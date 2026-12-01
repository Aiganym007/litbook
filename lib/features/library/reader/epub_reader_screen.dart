import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/local_epub_book.dart';
import '../models/epub_page.dart';
import 'epub_paginator.dart';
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
  List<EpubPage> _pages = [];
  List<ReaderChapter>? _cachedChapters;

  Object? _paginationKey;

  int _totalCharacters = 0;
  int _totalWords = 0;

  @override
  void initState() {
    super.initState();

    _chapters = context.read<EpubLibraryNotifier>().readChapters(widget.book);
  }

  void _changeChapter(int index) {
    if (_pages.isEmpty) return;

    final pageIndex = _pages.indexWhere((page) => page.chapterIndex == index);

    if (pageIndex >= 0) {
      _goToPage(pageIndex);
    }
  }

  void _goToPage(int index) {
    if (index < 0 || index >= _pages.length) return;

    final page = _pages[index];

    unawaited(
      context.read<EpubLibraryNotifier>().changeReadingPosition(
        id: widget.book.id,
        chapter: page.chapterIndex,
        characterOffset: page.startOffset,
        readCharacters: page.globalEndOffset,
        totalCharacters: _totalCharacters,
      ),
    );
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

  TextStyle _readingStyle(LocalEpubBook book) {
    return TextStyle(
      inherit: false,
      fontFamily: 'serif',
      fontSize: book.fontSize,
      fontWeight: FontWeight.normal,
      fontStyle: FontStyle.normal,
      color: Theme.of(context).colorScheme.onSurface,
      decoration: TextDecoration.none,
      letterSpacing: 0,
      wordSpacing: 0,
      height: 1.7,
    );
  }

  Widget _pageText(EpubPage page, TextStyle style, int index) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;

        if (velocity < -100) {
          _goToPage(index + 1);
        } else if (velocity > 100) {
          _goToPage(index - 1);
        }
      },
      child: SizedBox.expand(
        child: SingleChildScrollView(
          key: ValueKey('${page.chapterIndex}-${page.startOffset}'),
          padding: const EdgeInsets.all(20),
          child: Text(page.text, style: style),
        ),
      ),
    );
  }

  void _ensurePagination(
    List<ReaderChapter> chapters,
    BoxConstraints constraints,
    LocalEpubBook book,
    TextStyle style,
  ) {
    final width = (constraints.maxWidth - 40).clamp(40.0, 10000.0).toDouble();

    final height = (constraints.maxHeight - 44)
        .clamp(100.0, 10000.0)
        .toDouble();

    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    final key = (width, height, style, scaler, direction);

    if (_paginationKey == key && identical(_cachedChapters, chapters)) {
      return;
    }

    if (!identical(_cachedChapters, chapters)) {
      _totalCharacters = chapters.fold<int>(
        0,
        (sum, chapter) => sum + chapter.text.length,
      );

      _totalWords = chapters.fold<int>(
        0,
        (sum, chapter) => sum + RegExp(r'\S+').allMatches(chapter.text).length,
      );
    }

    _pages = EpubPaginator.paginate(
      chapters: chapters,
      width: width,
      height: height,
      style: style,
      textScaler: scaler,
      textDirection: direction,
    );

    _paginationKey = key;
    _cachedChapters = chapters;
  }

  String _remainingTime(double progress) {
    final remainingWords = (_totalWords * (1 - progress)).round();

    final minutes = (remainingWords / 200).ceil();

    if (minutes < 60) {
      return '~$minutes min left';
    }

    final hours = minutes ~/ 60;
    final remainder = minutes % 60;

    return '~${hours}h ${remainder}m left';
  }

  Widget _navigation(int index, int total) {
    final page = _pages[index];

    final progress = _totalCharacters == 0
        ? 0.0
        : (page.globalEndOffset / _totalCharacters).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(value: progress),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous page',
                onPressed: index == 0 ? null : () => _goToPage(index - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  'Page ${index + 1} of $total',
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: 'Next page',
                onPressed: index == total - 1
                    ? null
                    : () => _goToPage(index + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              Text('${(progress * 100).toStringAsFixed(1)}% read'),
              Text(_remainingTime(progress)),
            ],
          ),
          Text('$_totalWords words'),
        ],
      ),
    );
  }

  Widget _reader(LocalEpubBook book, List<ReaderChapter> chapters) {
    final chapterIndex = book.currentChapter
        .clamp(0, chapters.length - 1)
        .toInt();

    final style = _readingStyle(book);

    return LayoutBuilder(
      builder: (context, outerConstraints) {
        return Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: outerConstraints.maxHeight * 0.28,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _toolbar(book, chapters, chapterIndex),
                    Text(
                      'Chapter ${chapterIndex + 1}'
                      ' of ${chapters.length}',
                    ),
                    Text(
                      chapters[chapterIndex].title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return _paginatedContent(book, chapters, constraints, style);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _paginatedContent(
    LocalEpubBook book,
    List<ReaderChapter> chapters,
    BoxConstraints constraints,
    TextStyle style,
  ) {
    final footerHeight = (constraints.maxHeight * 0.25)
        .clamp(0.0, 120.0)
        .toDouble();

    final readingHeight = constraints.maxHeight - footerHeight;

    _ensurePagination(
      chapters,
      BoxConstraints.tightFor(
        width: constraints.maxWidth,
        height: readingHeight,
      ),
      book,
      style,
    );

    if (_pages.isEmpty) {
      return const Center(child: Text('No readable pages.'));
    }

    final index = EpubPaginator.findPage(
      _pages,
      book.currentChapter,
      book.characterOffset,
    );

    return Column(
      children: [
        Expanded(child: _pageText(_pages[index], style, index)),
        SizedBox(
          height: footerHeight,
          child: SingleChildScrollView(
            child: _navigation(index, _pages.length),
          ),
        ),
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
}
