// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

enum ScanFilterVariant {
  original,
  colour,
  blackAndWhite,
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
