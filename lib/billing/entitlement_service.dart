// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import '../core/constants.dart';

class EntitlementState {
  final bool isPro;
  final int scansUsedThisMonth;
  final int summariesUsedThisMonth;

  const EntitlementState({
    required this.isPro,
    required this.scansUsedThisMonth,
    required this.summariesUsedThisMonth,
  });

  int get freeScansRemaining =>
      isPro ? 999999 : (kFreeScansPerMonth - scansUsedThisMonth).clamp(0, kFreeScansPerMonth);

  int get freeSummariesRemaining => isPro
      ? 999999
      : (kFreeSummariesPerMonth - summariesUsedThisMonth).clamp(0, kFreeSummariesPerMonth);

  bool get canStartNewScan => isPro || scansUsedThisMonth < kFreeScansPerMonth;

  bool get canRunSummary => isPro || summariesUsedThisMonth < kFreeSummariesPerMonth;
}

abstract class EntitlementService {
  Future<EntitlementState> currentState(String monthKey);
  Future<void> recordScan(String monthKey);
  Future<void> recordSummary(String monthKey);
  Future<EntitlementState> restorePurchases();
}

class OfflineFreeTierEntitlementService implements EntitlementService {
  final Map<String, int> _scans = <String, int>{};
  final Map<String, int> _summaries = <String, int>{};

  @override
  Future<EntitlementState> currentState(String monthKey) async {
    return EntitlementState(
      isPro: false,
      scansUsedThisMonth: _scans[monthKey] ?? 0,
      summariesUsedThisMonth: _summaries[monthKey] ?? 0,
    );
  }

  @override
  Future<void> recordScan(String monthKey) async {
    _scans[monthKey] = (_scans[monthKey] ?? 0) + 1;
  }

  @override
  Future<void> recordSummary(String monthKey) async {
    _summaries[monthKey] = (_summaries[monthKey] ?? 0) + 1;
  }

  @override
  Future<EntitlementState> restorePurchases() async {
    return const EntitlementState(
      isPro: false,
      scansUsedThisMonth: 0,
      summariesUsedThisMonth: 0,
    );
  }
}
