import 'package:http/http.dart' as http;

import '../../../core/env.dart';
import 'epub_download_repository.dart';
import 'fake_free_books_repository.dart';
import 'free_books_repository.dart';
import 'http_epub_download_repository.dart';
import 'local_free_books_repository.dart';

abstract final class FreeBooksRepositoryFactory {
  static FreeBooksRepository createCatalogue() {
    if (Env.useFakes) {
      return FakeFreeBooksRepository();
    }

    return LocalFreeBooksRepository();
  }

  static EpubDownloadRepository? createDownloader() {
    if (Env.useFakes) return null;

    return HttpEpubDownloadRepository(http.Client());
  }
}
