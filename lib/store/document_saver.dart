// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'dart:io';

import '../capture/capture_models.dart';
import '../pdf/pdf_assembler.dart';
import 'document_store.dart';
import 'file_repository.dart';
import 'filename_sanitizer.dart';

class DocumentSaver {
  DocumentSaver({
    required DocumentStore store,
    required PdfAssembler assembler,
    required FileRepository fileRepository,
  })  : _store = store,
        _assembler = assembler,
        _fileRepository = fileRepository;

  final DocumentStore _store;
  final PdfAssembler _assembler;
  final FileRepository _fileRepository;

  Future<RecentDocument> savePages({
    required List<CapturedPage> pages,
    required String folderPath,
    DateTime? now,
  }) async {
    if (pages.isEmpty) {
      throw StateError('Cannot save a document with zero pages.');
    }
    final DateTime timestamp = now ?? DateTime.now();
    final String dateIso =
        '${timestamp.year.toString().padLeft(4, '0')}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
    final Directory folder = Directory(folderPath);
    await folder.create(recursive: true);
    final Set<String> existingNames = folder
        .listSync()
        .whereType<File>()
        .map((File file) => file.uri.pathSegments.last)
        .toSet();
    final String fileName = FilenameSanitizer.suggestPdfName(
      dateIso: dateIso,
      existingNames: existingNames,
    );
    final List<PdfPageInput> inputs = pages
        .map(
          (CapturedPage page) => PdfPageInput(
            imagePath: page.output.displayImagePath,
          ),
        )
        .toList();
    final List<int> pdfBytes = await _assembler.assembleSearchablePdf(inputs);
    final String targetPath = '${folder.path}/$fileName';
    await _fileRepository.writeAtomicBytes(targetPath, pdfBytes);
    final int documentId = await _store.saveDocument(
      title: fileName.replaceAll('.pdf', ''),
      filePath: targetPath,
      pageImagePaths: pages
          .map((CapturedPage page) => page.output.displayImagePath)
          .toList(),
    );
    return RecentDocument(
      id: documentId,
      title: fileName.replaceAll('.pdf', ''),
      filePath: targetPath,
      pageCount: pages.length,
      createdAt: timestamp,
      isFileMissing: false,
    );
  }
}
