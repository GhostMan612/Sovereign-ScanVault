// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'extracted_fields.dart';

class FieldExtractor {
  static final RegExp _preferredTotalLabel = RegExp(
    r'\b(grand\s+total|amount\s+due|balance\s+due|total)\b',
    caseSensitive: false,
  );

  static final RegExp _rejectedTotalLabel = RegExp(
    r'\b(subtotal|sub-total|tax|change|cash)\b',
    caseSensitive: false,
  );

  static final RegExp _currencyAmount = RegExp(
    r'(?:USD\s*|\$\s*)?(\d{1,3}(?:,\d{3})*\.\d{2}|\d+\.\d{2})(?!\d)',
  );

  static final RegExp _isoDate = RegExp(r'\b(20\d{2}|19\d{2})[-/](\d{1,2})[-/](\d{1,2})\b');
  static final RegExp _slashDate = RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](20\d{2}|19\d{2}|\d{2})\b');
  static final RegExp _namedMonthDate = RegExp(
    r'\b(Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\.?\s+(\d{1,2})(?:st|nd|rd|th)?,?\s+(20\d{2}|19\d{2})\b',
    caseSensitive: false,
  );

  static const Map<String, int> _months = <String, int>{
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  ExtractedFields extract(String page1OcrText, {bool dayFirstLocale = false}) {
    final List<String> lines = page1OcrText
        .split(RegExp(r'\r?\n'))
        .map((String l) => l.trim())
        .where((String l) => l.isNotEmpty)
        .toList();

    return ExtractedFields(
      total: _extractTotal(lines),
      dateIso: _extractDate(lines, dayFirstLocale: dayFirstLocale),
      vendorOrTitle: _extractVendorOrTitle(lines),
    );
  }

  ExtractedFieldValue _extractTotal(List<String> lines) {
    if (lines.isEmpty) {
      return const ExtractedFieldValue(value: null);
    }

    final List<double> labelledCandidates = <double>[];
    final List<double> unlabelledFinalThird = <double>[];
    final List<double> fallbackAll = <double>[];

    final int finalThirdStart = (lines.length * 2) ~/ 3;

    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];
      final List<double> amounts = _extractAmountsFromLine(line);
      if (amounts.isEmpty) {
        continue;
      }

      final bool isRejected = _rejectedTotalLabel.hasMatch(line);
      final bool isPreferred = _preferredTotalLabel.hasMatch(line) && !isRejected;

      if (isPreferred) {
        labelledCandidates.add(amounts.last);
      } else if (!isRejected && i >= finalThirdStart) {
        unlabelledFinalThird.addAll(amounts);
      }

      fallbackAll.addAll(amounts);
    }

    if (labelledCandidates.isNotEmpty) {
      final double chosen = labelledCandidates.last;
      final bool competing = _hasCompetingWithinTenPercent(
        chosen,
        <double>[...labelledCandidates.take(labelledCandidates.length - 1), ...unlabelledFinalThird],
      );
      return ExtractedFieldValue(
        value: chosen.toStringAsFixed(2),
        needsCheck: competing,
      );
    }

    if (unlabelledFinalThird.isNotEmpty) {
      unlabelledFinalThird.sort();
      final double chosen = unlabelledFinalThird.last;
      final bool competing = _hasCompetingWithinTenPercent(
        chosen,
        unlabelledFinalThird.take(unlabelledFinalThird.length - 1).toList(),
      );
      return ExtractedFieldValue(
        value: chosen.toStringAsFixed(2),
        needsCheck: competing,
      );
    }

    if (fallbackAll.isNotEmpty) {
      fallbackAll.sort();
      return ExtractedFieldValue(
        value: fallbackAll.last.toStringAsFixed(2),
        needsCheck: true,
      );
    }

    return const ExtractedFieldValue(value: null);
  }

  List<double> _extractAmountsFromLine(String line) {
    final List<double> out = <double>[];
    for (final RegExpMatch match in _currencyAmount.allMatches(line)) {
      final String raw = match.group(1)!.replaceAll(',', '');
      final double? parsed = double.tryParse(raw);
      if (parsed != null && parsed > 0) {
        out.add(parsed);
      }
    }
    return out;
  }

  bool _hasCompetingWithinTenPercent(double chosen, List<double> others) {
    if (chosen <= 0) {
      return false;
    }
    for (final double other in others) {
      if ((other - chosen).abs() < 0.005) {
        continue;
      }
      final double ratio = (other - chosen).abs() / chosen;
      if (ratio <= 0.10) {
        return true;
      }
    }
    return false;
  }

  ExtractedFieldValue _extractDate(List<String> lines, {required bool dayFirstLocale}) {
    for (final String line in lines) {
      final String? iso = _parseDateFromLine(line, dayFirstLocale: dayFirstLocale);
      if (iso != null) {
        return ExtractedFieldValue(value: iso);
      }
    }
    return const ExtractedFieldValue(value: null);
  }

  String? _parseDateFromLine(String line, {required bool dayFirstLocale}) {
    final RegExpMatch? isoMatch = _isoDate.firstMatch(line);
    if (isoMatch != null) {
      final int year = int.parse(isoMatch.group(1)!);
      final int month = int.parse(isoMatch.group(2)!);
      final int day = int.parse(isoMatch.group(3)!);
      return _formatValidDate(year, month, day);
    }

    final RegExpMatch? namedMatch = _namedMonthDate.firstMatch(line);
    if (namedMatch != null) {
      final String mKey = namedMatch.group(1)!.substring(0, 3).toLowerCase();
      final int? month = _months[mKey];
      final int day = int.parse(namedMatch.group(2)!);
      final int year = int.parse(namedMatch.group(3)!);
      if (month != null) {
        return _formatValidDate(year, month, day);
      }
    }

    final RegExpMatch? slashMatch = _slashDate.firstMatch(line);
    if (slashMatch != null) {
      final int first = int.parse(slashMatch.group(1)!);
      final int second = int.parse(slashMatch.group(2)!);
      int year = int.parse(slashMatch.group(3)!);
      if (year < 100) {
        year += year >= 70 ? 1900 : 2000;
      }
      int month;
      int day;
      if (first > 12) {
        day = first;
        month = second;
      } else if (second > 12) {
        month = first;
        day = second;
      } else if (dayFirstLocale) {
        day = first;
        month = second;
      } else {
        month = first;
        day = second;
      }
      return _formatValidDate(year, month, day);
    }

    return null;
  }

  String? _formatValidDate(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final DateTime dt = DateTime.utc(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) {
      return null;
    }
    final String mm = month.toString().padLeft(2, '0');
    final String dd = day.toString().padLeft(2, '0');
    return '$year-$mm-$dd';
  }

  ExtractedFieldValue _extractVendorOrTitle(List<String> lines) {
    for (final String line in lines) {
      final String cleaned = line
          .replaceAll(RegExp(r'^[^A-Za-z0-9]+|[^A-Za-z0-9]+$'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (cleaned.length >= 2 && RegExp(r'[A-Za-z]').hasMatch(cleaned)) {
        return ExtractedFieldValue(value: cleaned);
      }
    }
    return const ExtractedFieldValue(value: null);
  }
}
