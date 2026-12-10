// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:async';
import '../core/constants.dart';
import 'extractive_fallback.dart';
import 'summary_models.dart';

abstract class LocalGgufRunner {
  Future<bool> isModelAvailable();
  Future<bool> passesSpeedCheck();
  Future<String> generateSummary(String cappedOcrText);
  Future<void> cancel();
}

class SummaryService {
  final LocalGgufRunner? runner;
  final ExtractiveFallbackSummariser fallback;

  SummaryService({
    this.runner,
    ExtractiveFallbackSummariser? fallback,
  }) : fallback = fallback ?? ExtractiveFallbackSummariser();

  Future<SummaryResult> summarise({
    required List<String> pageTexts,
    String? vendorOrTitle,
    String? totalText,
    String? docDateIso,
  }) async {
    final Stopwatch sw = Stopwatch()..start();

    final SummaryResult fallbackResult = fallback.summarise(
      pageTexts: pageTexts,
      vendorOrTitle: vendorOrTitle,
      totalText: totalText,
      docDateIso: docDateIso,
      elapsedMs: sw.elapsedMilliseconds,
    );

    if (fallbackResult.level == SummaryLevel.l3InsufficientText) {
      return fallbackResult;
    }

    final LocalGgufRunner? activeRunner = runner;
    if (activeRunner == null) {
      return fallbackResult;
    }

    final bool modelPresent = await activeRunner.isModelAvailable();
    if (!modelPresent) {
      return fallbackResult;
    }

    final bool fastEnough = await activeRunner.passesSpeedCheck();
    if (!fastEnough) {
      return fallbackResult;
    }

    final bool truncated = pageTexts.length > kSummaryMaxPages;
    final String cappedText = (truncated
            ? pageTexts.take(kSummaryMaxPages).toList()
            : pageTexts)
        .join('\n');

    try {
      final String modelOutput = await activeRunner
          .generateSummary(cappedText)
          .timeout(const Duration(seconds: kSummaryHardCeilingSeconds));
      sw.stop();
      if (modelOutput.trim().isEmpty) {
        return fallbackResult;
      }
      return SummaryResult(
        level: SummaryLevel.l1Model,
        text: modelOutput.trim(),
        keyFacts: fallbackResult.keyFacts,
        label: kLabelSummarisedOnDevice,
        truncatedToFirstThreePages: truncated,
        showLegalDisclaimer: fallbackResult.showLegalDisclaimer,
        elapsedMs: sw.elapsedMilliseconds,
      );
    } on TimeoutException {
      await activeRunner.cancel();
      sw.stop();
      return SummaryResult(
        level: fallbackResult.level,
        text: fallbackResult.text,
        keyFacts: fallbackResult.keyFacts,
        label: fallbackResult.label,
        truncatedToFirstThreePages: fallbackResult.truncatedToFirstThreePages,
        showLegalDisclaimer: fallbackResult.showLegalDisclaimer,
        elapsedMs: sw.elapsedMilliseconds,
      );
    } catch (_) {
      sw.stop();
      return fallbackResult;
    }
  }
}
