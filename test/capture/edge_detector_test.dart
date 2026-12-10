// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sovereign_scanvault/capture/capture_models.dart';
import 'package:sovereign_scanvault/capture/edge_detector.dart';

Uint8List rectJpeg({
  required int width,
  required int height,
  required List<QuadPoint> corners,
  int background = 220,
  int foreground = 40,
}) {
  final img.Image image = img.Image(width: width, height: height);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      image.setPixelRgb(x, y, background, background, background);
    }
  }
  final List<QuadPoint> ordered = <QuadPoint>[
    corners[0],
    corners[1],
    corners[2],
    corners[3],
  ];
  bool inside(int x, int y) {
    bool sign(double px, double py, QuadPoint a, QuadPoint b) {
      return (px - b.x) * (a.y - b.y) - (a.x - b.x) * (py - b.y) > 0;
    }

    final double px = x.toDouble();
    final double py = y.toDouble();
    final bool d1 = sign(px, py, ordered[0], ordered[1]);
    final bool d2 = sign(px, py, ordered[1], ordered[2]);
    final bool d3 = sign(px, py, ordered[2], ordered[3]);
    final bool d4 = sign(px, py, ordered[3], ordered[0]);
    return (d1 == d2) && (d2 == d3) && (d3 == d4);
  }

  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      if (inside(x, y)) {
        image.setPixelRgb(x, y, foreground, foreground, foreground);
      }
    }
  }
  return img.encodeJpg(image, quality: 92);
}

List<QuadPoint> rotatedRect(
  double cx,
  double cy,
  double halfWidth,
  double halfHeight,
  double degrees,
) {
  final double radians = degrees * math.pi / 180.0;
  final double cosValue = math.cos(radians);
  final double sinValue = math.sin(radians);
  QuadPoint rotate(double dx, double dy) {
    return QuadPoint(
      cx + dx * cosValue - dy * sinValue,
      cy + dx * sinValue + dy * cosValue,
    );
  }

  return <QuadPoint>[
    rotate(-halfWidth, -halfHeight),
    rotate(halfWidth, -halfHeight),
    rotate(halfWidth, halfHeight),
    rotate(-halfWidth, halfHeight),
  ];
}

CameraFrame rectFrame({
  required int width,
  required int height,
  required List<QuadPoint> corners,
}) {
  final Uint8List yBytes = Uint8List(width * height);
  for (int i = 0; i < yBytes.length; i++) {
    yBytes[i] = 220;
  }
  final int minX = corners.map((QuadPoint p) => p.x).reduce(math.min).floor();
  final int maxX = corners.map((QuadPoint p) => p.x).reduce(math.max).ceil();
  final int minY = corners.map((QuadPoint p) => p.y).reduce(math.min).floor();
  final int maxY = corners.map((QuadPoint p) => p.y).reduce(math.max).ceil();
  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      if (x >= 0 && x < width && y >= 0 && y < height) {
        yBytes[y * width + x] = 40;
      }
    }
  }
  return CameraFrame(
    width: width,
    height: height,
    yBytes: yBytes,
    yRowStride: width,
  );
}

void expectQuadNear(
  DocumentQuad? actual,
  List<QuadPoint> expected, {
  double tolerance = 0.03,
}) {
  expect(actual, isNotNull);
  expect(actual!.topLeft.x, closeTo(expected[0].x, tolerance));
  expect(actual.topLeft.y, closeTo(expected[0].y, tolerance));
  expect(actual.topRight.x, closeTo(expected[1].x, tolerance));
  expect(actual.topRight.y, closeTo(expected[1].y, tolerance));
  expect(actual.bottomRight.x, closeTo(expected[2].x, tolerance));
  expect(actual.bottomRight.y, closeTo(expected[2].y, tolerance));
  expect(actual.bottomLeft.x, closeTo(expected[3].x, tolerance));
  expect(actual.bottomLeft.y, closeTo(expected[3].y, tolerance));
}

void main() {
  late Directory temp;
  late DartEdgeDetector detector;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('scanvault_edge');
    detector = DartEdgeDetector();
  });

  tearDown(() async {
    await temp.delete(recursive: true);
  });

  Future<String> writeJpeg(String name, Uint8List bytes) async {
    final File file = File('${temp.path}/$name');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  test('detectFile finds an axis-aligned document rectangle', () async {
    final String path = await writeJpeg(
      'rect.jpg',
      rectJpeg(
        width: 400,
        height: 200,
        corners: const <QuadPoint>[
          QuadPoint(100, 50),
          QuadPoint(300, 50),
          QuadPoint(300, 150),
          QuadPoint(100, 150),
        ],
      ),
    );
    final DocumentQuad? quad = await detector.detectFile(path);
    expectQuadNear(quad, const <QuadPoint>[
      QuadPoint(0.25, 0.25),
      QuadPoint(0.75, 0.25),
      QuadPoint(0.75, 0.75),
      QuadPoint(0.25, 0.75),
    ]);
  });

  test('detectFile finds a rotated document rectangle', () async {
    final List<QuadPoint> corners = rotatedRect(200, 100, 120, 60, 20);
    final String path = await writeJpeg(
      'rotated.jpg',
      rectJpeg(width: 400, height: 200, corners: corners),
    );
    final DocumentQuad? quad = await detector.detectFile(path);
    expectQuadNear(
      quad,
      <QuadPoint>[
        QuadPoint(corners[0].x / 400, corners[0].y / 200),
        QuadPoint(corners[1].x / 400, corners[1].y / 200),
        QuadPoint(corners[2].x / 400, corners[2].y / 200),
        QuadPoint(corners[3].x / 400, corners[3].y / 200),
      ],
      tolerance: 0.04,
    );
  });

  test('detectFile returns null for a blank image', () async {
    final String path = await writeJpeg(
      'blank.jpg',
      rectJpeg(
        width: 200,
        height: 120,
        corners: const <QuadPoint>[
          QuadPoint(0, 0),
          QuadPoint(0, 0),
          QuadPoint(0, 0),
          QuadPoint(0, 0),
        ],
        foreground: 220,
      ),
    );
    expect(await detector.detectFile(path), isNull);
  });

  test('detectFile returns null for a tiny speck', () async {
    final String path = await writeJpeg(
      'speck.jpg',
      rectJpeg(
        width: 400,
        height: 200,
        corners: const <QuadPoint>[
          QuadPoint(195, 95),
          QuadPoint(205, 95),
          QuadPoint(205, 105),
          QuadPoint(195, 105),
        ],
      ),
    );
    expect(await detector.detectFile(path), isNull);
  });

  test('detectFile returns null for undecodable bytes', () async {
    final File file = File('${temp.path}/broken.jpg');
    await file.writeAsBytes(<int>[1, 2, 3, 4, 5]);
    expect(await detector.detectFile(file.path), isNull);
    expect(await detector.detectFile('${temp.path}/missing.jpg'), isNull);
  });

  test('detectQuadInLuminance finds a rectangle without decoding', () {
    final Uint8List gray = Uint8List(400 * 200);
    for (int i = 0; i < gray.length; i++) {
      gray[i] = 220;
    }
    for (int y = 50; y < 150; y++) {
      for (int x = 100; x < 300; x++) {
        gray[y * 400 + x] = 40;
      }
    }
    final DocumentQuad? quad = detectQuadInLuminance(gray, 400, 200);
    expectQuadNear(quad, const <QuadPoint>[
      QuadPoint(0.25, 0.25),
      QuadPoint(0.75, 0.25),
      QuadPoint(0.75, 0.75),
      QuadPoint(0.25, 0.75),
    ]);
  });

  test('detectFrames emits a quad for a document frame', () async {
    final CameraFrame frame = rectFrame(
      width: 400,
      height: 200,
      corners: const <QuadPoint>[
        QuadPoint(100, 50),
        QuadPoint(300, 50),
        QuadPoint(300, 150),
        QuadPoint(100, 150),
      ],
    );
    final List<DocumentQuad?> quads = await detector
        .detectFrames(Stream<CameraFrame>.value(frame))
        .toList();
    expect(quads, hasLength(1));
    expectQuadNear(quads.first, const <QuadPoint>[
      QuadPoint(0.25, 0.25),
      QuadPoint(0.75, 0.25),
      QuadPoint(0.75, 0.75),
      QuadPoint(0.25, 0.75),
    ]);
  });
}
