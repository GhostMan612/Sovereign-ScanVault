// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sovereign_scanvault/capture/capture_models.dart';
import 'package:sovereign_scanvault/capture/quad_geometry.dart';
import 'package:sovereign_scanvault/pdf/pdf_assembler.dart';
import 'package:sovereign_scanvault/store/app_database.dart';
import 'package:sovereign_scanvault/store/document_saver.dart';
import 'package:sovereign_scanvault/store/document_store.dart';
import 'package:sovereign_scanvault/store/file_repository.dart';

Uint8List pageJpeg(int width, int height) {
  final img.Image image = img.Image(width: width, height: height);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      image.setPixelRgb(x, y, 200, 200, 200);
    }
  }
  return img.encodeJpg(image, quality: 85);
}

void main() {
  late AppDatabase database;
  late DocumentStore store;
  late DocumentSaver saver;
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('scanvault_saver');
    database = AppDatabase(NativeDatabase.memory());
    store = DocumentStore(
      database: database,
      fileRepository: FileRepository(),
    );
    saver = DocumentSaver(
      store: store,
      assembler: PdfDocumentAssembler(),
      fileRepository: FileRepository(),
    );
  });

  tearDown(() async {
    await database.close();
    await temp.delete(recursive: true);
  });

  Future<CapturedPage> capturedPage(String name) async {
    final File file = File('${temp.path}/$name');
    await file.writeAsBytes(pageJpeg(200, 300));
    return CapturedPage(
      id: name,
      rawImagePath: file.path,
      output: CapturedPageOutput(
        displayImagePath: file.path,
        ocrGrayscaleImagePath: file.path,
        selectedFilter: ScanFilterVariant.original,
        rotationDegrees: 0,
      ),
      quad: QuadGeometry.fullFrame(),
    );
  }

  test('saves a 12-page PDF to the folder and records the document', () async {
    final Directory folder = Directory('${temp.path}/scans');
    final List<CapturedPage> pages = <CapturedPage>[];
    for (int i = 0; i < 12; i++) {
      pages.add(await capturedPage('page_$i.jpg'));
    }
    final RecentDocument saved = await saver.savePages(
      pages: pages,
      folderPath: folder.path,
      now: DateTime(2026, 12, 10, 8, 0, 0),
    );
    expect(saved.pageCount, 12);
    expect(saved.title, '2026-12-10');
    expect(await File(saved.filePath).exists(), isTrue);
    final String header = String.fromCharCodes(
      (await File(saved.filePath).readAsBytes()).take(5),
    );
    expect(header, '%PDF-');
    final List<RecentDocument> recent = await store.recentDocuments();
    expect(recent.length, 1);
    expect(recent.first.filePath, saved.filePath);
    expect(
      await store.pageImagePaths(saved.id),
      pages.map((CapturedPage p) => p.output.displayImagePath).toList(),
    );
  });

  test('second save on the same day deduplicates the filename', () async {
    final Directory folder = Directory('${temp.path}/scans');
    final CapturedPage page = await capturedPage('page.jpg');
    final RecentDocument first = await saver.savePages(
      pages: <CapturedPage>[page],
      folderPath: folder.path,
      now: DateTime(2026, 12, 10, 8, 0, 0),
    );
    final RecentDocument second = await saver.savePages(
      pages: <CapturedPage>[page],
      folderPath: folder.path,
      now: DateTime(2026, 12, 10, 8, 5, 0),
    );
    expect(first.filePath, isNot(second.filePath));
    expect(second.title, '2026-12-10_2');
    expect(await File(second.filePath).exists(), isTrue);
  });

  test('zero pages throws', () async {
    expect(
      () => saver.savePages(
        pages: <CapturedPage>[],
        folderPath: '${temp.path}/scans',
      ),
      throwsStateError,
    );
  });
}
