// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';

class FileRepository {
  Future<File> writeAtomicBytes(String targetPath, List<int> bytes) async {
    final File tmpFile = File('$targetPath.tmp');
    final File targetFile = File(targetPath);
    await targetFile.parent.create(recursive: true);
    await tmpFile.writeAsBytes(bytes, flush: true);
    return tmpFile.rename(targetPath);
  }

  Future<bool> existsOnDisk(String targetPath) async {
    return File(targetPath).exists();
  }

  Future<void> deleteIfPresent(String targetPath) async {
    final File file = File(targetPath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
