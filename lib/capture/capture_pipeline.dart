// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';

import 'package:flutter/foundation.dart';

import 'capture_models.dart';
import 'edge_detector.dart';
import 'image_pipeline.dart';

abstract class CapturePipeline {
  Future<DocumentQuad?> detectEdges(String rawFramePath);

  Future<CapturedPageOutput> processPage({
    required String rawImagePath,
    required DocumentQuad quad,
    required ScanFilterVariant filter,
    int rotationDegrees = 0,
  });
}

class ImageCapturePipeline implements CapturePipeline {
  ImageCapturePipeline({
    required EdgeDetector detector,
    required Future<Directory> workingDirectory,
  })  : _detector = detector,
        _workingDirectory = workingDirectory;

  final EdgeDetector _detector;
  final Future<Directory> _workingDirectory;
  int _pageCounter = 0;

  @override
  Future<DocumentQuad?> detectEdges(String rawFramePath) {
    return _detector.detectFile(rawFramePath);
  }

  @override
  Future<CapturedPageOutput> processPage({
    required String rawImagePath,
    required DocumentQuad quad,
    required ScanFilterVariant filter,
    int rotationDegrees = 0,
  }) async {
    final Directory directory = await _workingDirectory;
    await directory.create(recursive: true);
    _pageCounter++;
    final String stamp =
        '${DateTime.now().microsecondsSinceEpoch}_$_pageCounter';
    final ProcessPageRequest request = ProcessPageRequest(
      rawImagePath: rawImagePath,
      quad: quad,
      filter: filter,
      rotationDegrees: rotationDegrees,
      displayOutputPath: '${directory.path}/page_${stamp}_display.jpg',
      grayscaleOutputPath: '${directory.path}/page_${stamp}_gray.jpg',
    );
    return compute(processPageInIsolate, request);
  }
}
