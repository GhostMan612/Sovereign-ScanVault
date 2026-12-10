// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:math' as math;

import 'capture_models.dart';

class QuadGeometry {
  static double edgeLength(QuadPoint a, QuadPoint b) {
    final double dx = a.x - b.x;
    final double dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  static double aspectRatio(DocumentQuad quad) {
    final double top = edgeLength(quad.topLeft, quad.topRight);
    final double bottom = edgeLength(quad.bottomLeft, quad.bottomRight);
    final double left = edgeLength(quad.topLeft, quad.bottomLeft);
    final double right = edgeLength(quad.topRight, quad.bottomRight);
    final double width = (top + bottom) / 2.0;
    final double height = (left + right) / 2.0;
    if (height == 0) {
      return 1.0;
    }
    return width / height;
  }

  static double area(DocumentQuad quad) {
    final List<QuadPoint> points = <QuadPoint>[
      quad.topLeft,
      quad.topRight,
      quad.bottomRight,
      quad.bottomLeft,
    ];
    double sum = 0;
    for (int i = 0; i < points.length; i++) {
      final QuadPoint current = points[i];
      final QuadPoint next = points[(i + 1) % points.length];
      sum += current.x * next.y - next.x * current.y;
    }
    return sum.abs() / 2.0;
  }

  static double maxCornerDistance(DocumentQuad a, DocumentQuad b) {
    final List<double> distances = <double>[
      edgeLength(a.topLeft, b.topLeft),
      edgeLength(a.topRight, b.topRight),
      edgeLength(a.bottomRight, b.bottomRight),
      edgeLength(a.bottomLeft, b.bottomLeft),
    ];
    return distances.reduce(math.max);
  }

  static DocumentQuad toPixels(DocumentQuad quad, int width, int height) {
    return DocumentQuad(
      topLeft: QuadPoint(quad.topLeft.x * width, quad.topLeft.y * height),
      topRight: QuadPoint(quad.topRight.x * width, quad.topRight.y * height),
      bottomRight:
          QuadPoint(quad.bottomRight.x * width, quad.bottomRight.y * height),
      bottomLeft:
          QuadPoint(quad.bottomLeft.x * width, quad.bottomLeft.y * height),
    );
  }

  static DocumentQuad toNormalized(DocumentQuad quad, int width, int height) {
    return DocumentQuad(
      topLeft: QuadPoint(quad.topLeft.x / width, quad.topLeft.y / height),
      topRight: QuadPoint(quad.topRight.x / width, quad.topRight.y / height),
      bottomRight:
          QuadPoint(quad.bottomRight.x / width, quad.bottomRight.y / height),
      bottomLeft:
          QuadPoint(quad.bottomLeft.x / width, quad.bottomLeft.y / height),
    );
  }

  static DocumentQuad fullFrame() {
    return const DocumentQuad(
      topLeft: QuadPoint(0, 0),
      topRight: QuadPoint(1, 0),
      bottomRight: QuadPoint(1, 1),
      bottomLeft: QuadPoint(0, 1),
    );
  }
}
