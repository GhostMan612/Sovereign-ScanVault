// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'file_repository.dart';

class ScansFolderStore {
  ScansFolderStore({
    required Future<Directory> appDocumentsDirectory,
    required FileRepository fileRepository,
  })  : _appDocumentsDirectory = appDocumentsDirectory,
        _fileRepository = fileRepository;

  final Future<Directory> _appDocumentsDirectory;
  final FileRepository _fileRepository;

  static const String kScansFolderFileName = 'scans_folder.json';

  Future<String?> savedFolderPath() async {
    final Directory directory = await _appDocumentsDirectory;
    final File file = File('${directory.path}/$kScansFolderFileName');
    if (!await file.exists()) {
      return null;
    }
    final Map<String, Object?> decoded =
        jsonDecode(await file.readAsString()) as Map<String, Object?>;
    final Object? path = decoded['path'];
    if (path is String && path.isNotEmpty) {
      return path;
    }
    return null;
  }

  Future<void> saveFolderPath(String path) async {
    final Directory directory = await _appDocumentsDirectory;
    final String target = '${directory.path}/$kScansFolderFileName';
    await _fileRepository.writeAtomicBytes(
      target,
      utf8.encode(jsonEncode(<String, String>{'path': path})),
    );
  }

  Future<String?> pickFolder() async {
    final String? picked = await FilePicker.platform.getDirectoryPath();
    if (picked == null) {
      return null;
    }
    await saveFolderPath(picked);
    return picked;
  }

  Future<Directory> workingDirectory() async {
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory working = Directory('${base.path}/scanvault_work');
    await working.create(recursive: true);
    return working;
  }
}
