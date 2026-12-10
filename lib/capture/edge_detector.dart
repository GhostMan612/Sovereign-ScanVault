// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:document_scan/document_scan.dart';

import 'capture_models.dart';

abstract class EdgeDetector {
  Future<DocumentQuad?> detectFile(String imagePath);

  Stream<DocumentQuad?> detectFrames(Stream<ScanInput> frames);
}

class DocumentScanEdgeDetector implements EdgeDetector {
  DocumentScanEdgeDetector({DocumentDetector? detector})
      : _detector = detector ?? DocumentDetector();

  final DocumentDetector _detector;

  @override
  Future<DocumentQuad?> detectFile(String imagePath) async {
    try {
      final DocumentCorners? corners =
          await _detector.detect(ScanInput.file(imagePath));
      return _toQuad(corners);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<DocumentQuad?> detectFrames(Stream<ScanInput> frames) {
    return _detector
        .detectStream(
          frames,
          minInterval: const Duration(milliseconds: 100),
          stabilize: CornerStabilizer(),
        )
        .map((DetectionEvent event) {
      if (event is DetectionSuccess) {
        return _toQuad(event.corners);
      }
      return null;
    });
  }

  DocumentQuad? _toQuad(DocumentCorners? corners) {
    if (corners == null) {
      return null;
    }
    return DocumentQuad(
      topLeft: QuadPoint(corners.topLeft.x, corners.topLeft.y),
      topRight: QuadPoint(corners.topRight.x, corners.topRight.y),
      bottomRight: QuadPoint(corners.bottomRight.x, corners.bottomRight.y),
      bottomLeft: QuadPoint(corners.bottomLeft.x, corners.bottomLeft.y),
    );
  }
}
