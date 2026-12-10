// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:typed_data';

enum ScanFilterVariant {
  original,
  colour,
  blackAndWhite,
}

class CameraFrame {
  const CameraFrame({
    required this.width,
    required this.height,
    required this.yBytes,
    required this.yRowStride,
  });

  final int width;
  final int height;
  final Uint8List yBytes;
  final int yRowStride;
}

class QuadPoint {
  final double x;
  final double y;

  const QuadPoint(this.x, this.y);
}

class DocumentQuad {
  final QuadPoint topLeft;
  final QuadPoint topRight;
  final QuadPoint bottomRight;
  final QuadPoint bottomLeft;

  const DocumentQuad({
    required this.topLeft,
    required this.topRight,
    required this.bottomRight,
    required this.bottomLeft,
  });
}

class CapturedPage {
  const CapturedPage({
    required this.id,
    required this.rawImagePath,
    required this.output,
    required this.quad,
  });

  final String id;
  final String rawImagePath;
  final CapturedPageOutput output;
  final DocumentQuad quad;

  CapturedPage copyWith({
    String? id,
    String? rawImagePath,
    CapturedPageOutput? output,
    DocumentQuad? quad,
  }) {
    return CapturedPage(
      id: id ?? this.id,
      rawImagePath: rawImagePath ?? this.rawImagePath,
      output: output ?? this.output,
      quad: quad ?? this.quad,
    );
  }
}

class CapturedPageOutput {
  final String displayImagePath;
  final String ocrGrayscaleImagePath;
  final ScanFilterVariant selectedFilter;
  final int rotationDegrees;

  const CapturedPageOutput({
    required this.displayImagePath,
    required this.ocrGrayscaleImagePath,
    required this.selectedFilter,
    required this.rotationDegrees,
  });
}
