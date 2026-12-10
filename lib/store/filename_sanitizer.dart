// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

class FilenameSanitizer {
  static String suggestPdfName({
    String? dateIso,
    String? vendorOrTitle,
    String? totalText,
    Set<String> existingNames = const <String>{},
  }) {
    final List<String> parts = <String>[];

    if (dateIso != null && dateIso.trim().isNotEmpty) {
      parts.add(_cleanSegment(dateIso));
    }
    if (vendorOrTitle != null && vendorOrTitle.trim().isNotEmpty) {
      parts.add(_cleanSegment(vendorOrTitle));
    }
    if (totalText != null && totalText.trim().isNotEmpty) {
      parts.add(_cleanAmount(totalText));
    }

    final String base = parts.isEmpty ? 'scan' : parts.join('_');
    String candidate = '$base.pdf';
    int suffix = 2;
    while (existingNames.contains(candidate)) {
      candidate = '${base}_$suffix.pdf';
      suffix++;
    }
    return candidate;
  }

  static String _cleanSegment(String input) {
    final String lowered = input.trim().toLowerCase();
    final String replaced = lowered.replaceAll(RegExp(r'[^a-z0-9-]+'), '-');
    final String collapsed = replaced.replaceAll(RegExp(r'-+'), '-');
    return collapsed.replaceAll(RegExp(r'^-|-$'), '');
  }

  static String _cleanAmount(String input) {
    return input.trim().replaceAll(RegExp(r'[^0-9.]'), '');
  }
}
