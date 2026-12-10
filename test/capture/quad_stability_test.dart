// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:flutter_test/flutter_test.dart';
import 'package:sovereign_scanvault/capture/capture_models.dart';
import 'package:sovereign_scanvault/capture/quad_stability.dart';

const DocumentQuad quadA = DocumentQuad(
  topLeft: QuadPoint(0.1, 0.1),
  topRight: QuadPoint(0.9, 0.1),
  bottomRight: QuadPoint(0.9, 0.9),
  bottomLeft: QuadPoint(0.1, 0.9),
);

const DocumentQuad quadB = DocumentQuad(
  topLeft: QuadPoint(0.15, 0.1),
  topRight: QuadPoint(0.9, 0.1),
  bottomRight: QuadPoint(0.9, 0.9),
  bottomLeft: QuadPoint(0.1, 0.9),
);

void main() {
  test('stable after 500 ms without movement', () {
    final QuadStabilityTracker tracker = QuadStabilityTracker();
    final DateTime start = DateTime(2026, 12, 10, 7, 30, 0);
    expect(tracker.observe(quadA, start), isFalse);
    expect(
      tracker.observe(quadA, start.add(const Duration(milliseconds: 400))),
      isFalse,
    );
    expect(
      tracker.observe(quadA, start.add(const Duration(milliseconds: 500))),
      isTrue,
    );
    expect(tracker.stableQuad, quadA);
  });

  test('movement resets the stability clock', () {
    final QuadStabilityTracker tracker = QuadStabilityTracker();
    final DateTime start = DateTime(2026, 12, 10, 7, 30, 0);
    tracker.observe(quadA, start);
    expect(
      tracker.observe(quadA, start.add(const Duration(milliseconds: 500))),
      isTrue,
    );
    expect(
      tracker.observe(quadB, start.add(const Duration(milliseconds: 600))),
      isFalse,
    );
    expect(
      tracker.observe(quadB, start.add(const Duration(milliseconds: 900))),
      isFalse,
    );
    expect(
      tracker.observe(quadB, start.add(const Duration(milliseconds: 1100))),
      isTrue,
    );
  });

  test('null quad clears stability', () {
    final QuadStabilityTracker tracker = QuadStabilityTracker();
    final DateTime start = DateTime(2026, 12, 10, 7, 30, 0);
    tracker.observe(quadA, start);
    expect(tracker.observe(null, start), isFalse);
    expect(tracker.isStable, isFalse);
    expect(tracker.stableQuad, isNull);
  });
}
