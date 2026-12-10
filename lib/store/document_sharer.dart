// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:share_plus/share_plus.dart';

class DocumentSharer {
  Future<void> sharePdf(String filePath) async {
    await Share.shareXFiles(<XFile>[XFile(filePath)]);
  }
}
