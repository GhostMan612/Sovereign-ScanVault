// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sovereign_scanvault/store/app_database.dart';
import 'package:sovereign_scanvault/store/document_store.dart';
import 'package:sovereign_scanvault/store/file_repository.dart';

void main() {
  late AppDatabase database;
  late DocumentStore store;
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('scanvault_store');
    database = AppDatabase(NativeDatabase.memory());
    store = DocumentStore(
      database: database,
      fileRepository: FileRepository(),
    );
  });

  tearDown(() async {
    await database.close();
    await temp.delete(recursive: true);
  });

  Future<String> writeFile(String name, List<int> bytes) async {
    final File file = File('${temp.path}/$name');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  test('save and list recent documents in newest-first order', () async {
    final String pdfA = await writeFile('a.pdf', <int>[1, 2, 3]);
    final String pdfB = await writeFile('b.pdf', <int>[4, 5, 6]);
    final String pageA = await writeFile('a_page.jpg', <int>[7]);
    final String pageB = await writeFile('b_page.jpg', <int>[8]);
    final int idA = await store.saveDocument(
      title: 'a',
      filePath: pdfA,
      pageImagePaths: <String>[pageA],
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final int idB = await store.saveDocument(
      title: 'b',
      filePath: pdfB,
      pageImagePaths: <String>[pageB],
    );
    expect(idA, isNot(idB));
    final List<RecentDocument> recent = await store.recentDocuments();
    expect(recent.length, 2);
    expect(recent.first.id, idB);
    expect(recent.first.pageCount, 1);
    expect(recent.first.isFileMissing, isFalse);
    expect(recent.last.id, idA);
  });

  test('reorder pages updates stored order', () async {
    final String pdf = await writeFile('doc.pdf', <int>[1]);
    final List<String> paths = <String>[];
    for (int i = 0; i < 3; i++) {
      paths.add(await writeFile('page_$i.jpg', <int>[i]));
    }
    final int documentId = await store.saveDocument(
      title: 'doc',
      filePath: pdf,
      pageImagePaths: paths,
    );
    expect(await store.pageImagePaths(documentId), paths);
    final List<Page> rows = await (database.select(database.pages)
          ..where((t) => t.documentId.equals(documentId)))
        .get();
    expect(rows.length, 3);
    final List<int> reversed =
        rows.map((Page row) => row.id).toList().reversed.toList();
    await store.reorderPages(documentId, reversed);
    expect(
      await store.pageImagePaths(documentId),
      paths.reversed.toList(),
    );
  });

  test('delete removes rows and disk files', () async {
    final String pdf = await writeFile('doc.pdf', <int>[1]);
    final String page = await writeFile('page.jpg', <int>[2]);
    final int documentId = await store.saveDocument(
      title: 'doc',
      filePath: pdf,
      pageImagePaths: <String>[page],
    );
    await store.deleteDocument(documentId);
    expect(await store.recentDocuments(), isEmpty);
    final List<Page> rows = await (database.select(database.pages)
          ..where((t) => t.documentId.equals(documentId)))
        .get();
    expect(rows, isEmpty);
    expect(await File(pdf).exists(), isFalse);
    expect(await File(page).exists(), isFalse);
  });

  test('reconciliation flags a missing PDF without crashing', () async {
    final String pdfA = await writeFile('a.pdf', <int>[1]);
    final String pdfB = await writeFile('b.pdf', <int>[2]);
    await store.saveDocument(
      title: 'a',
      filePath: pdfA,
      pageImagePaths: <String>[],
    );
    await store.saveDocument(
      title: 'b',
      filePath: pdfB,
      pageImagePaths: <String>[],
    );
    await File(pdfA).delete();
    final List<RecentDocument> reconciled =
        await store.reconcileMissingFiles();
    expect(reconciled.length, 2);
    final RecentDocument missing =
        reconciled.firstWhere((RecentDocument doc) => doc.title == 'a');
    final RecentDocument present =
        reconciled.firstWhere((RecentDocument doc) => doc.title == 'b');
    expect(missing.isFileMissing, isTrue);
    expect(present.isFileMissing, isFalse);
    final List<RecentDocument> listed = await store.recentDocuments();
    expect(
      listed
          .firstWhere((RecentDocument doc) => doc.title == 'a')
          .isFileMissing,
      isTrue,
    );
  });

  test('FTS table is created with the database', () async {
    await store.saveDocument(
      title: 'fts',
      filePath: await writeFile('fts.pdf', <int>[1]),
      pageImagePaths: <String>[],
    );
    final QueryRow row = await database
        .customSelect('SELECT count(*) AS c FROM pages_fts')
        .getSingle();
    expect(row.read<int>('c'), 0);
  });
}
