import '../../account/state/auth_notifier.dart';
import '../../library/reader/reader_account_scope.dart';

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

  late final EpubLibraryNotifier _reader;

  Timer? _debounce;

  int? _downloadingId;
  double? _progress;

  @override
  void initState() {
    super.initState();

    final userId = context.read<AuthNotifier?>()?.user?.id;

    final scope = userId == null
        ? 'unassigned'
        : ReaderAccountScope.forUser(userId);

    _reader = EpubLibraryNotifier(EpubStorage(accountScope: scope));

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

        final books = state.books;

        return RefreshIndicator(
          onRefresh: state.refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: books.length + (state.hasMore ? 1 : 0),
            itemBuilder: (_, index) {
              if (index == books.length) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: OutlinedButton(
                    onPressed: state.loadMore,
                    child: Text(
                      'Load More (${books.length}/${state.bookCount})',
                    ),
                  ),
                );
              }

              return _bookCard(books[index]);
            },
          ),
        );
    }
  }

  Widget _filters(FreeBooksNotifier state) {
    const languages = {
      '': 'All languages',
      'en': 'English',
      'ru': 'Russian',
      'fr': 'French',
      'de': 'German',
      'es': 'Spanish',
      'it': 'Italian',
      'pt': 'Portuguese',
      'zh': 'Chinese',
    };

    const sorts = {
      'catalogue': 'Catalogue order',
      'title': 'Title A-Z',
      'author': 'Author A-Z',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButton<String>(
                value: state.language,
                items: languages.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  _debounce?.cancel();

                  unawaited(
                    state.load(language: value, query: _searchController.text),
                  );
                },
              ),
              DropdownButton<String>(
                value: state.sort,
                items: sorts.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) state.setSort(value);
                },
              ),
            ],
          ),
          if (state.status == FreeBooksStatus.loaded)
            Text('${state.bookCount} books found'),
          const SizedBox(height: 8),
        ],
      ),
    );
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
              _filters(state),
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
