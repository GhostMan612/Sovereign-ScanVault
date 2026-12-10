// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:drift/drift.dart';

import 'database.dart';

part 'app_database.g.dart';

const String kPagesFtsInsertTriggerSql = '''
CREATE TRIGGER IF NOT EXISTS pages_fts_ai AFTER INSERT ON pages BEGIN
  INSERT INTO pages_fts(rowid, ocr_text) VALUES (new.id, new.ocr_text);
END;
''';

const String kPagesFtsDeleteTriggerSql = '''
CREATE TRIGGER IF NOT EXISTS pages_fts_ad AFTER DELETE ON pages BEGIN
  INSERT INTO pages_fts(pages_fts, rowid, ocr_text)
    VALUES ('delete', old.id, old.ocr_text);
END;
''';

const String kPagesFtsUpdateTriggerSql = '''
CREATE TRIGGER IF NOT EXISTS pages_fts_au AFTER UPDATE ON pages BEGIN
  INSERT INTO pages_fts(pages_fts, rowid, ocr_text)
    VALUES ('delete', old.id, old.ocr_text);
  INSERT INTO pages_fts(rowid, ocr_text) VALUES (new.id, new.ocr_text);
END;
''';

@DriftDatabase(tables: [Documents, Pages, Folders, Usage])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await customStatement(kPagesFtsCreateSql);
        await customStatement(kPagesFtsInsertTriggerSql);
        await customStatement(kPagesFtsDeleteTriggerSql);
        await customStatement(kPagesFtsUpdateTriggerSql);
      },
    );
  }
}
