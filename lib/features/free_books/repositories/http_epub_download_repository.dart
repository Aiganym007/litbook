import 'package:xml/xml.dart';

import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../../core/api/api_exception.dart';
import '../models/free_book.dart';
import 'epub_download_repository.dart';

class HttpEpubDownloadRepository implements EpubDownloadRepository {
  final http.Client _client;

  final String accountScope;

  HttpEpubDownloadRepository(this._client, {this.accountScope = 'unassigned'});

  static const _timeout = Duration(seconds: 30);
  static const _maxBytes = 50 * 1024 * 1024;

  Future<Directory> _directory() async {
    final documents = await getApplicationDocumentsDirectory();

    final directory = Directory(
      '${documents.path}/reader_accounts/$accountScope/downloaded_epubs',
    );

    await directory.create(recursive: true);

    return directory;
  }

  Uri _downloadUri(FreeBook book) {
    return Uri.https(
      'gutenberg.pglaf.org',
      '/cache/epub/${book.id}/pg${book.id}.epub',
    );
  }

  Future<void> _verifyAvailability(FreeBook book) async {
    final uri = Uri.https(
      'gutenberg.pglaf.org',
      '/cache/epub/${book.id}/pg${book.id}.rdf',
    );

    final response = await _client.get(uri).timeout(_timeout);

    if (response.statusCode == 404) {
      throw const NotFoundException();
    }

    if (response.statusCode >= 500) {
      throw ServerException(response.statusCode);
    }

    if (response.statusCode != 200) {
      throw ClientException(response.statusCode);
    }

    final document = XmlDocument.parse(response.body);

    final rights = document
        .findAllElements('rights', namespace: 'http://purl.org/dc/terms/')
        .map((element) => element.innerText.trim().toLowerCase());

    if (!rights.contains('public domain in the usa.')) {
      throw const BadResponseException(
        'This edition is not confirmed as public domain.',
      );
    }
  }

  Future<void> _validateEpub(File file) async {
    try {
      final bytes = await file.readAsBytes();

      final archive = ZipDecoder().decodeBytes(bytes, verify: true);

      final mimetype = archive.findFile('mimetype');

      if (mimetype == null ||
          String.fromCharCodes(mimetype.content as List<int>).trim() !=
              'application/epub+zip' ||
          archive.findFile('META-INF/container.xml') == null) {
        throw const FormatException('Invalid EPUB');
      }
    } catch (_) {
      throw const BadResponseException(
        'The downloaded file is not a valid EPUB.',
      );
    }
  }

  @override
  Future<File> download(
    FreeBook book, {
    void Function(double? progress)? onProgress,
  }) async {
    if (book.copyright == true || book.id <= 0) {
      throw const BadResponseException(
        'This book is unavailable for download.',
      );
    }

    final directory = await _directory();

    final destination = File('${directory.path}/gutenberg_${book.id}.epub');

    if (await destination.exists()) {
      await _validateEpub(destination);
      onProgress?.call(1);
      return destination;
    }

    final temporary = File('${destination.path}.part');

    try {
      await _verifyAvailability(book);

      final request = http.Request('GET', _downloadUri(book));

      request.headers['Accept'] =
          'application/epub+zip, application/octet-stream';

      final response = await _client.send(request).timeout(_timeout);

      final status = response.statusCode;

      if (status == 404) {
        await response.stream.listen((_) {}).cancel();
        throw const NotFoundException();
      }

      if (status >= 500) {
        await response.stream.listen((_) {}).cancel();
        throw ServerException(status);
      }

      if (status != 200) {
        await response.stream.listen((_) {}).cancel();
        throw ClientException(status);
      }

      final total = response.contentLength;

      if (total != null && total > _maxBytes) {
        await response.stream.listen((_) {}).cancel();

        throw const BadResponseException('The EPUB file is too large.');
      }

      var received = 0;

      final sink = temporary.openWrite();

      try {
        await for (final chunk in response.stream.timeout(_timeout)) {
          received += chunk.length;

          if (received > _maxBytes) {
            throw const BadResponseException('The EPUB file is too large.');
          }

          sink.add(chunk);

          onProgress?.call(
            total == null || total == 0
                ? null
                : (received / total).clamp(0.0, 1.0).toDouble(),
          );
        }
      } finally {
        await sink.close();
      }

      if (total != null && received != total) {
        throw const BadResponseException('The EPUB download is incomplete.');
      }

      await _validateEpub(temporary);

      final saved = await temporary.rename(destination.path);

      onProgress?.call(1);

      return saved;
    } on TimeoutException {
      throw const NoConnectionException();
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      if (await temporary.exists()) {
        await temporary.delete();
      }
    }
  }
}
