// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sovereign_scanvault/pdf/pdf_assembler.dart';

Uint8List pageJpeg(int width, int height, int shade) {
  final img.Image image = img.Image(width: width, height: height);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      image.setPixelRgb(x, y, shade, shade, shade);
    }
  }
  return img.encodeJpg(image, quality: 85);
}

void main() {
  test('12-page PDF is valid, ordered, and watermark-free', () async {
    final Directory temp =
        await Directory.systemTemp.createTemp('scanvault_pdf');
    try {
      final List<PdfPageInput> inputs = <PdfPageInput>[];
      final List<List<int>> sizes = <List<int>>[];
      for (int i = 0; i < 12; i++) {
        final int width = 600 + i * 10;
        final int height = 800 + i * 10;
        sizes.add(<int>[width, height]);
        final File file = File('${temp.path}/page_$i.jpg');
        await file.writeAsBytes(pageJpeg(width, height, 200 - i * 10));
        inputs.add(PdfPageInput(imagePath: file.path));
      }
      final PdfDocumentAssembler assembler = PdfDocumentAssembler();
      final List<int> bytes = await assembler.assembleSearchablePdf(inputs);
      expect(bytes.length, greaterThan(1000));
      final String header = String.fromCharCodes(bytes.take(5));
      expect(header, '%PDF-');
      final String text = String.fromCharCodes(bytes);
      final int pageCount =
          RegExp(r'/Type\s*/Page[^s]').allMatches(text).length;
      expect(pageCount, 12);
      expect(text.toLowerCase().contains('watermark'), isFalse);
      final List<RegExpMatch> boxes =
          RegExp(r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]')
              .allMatches(text)
              .toList();
      expect(boxes.length, 12);
      for (int i = 0; i < 12; i++) {
        expect(double.parse(boxes[i].group(1)!), sizes[i][0]);
        expect(double.parse(boxes[i].group(2)!), sizes[i][1]);
      }
    } finally {
      await temp.delete(recursive: true);
    }
  });

  test('zero pages throws', () async {
    final PdfDocumentAssembler assembler = PdfDocumentAssembler();
    expect(
      () => assembler.assembleSearchablePdf(<PdfPageInput>[]),
      throwsStateError,
    );
  });

  test('single page PDF is valid', () async {
    final Directory temp =
        await Directory.systemTemp.createTemp('scanvault_pdf_single');
    try {
      final File file = File('${temp.path}/page.jpg');
      await file.writeAsBytes(pageJpeg(400, 600, 180));
      final PdfDocumentAssembler assembler = PdfDocumentAssembler();
      final List<int> bytes = await assembler.assembleSearchablePdf(
        <PdfPageInput>[PdfPageInput(imagePath: file.path)],
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      final String text = String.fromCharCodes(bytes);
      expect(RegExp(r'/Type\s*/Page[^s]').allMatches(text).length, 1);
    } finally {
      await temp.delete(recursive: true);
    }
  });
}
