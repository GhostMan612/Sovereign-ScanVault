// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'capture_models.dart';

abstract class CapturePipeline {
  Future<DocumentQuad?> detectEdges(String rawFramePath);

  Future<CapturedPageOutput> processPage({
    required String rawImagePath,
    required DocumentQuad quad,
    required ScanFilterVariant filter,
    int rotationDegrees = 0,
  });
}

class StubCapturePipeline implements CapturePipeline {
  @override
  Future<DocumentQuad?> detectEdges(String rawFramePath) async {
    return null;
  }

  @override
  Future<CapturedPageOutput> processPage({
    required String rawImagePath,
    required DocumentQuad quad,
    required ScanFilterVariant filter,
    int rotationDegrees = 0,
  }) async {
    return CapturedPageOutput(
      displayImagePath: rawImagePath,
      ocrGrayscaleImagePath: rawImagePath,
      selectedFilter: filter,
      rotationDegrees: rotationDegrees,
    );
  }
}
