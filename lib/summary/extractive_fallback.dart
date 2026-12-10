// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import '../core/constants.dart';
import 'summary_models.dart';

class ExtractiveFallbackSummariser {
  static final RegExp _signalPattern = RegExp(
    r'(\b(must|due|by|shall|agree|payment|total|deadline|expires|terminate)\b|\$\d|20\d{2}-\d{2}-\d{2})',
    caseSensitive: false,
  );

  static final RegExp _legalSignal = RegExp(
    r'\b(agreement|contract|hereby|indemnify|liability|governing\s+law|termination|party|parties)\b',
    caseSensitive: false,
  );

  SummaryResult summarise({
    required List<String> pageTexts,
    String? vendorOrTitle,
    String? totalText,
    String? docDateIso,
    int elapsedMs = 0,
  }) {
    final bool truncated = pageTexts.length > kSummaryMaxPages;
    final List<String> cappedPages =
        truncated ? pageTexts.take(kSummaryMaxPages).toList() : pageTexts;
    final String combined = cappedPages.join('\n').trim();

    final List<String> words = combined
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();

    if (words.length < kSummaryMinWordCount) {
      return SummaryResult(
        level: SummaryLevel.l3InsufficientText,
        text: kLabelTooLittleText,
        keyFacts: const <String>[],
        label: kLabelTooLittleText,
        truncatedToFirstThreePages: truncated,
        showLegalDisclaimer: false,
        elapsedMs: elapsedMs,
      );
    }

    final List<String> sentences = combined
        .split(RegExp(r'(?<=[.!?])\s+|\r?\n+'))
        .map((String s) => s.trim())
        .where((String s) => s.length >= 12)
        .toList();

    final List<String> selected = <String>[];
    if (sentences.isNotEmpty) {
      selected.add(sentences.first);
    }

    for (final String sentence in sentences.skip(1)) {
      if (selected.length >= 4) {
        break;
      }
      if (_signalPattern.hasMatch(sentence) && !selected.contains(sentence)) {
        selected.add(sentence);
      }
    }

    if (selected.length < 3) {
      for (final String sentence in sentences.skip(1)) {
        if (selected.length >= 3) {
          break;
        }
        if (!selected.contains(sentence)) {
          selected.add(sentence);
        }
      }
    }

    final List<String> facts = <String>[];
    if (vendorOrTitle != null && vendorOrTitle.trim().isNotEmpty) {
      facts.add('Vendor/Title: ${vendorOrTitle.trim()}');
    }
    if (docDateIso != null && docDateIso.trim().isNotEmpty) {
      facts.add('Date: ${docDateIso.trim()}');
    }
    if (totalText != null && totalText.trim().isNotEmpty) {
      facts.add('Amount: ${totalText.trim()}');
    }

    return SummaryResult(
      level: SummaryLevel.l2Extractive,
      text: selected.join(' '),
      keyFacts: facts,
      label: kLabelFallbackSummary,
      truncatedToFirstThreePages: truncated,
      showLegalDisclaimer: _legalSignal.hasMatch(combined),
      elapsedMs: elapsedMs,
    );
  }
}
