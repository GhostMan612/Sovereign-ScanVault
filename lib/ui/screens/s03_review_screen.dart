// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../capture/capture_models.dart';
import '../../capture/capture_session.dart';
import '../../store/document_saver.dart';
import '../../store/document_sharer.dart';
import '../../store/document_store.dart';
import '../../store/scans_folder.dart';

class S03ReviewScreen extends StatefulWidget {
  final CaptureSession session;
  final DocumentSaver saver;
  final DocumentStore store;
  final ScansFolderStore folderStore;
  final DocumentSharer sharer;

  const S03ReviewScreen({
    super.key,
    required this.session,
    required this.saver,
    required this.store,
    required this.folderStore,
    required this.sharer,
  });

  @override
  State<S03ReviewScreen> createState() => _S03ReviewScreenState();
}

class _S03ReviewScreenState extends State<S03ReviewScreen> {
  int _selectedIndex = 0;
  Size? _imageSize;
  DocumentQuad? _dragQuad;
  bool _saving = false;
  String? _savedPath;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSessionChanged);
    _resolveImageSize();
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (!mounted) {
      return;
    }
    final int count = widget.session.pageCount;
    if (_selectedIndex >= count && count > 0) {
      _selectedIndex = count - 1;
    }
    setState(() {});
    _resolveImageSize();
  }

  CapturedPage? get _selectedPage {
    final List<CapturedPage> pages = widget.session.pages;
    if (pages.isEmpty || _selectedIndex >= pages.length) {
      return null;
    }
    return pages[_selectedIndex];
  }

  void _resolveImageSize() {
    final CapturedPage? page = _selectedPage;
    if (page == null) {
      return;
    }
    final ImageProvider provider =
        FileImage(File(page.output.displayImagePath));
    provider
        .resolve(const ImageConfiguration())
        .addListener(
          ImageStreamListener((ImageInfo info, bool synchronousCall) {
            if (!mounted) {
              return;
            }
            final Size size = Size(
              info.image.width.toDouble(),
              info.image.height.toDouble(),
            );
            if (_imageSize != size) {
              setState(() {
                _imageSize = size;
              });
            }
          }),
        );
  }

  Rect _displayRect(Size box, Size image) {
    final double scale =
        math.min(box.width / image.width, box.height / image.height);
    final double width = image.width * scale;
    final double height = image.height * scale;
    return Rect.fromLTWH(
      (box.width - width) / 2,
      (box.height - height) / 2,
      width,
      height,
    );
  }

  Offset _cornerPosition(QuadPoint point, Rect rect) {
    return Offset(
      rect.left + point.x * rect.width,
      rect.top + point.y * rect.height,
    );
  }

  QuadPoint _toNormalized(Offset position, Rect rect) {
    final double x =
        ((position.dx - rect.left) / rect.width).clamp(0.0, 1.0);
    final double y =
        ((position.dy - rect.top) / rect.height).clamp(0.0, 1.0);
    return QuadPoint(x, y);
  }

  DocumentQuad _quadFor(CapturedPage page) {
    return _dragQuad ?? page.quad;
  }

  DocumentQuad _withCorner(DocumentQuad quad, int index, QuadPoint point) {
    switch (index) {
      case 0:
        return DocumentQuad(
          topLeft: point,
          topRight: quad.topRight,
          bottomRight: quad.bottomRight,
          bottomLeft: quad.bottomLeft,
        );
      case 1:
        return DocumentQuad(
          topLeft: quad.topLeft,
          topRight: point,
          bottomRight: quad.bottomRight,
          bottomLeft: quad.bottomLeft,
        );
      case 2:
        return DocumentQuad(
          topLeft: quad.topLeft,
          topRight: quad.topRight,
          bottomRight: point,
          bottomLeft: quad.bottomLeft,
        );
      default:
        return DocumentQuad(
          topLeft: quad.topLeft,
          topRight: quad.topRight,
          bottomRight: quad.bottomRight,
          bottomLeft: point,
        );
    }
  }

  Future<String?> _ensureFolder() async {
    final String? saved = await widget.folderStore.savedFolderPath();
    if (saved != null) {
      return saved;
    }
    return widget.folderStore.pickFolder();
  }

  Future<RecentDocument?> _save() async {
    if (_saving) {
      return null;
    }
    final List<CapturedPage> pages = widget.session.pages;
    if (pages.isEmpty) {
      return null;
    }
    final String? folder = await _ensureFolder();
    if (folder == null) {
      if (!mounted) {
        return null;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a folder to save the PDF.')),
      );
      return null;
    }
    setState(() {
      _saving = true;
    });
    try {
      final RecentDocument saved = await widget.saver.savePages(
        pages: pages,
        folderPath: folder,
      );
      _savedPath = saved.filePath;
      return saved;
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<CapturedPage> pages = widget.session.pages;
    final CapturedPage? page = _selectedPage;
    return Scaffold(
      appBar: AppBar(
        title: const Text('S-03 Review and Adjust'),
        actions: [
          IconButton(
            icon: const Icon(Icons.rotate_right),
            onPressed: page == null
                ? null
                : () => widget.session.rotatePage(page.id),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: _saving
                ? null
                : () async {
                    String? path = _savedPath;
                    path ??= (await _save())?.filePath;
                    if (path != null) {
                      await widget.sharer.sharePdf(path);
                    }
                  },
          ),
        ],
      ),
      body: pages.isEmpty
          ? const Center(child: Text('No pages yet - go back and scan.'))
          : Column(
              children: [
                SizedBox(
                  height: 96,
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: pages.length,
                    onReorderItem: (int oldIndex, int newIndex) {
                      widget.session.reorderPage(oldIndex, newIndex);
                      setState(() {
                        if (_selectedIndex == oldIndex) {
                          _selectedIndex = newIndex;
                        } else if (_selectedIndex > oldIndex &&
                            _selectedIndex <= newIndex) {
                          _selectedIndex -= 1;
                        } else if (_selectedIndex < oldIndex &&
                            _selectedIndex >= newIndex) {
                          _selectedIndex += 1;
                        }
                      });
                    },
                    itemBuilder: (BuildContext context, int index) {
                      final CapturedPage thumb = pages[index];
                      return Stack(
                        key: ValueKey<String>(thumb.id),
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedIndex = index;
                                _dragQuad = null;
                              });
                              _resolveImageSize();
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Image.file(
                                File(thumb.output.displayImagePath),
                                width: 72,
                                height: 88,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              iconSize: 18,
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                widget.session.deletePage(thumb.id);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (page != null) _filterRow(page),
                if (page != null)
                  Expanded(
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                        final Size box = Size(
                          constraints.maxWidth,
                          constraints.maxHeight,
                        );
                        final Size? imageSize = _imageSize;
                        final Rect rect = imageSize == null
                            ? Rect.fromLTWH(0, 0, box.width, box.height)
                            : _displayRect(box, imageSize);
                        final DocumentQuad quad = _quadFor(page);
                        final List<QuadPoint> corners = <QuadPoint>[
                          quad.topLeft,
                          quad.topRight,
                          quad.bottomRight,
                          quad.bottomLeft,
                        ];
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: Image.file(
                                File(page.output.displayImagePath),
                                fit: BoxFit.contain,
                              ),
                            ),
                            CustomPaint(
                              painter: QuadAdjustPainter(
                                quad: quad,
                                rect: rect,
                              ),
                            ),
                            for (int i = 0; i < corners.length; i++)
                              Positioned(
                                left: _cornerPosition(corners[i], rect).dx - 18,
                                top: _cornerPosition(corners[i], rect).dy - 18,
                                child: GestureDetector(
                                  onPanUpdate:
                                      (DragUpdateDetails details) {
                                    final RenderBox boxObject =
                                        context.findRenderObject()!
                                            as RenderBox;
                                    final Offset local = boxObject
                                        .globalToLocal(details.globalPosition);
                                    setState(() {
                                      _dragQuad = _withCorner(
                                        _quadFor(page),
                                        i,
                                        _toNormalized(local, rect),
                                      );
                                    });
                                  },
                                  onPanEnd: (_) {
                                    final DocumentQuad? drag = _dragQuad;
                                    if (drag != null) {
                                      _dragQuad = null;
                                      widget.session.updatePageQuad(
                                        page.id,
                                        drag,
                                      );
                                    }
                                  },
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFFC107),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton.icon(
                    onPressed: _saving || page == null
                        ? null
                        : () async {
                            final ScaffoldMessengerState messenger =
                                ScaffoldMessenger.of(context);
                            final NavigatorState navigator =
                                Navigator.of(context);
                            final RecentDocument? saved = await _save();
                            if (saved == null || !mounted) {
                              return;
                            }
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Saved ${saved.title}.pdf'),
                              ),
                            );
                            navigator.popUntil(
                              (Route<dynamic> route) => route.isFirst,
                            );
                          },
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Save PDF'),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _filterRow(CapturedPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final ScanFilterVariant variant in ScanFilterVariant.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(variant.name),
                selected: page.output.selectedFilter == variant,
                onSelected: (_) {
                  widget.session.setPageFilter(page.id, variant);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class QuadAdjustPainter extends CustomPainter {
  QuadAdjustPainter({required this.quad, required this.rect});

  final DocumentQuad quad;
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final List<Offset> points = <Offset>[
      Offset(
        rect.left + quad.topLeft.x * rect.width,
        rect.top + quad.topLeft.y * rect.height,
      ),
      Offset(
        rect.left + quad.topRight.x * rect.width,
        rect.top + quad.topRight.y * rect.height,
      ),
      Offset(
        rect.left + quad.bottomRight.x * rect.width,
        rect.top + quad.bottomRight.y * rect.height,
      ),
      Offset(
        rect.left + quad.bottomLeft.x * rect.width,
        rect.top + quad.bottomLeft.y * rect.height,
      ),
    ];
    final Path path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(QuadAdjustPainter oldDelegate) {
    return oldDelegate.quad != quad || oldDelegate.rect != rect;
  }
}
