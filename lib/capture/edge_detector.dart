// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import 'capture_models.dart';

abstract class EdgeDetector {
  Future<DocumentQuad?> detectFile(String imagePath);

  Stream<DocumentQuad?> detectFrames(Stream<CameraFrame> frames);
}

class DartEdgeDetector implements EdgeDetector {
  DartEdgeDetector({
    this.minInterval = const Duration(milliseconds: 100),
  });

  final Duration minInterval;

  @override
  Future<DocumentQuad?> detectFile(String imagePath) {
    return compute(detectQuadInFile, imagePath);
  }

  @override
  Stream<DocumentQuad?> detectFrames(Stream<CameraFrame> frames) async* {
    CameraFrame? latest;
    bool done = false;
    final StreamSubscription<CameraFrame> subscription = frames.listen(
      (CameraFrame frame) {
        latest = frame;
      },
      onDone: () {
        done = true;
      },
    );
    try {
      while (!done || latest != null) {
        final CameraFrame? frame = latest;
        latest = null;
        if (frame == null) {
          await Future.delayed(const Duration(milliseconds: 20));
          continue;
        }
        final DateTime started = DateTime.now();
        yield await compute(detectQuadInFrame, frame);
        final Duration elapsed = DateTime.now().difference(started);
        if (elapsed < minInterval) {
          await Future.delayed(minInterval - elapsed);
        }
      }
    } finally {
      await subscription.cancel();
    }
  }
}

DocumentQuad? detectQuadInFile(String imagePath) {
  try {
    final Uint8List bytes = File(imagePath).readAsBytesSync();
    final img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return null;
    }
    final img.Image gray = img.grayscale(decoded);
    final Uint8List luminance = Uint8List(gray.width * gray.height);
    for (int y = 0; y < gray.height; y++) {
      for (int x = 0; x < gray.width; x++) {
        luminance[y * gray.width + x] = gray.getPixel(x, y).r.toInt();
      }
    }
    return detectQuadInLuminance(luminance, gray.width, gray.height);
  } catch (_) {
    return null;
  }
}

DocumentQuad? detectQuadInFrame(CameraFrame frame) {
  final Uint8List luminance = Uint8List(frame.width * frame.height);
  for (int y = 0; y < frame.height; y++) {
    final int rowStart = y * frame.yRowStride;
    for (int x = 0; x < frame.width; x++) {
      luminance[y * frame.width + x] = frame.yBytes[rowStart + x];
    }
  }
  return detectQuadInLuminance(luminance, frame.width, frame.height);
}

const int kDetectMaxSide = 360;
const int kDetectEdgeThreshold = 48;
const int kDetectMinComponentSize = 150;
const double kDetectMinAreaFraction = 0.08;

DocumentQuad? detectQuadInLuminance(
  Uint8List gray,
  int width,
  int height,
) {
  final _ScaledGray scaled = _downscale(gray, width, height, kDetectMaxSide);
  final Uint8List blurred =
      _boxBlur(scaled.bytes, scaled.width, scaled.height);
  final List<bool> edges =
      _sobelEdges(blurred, scaled.width, scaled.height);
  final List<math.Point<int>> component =
      _largestComponent(edges, scaled.width, scaled.height);
  if (component.length < kDetectMinComponentSize) {
    return null;
  }
  final List<math.Point<int>> hull = _convexHull(component);
  if (hull.length < 4) {
    return null;
  }
  final List<math.Point<int>> corners = _reduceToQuad(hull);
  final List<math.Point<int>> ordered = _orderCorners(corners);
  final double area = _polygonArea(ordered);
  if (area < kDetectMinAreaFraction * scaled.width * scaled.height) {
    return null;
  }
  return DocumentQuad(
    topLeft: QuadPoint(
      ordered[0].x / scaled.width,
      ordered[0].y / scaled.height,
    ),
    topRight: QuadPoint(
      ordered[1].x / scaled.width,
      ordered[1].y / scaled.height,
    ),
    bottomRight: QuadPoint(
      ordered[2].x / scaled.width,
      ordered[2].y / scaled.height,
    ),
    bottomLeft: QuadPoint(
      ordered[3].x / scaled.width,
      ordered[3].y / scaled.height,
    ),
  );
}

class _ScaledGray {
  const _ScaledGray(this.bytes, this.width, this.height);

  final Uint8List bytes;
  final int width;
  final int height;
}

_ScaledGray _downscale(
  Uint8List src,
  int width,
  int height,
  int maxSide,
) {
  final int longSide = math.max(width, height);
  if (longSide <= maxSide) {
    return _ScaledGray(Uint8List.fromList(src), width, height);
  }
  final double scale = maxSide / longSide;
  final int outWidth = math.max(1, (width * scale).round());
  final int outHeight = math.max(1, (height * scale).round());
  final Uint8List out = Uint8List(outWidth * outHeight);
  for (int y = 0; y < outHeight; y++) {
    final int y0 = (y / scale).floor();
    final int y1 = math.min(height, ((y + 1) / scale).ceil());
    for (int x = 0; x < outWidth; x++) {
      final int x0 = (x / scale).floor();
      final int x1 = math.min(width, ((x + 1) / scale).ceil());
      int sum = 0;
      int count = 0;
      for (int sy = y0; sy < y1; sy++) {
        for (int sx = x0; sx < x1; sx++) {
          sum += src[sy * width + sx];
          count++;
        }
      }
      out[y * outWidth + x] = count == 0 ? 0 : sum ~/ count;
    }
  }
  return _ScaledGray(out, outWidth, outHeight);
}

Uint8List _boxBlur(Uint8List src, int width, int height) {
  final Uint8List tmp = Uint8List(src.length);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final int xm = x == 0 ? 0 : x - 1;
      final int xp = x == width - 1 ? width - 1 : x + 1;
      tmp[y * width + x] =
          (src[y * width + xm] + src[y * width + x] + src[y * width + xp]) ~/
              3;
    }
  }
  final Uint8List out = Uint8List(src.length);
  for (int y = 0; y < height; y++) {
    final int ym = y == 0 ? 0 : y - 1;
    final int yp = y == height - 1 ? height - 1 : y + 1;
    for (int x = 0; x < width; x++) {
      out[y * width + x] =
          (tmp[ym * width + x] + tmp[y * width + x] + tmp[yp * width + x]) ~/
              3;
    }
  }
  return out;
}

List<bool> _sobelEdges(Uint8List src, int width, int height) {
  final List<bool> edges = List<bool>.filled(width * height, false);
  for (int y = 1; y < height - 1; y++) {
    for (int x = 1; x < width - 1; x++) {
      final int gx = -src[(y - 1) * width + x - 1] -
          2 * src[y * width + x - 1] -
          src[(y + 1) * width + x - 1] +
          src[(y - 1) * width + x + 1] +
          2 * src[y * width + x + 1] +
          src[(y + 1) * width + x + 1];
      final int gy = -src[(y - 1) * width + x - 1] -
          2 * src[(y - 1) * width + x] -
          src[(y - 1) * width + x + 1] +
          src[(y + 1) * width + x - 1] +
          2 * src[(y + 1) * width + x] +
          src[(y + 1) * width + x + 1];
      edges[y * width + x] = gx.abs() + gy.abs() > kDetectEdgeThreshold;
    }
  }
  return edges;
}

List<math.Point<int>> _largestComponent(
  List<bool> edges,
  int width,
  int height,
) {
  final List<bool> seen = List<bool>.filled(width * height, false);
  List<math.Point<int>> best = <math.Point<int>>[];
  final List<int> stack = <int>[];
  for (int start = 0; start < edges.length; start++) {
    if (!edges[start] || seen[start]) {
      continue;
    }
    final List<math.Point<int>> component = <math.Point<int>>[];
    stack.add(start);
    seen[start] = true;
    while (stack.isNotEmpty) {
      final int index = stack.removeLast();
      final int x = index % width;
      final int y = index ~/ width;
      component.add(math.Point<int>(x, y));
      for (int dy = -1; dy <= 1; dy++) {
        final int ny = y + dy;
        if (ny < 0 || ny >= height) {
          continue;
        }
        for (int dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) {
            continue;
          }
          final int nx = x + dx;
          if (nx < 0 || nx >= width) {
            continue;
          }
          final int nextIndex = ny * width + nx;
          if (edges[nextIndex] && !seen[nextIndex]) {
            seen[nextIndex] = true;
            stack.add(nextIndex);
          }
        }
      }
    }
    if (component.length > best.length) {
      best = component;
    }
  }
  return best;
}

List<math.Point<int>> _convexHull(List<math.Point<int>> points) {
  final List<math.Point<int>> sorted = List<math.Point<int>>.from(points)
    ..sort((math.Point<int> a, math.Point<int> b) {
      if (a.x != b.x) {
        return a.x.compareTo(b.x);
      }
      return a.y.compareTo(b.y);
    });
  int cross(math.Point<int> o, math.Point<int> a, math.Point<int> b) {
    return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x);
  }

  final List<math.Point<int>> lower = <math.Point<int>>[];
  for (final math.Point<int> point in sorted) {
    while (lower.length >= 2 &&
        cross(lower[lower.length - 2], lower[lower.length - 1], point) <=
            0) {
      lower.removeLast();
    }
    lower.add(point);
  }
  final List<math.Point<int>> upper = <math.Point<int>>[];
  for (final math.Point<int> point in sorted.reversed) {
    while (upper.length >= 2 &&
        cross(upper[upper.length - 2], upper[upper.length - 1], point) <=
            0) {
      upper.removeLast();
    }
    upper.add(point);
  }
  lower.removeLast();
  upper.removeLast();
  return lower + upper;
}

List<math.Point<int>> _reduceToQuad(List<math.Point<int>> hull) {
  final List<math.Point<int>> polygon = List<math.Point<int>>.from(hull);
  double triangleArea(
    math.Point<int> a,
    math.Point<int> b,
    math.Point<int> c,
  ) {
    return ((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)).abs() /
        2.0;
  }

  while (polygon.length > 4) {
    int removeIndex = 0;
    double removeArea = double.infinity;
    for (int i = 0; i < polygon.length; i++) {
      final math.Point<int> prev =
          polygon[(i - 1 + polygon.length) % polygon.length];
      final math.Point<int> next = polygon[(i + 1) % polygon.length];
      final double area = triangleArea(prev, polygon[i], next);
      if (area < removeArea) {
        removeArea = area;
        removeIndex = i;
      }
    }
    polygon.removeAt(removeIndex);
  }
  return polygon;
}

List<math.Point<int>> _orderCorners(List<math.Point<int>> corners) {
  double cx = 0;
  double cy = 0;
  for (final math.Point<int> point in corners) {
    cx += point.x;
    cy += point.y;
  }
  cx /= corners.length;
  cy /= corners.length;
  final List<math.Point<int>> sorted = List<math.Point<int>>.from(corners)
    ..sort((math.Point<int> a, math.Point<int> b) {
      final double angleA = math.atan2(a.y - cy, a.x - cx);
      final double angleB = math.atan2(b.y - cy, b.x - cx);
      return angleA.compareTo(angleB);
    });
  int topLeft = 0;
  int minSum = sorted[0].x + sorted[0].y;
  for (int i = 1; i < sorted.length; i++) {
    final int sum = sorted[i].x + sorted[i].y;
    if (sum < minSum) {
      minSum = sum;
      topLeft = i;
    }
  }
  return <math.Point<int>>[
    for (int i = 0; i < sorted.length; i++)
      sorted[(topLeft + i) % sorted.length],
  ];
}

double _polygonArea(List<math.Point<int>> polygon) {
  double sum = 0;
  for (int i = 0; i < polygon.length; i++) {
    final math.Point<int> current = polygon[i];
    final math.Point<int> next = polygon[(i + 1) % polygon.length];
    sum += current.x * next.y - next.x * current.y;
  }
  return sum.abs() / 2.0;
}
