import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:provider/provider.dart';

import '../models/local_pdf_book.dart';
import 'pdf_library_notifier.dart';

class PdfReaderScreen extends StatefulWidget {
  final LocalPdfBook book;
  final String path;

  const PdfReaderScreen({super.key, required this.book, required this.path});

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  late final PdfControllerPinch _controller;
  late final PdfLibraryNotifier _notifier;

  late int _currentPage;
  int _totalPages = 0;
  String? _error;

  @override
  void initState() {
    super.initState();

    _notifier = context.read<PdfLibraryNotifier>();
    _currentPage = widget.book.currentPage;

    _controller = PdfControllerPinch(
      document: PdfDocument.openFile(widget.path),
      initialPage: _currentPage,
    );
  }

  void _documentLoaded(PdfDocument document) {
    if (!mounted) return;

    setState(() {
      _totalPages = document.pagesCount;
      _currentPage = _currentPage.clamp(1, _totalPages).toInt();
    });

    _saveProgress();
  }

  void _pageChanged(int page) {
    if (!mounted) return;

    setState(() {
      _currentPage = page;
    });

    _saveProgress();
  }

  void _saveProgress() {
    if (_totalPages == 0) return;

    unawaited(
      _notifier.updateProgress(
        widget.book.id,
        currentPage: _currentPage,
        totalPages: _totalPages,
      ),
    );
  }

  void _goToPage(int page) {
    if (_totalPages == 0) return;

    final target = page.clamp(1, _totalPages).toInt();

    unawaited(
      _controller.animateToPage(
        pageNumber: target,
        duration: const Duration(milliseconds: 250),
      ),
    );
  }

  Future<void> _showBookmarks() async {
    final book = _notifier.findBook(widget.book.id);

    if (book == null) return;

    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Bookmarks',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
              ),
              if (book.bookmarks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No bookmarks yet.'),
                ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final page in book.bookmarks)
                      ListTile(
                        leading: const Icon(Icons.bookmark),
                        title: Text('Page $page'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context, page),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || selected == null) return;

    _goToPage(selected);
  }

  Widget _toolbar(LocalPdfBook book) {
    final bookmarked = book.bookmarks.contains(_currentPage);

    return Row(
      children: [
        IconButton(
          tooltip: 'Bookmarks',
          onPressed: _totalPages == 0 ? null : _showBookmarks,
          icon: const Icon(Icons.bookmarks_outlined),
        ),
        IconButton(
          tooltip: bookmarked ? 'Remove bookmark' : 'Add bookmark',
          onPressed: _totalPages == 0
              ? null
              : () => unawaited(
                  _notifier.toggleBookmark(widget.book.id, _currentPage),
                ),
          icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
        ),
      ],
    );
  }

  Widget _pageControls() {
    final progress = _totalPages == 0
        ? 0.0
        : (_currentPage / _totalPages).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _totalPages == 0 || _currentPage <= 1
                    ? null
                    : () => _goToPage(_currentPage - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  'Page $_currentPage / $_totalPages'
                  ' · ${(progress * 100).round()}%',
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                onPressed: _currentPage >= _totalPages
                    ? null
                    : () => _goToPage(_currentPage + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _document() {
    return PdfViewPinch(
      controller: _controller,
      onDocumentLoaded: _documentLoaded,
      onPageChanged: _pageChanged,
      onDocumentError: (error) {
        if (!mounted) return;

        setState(() {
          _error = 'Could not open this PDF document.';
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PdfLibraryNotifier>();
    final book = state.findBook(widget.book.id) ?? widget.book;
    final error = _error;

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [_toolbar(book)],
      ),
      body: SafeArea(
        child: error != null
            ? Center(child: Text(error))
            : Column(
                children: [
                  Expanded(child: _document()),
                  if (state.error != null) Text(state.error ?? ''),
                  _pageControls(),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
