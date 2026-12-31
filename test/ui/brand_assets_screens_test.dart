// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sovereign_scanvault/core/asset_paths.dart';
import 'package:sovereign_scanvault/store/app_database.dart';
import 'package:sovereign_scanvault/store/document_store.dart';
import 'package:sovereign_scanvault/store/file_repository.dart';
import 'package:sovereign_scanvault/ui/screens/s01_home_screen.dart';
import 'package:sovereign_scanvault/ui/screens/s07_summary_screen.dart';
import 'package:sovereign_scanvault/ui/screens/s08_paywall_screen.dart';

class _EmptyDocumentStore extends DocumentStore {
  _EmptyDocumentStore()
      : super(
          database: AppDatabase(NativeDatabase.memory()),
          fileRepository: FileRepository(),
        );

  @override
  Future<List<RecentDocument>> recentDocuments() async => <RecentDocument>[];

  @override
  Future<List<RecentDocument>> reconcileMissingFiles() async =>
      <RecentDocument>[];
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('all wired ScanVaultAssets load non-empty bytes from rootBundle',
      (WidgetTester tester) async {
    const List<String> assets = <String>[
      ScanVaultAssets.logoEmblem,
      ScanVaultAssets.logoHorizontal,
      ScanVaultAssets.emptyLibrary,
      ScanVaultAssets.airplaneModeBadge,
      ScanVaultAssets.cameraHudOverlay,
      ScanVaultAssets.summaryAiBadge,
      ScanVaultAssets.paywallHeader,
    ];
    for (final String path in assets) {
      final ByteData data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: 'Empty asset: $path');
    }
  });

  testWidgets(
      'S01HomeScreen empty state renders empty illustration and airplane badge without overflow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: S01HomeScreen(store: _EmptyDocumentStore()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.text('Point, scan to searchable PDF, stays on your phone.'),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage(ScanVaultAssets.emptyLibrary)),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage(ScanVaultAssets.airplaneModeBadge)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('S07SummaryScreen renders local AI summary badge and label',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: S07SummaryScreen()));
    await tester.pump();

    expect(
      find.image(const AssetImage(ScanVaultAssets.summaryAiBadge)),
      findsOneWidget,
    );
    expect(find.text('On-device - nothing uploaded'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S08PaywallScreen renders Pro header banner and close button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: S08PaywallScreen()));
    await tester.pump();

    expect(
      find.image(const AssetImage(ScanVaultAssets.paywallHeader)),
      findsOneWidget,
    );
    expect(find.text('Back to Library'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
