// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'capture/capture_pipeline.dart';
import 'capture/capture_session.dart';
import 'capture/edge_detector.dart';
import 'core/constants.dart';
import 'pdf/pdf_assembler.dart';
import 'store/app_database.dart';
import 'store/document_saver.dart';
import 'store/document_sharer.dart';
import 'store/document_store.dart';
import 'store/file_repository.dart';
import 'store/scans_folder.dart';
import 'ui/routes.dart';
import 'ui/screens/s01_home_screen.dart';
import 'ui/screens/s02_camera_screen.dart';
import 'ui/screens/s03_review_screen.dart';
import 'ui/screens/s04_fields_screen.dart';
import 'ui/screens/s05_library_screen.dart';
import 'ui/screens/s06_document_screen.dart';
import 'ui/screens/s07_summary_screen.dart';
import 'ui/screens/s08_paywall_screen.dart';
import 'ui/theme/sovereign_theme.dart';

class ScanVaultApp extends StatelessWidget {
  ScanVaultApp({super.key}) {
    _database = AppDatabase(
      LazyDatabase(() async {
        final Directory directory = await getApplicationDocumentsDirectory();
        return NativeDatabase.createInBackground(
          File('${directory.path}/scanvault.db'),
        );
      }),
    );
    _store = DocumentStore(
      database: _database,
      fileRepository: FileRepository(),
    );
    _folderStore = ScansFolderStore(
      appDocumentsDirectory: getApplicationDocumentsDirectory(),
      fileRepository: FileRepository(),
    );
    _saver = DocumentSaver(
      store: _store,
      assembler: PdfDocumentAssembler(),
      fileRepository: FileRepository(),
    );
    _sharer = DocumentSharer();
    final EdgeDetector detector = DocumentScanEdgeDetector();
    _session = CaptureSession(
      pipeline: ImageCapturePipeline(
        detector: detector,
        workingDirectory: _folderStore.workingDirectory(),
      ),
      detector: detector,
    );
  }

  late final AppDatabase _database;
  late final DocumentStore _store;
  late final ScansFolderStore _folderStore;
  late final DocumentSaver _saver;
  late final DocumentSharer _sharer;
  late final CaptureSession _session;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      theme: SovereignTheme.dark(),
      initialRoute: AppRoutes.s01Home,
      routes: {
        AppRoutes.s01Home: (_) => S01HomeScreen(store: _store),
        AppRoutes.s02Camera: (_) => S02CameraScreen(session: _session),
        AppRoutes.s03Review: (_) => S03ReviewScreen(
              session: _session,
              saver: _saver,
              store: _store,
              folderStore: _folderStore,
              sharer: _sharer,
            ),
        AppRoutes.s04Fields: (_) => const S04FieldsScreen(),
        AppRoutes.s05Library: (_) => const S05LibraryScreen(),
        AppRoutes.s06Document: (_) => const S06DocumentScreen(),
        AppRoutes.s07Summary: (_) => const S07SummaryScreen(),
        AppRoutes.s08Paywall: (_) => const S08PaywallScreen(),
      },
    );
  }
}
