// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'capture_models.dart';
import 'quad_geometry.dart';

class QuadStabilityTracker {
  QuadStabilityTracker({
    this.stableDuration = const Duration(milliseconds: 500),
    this.movementTolerance = 0.02,
  });

  final Duration stableDuration;
  final double movementTolerance;

  DocumentQuad? _lastQuad;
  DateTime? _stableSince;

  bool get isStable => _stableSince != null;

  DocumentQuad? get stableQuad => isStable ? _lastQuad : null;

  bool observe(DocumentQuad? quad, DateTime now) {
    if (quad == null) {
      _lastQuad = null;
      _stableSince = null;
      return false;
    }
    final DocumentQuad? previous = _lastQuad;
    if (previous == null ||
        QuadGeometry.maxCornerDistance(previous, quad) > movementTolerance) {
      _lastQuad = quad;
      _stableSince = now;
      return false;
    }
    _lastQuad = quad;
    if (_stableSince == null) {
      _stableSince = now;
      return false;
    }
    return now.difference(_stableSince!) >= stableDuration;
  }

  void reset() {
    _lastQuad = null;
    _stableSince = null;
  }
}
