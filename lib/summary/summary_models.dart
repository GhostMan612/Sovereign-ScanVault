// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

enum SummaryLevel {
  none,
  l1Model,
  l2Extractive,
  l3InsufficientText,
}

class SummaryResult {
  final SummaryLevel level;
  final String text;
  final List<String> keyFacts;
  final String label;
  final bool truncatedToFirstThreePages;
  final bool showLegalDisclaimer;
  final int elapsedMs;

  const SummaryResult({
    required this.level,
    required this.text,
    required this.keyFacts,
    required this.label,
    required this.truncatedToFirstThreePages,
    required this.showLegalDisclaimer,
    required this.elapsedMs,
  });
}
