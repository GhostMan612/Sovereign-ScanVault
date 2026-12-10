// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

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

class StubPdfAssembler implements PdfAssembler {
  @override
  Future<List<int>> assembleSearchablePdf(List<PdfPageInput> pages) async {
    return <int>[];
  }
}
