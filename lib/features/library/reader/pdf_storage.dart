import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/local_pdf_book.dart';

class PdfStorage {
  final String accountScope;

  PdfStorage({this.accountScope = 'unassigned'});

  String get _storageKey => 'local_pdf_books_$accountScope';

  Future<Directory> _directory() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(
      '${documents.path}/reader_accounts/$accountScope/pdf_books',
    );

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  Future<LocalPdfBook?> importPdf() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (files.isEmpty) return null;

    final picked = files.first;
    final directory = await _directory();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final fileName = '$id.pdf';

    final destination = File('${directory.path}/$fileName');

    await picked.readAsByteStream().cast<List<int>>().pipe(
      destination.openWrite(),
    );

    return LocalPdfBook(
      id: id,
      title: picked.name.replaceFirst(
        RegExp(r'\.pdf$', caseSensitive: false),
        '',
      ),
      fileName: fileName,
    );
  }

  Future<String> getPath(LocalPdfBook book) async {
    final directory = await _directory();

    return '${directory.path}/${book.fileName}';
  }

  Future<List<LocalPdfBook>> loadBooks() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);

    if (stored == null) return [];

    final json = jsonDecode(stored) as List<dynamic>;

    return json
        .map((item) => LocalPdfBook.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveBooks(List<LocalPdfBook> books) async {
    final preferences = await SharedPreferences.getInstance();

    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(books.map((book) => book.toJson()).toList()),
    );

    if (!saved) {
      throw const FileSystemException('Could not save PDF reading data.');
    }
  }

  Future<void> deleteBook(LocalPdfBook book) async {
    final path = await getPath(book);
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
