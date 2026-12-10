// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

class OcrTextBox {
  final String text;
  final double left;
  final double top;
  final double width;
  final double height;
  final double? confidence;

  const OcrTextBox({
    required this.text,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.confidence,
  });
}

class OcrPageResult {
  final String fullText;
  final List<OcrTextBox> blocks;
  final int detectedRotationDegrees;

  const OcrPageResult({
    required this.fullText,
    required this.blocks,
    this.detectedRotationDegrees = 0,
  });

  bool get hasReadableText => fullText.trim().isNotEmpty;
}
