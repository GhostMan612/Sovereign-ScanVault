// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'capture_models.dart';
import 'quad_geometry.dart';

const int kMaxWarpLongSide = 2048;
const int kDisplayJpegQuality = 88;
const int kGrayscaleJpegQuality = 85;

class ProcessPageRequest {
  const ProcessPageRequest({
    required this.rawImagePath,
    required this.quad,
    required this.filter,
    required this.rotationDegrees,
    required this.displayOutputPath,
    required this.grayscaleOutputPath,
  });

  final String rawImagePath;
  final DocumentQuad quad;
  final ScanFilterVariant filter;
  final int rotationDegrees;
  final String displayOutputPath;
  final String grayscaleOutputPath;
}

List<double> solveHomography(
  List<QuadPoint> source,
  List<QuadPoint> destination,
) {
  final List<List<double>> matrix = List<List<double>>.generate(
    8,
    (_) => List<double>.filled(9, 0),
  );
  for (int i = 0; i < 4; i++) {
    final double sx = source[i].x;
    final double sy = source[i].y;
    final double dx = destination[i].x;
    final double dy = destination[i].y;
    matrix[i * 2][0] = sx;
    matrix[i * 2][1] = sy;
    matrix[i * 2][2] = 1;
    matrix[i * 2][6] = -dx * sx;
    matrix[i * 2][7] = -dx * sy;
    matrix[i * 2][8] = dx;
    matrix[i * 2 + 1][3] = sx;
    matrix[i * 2 + 1][4] = sy;
    matrix[i * 2 + 1][5] = 1;
    matrix[i * 2 + 1][6] = -dy * sx;
    matrix[i * 2 + 1][7] = -dy * sy;
    matrix[i * 2 + 1][8] = dy;
  }
  for (int column = 0; column < 8; column++) {
    int pivotRow = column;
    double pivotValue = matrix[column][column].abs();
    for (int row = column + 1; row < 8; row++) {
      final double candidate = matrix[row][column].abs();
      if (candidate > pivotValue) {
        pivotValue = candidate;
        pivotRow = row;
      }
    }
    if (pivotValue == 0) {
      return <double>[1, 0, 0, 0, 1, 0, 0, 0];
    }
    if (pivotRow != column) {
      final List<double> swapped = matrix[pivotRow];
      matrix[pivotRow] = matrix[column];
      matrix[column] = swapped;
    }
    final double divisor = matrix[column][column];
    for (int j = column; j < 9; j++) {
      matrix[column][j] /= divisor;
    }
    for (int row = 0; row < 8; row++) {
      if (row == column) {
        continue;
      }
      final double factor = matrix[row][column];
      if (factor == 0) {
        continue;
      }
      for (int j = column; j < 9; j++) {
        matrix[row][j] -= factor * matrix[column][j];
      }
    }
  }
  return List<double>.generate(8, (int i) => matrix[i][8]);
}

img.Image warpPerspective(img.Image source, DocumentQuad quad) {
  final DocumentQuad pixelQuad =
      QuadGeometry.toPixels(quad, source.width, source.height);
  final double top =
      QuadGeometry.edgeLength(pixelQuad.topLeft, pixelQuad.topRight);
  final double bottom =
      QuadGeometry.edgeLength(pixelQuad.bottomLeft, pixelQuad.bottomRight);
  final double left =
      QuadGeometry.edgeLength(pixelQuad.topLeft, pixelQuad.bottomLeft);
  final double right =
      QuadGeometry.edgeLength(pixelQuad.topRight, pixelQuad.bottomRight);
  int outWidth = ((top + bottom) / 2.0).round();
  int outHeight = ((left + right) / 2.0).round();
  outWidth = outWidth.clamp(1, source.width);
  outHeight = outHeight.clamp(1, source.height);
  final int longSide = math.max(outWidth, outHeight);
  if (longSide > kMaxWarpLongSide) {
    final double scale = kMaxWarpLongSide / longSide;
    outWidth = (outWidth * scale).round().clamp(1, kMaxWarpLongSide);
    outHeight = (outHeight * scale).round().clamp(1, kMaxWarpLongSide);
  }
  final List<QuadPoint> destination = <QuadPoint>[
    const QuadPoint(0, 0),
    QuadPoint(outWidth.toDouble(), 0),
    QuadPoint(outWidth.toDouble(), outHeight.toDouble()),
    QuadPoint(0, outHeight.toDouble()),
  ];
  final List<QuadPoint> sourcePoints = <QuadPoint>[
    pixelQuad.topLeft,
    pixelQuad.topRight,
    pixelQuad.bottomRight,
    pixelQuad.bottomLeft,
  ];
  final List<double> h = solveHomography(destination, sourcePoints);
  final img.Image output = img.Image(width: outWidth, height: outHeight);
  for (int y = 0; y < outHeight; y++) {
    for (int x = 0; x < outWidth; x++) {
      final double denominator =
          h[6] * x + h[7] * y + 1.0;
      final double srcX = (h[0] * x + h[1] * y + h[2]) / denominator;
      final double srcY = (h[3] * x + h[4] * y + h[5]) / denominator;
      final List<int> rgb = sampleBilinear(source, srcX, srcY);
      output.setPixelRgb(x, y, rgb[0], rgb[1], rgb[2]);
    }
  }
  return output;
}

List<int> sampleBilinear(img.Image source, double x, double y) {
  final int x0 = x.floor().clamp(0, source.width - 1);
  final int y0 = y.floor().clamp(0, source.height - 1);
  final int x1 = (x0 + 1).clamp(0, source.width - 1);
  final int y1 = (y0 + 1).clamp(0, source.height - 1);
  final double fx = (x - x0).clamp(0.0, 1.0);
  final double fy = (y - y0).clamp(0.0, 1.0);
  final img.Pixel p00 = source.getPixel(x0, y0);
  final img.Pixel p10 = source.getPixel(x1, y0);
  final img.Pixel p01 = source.getPixel(x0, y1);
  final img.Pixel p11 = source.getPixel(x1, y1);
  int blend(num a, num b, num c, num d) {
    final double value = a * (1 - fx) * (1 - fy) +
        b * fx * (1 - fy) +
        c * (1 - fx) * fy +
        d * fx * fy;
    return value.round().clamp(0, 255);
  }

  return <int>[
    blend(p00.r, p10.r, p01.r, p11.r),
    blend(p00.g, p10.g, p01.g, p11.g),
    blend(p00.b, p10.b, p01.b, p11.b),
  ];
}

img.Image applyFilter(img.Image corrected, ScanFilterVariant filter) {
  switch (filter) {
    case ScanFilterVariant.original:
      return img.Image.from(corrected);
    case ScanFilterVariant.colour:
      return img.adjustColor(
        corrected,
        contrast: 1.2,
        saturation: 1.15,
        brightness: 1.05,
      );
    case ScanFilterVariant.blackAndWhite:
      return adaptiveThreshold(img.grayscale(corrected));
  }
}

img.Image grayscaleEnhanced(img.Image corrected) {
  return img.adjustColor(
    img.grayscale(corrected),
    contrast: 1.3,
  );
}

img.Image adaptiveThreshold(img.Image gray) {
  final int width = gray.width;
  final int height = gray.height;
  final int block = math.max(16, math.min(width, height) ~/ 12);
  final List<List<int>> integral = List<List<int>>.generate(
    height + 1,
    (_) => List<int>.filled(width + 1, 0),
  );
  for (int y = 0; y < height; y++) {
    int rowSum = 0;
    for (int x = 0; x < width; x++) {
      rowSum += gray.getPixel(x, y).r.toInt();
      integral[y + 1][x + 1] = integral[y][x + 1] + rowSum;
    }
  }

  int blockMean(int x0, int y0, int x1, int y1) {
    final int count = (x1 - x0) * (y1 - y0);
    final int sum = integral[y1][x1] -
        integral[y0][x1] -
        integral[y1][x0] +
        integral[y0][x0];
    return sum ~/ count;
  }

  final img.Image output = img.Image(width: width, height: height);
  for (int y = 0; y < height; y++) {
    final int y0 = math.max(0, y - block ~/ 2);
    final int y1 = math.min(height, y + block ~/ 2);
    for (int x = 0; x < width; x++) {
      final int x0 = math.max(0, x - block ~/ 2);
      final int x1 = math.min(width, x + block ~/ 2);
      final int threshold = blockMean(x0, y0, x1, y1) - 12;
      final int value = gray.getPixel(x, y).r.toInt();
      final int out = value < threshold ? 0 : 255;
      output.setPixelRgb(x, y, out, out, out);
    }
  }
  return output;
}

img.Image applyRotation(img.Image image, int rotationDegrees) {
  final int normalized = ((rotationDegrees % 360) + 360) % 360;
  if (normalized == 0) {
    return img.Image.from(image);
  }
  return img.copyRotate(image, angle: normalized);
}

CapturedPageOutput processPageInIsolate(ProcessPageRequest request) {
  final Uint8List rawBytes = File(request.rawImagePath).readAsBytesSync();
  final img.Image? decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    throw StateError('Undecodable image: ${request.rawImagePath}');
  }
  final img.Image corrected = warpPerspective(decoded, request.quad);
  final img.Image display = applyRotation(
    applyFilter(corrected, request.filter),
    request.rotationDegrees,
  );
  final img.Image gray = applyRotation(
    grayscaleEnhanced(corrected),
    request.rotationDegrees,
  );
  writeAtomicBytesSync(
    request.displayOutputPath,
    img.encodeJpg(display, quality: kDisplayJpegQuality),
  );
  writeAtomicBytesSync(
    request.grayscaleOutputPath,
    img.encodeJpg(gray, quality: kGrayscaleJpegQuality),
  );
  return CapturedPageOutput(
    displayImagePath: request.displayOutputPath,
    ocrGrayscaleImagePath: request.grayscaleOutputPath,
    selectedFilter: request.filter,
    rotationDegrees: request.rotationDegrees,
  );
}

void writeAtomicBytesSync(String targetPath, List<int> bytes) {
  final File tmpFile = File('$targetPath.tmp');
  final File targetFile = File(targetPath);
  targetFile.parent.createSync(recursive: true);
  tmpFile.writeAsBytesSync(bytes, flush: true);
  tmpFile.renameSync(targetPath);
}
