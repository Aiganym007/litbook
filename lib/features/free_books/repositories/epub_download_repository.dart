import 'dart:io';

import '../models/free_book.dart';

abstract interface class EpubDownloadRepository {
  Future<File> download(
    FreeBook book, {
    void Function(double? progress)? onProgress,
  });
}
