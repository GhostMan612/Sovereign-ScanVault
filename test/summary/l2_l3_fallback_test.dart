// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:test/test.dart';
import 'package:sovereign_scanvault/core/constants.dart';
import 'package:sovereign_scanvault/summary/extractive_fallback.dart';
import 'package:sovereign_scanvault/summary/summary_models.dart';

void main() {
  final ExtractiveFallbackSummariser summariser = ExtractiveFallbackSummariser();

  test('L3 refuses to fabricate under 40 words', () {
    final result = summariser.summarise(
      pageTexts: const <String>['Short receipt text only ten words here right now.'],
    );
    expect(result.level, SummaryLevel.l3InsufficientText);
    expect(result.text, kLabelTooLittleText);
  });

  test('L2 selects high-signal sentences, flags 3-page cap, and legal disclaimer', () {
    final String page =
        'This Service Agreement is entered between Alpha LLC and Beta Corp on 2026-12-09. '
        'The client must remit payment of \$1,250.00 due by 2027-01-15 under this contract. '
        'Either party may terminate with thirty days written notice under governing law. '
        'All invoices remain payable in full without setoff or deduction.';
    final result = summariser.summarise(
      pageTexts: <String>[page, page, page, page],
      vendorOrTitle: 'Service Agreement',
      totalText: '1250.00',
      docDateIso: '2026-12-09',
    );
    expect(result.level, SummaryLevel.l2Extractive);
    expect(result.label, kLabelFallbackSummary);
    expect(result.truncatedToFirstThreePages, isTrue);
    expect(result.showLegalDisclaimer, isTrue);
    expect(result.keyFacts.length, 3);
  });
}
