// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:flutter/material.dart';

import '../../core/asset_paths.dart';
import '../theme/sovereign_theme.dart';

class S07SummaryScreen extends StatelessWidget {
  const S07SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('S-07 Summary')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                ScanVaultAssets.summaryAiBadge,
                width: 128,
                height: 128,
              ),
              const SizedBox(height: 16),
              const Text(
                'On-device - nothing uploaded',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'S-07 Summary — scaffold stub',
                style: TextStyle(color: SovereignTheme.textMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
