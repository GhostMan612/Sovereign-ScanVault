// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:flutter/material.dart';

import '../../core/asset_paths.dart';
import '../theme/sovereign_theme.dart';

class S08PaywallScreen extends StatelessWidget {
  const S08PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('S-08 Paywall')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                ScanVaultAssets.paywallHeader,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Image.asset(
                ScanVaultAssets.airplaneModeBadge,
                height: 36,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'S-08 Paywall — Play Billing wired in Milestone B5',
              style: TextStyle(color: SovereignTheme.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Back to Library'),
            ),
          ],
        ),
      ),
    );
  }
}
