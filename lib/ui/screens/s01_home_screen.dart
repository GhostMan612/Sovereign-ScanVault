// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../routes.dart';

class S01HomeScreen extends StatelessWidget {
  final int freeScansRemaining;
  final bool isPro;

  const S01HomeScreen({
    super.key,
    this.freeScansRemaining = kFreeScansPerMonth,
    this.isPro = false,
  });

  @override
  Widget build(BuildContext context) {
    final String statusText = isPro
        ? 'Pro'
        : (freeScansRemaining > 0
            ? '\$freeScansRemaining free scans this month'
            : '0 free scans left - resets next month');

    return Scaffold(
      appBar: AppBar(
        title: const Text(kAppName),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.s05Library),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(statusText),
              ),
            ),
            const SizedBox(height: 16),
            const Expanded(
              child: Center(
                child: Text('Point, scan to searchable PDF, stays on your phone.'),
              ),
            ),
            FilledButton.icon(
              onPressed: () {
                if (!isPro && freeScansRemaining <= 0) {
                  Navigator.pushNamed(context, AppRoutes.s08Paywall);
                } else {
                  Navigator.pushNamed(context, AppRoutes.s02Camera);
                }
              },
              icon: const Icon(Icons.document_scanner_outlined),
              label: const Text('Scan'),
            ),
          ],
        ),
      ),
    );
  }
}
