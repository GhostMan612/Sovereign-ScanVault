// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'ocr_models.dart';

abstract class OcrService {
  Future<OcrPageResult> recognizePage(String grayscaleImagePath);
  Future<void> dispose();
}

class StubOcrService implements OcrService {
  @override
  Future<OcrPageResult> recognizePage(String grayscaleImagePath) async {
    return const OcrPageResult(fullText: '', blocks: <OcrTextBox>[]);
  }

  @override
  Future<void> dispose() async {}
}
