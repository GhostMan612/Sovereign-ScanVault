// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:document_scan/document_scan.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import 'capture_models.dart';
import 'capture_pipeline.dart';
import 'edge_detector.dart';
import 'quad_geometry.dart';
import 'quad_stability.dart';

class CaptureSession extends ChangeNotifier {
  CaptureSession({
    required CapturePipeline pipeline,
    required EdgeDetector detector,
  })  : _pipeline = pipeline,
        _detector = detector;

  final CapturePipeline _pipeline;
  final EdgeDetector _detector;
  final QuadStabilityTracker _stabilityTracker = QuadStabilityTracker();

  CameraController? _controller;
  StreamController<ScanInput>? _frameController;
  StreamSubscription<DocumentQuad?>? _detectionSubscription;
  bool _isCapturing = false;
  bool _isInitializing = false;
  bool _hasPermission = false;
  bool _permissionPermanentlyDenied = false;
  bool _autoCaptureEnabled = true;
  bool _flashOn = false;
  bool _isLowLight = false;
  int _sensorOrientation = 0;
  DocumentQuad? _currentQuad;
  final List<CapturedPage> _pages = <CapturedPage>[];
  int _pageIdCounter = 0;

  CameraController? get controller => _controller;
  bool get isCapturing => _isCapturing;
  bool get isInitializing => _isInitializing;
  bool get hasPermission => _hasPermission;
  bool get permissionPermanentlyDenied => _permissionPermanentlyDenied;
  bool get autoCaptureEnabled => _autoCaptureEnabled;
  bool get flashOn => _flashOn;
  bool get isLowLight => _isLowLight;
  int get sensorOrientation => _sensorOrientation;
  DocumentQuad? get currentQuad => _currentQuad;
  List<CapturedPage> get pages => List<CapturedPage>.unmodifiable(_pages);
  int get pageCount => _pages.length;

  Future<void> initialize() async {
    if (_controller != null || _isInitializing) {
      return;
    }
    _isInitializing = true;
    notifyListeners();
    final PermissionStatus status = await Permission.camera.status;
    PermissionStatus granted = status;
    if (status.isDenied) {
      granted = await Permission.camera.request();
    }
    if (!granted.isGranted) {
      _hasPermission = false;
      _permissionPermanentlyDenied = granted.isPermanentlyDenied;
      _isInitializing = false;
      notifyListeners();
      return;
    }
    _hasPermission = true;
    final List<CameraDescription> cameras = await availableCameras();
    final CameraDescription description = cameras.firstWhere(
      (CameraDescription camera) =>
          camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    _sensorOrientation = description.sensorOrientation;
    final CameraController controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await controller.initialize();
    _controller = controller;
    _isInitializing = false;
    notifyListeners();
    await _startDetection();
  }

  Future<void> _startDetection() async {
    final CameraController? controller = _controller;
    if (controller == null) {
      return;
    }
    _frameController = StreamController<ScanInput>();
    _detectionSubscription = _detector
        .detectFrames(_frameController!.stream)
        .listen(_onDetection);
    await controller.startImageStream(_onCameraImage);
  }

  void _onCameraImage(CameraImage image) {
    _updateLowLight(image);
    final StreamController<ScanInput>? frames = _frameController;
    if (frames == null || frames.isClosed) {
      return;
    }
    frames.add(
      ScanInput.yuvFrame(
        width: image.width,
        height: image.height,
        rotation: _sensorOrientation,
        yBytes: image.planes[0].bytes,
        uBytes: image.planes[1].bytes,
        vBytes: image.planes[2].bytes,
        yRowStride: image.planes[0].bytesPerRow,
        uvRowStride: image.planes[1].bytesPerRow,
        uvPixelStride: image.planes[1].bytesPerPixel ?? 1,
      ),
    );
  }

  void _updateLowLight(CameraImage image) {
    final Uint8List yPlane = image.planes[0].bytes;
    int sum = 0;
    int count = 0;
    for (int i = 0; i < yPlane.length; i += 32) {
      sum += yPlane[i];
      count++;
    }
    final bool lowLight = count > 0 && (sum / count) < 45;
    if (lowLight != _isLowLight) {
      _isLowLight = lowLight;
      notifyListeners();
    }
  }

  void _onDetection(DocumentQuad? quad) {
    _currentQuad = quad;
    final bool stable = _stabilityTracker.observe(quad, DateTime.now());
    if (stable && _autoCaptureEnabled && !_isCapturing) {
      unawaited(captureStill());
    }
    notifyListeners();
  }

  Future<void> captureStill() async {
    final CameraController? controller = _controller;
    if (controller == null || _isCapturing) {
      return;
    }
    _isCapturing = true;
    notifyListeners();
    try {
      final XFile file = await controller.takePicture();
      await addPageFromRaw(file.path, _currentQuad);
    } finally {
      _isCapturing = false;
      notifyListeners();
    }
  }

  Future<CapturedPage?> addPageFromRaw(
    String rawImagePath,
    DocumentQuad? quad,
  ) async {
    final DocumentQuad effectiveQuad = quad ?? QuadGeometry.fullFrame();
    final CapturedPageOutput output = await _pipeline.processPage(
      rawImagePath: rawImagePath,
      quad: effectiveQuad,
      filter: ScanFilterVariant.original,
    );
    _pageIdCounter++;
    final CapturedPage page = CapturedPage(
      id: 'page_$_pageIdCounter',
      rawImagePath: rawImagePath,
      output: output,
      quad: effectiveQuad,
    );
    _pages.add(page);
    _stabilityTracker.reset();
    notifyListeners();
    return page;
  }

  Future<void> reorderPage(int oldIndex, int newIndex) async {
    if (oldIndex < 0 ||
        oldIndex >= _pages.length ||
        newIndex < 0 ||
        newIndex >= _pages.length) {
      return;
    }
    final CapturedPage page = _pages.removeAt(oldIndex);
    _pages.insert(newIndex, page);
    notifyListeners();
  }

  Future<void> deletePage(String pageId) async {
    final int index =
        _pages.indexWhere((CapturedPage page) => page.id == pageId);
    if (index < 0) {
      return;
    }
    final CapturedPage page = _pages.removeAt(index);
    await _deleteFile(page.rawImagePath);
    await _deleteFile(page.output.displayImagePath);
    await _deleteFile(page.output.ocrGrayscaleImagePath);
    notifyListeners();
  }

  Future<void> _deleteFile(String path) async {
    final File file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> setPageFilter(
    String pageId,
    ScanFilterVariant filter,
  ) async {
    final int index =
        _pages.indexWhere((CapturedPage page) => page.id == pageId);
    if (index < 0) {
      return;
    }
    final CapturedPage page = _pages[index];
    if (page.output.selectedFilter == filter) {
      return;
    }
    final CapturedPageOutput output = await _pipeline.processPage(
      rawImagePath: page.rawImagePath,
      quad: page.quad,
      filter: filter,
      rotationDegrees: page.output.rotationDegrees,
    );
    _pages[index] = page.copyWith(output: output);
    notifyListeners();
  }

  Future<void> rotatePage(String pageId) async {
    final int index =
        _pages.indexWhere((CapturedPage page) => page.id == pageId);
    if (index < 0) {
      return;
    }
    final CapturedPage page = _pages[index];
    final int rotation = (page.output.rotationDegrees + 90) % 360;
    final CapturedPageOutput output = await _pipeline.processPage(
      rawImagePath: page.rawImagePath,
      quad: page.quad,
      filter: page.output.selectedFilter,
      rotationDegrees: rotation,
    );
    _pages[index] = page.copyWith(output: output);
    notifyListeners();
  }

  Future<void> updatePageQuad(String pageId, DocumentQuad quad) async {
    final int index =
        _pages.indexWhere((CapturedPage page) => page.id == pageId);
    if (index < 0) {
      return;
    }
    final CapturedPage page = _pages[index];
    final CapturedPageOutput output = await _pipeline.processPage(
      rawImagePath: page.rawImagePath,
      quad: quad,
      filter: page.output.selectedFilter,
      rotationDegrees: page.output.rotationDegrees,
    );
    _pages[index] = page.copyWith(output: output, quad: quad);
    notifyListeners();
  }

  Future<void> toggleFlash() async {
    final CameraController? controller = _controller;
    if (controller == null) {
      return;
    }
    _flashOn = !_flashOn;
    await controller.setFlashMode(
      _flashOn ? FlashMode.torch : FlashMode.off,
    );
    notifyListeners();
  }

  void toggleAutoCapture() {
    _autoCaptureEnabled = !_autoCaptureEnabled;
    _stabilityTracker.reset();
    notifyListeners();
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }

  @override
  void dispose() {
    unawaited(_detectionSubscription?.cancel());
    unawaited(_frameController?.close());
    final CameraController? controller = _controller;
    if (controller != null) {
      unawaited(controller.stopImageStream());
      unawaited(controller.dispose());
    }
    super.dispose();
  }
}
