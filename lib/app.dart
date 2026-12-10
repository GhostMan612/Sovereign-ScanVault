// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:flutter/material.dart';
import 'core/constants.dart';
import 'ui/routes.dart';
import 'ui/theme/sovereign_theme.dart';
import 'ui/screens/s01_home_screen.dart';
import 'ui/screens/s02_camera_screen.dart';
import 'ui/screens/s03_review_screen.dart';
import 'ui/screens/s04_fields_screen.dart';
import 'ui/screens/s05_library_screen.dart';
import 'ui/screens/s06_document_screen.dart';
import 'ui/screens/s07_summary_screen.dart';
import 'ui/screens/s08_paywall_screen.dart';

class ScanVaultApp extends StatelessWidget {
  const ScanVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      theme: SovereignTheme.dark(),
      initialRoute: AppRoutes.s01Home,
      routes: {
        AppRoutes.s01Home: (_) => const S01HomeScreen(),
        AppRoutes.s02Camera: (_) => const S02CameraScreen(),
        AppRoutes.s03Review: (_) => const S03ReviewScreen(),
        AppRoutes.s04Fields: (_) => const S04FieldsScreen(),
        AppRoutes.s05Library: (_) => const S05LibraryScreen(),
        AppRoutes.s06Document: (_) => const S06DocumentScreen(),
        AppRoutes.s07Summary: (_) => const S07SummaryScreen(),
        AppRoutes.s08Paywall: (_) => const S08PaywallScreen(),
      },
    );
  }
}
