// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:convert';
import 'dart:io';
import 'package:test/test.dart';
import 'package:sovereign_scanvault/extract/field_extractor.dart';

void main() {
  final FieldExtractor extractor = FieldExtractor();

  group('AT-04 FieldExtractor deterministic rules', () {
    test('extracts labelled total while ignoring subtotal, tax, and change', () {
      const String sample = '''
NORTHSIDE HARDWARE
12/09/2026
Subtotal   38.50
Tax         3.67
TOTAL      42.17
Cash       50.00
Change      7.83
''';
      final result = extractor.extract(sample);
      expect(result.vendorOrTitle.value, 'NORTHSIDE HARDWARE');
      expect(result.dateIso.value, '2026-12-09');
      expect(result.total.value, '42.17');
    });

    test('marks competing totals within 10 percent as needsCheck', () {
      const String sample = '''
CORNER GROCER
2026-12-09
Amount Due 100.00
Total 95.00
''';
      final result = extractor.extract(sample);
      expect(result.total.value, '95.00');
      expect(result.total.needsCheck, isTrue);
    });

    test('corpus manifest contains all 35 Appendix A fixtures', () {
      final File manifestFile = File('test/fixtures/corpus/manifest.json');
      expect(manifestFile.existsSync(), isTrue);
      final Map<String, dynamic> data =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      expect((data['receipts'] as List<dynamic>).length, 20);
      expect((data['letters'] as List<dynamic>).length, 5);
      expect((data['contracts'] as List<dynamic>).length, 5);
      expect((data['edge_cases'] as List<dynamic>).length, 5);
    });
  });
}
