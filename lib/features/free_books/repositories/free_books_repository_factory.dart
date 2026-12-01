import 'fake_epub_download_repository.dart';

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

  static EpubDownloadRepository? createDownloader({
    required String accountScope,
  }) {
    if (Env.useFakes) return FakeEpubDownloadRepository();

    return HttpEpubDownloadRepository(
      http.Client(),
      accountScope: accountScope,
    );
  }
}
