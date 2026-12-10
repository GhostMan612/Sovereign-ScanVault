// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sovereign_scanvault/capture/capture_models.dart';
import 'package:sovereign_scanvault/capture/image_pipeline.dart';
import 'package:sovereign_scanvault/capture/quad_geometry.dart';

Uint8List testJpeg(int width, int height) {
  final img.Image image = img.Image(width: width, height: height);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final bool dark = x > width ~/ 4 &&
          x < (width * 3) ~/ 4 &&
          y > height ~/ 4 &&
          y < (height * 3) ~/ 4;
      final int value = dark ? 40 : 220;
      image.setPixelRgb(x, y, value, value, value);
    }
  }
  return img.encodeJpg(image, quality: 90);
}

void main() {
  test('warp preserves the detected aspect ratio', () {
    final img.Image source =
        img.decodeImage(testJpeg(400, 200))!;
    final DocumentQuad quad = QuadGeometry.toNormalized(
      const DocumentQuad(
        topLeft: QuadPoint(40, 20),
        topRight: QuadPoint(360, 20),
        bottomRight: QuadPoint(360, 180),
        bottomLeft: QuadPoint(40, 180),
      ),
      400,
      200,
    );
    final img.Image warped = warpPerspective(source, quad);
    expect(warped.width, 320);
    expect(warped.height, 160);
    expect(warped.width / warped.height, closeTo(2.0, 0.01));
  });

  test('warp of the full frame keeps source dimensions', () {
    final img.Image source =
        img.decodeImage(testJpeg(120, 80))!;
    final img.Image warped =
        warpPerspective(source, QuadGeometry.fullFrame());
    expect(warped.width, 120);
    expect(warped.height, 80);
  });

  test('colour and black-and-white variants differ from original', () {
    final img.Image spot = img.Image(width: 120, height: 80);
    for (int y = 0; y < 80; y++) {
      for (int x = 0; x < 120; x++) {
        spot.setPixelRgb(x, y, 220, 220, 220);
      }
    }
    for (int y = 35; y < 45; y++) {
      for (int x = 55; x < 65; x++) {
        spot.setPixelRgb(x, y, 40, 40, 40);
      }
    }
    final img.Image colour = applyFilter(spot, ScanFilterVariant.colour);
    final img.Image blackWhite =
        applyFilter(spot, ScanFilterVariant.blackAndWhite);
    expect(colour.getPixel(10, 10).r, isNot(220));
    expect(blackWhite.getPixel(10, 10).r, 255);
    expect(blackWhite.getPixel(60, 40).r, 0);
  });

  test('grayscale variant is single channel and rotation swaps dimensions',
      () {
    final img.Image source =
        img.decodeImage(testJpeg(120, 80))!;
    final img.Image warped =
        warpPerspective(source, QuadGeometry.fullFrame());
    final img.Image gray = grayscaleEnhanced(warped);
    final img.Pixel pixel = gray.getPixel(10, 10);
    expect(pixel.r, pixel.g);
    expect(pixel.g, pixel.b);
    final img.Image rotated = applyRotation(warped, 90);
    expect(rotated.width, 80);
    expect(rotated.height, 120);
  });

  test('processPageInIsolate writes display and grayscale files', () async {
    final Directory temp =
        await Directory.systemTemp.createTemp('scanvault_pipeline');
    try {
      final File raw = File('${temp.path}/raw.jpg');
      await raw.writeAsBytes(testJpeg(200, 120));
      final ProcessPageRequest request = ProcessPageRequest(
        rawImagePath: raw.path,
        quad: QuadGeometry.fullFrame(),
        filter: ScanFilterVariant.blackAndWhite,
        rotationDegrees: 0,
        displayOutputPath: '${temp.path}/display.jpg',
        grayscaleOutputPath: '${temp.path}/gray.jpg',
      );
      final CapturedPageOutput output = processPageInIsolate(request);
      expect(await File(output.displayImagePath).exists(), isTrue);
      expect(await File(output.ocrGrayscaleImagePath).exists(), isTrue);
      expect(output.selectedFilter, ScanFilterVariant.blackAndWhite);
      final img.Image? display =
          img.decodeImage(await File(output.displayImagePath).readAsBytes());
      expect(display, isNotNull);
      expect(display!.width, 200);
      expect(display.height, 120);
    } finally {
      await temp.delete(recursive: true);
    }
  });

  test('quad geometry aspect ratio and stability distance', () {
    const DocumentQuad wide = DocumentQuad(
      topLeft: QuadPoint(0, 0),
      topRight: QuadPoint(1, 0),
      bottomRight: QuadPoint(1, 0.5),
      bottomLeft: QuadPoint(0, 0.5),
    );
    expect(QuadGeometry.aspectRatio(wide), closeTo(2.0, 0.001));
    expect(QuadGeometry.area(wide), closeTo(0.5, 0.001));
    const DocumentQuad moved = DocumentQuad(
      topLeft: QuadPoint(0.01, 0),
      topRight: QuadPoint(1, 0),
      bottomRight: QuadPoint(1, 0.5),
      bottomLeft: QuadPoint(0, 0.5),
    );
    expect(
      QuadGeometry.maxCornerDistance(wide, moved),
      closeTo(0.01, 0.001),
    );
  });
}
