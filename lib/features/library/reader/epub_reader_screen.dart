import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/local_epub_book.dart';
import '../models/reader_chapter.dart';
import 'epub_library_notifier.dart';

class EpubReaderScreen extends StatefulWidget {
  final LocalEpubBook book;

  const EpubReaderScreen({super.key, required this.book});

  @override
  State<EpubReaderScreen> createState() => _EpubReaderScreenState();
}

class _EpubReaderScreenState extends State<EpubReaderScreen> {
  late Future<List<ReaderChapter>> _chapters;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();

    _chapters = context.read<EpubLibraryNotifier>().readChapters(widget.book);
  }

  void _changeChapter(int index) {
    unawaited(
      context.read<EpubLibraryNotifier>().changeChapter(widget.book.id, index),
    );

    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  Future<void> _showChapters(
    LocalEpubBook book,
    List<ReaderChapter> chapters,
    bool bookmarksOnly,
  ) async {
    final indexes = bookmarksOnly
        ? book.bookmarks
              .where((index) => index >= 0 && index < chapters.length)
              .toList()
        : List<int>.generate(chapters.length, (index) => index);

    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                bookmarksOnly ? 'Bookmarks' : 'Contents',
                style: const TextStyle(fontSize: 22),
              ),
            ),
            Expanded(
              child: indexes.isEmpty
                  ? const Center(child: Text('No bookmarks yet.'))
                  : ListView.builder(
                      itemCount: indexes.length,
                      itemBuilder: (context, position) {
                        final index = indexes[position];

                        return ListTile(
                          leading: Icon(
                            bookmarksOnly
                                ? Icons.bookmark
                                : Icons.menu_book_outlined,
                          ),
                          title: Text(chapters[index].title),
                          onTap: () => Navigator.pop(context, index),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );

    if (!mounted || selected == null) return;

    _changeChapter(selected);
  }

  Widget _fontControls(LocalEpubBook book) {
    final state = context.read<EpubLibraryNotifier>();

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(
          onPressed: book.fontSize <= 12
              ? null
              : () =>
                    unawaited(state.changeFontSize(book.id, book.fontSize - 2)),
          child: const Text('A−'),
        ),
        Text('${book.fontSize.toInt()} pt'),
        TextButton(
          onPressed: book.fontSize >= 32
              ? null
              : () =>
                    unawaited(state.changeFontSize(book.id, book.fontSize + 2)),
          child: const Text('A+'),
        ),
      ],
    );
  }

  Widget _toolbar(LocalEpubBook book, List<ReaderChapter> chapters, int index) {
    final state = context.read<EpubLibraryNotifier>();

    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Contents',
          icon: const Icon(Icons.list),
          onPressed: () => unawaited(_showChapters(book, chapters, false)),
        ),
        _fontControls(book),
        IconButton(
          tooltip: 'Bookmarks',
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: () => unawaited(_showChapters(book, chapters, true)),
        ),
        IconButton(
          tooltip: 'Toggle bookmark',
          icon: Icon(
            book.bookmarks.contains(index)
                ? Icons.bookmark
                : Icons.bookmark_border,
          ),
          onPressed: () => unawaited(state.toggleBookmark(book.id, index)),
        ),
      ],
    );
  }

  Widget _chapterText(ReaderChapter chapter, LocalEpubBook book) {
    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chapter.title,
            style: const TextStyle(
              fontSize: 26,
              fontFamily: 'serif',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SelectableText(
            chapter.text,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: book.fontSize,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navigation(int index, int total) {
    final progress = (index + 1) / total;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          LinearProgressIndicator(value: progress),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: index == 0 ? null : () => _changeChapter(index - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  'Chapter ${index + 1}/$total'
                  ' · ${(progress * 100).round()}%',
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                onPressed: index == total - 1
                    ? null
                    : () => _changeChapter(index + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reader(LocalEpubBook book, List<ReaderChapter> chapters) {
    final index = book.currentChapter.clamp(0, chapters.length - 1).toInt();

    return Column(
      children: [
        _toolbar(book, chapters, index),
        const Divider(),
        Expanded(child: _chapterText(chapters[index], book)),
        _navigation(index, chapters.length),
      ],
    );
  }

  void _retry() {
    setState(() {
      _chapters = context.read<EpubLibraryNotifier>().readChapters(widget.book);
    });
  }

  Widget _errorView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Could not open EPUB.'),
          const SizedBox(height: 12),
          FilledButton(onPressed: _retry, child: const Text('Retry')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EpubLibraryNotifier>();
    final book = state.findBook(widget.book.id) ?? widget.book;

    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: SafeArea(
        child: FutureBuilder<List<ReaderChapter>>(
          future: _chapters,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final chapters = snapshot.data;

            if (snapshot.hasError || chapters == null || chapters.isEmpty) {
              return _errorView();
            }

            return Column(
              children: [
                if (state.error != null) Text(state.error ?? ''),
                Expanded(child: _reader(book, chapters)),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }
}
