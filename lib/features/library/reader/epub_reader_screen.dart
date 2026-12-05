import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/local_epub_book.dart';
import '../models/reader_chapter.dart';
import '../models/epub_page.dart';
import 'epub_library_notifier.dart';
import 'responsive_epub_paginator.dart';

class EpubReaderScreen extends StatefulWidget {
  final LocalEpubBook book;

  const EpubReaderScreen({super.key, required this.book});

  @override
  State<EpubReaderScreen> createState() => _EpubReaderScreenState();
}

class _EpubReaderScreenState extends State<EpubReaderScreen> {
  late Future<List<ReaderChapter>> _chapters;

  Future<List<EpubPage>>? _pagination;
  Object? _paginationKey;

  int _generation = 0;
  int _totalWords = 0;

  List<ReaderChapter>? _countedChapters;

  @override
  void initState() {
    super.initState();

    _chapters = context.read<EpubLibraryNotifier>().readChapters(widget.book);
  }

  TextStyle _readingStyle(LocalEpubBook book) {
    return TextStyle(
      inherit: false,
      fontFamily: 'serif',
      fontSize: book.fontSize,
      fontWeight: FontWeight.normal,
      color: Theme.of(context).colorScheme.onSurface,
      decoration: TextDecoration.none,
      letterSpacing: 0,
      wordSpacing: 0,
      height: 1.7,
    );
  }

  Future<List<EpubPage>> _calculatePages({
    required List<ReaderChapter> chapters,
    required double width,
    required double height,
    required TextStyle style,
    required TextScaler scaler,
    required TextDirection direction,
    required int generation,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    if (!mounted || generation != _generation) {
      return [];
    }

    if (!identical(_countedChapters, chapters)) {
      _totalWords = chapters.fold<int>(
        0,
        (sum, chapter) => sum + RegExp(r'\S+').allMatches(chapter.text).length,
      );

      _countedChapters = chapters;
    }

    return ResponsiveEpubPaginator.paginate(
      chapters: chapters,
      width: width,
      height: height,
      style: style,
      textScaler: scaler,
      textDirection: direction,
      isCancelled: () => !mounted || generation != _generation,
    );
  }

  Future<List<EpubPage>> _getPagination(
    LocalEpubBook book,
    List<ReaderChapter> chapters,
    double width,
    double height,
  ) {
    final style = _readingStyle(book);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    final key = (chapters, width, height, style, scaler, direction);

    final existing = _pagination;

    if (_paginationKey == key && existing != null) {
      return existing;
    }

    _paginationKey = key;

    final future = _calculatePages(
      chapters: chapters,
      width: width,
      height: height,
      style: style,
      scaler: scaler,
      direction: direction,
      generation: ++_generation,
    );

    _pagination = future;

    return future;
  }

  void _goToPage(List<EpubPage> pages, int index) {
    if (pages.isEmpty || index < 0 || index >= pages.length) {
      return;
    }

    final page = pages[index];

    unawaited(
      context.read<EpubLibraryNotifier>().changeReadingPosition(
        id: widget.book.id,
        chapter: page.chapterIndex,
        characterOffset: page.startOffset,
        readCharacters: page.globalEndOffset,
        totalCharacters: pages.last.globalEndOffset,
      ),
    );
  }

  Future<void> _showChapters(
    LocalEpubBook book,
    List<ReaderChapter> chapters,
    List<EpubPage> pages,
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

    final pageIndex = ResponsiveEpubPaginator.findPage(pages, selected, 0);

    _goToPage(pages, pageIndex);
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

  Widget _toolbar(
    LocalEpubBook book,
    List<ReaderChapter> chapters,
    List<EpubPage> pages,
  ) {
    final state = context.read<EpubLibraryNotifier>();

    final chapter = book.currentChapter.clamp(0, chapters.length - 1).toInt();

    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Contents',
          icon: const Icon(Icons.list),
          onPressed: pages.isEmpty
              ? null
              : () => unawaited(_showChapters(book, chapters, pages, false)),
        ),
        _fontControls(book),
        IconButton(
          tooltip: 'Bookmarks',
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: pages.isEmpty
              ? null
              : () => unawaited(_showChapters(book, chapters, pages, true)),
        ),
        IconButton(
          tooltip: 'Toggle bookmark',
          icon: Icon(
            book.bookmarks.contains(chapter)
                ? Icons.bookmark
                : Icons.bookmark_border,
          ),
          onPressed: pages.isEmpty
              ? null
              : () => unawaited(state.toggleBookmark(book.id, chapter)),
        ),
      ],
    );
  }

  Widget _pageText(LocalEpubBook book, List<EpubPage> pages, int index) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;

        if (velocity < -100) {
          _goToPage(pages, index + 1);
        } else if (velocity > 100) {
          _goToPage(pages, index - 1);
        }
      },
      child: SingleChildScrollView(
        key: ValueKey((index, book.fontSize)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Text(pages[index].text, style: _readingStyle(book)),
      ),
    );
  }

  String _remainingTime(double progress) {
    final minutes = (_totalWords * (1 - progress) / 200).ceil();

    final hours = minutes ~/ 60;
    final remainder = minutes % 60;

    return hours > 0 ? '~${hours}h ${remainder}m left' : '~${remainder}m left';
  }

  Widget _navigation(List<EpubPage> pages, int index) {
    final total = pages.last.globalEndOffset;

    final progress = total <= 0
        ? 0.0
        : (pages[index].globalEndOffset / total).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          LinearProgressIndicator(value: progress),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: index == 0
                    ? null
                    : () => _goToPage(pages, index - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  'Page ${index + 1} of ${pages.length}',
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                onPressed: index >= pages.length - 1
                    ? null
                    : () => _goToPage(pages, index + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Text(
            '${(progress * 100).toStringAsFixed(1)}% read'
            ' · ${_remainingTime(progress)}',
            textAlign: TextAlign.center,
          ),
          Text('$_totalWords words'),
        ],
      ),
    );
  }

  Widget _loadingPages() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Preparing pages...'),
        ],
      ),
    );
  }

  Widget _readerBody(
    LocalEpubBook book,
    List<ReaderChapter> chapters,
    AsyncSnapshot<List<EpubPage>> snapshot,
    double headerHeight,
    double footerHeight,
  ) {
    final pages = snapshot.connectionState == ConnectionState.done
        ? snapshot.data ?? <EpubPage>[]
        : <EpubPage>[];

    final ready = pages.isNotEmpty;

    final index = ready
        ? ResponsiveEpubPaginator.findPage(
            pages,
            book.currentChapter,
            book.characterOffset,
          )
        : 0;

    return Column(
      children: [
        SizedBox(
          height: headerHeight,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _toolbar(book, chapters, pages),
                Text(
                  chapters[book.currentChapter
                          .clamp(0, chapters.length - 1)
                          .toInt()]
                      .title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: snapshot.hasError
              ? _errorView()
              : ready
              ? _pageText(book, pages, index)
              : snapshot.connectionState == ConnectionState.done
              ? const Center(child: Text('No readable text.'))
              : _loadingPages(),
        ),
        SizedBox(
          height: footerHeight,
          child: ready
              ? SingleChildScrollView(child: _navigation(pages, index))
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _reader(LocalEpubBook book, List<ReaderChapter> chapters) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = (constraints.maxHeight * 0.24)
            .clamp(0.0, 110.0)
            .toDouble();

        final footerHeight = (constraints.maxHeight * 0.28)
            .clamp(0.0, 125.0)
            .toDouble();

        final width = (constraints.maxWidth - 40)
            .clamp(1.0, 10000.0)
            .toDouble();

        final height =
            (constraints.maxHeight - headerHeight - footerHeight - 32)
                .clamp(1.0, 10000.0)
                .toDouble();

        final future = _getPagination(book, chapters, width, height);

        return FutureBuilder<List<EpubPage>>(
          future: future,
          builder: (context, snapshot) =>
              _readerBody(book, chapters, snapshot, headerHeight, footerHeight),
        );
      },
    );
  }

  void _retry() {
    setState(() {
      _generation++;
      _pagination = null;
      _paginationKey = null;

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
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: FutureBuilder<List<ReaderChapter>>(
          future: _chapters,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _loadingPages();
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
    _generation++;
    super.dispose();
  }
}
