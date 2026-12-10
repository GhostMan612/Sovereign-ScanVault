// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';

import 'package:drift/drift.dart';

import 'app_database.dart';
import 'file_repository.dart';

class RecentDocument {
  const RecentDocument({
    required this.id,
    required this.title,
    required this.filePath,
    required this.pageCount,
    required this.createdAt,
    required this.isFileMissing,
  });

  final int id;
  final String title;
  final String filePath;
  final int pageCount;
  final DateTime createdAt;
  final bool isFileMissing;

  RecentDocument copyWith({bool? isFileMissing}) {
    return RecentDocument(
      id: id,
      title: title,
      filePath: filePath,
      pageCount: pageCount,
      createdAt: createdAt,
      isFileMissing: isFileMissing ?? this.isFileMissing,
    );
  }
}

class DocumentStore {
  DocumentStore({
    required AppDatabase database,
    required FileRepository fileRepository,
  })  : _database = database,
        _fileRepository = fileRepository;

  final AppDatabase _database;
  final FileRepository _fileRepository;

  Future<List<RecentDocument>> recentDocuments() async {
    final List<Document> rows = await (_database.select(_database.documents)
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return rows.map(_toRecent).toList();
  }

  Future<int> saveDocument({
    required String title,
    required String filePath,
    required List<String> pageImagePaths,
  }) async {
    final DateTime now = DateTime.now();
    return _database.transaction<int>(() async {
      final int documentId = await _database.into(_database.documents).insert(
            DocumentsCompanion.insert(
              title: title,
              filePath: filePath,
              pageCount: Value<int>(pageImagePaths.length),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (int index = 0; index < pageImagePaths.length; index++) {
        await _database.into(_database.pages).insert(
              PagesCompanion.insert(
                documentId: documentId,
                pageIndex: index,
                imagePath: pageImagePaths[index],
              ),
            );
      }
      return documentId;
    });
  }

  Future<List<String>> pageImagePaths(int documentId) async {
    final List<Page> rows = await (_database.select(_database.pages)
          ..where((t) => t.documentId.equals(documentId))
          ..orderBy([(t) => OrderingTerm.asc(t.pageIndex)]))
        .get();
    return rows.map((Page row) => row.imagePath).toList();
  }

  Future<void> reorderPages(
    int documentId,
    List<int> pageIdsInOrder,
  ) async {
    await _database.transaction(() async {
      for (int index = 0; index < pageIdsInOrder.length; index++) {
        await (_database.update(_database.pages)
              ..where((t) => t.id.equals(pageIdsInOrder[index])))
            .write(
          PagesCompanion(pageIndex: Value<int>(index)),
        );
      }
    });
  }

  Future<void> deleteDocument(int documentId) async {
    final Document? document = await (_database.select(_database.documents)
          ..where((t) => t.id.equals(documentId)))
        .getSingleOrNull();
    if (document == null) {
      return;
    }
    final List<String> imagePaths = await pageImagePaths(documentId);
    await _database.transaction(() async {
      await (_database.delete(_database.pages)
            ..where((t) => t.documentId.equals(documentId)))
          .go();
      await (_database.delete(_database.documents)
            ..where((t) => t.id.equals(documentId)))
          .go();
    });
    await _fileRepository.deleteIfPresent(document.filePath);
    for (final String path in imagePaths) {
      await _fileRepository.deleteIfPresent(path);
    }
  }

  Future<List<RecentDocument>> reconcileMissingFiles() async {
    final List<Document> rows =
        await _database.select(_database.documents).get();
    final List<RecentDocument> reconciled = <RecentDocument>[];
    for (final Document row in rows) {
      final bool exists = await File(row.filePath).exists();
      final bool missing = !exists;
      if (missing != row.isFileMissing) {
        await (_database.update(_database.documents)
              ..where((t) => t.id.equals(row.id)))
            .write(
          DocumentsCompanion(isFileMissing: Value<bool>(missing)),
        );
      }
      reconciled.add(_toRecent(row).copyWith(isFileMissing: missing));
    }
    reconciled.sort((RecentDocument a, RecentDocument b) {
      final int byDate = b.createdAt.compareTo(a.createdAt);
      if (byDate != 0) {
        return byDate;
      }
      return b.id.compareTo(a.id);
    });
    return reconciled;
  }

  RecentDocument _toRecent(Document row) {
    return RecentDocument(
      id: row.id,
      title: row.title,
      filePath: row.filePath,
      pageCount: row.pageCount,
      createdAt: row.createdAt,
      isFileMissing: row.isFileMissing,
    );
  }
}
