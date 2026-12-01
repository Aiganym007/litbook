import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../library/reader/epub_library_notifier.dart';
import '../../library/reader/epub_reader_screen.dart';
import '../../library/reader/epub_storage.dart';
import '../../library/reader/epub_library_screen.dart';
import '../models/free_book.dart';
import '../repositories/epub_download_repository.dart';
import '../state/free_books_notifier.dart';

class FreeBooksScreen extends StatefulWidget {
  final EpubDownloadRepository? downloader;

  const FreeBooksScreen({super.key, this.downloader});

  @override
  State<FreeBooksScreen> createState() => _FreeBooksScreenState();
}

class _FreeBooksScreenState extends State<FreeBooksScreen> {
  final _searchController = TextEditingController();

  final _reader = EpubLibraryNotifier(EpubStorage());

  Timer? _debounce;

  int? _downloadingId;
  double? _progress;

  @override
  void initState() {
    super.initState();

    unawaited(_reader.load());
  }

  void _search(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      unawaited(context.read<FreeBooksNotifier>().load(query: value));
    });
  }

  void _submitSearch(String value) {
    _debounce?.cancel();

    FocusScope.of(context).unfocus();

    unawaited(context.read<FreeBooksNotifier>().load(query: value));
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _readBook(FreeBook book) async {
    if (_downloadingId != null || _reader.busy) return;

    final downloader = widget.downloader;

    if (downloader == null) {
      _showMessage('Online downloads are unavailable in Fake Mode.');

      return;
    }

    setState(() {
      _downloadingId = book.id;
      _progress = null;
    });

    try {
      await _reader.load();

      if (!mounted) return;

      var localBook = _reader.findBook('gutenberg_${book.id}');

      if (localBook == null) {
        final file = await downloader.download(
          book,
          onProgress: (progress) {
            if (!mounted) return;

            setState(() => _progress = progress);
          },
        );

        if (!mounted) return;

        localBook = await _reader.importDownloadedEpub(
          source: file,
          gutenbergId: book.id,
          title: book.title,
        );
      }

      if (!mounted) return;

      final readyBook = localBook;

      if (readyBook == null) {
        _showMessage(_reader.error ?? 'Unable to open this book.');

        return;
      }

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider.value(
            value: _reader,
            child: EpubReaderScreen(book: readyBook),
          ),
        ),
      );
    } on ApiException catch (error) {
      _showMessage(switch (error) {
        NoConnectionException() =>
          'Download interrupted. Check your connection.',
        NotFoundException() => 'This EPUB edition is unavailable.',
        ServerException(:final statusCode) =>
          'Download server error ($statusCode). Try again.',
        _ => error.message,
      });
    } on Exception {
      _showMessage('Unable to download or open this EPUB.');
    } finally {
      if (mounted) {
        setState(() {
          _downloadingId = null;
          _progress = null;
        });
      }
    }
  }

  Widget _cover(FreeBook book) {
    final url = book.coverUrl;

    const placeholder = SizedBox(
      width: 72,
      height: 108,
      child: Icon(Icons.menu_book_outlined, size: 42),
    );

    if (url == null) return placeholder;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 72,
        height: 108,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }

  Widget _bookCard(FreeBook book) {
    final downloading = _downloadingId == book.id;

    final downloaded = _reader.findBook('gutenberg_${book.id}') != null;

    final label = downloaded ? 'Read Now' : 'Download & Read';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cover(book),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(book.authorLabel),
                      const SizedBox(height: 8),
                      Text(
                        downloaded ? 'Available offline' : 'Gutenberg ebook',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (downloading) ...[
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 8),
              Text(
                _progress == null
                    ? 'Checking availability...'
                    : 'Downloading '
                          '${((_progress ?? 0) * 100).round()}%',
                textAlign: TextAlign.center,
              ),
            ] else
              FilledButton.icon(
                onPressed: _downloadingId != null
                    ? null
                    : () => unawaited(_readBook(book)),
                icon: Icon(
                  downloaded ? Icons.menu_book : Icons.download_outlined,
                ),
                label: Text(label),
              ),
          ],
        ),
      ),
    );
  }

  Widget _content(FreeBooksNotifier state) {
    switch (state.status) {
      case FreeBooksStatus.initial:
      case FreeBooksStatus.loading:
        return const LoadingView();

      case FreeBooksStatus.error:
        return ErrorView(
          error: state.error ?? const BadResponseException(),
          onRetry: () => unawaited(state.refresh()),
        );

      case FreeBooksStatus.loaded:
        if (state.books.isEmpty) {
          return const Center(child: Text('No matching free books.'));
        }

        return RefreshIndicator(
          onRefresh: state.refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: state.books.length,
            itemBuilder: (_, index) => _bookCard(state.books[index]),
          ),
        );
    }
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        onChanged: _search,
        onSubmitted: _submitSearch,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search free books or authors...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => _submitSearch(_searchController.text),
          ),
        ),
      ),
    );
  }

  Future<void> _openDownloads() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const EpubLibraryScreen()),
    );

    if (!mounted) return;

    await _reader.load();

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FreeBooksNotifier>();

    return PopScope(
      canPop: _downloadingId == null,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Free to Read'),
          actions: [
            IconButton(
              tooltip: 'Downloaded books',
              onPressed: _downloadingId != null
                  ? null
                  : () => unawaited(_openDownloads()),
              icon: const Icon(Icons.download_done),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _searchField(),
              Expanded(child: _content(state)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _reader.dispose();

    super.dispose();
  }
}
