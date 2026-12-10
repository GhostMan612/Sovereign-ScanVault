// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:async';
import 'dart:io';

import 'package:document_scan/document_scan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sovereign_scanvault/capture/capture_models.dart';
import 'package:sovereign_scanvault/capture/capture_pipeline.dart';
import 'package:sovereign_scanvault/capture/capture_session.dart';
import 'package:sovereign_scanvault/capture/edge_detector.dart';
import 'package:sovereign_scanvault/capture/quad_geometry.dart';

class FakePipeline implements CapturePipeline {
  int calls = 0;

  @override
  Future<DocumentQuad?> detectEdges(String rawFramePath) async {
    return QuadGeometry.fullFrame();
  }

  @override
  Future<CapturedPageOutput> processPage({
    required String rawImagePath,
    required DocumentQuad quad,
    required ScanFilterVariant filter,
    int rotationDegrees = 0,
  }) async {
    calls++;
    return CapturedPageOutput(
      displayImagePath: rawImagePath,
      ocrGrayscaleImagePath: rawImagePath,
      selectedFilter: filter,
      rotationDegrees: rotationDegrees,
    );
  }
}

class FakeDetector implements EdgeDetector {
  @override
  Future<DocumentQuad?> detectFile(String imagePath) async {
    return QuadGeometry.fullFrame();
  }

  @override
  Stream<DocumentQuad?> detectFrames(Stream<ScanInput> frames) {
    return const Stream<DocumentQuad?>.empty();
  }
}

void main() {
  late Directory temp;
  late CaptureSession session;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('scanvault_session');
    session = CaptureSession(
      pipeline: FakePipeline(),
      detector: FakeDetector(),
    );
  });

  tearDown(() async {
    session.dispose();
    await temp.delete(recursive: true);
  });

  Future<String> rawPage(String name) async {
    final File file = File('${temp.path}/$name');
    await file.writeAsBytes(<int>[1, 2, 3, 4]);
    return file.path;
  }

  test('add, reorder, and delete pages', () async {
    final String first = await rawPage('first.jpg');
    final String second = await rawPage('second.jpg');
    final String third = await rawPage('third.jpg');
    await session.addPageFromRaw(first, QuadGeometry.fullFrame());
    await session.addPageFromRaw(second, QuadGeometry.fullFrame());
    await session.addPageFromRaw(third, QuadGeometry.fullFrame());
    expect(session.pageCount, 3);
    final String firstId = session.pages[0].id;
    final String secondId = session.pages[1].id;
    final String thirdId = session.pages[2].id;
    await session.reorderPage(2, 0);
    expect(session.pages[0].id, thirdId);
    expect(session.pages[1].id, firstId);
    expect(session.pages[2].id, secondId);
    await session.deletePage(thirdId);
    expect(session.pageCount, 2);
    expect(await File(third).exists(), isFalse);
    expect(session.pages.any((CapturedPage p) => p.id == thirdId), isFalse);
  });

  test('filter change and rotation reprocess the page', () async {
    final String raw = await rawPage('page.jpg');
    final CapturedPage? page =
        await session.addPageFromRaw(raw, QuadGeometry.fullFrame());
    expect(page, isNotNull);
    await session.setPageFilter(page!.id, ScanFilterVariant.blackAndWhite);
    expect(
      session.pages.first.output.selectedFilter,
      ScanFilterVariant.blackAndWhite,
    );
    await session.rotatePage(page.id);
    expect(session.pages.first.output.rotationDegrees, 90);
    await session.rotatePage(page.id);
    expect(session.pages.first.output.rotationDegrees, 180);
  });

  test('quad update reprocesses with the new corners', () async {
    final String raw = await rawPage('page.jpg');
    final CapturedPage? page =
        await session.addPageFromRaw(raw, QuadGeometry.fullFrame());
    expect(page, isNotNull);
    const DocumentQuad adjusted = DocumentQuad(
      topLeft: QuadPoint(0.05, 0.05),
      topRight: QuadPoint(0.95, 0.05),
      bottomRight: QuadPoint(0.95, 0.95),
      bottomLeft: QuadPoint(0.05, 0.95),
    );
    await session.updatePageQuad(page!.id, adjusted);
    expect(session.pages.first.quad.topLeft.x, 0.05);
  });

  test('out-of-range reorder is a no-op', () async {
    final String raw = await rawPage('page.jpg');
    await session.addPageFromRaw(raw, QuadGeometry.fullFrame());
    await session.reorderPage(0, 5);
    expect(session.pageCount, 1);
    await session.deletePage('missing-id');
    expect(session.pageCount, 1);
  });
}
