// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sovereign_scanvault/store/app_database.dart';
import 'package:sovereign_scanvault/store/document_store.dart';
import 'package:sovereign_scanvault/store/file_repository.dart';
import 'package:sovereign_scanvault/ui/screens/s01_home_screen.dart';

class FakeDocumentStore extends DocumentStore {
  FakeDocumentStore({required this.documents})
      : super(
          database: AppDatabase(NativeDatabase.memory()),
          fileRepository: FileRepository(),
        );

  final List<RecentDocument> documents;

  @override
  Future<List<RecentDocument>> recentDocuments() async {
    return documents;
  }

  @override
  Future<List<RecentDocument>> reconcileMissingFiles() async {
    return documents;
  }
}

void main() {
  Future<void> pumpHome(
    WidgetTester tester,
    List<RecentDocument> documents,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: S01HomeScreen(store: FakeDocumentStore(documents: documents)),
        routes: <String, WidgetBuilder>{
          '/camera': (_) => const Scaffold(body: Text('camera')),
          '/library': (_) => const Scaffold(body: Text('library')),
          '/paywall': (_) => const Scaffold(body: Text('paywall')),
        },
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('shows saved recent documents', (WidgetTester tester) async {
    await pumpHome(tester, <RecentDocument>[
      RecentDocument(
        id: 1,
        title: '2026-12-10',
        filePath: '/scans/2026-12-10.pdf',
        pageCount: 12,
        createdAt: DateTime(2026, 12, 10),
        isFileMissing: false,
      ),
    ]);
    expect(find.text('2026-12-10'), findsOneWidget);
    expect(find.text('12 pages'), findsOneWidget);
    expect(find.text('10 free scans this month'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
  });

  testWidgets('marks a document whose PDF was deleted externally',
      (WidgetTester tester) async {
    await pumpHome(tester, <RecentDocument>[
      RecentDocument(
        id: 1,
        title: 'gone-doc',
        filePath: '/scans/gone.pdf',
        pageCount: 3,
        createdAt: DateTime(2026, 12, 10),
        isFileMissing: true,
      ),
    ]);
    expect(find.text('gone-doc'), findsOneWidget);
    expect(find.text('File missing'), findsOneWidget);
  });

  testWidgets('empty home shows the how-it-works line',
      (WidgetTester tester) async {
    await pumpHome(tester, <RecentDocument>[]);
    expect(
      find.text('Point, scan to searchable PDF, stays on your phone.'),
      findsOneWidget,
    );
  });
}
