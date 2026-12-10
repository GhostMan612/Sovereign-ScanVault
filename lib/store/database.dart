// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:drift/drift.dart';

class Documents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get filePath => text()();
  IntColumn get folderId => integer().nullable().references(Folders, #id)();
  IntColumn get pageCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get totalText => text().nullable()();
  TextColumn get docDate => text().nullable()();
  TextColumn get vendor => text().nullable()();
  TextColumn get summaryText => text().nullable()();
  IntColumn get summaryLevel => integer().withDefault(const Constant(0))();
  BoolColumn get isFileMissing => boolean().withDefault(const Constant(false))();
}

class Pages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get documentId => integer().references(Documents, #id)();
  IntColumn get pageIndex => integer()();
  TextColumn get imagePath => text()();
  TextColumn get ocrText => text().withDefault(const Constant(''))();
  BoolColumn get ocrDone => boolean().withDefault(const Constant(false))();
}

class Folders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
}

class Usage extends Table {
  TextColumn get monthKey => text()();
  IntColumn get scanCount => integer().withDefault(const Constant(0))();
  IntColumn get summaryCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{monthKey};
}

const String kPagesFtsCreateSql = '''
CREATE VIRTUAL TABLE IF NOT EXISTS pages_fts USING fts5(
  ocr_text,
  content='pages',
  content_rowid='id'
);
''';
