// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../ocr/ocr_models.dart';

class PdfPageInput {
  final String imagePath;
  final OcrPageResult? ocrResult;

  const PdfPageInput({
    required this.imagePath,
    this.ocrResult,
  });
}

abstract class PdfAssembler {
  Future<List<int>> assembleSearchablePdf(List<PdfPageInput> pages);
}

class PdfDocumentAssembler implements PdfAssembler {
  @override
  Future<List<int>> assembleSearchablePdf(List<PdfPageInput> pages) async {
    if (pages.isEmpty) {
      throw StateError('Cannot assemble a PDF with zero pages.');
    }
    final pw.Document document = pw.Document();
    for (final PdfPageInput page in pages) {
      final Uint8List bytes = await File(page.imagePath).readAsBytes();
      final img.Image? decoded = img.decodeImage(bytes);
      if (decoded == null) {
        throw StateError('Undecodable page image: ${page.imagePath}');
      }
      final PdfPageFormat format = PdfPageFormat(
        decoded.width.toDouble(),
        decoded.height.toDouble(),
        marginAll: 0,
      );
      final pw.MemoryImage image = pw.MemoryImage(bytes);
      document.addPage(
        pw.Page(
          pageFormat: format,
          build: (pw.Context context) {
            return pw.Image(image, fit: pw.BoxFit.fill);
          },
        ),
      );
    }
    return document.save();
  }
}
