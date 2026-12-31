// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../capture/capture_models.dart';
import '../../capture/capture_session.dart';
import '../../core/asset_paths.dart';
import '../routes.dart';

class S02CameraScreen extends StatefulWidget {
  final CaptureSession session;

  const S02CameraScreen({super.key, required this.session});

  @override
  State<S02CameraScreen> createState() => _S02CameraScreenState();
}

class _S02CameraScreenState extends State<S02CameraScreen> {
  @override
  void initState() {
    super.initState();
    widget.session.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.session,
      builder: (BuildContext context, Widget? child) {
        final CaptureSession session = widget.session;
        if (session.isInitializing) {
          return Scaffold(
            appBar: AppBar(title: const Text('S-02 Camera Capture')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (!session.hasPermission) {
          return Scaffold(
            appBar: AppBar(title: const Text('S-02 Camera Capture')),
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'ScanVault needs the camera to scan a page. '
                    'Photos stay on your phone.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => session.initialize(),
                    child: const Text('Allow camera'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => session.openSettings(),
                    child: const Text('Open Settings'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Not now'),
                  ),
                ],
              ),
            ),
          );
        }
        final CameraController? controller = session.controller;
        if (controller == null || !controller.value.isInitialized) {
          return Scaffold(
            appBar: AppBar(title: const Text('S-02 Camera Capture')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('S-02 Camera Capture'),
            actions: [
              IconButton(
                icon: Icon(
                  session.flashOn ? Icons.flash_on : Icons.flash_off,
                ),
                onPressed: () => session.toggleFlash(),
              ),
              IconButton(
                icon: Icon(
                  session.autoCaptureEnabled
                      ? Icons.auto_awesome
                      : Icons.auto_awesome_outlined,
                ),
                onPressed: () => session.toggleAutoCapture(),
              ),
            ],
          ),
          body: Column(
            children: [
              if (session.isLowLight)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'Low light - move to a brighter spot for a sharper scan.',
                  ),
                ),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CameraPreview(controller),
                    IgnorePointer(
                      child: Opacity(
                        opacity: session.currentQuad == null ? 0.85 : 0.35,
                        child: Image.asset(
                          ScanVaultAssets.cameraHudOverlay,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    CustomPaint(
                      painter: QuadOverlayPainter(
                        quad: session.currentQuad,
                        sensorOrientation: session.sensorOrientation,
                      ),
                    ),
                    if (session.currentQuad == null)
                      const Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'Point at a document - or tap Add page to capture manually.',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    FilledButton.icon(
                      onPressed: session.isCapturing
                          ? null
                          : () => session.captureStill(),
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text('Add page (${session.pageCount})'),
                    ),
                    FilledButton(
                      onPressed: session.pageCount == 0
                          ? null
                          : () => Navigator.pushNamed(
                                context,
                                AppRoutes.s03Review,
                              ),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class QuadOverlayPainter extends CustomPainter {
  QuadOverlayPainter({required this.quad, required this.sensorOrientation});

  final DocumentQuad? quad;
  final int sensorOrientation;

  @override
  void paint(Canvas canvas, Size size) {
    final DocumentQuad? corners = quad;
    if (corners == null) {
      return;
    }
    final Paint paint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final List<Offset> points = <Offset>[
      _map(corners.topLeft, size),
      _map(corners.topRight, size),
      _map(corners.bottomRight, size),
      _map(corners.bottomLeft, size),
    ];
    final Path path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();
    canvas.drawPath(path, paint);
    final Paint dotPaint = Paint()..color = const Color(0xFFFFC107);
    for (final Offset point in points) {
      canvas.drawCircle(point, 8, dotPaint);
    }
  }

  Offset _map(QuadPoint point, Size size) {
    if (sensorOrientation == 90 || sensorOrientation == 270) {
      final double x = sensorOrientation == 90 ? point.y : 1 - point.y;
      final double y = sensorOrientation == 90 ? 1 - point.x : point.x;
      return Offset(x * size.width, y * size.height);
    }
    return Offset(point.x * size.width, point.y * size.height);
  }

  @override
  bool shouldRepaint(QuadOverlayPainter oldDelegate) {
    return oldDelegate.quad != quad ||
        oldDelegate.sensorOrientation != sensorOrientation;
  }
}
