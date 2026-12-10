// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../store/document_store.dart';
import '../routes.dart';

class S01HomeScreen extends StatefulWidget {
  final DocumentStore store;
  final int freeScansRemaining;
  final bool isPro;

  const S01HomeScreen({
    super.key,
    required this.store,
    this.freeScansRemaining = kFreeScansPerMonth,
    this.isPro = false,
  });

  @override
  State<S01HomeScreen> createState() => _S01HomeScreenState();
}

class _S01HomeScreenState extends State<S01HomeScreen> {
  List<RecentDocument> _recent = <RecentDocument>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<RecentDocument> reconciled =
        await widget.store.reconcileMissingFiles();
    if (!mounted) {
      return;
    }
    setState(() {
      _recent = reconciled;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String statusText = widget.isPro
        ? 'Pro'
        : (widget.freeScansRemaining > 0
            ? '${widget.freeScansRemaining} free scans this month'
            : '0 free scans left - resets next month');

    return Scaffold(
      appBar: AppBar(
        title: const Text(kAppName),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.s05Library),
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
            if (_loading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_recent.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'Point, scan to searchable PDF, stays on your phone.',
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _recent.length,
                  itemBuilder: (BuildContext context, int index) {
                    final RecentDocument document = _recent[index];
                    return ListTile(
                      leading:
                          const Icon(Icons.picture_as_pdf_outlined),
                      title: Text(document.title),
                      subtitle: Text(
                        '${document.pageCount} pages',
                      ),
                      trailing: document.isFileMissing
                          ? const Chip(label: Text('File missing'))
                          : null,
                      onTap: () {
                        if (document.isFileMissing) {
                          return;
                        }
                        Navigator.pushNamed(
                          context,
                          AppRoutes.s06Document,
                        );
                      },
                    );
                  },
                ),
              ),
            FilledButton.icon(
              onPressed: () {
                if (!widget.isPro && widget.freeScansRemaining <= 0) {
                  Navigator.pushNamed(context, AppRoutes.s08Paywall);
                } else {
                  Navigator.pushNamed(context, AppRoutes.s02Camera)
                      .then((_) => _load());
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
