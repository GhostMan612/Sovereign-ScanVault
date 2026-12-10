// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:test/test.dart';
import 'package:sovereign_scanvault/store/filename_sanitizer.dart';

void main() {
  test('builds sanitized YYYY-MM-DD_vendor_total.pdf and deduplicates', () {
    final String first = FilenameSanitizer.suggestPdfName(
      dateIso: '2026-12-09',
      vendorOrTitle: 'Grocery Store #4!',
      totalText: '\$42.17',
    );
    expect(first, '2026-12-09_grocery-store-4_42.17.pdf');

    final String second = FilenameSanitizer.suggestPdfName(
      dateIso: '2026-12-09',
      vendorOrTitle: 'Grocery Store #4!',
      totalText: '\$42.17',
      existingNames: <String>{first},
    );
    expect(second, '2026-12-09_grocery-store-4_42.17_2.pdf');
  });
}
