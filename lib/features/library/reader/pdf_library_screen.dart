import '../../account/state/auth_notifier.dart';
import 'reader_account_scope.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/loading_view.dart';
import '../models/local_pdf_book.dart';
import 'pdf_library_notifier.dart';
import 'pdf_reader_screen.dart';
import 'pdf_storage.dart';

class PdfLibraryScreen extends StatelessWidget {
  const PdfLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthNotifier?>()?.user?.id;

    final scope = userId == null
        ? 'unassigned'
        : ReaderAccountScope.forUser(userId);

    return ChangeNotifierProvider(
      create: (_) {
        final notifier = PdfLibraryNotifier(PdfStorage(accountScope: scope));
        unawaited(notifier.load());
        return notifier;
      },
      child: const _PdfLibraryContent(),
    );
  }
}

class _PdfLibraryContent extends StatelessWidget {
  const _PdfLibraryContent();

  Future<void> _openBook(BuildContext context, LocalPdfBook book) async {
    final state = context.read<PdfLibraryNotifier>();

    try {
      final path = await state.getPath(book);

      if (!context.mounted) return;

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider.value(
            value: state,
            child: PdfReaderScreen(book: book, path: path),
          ),
        ),
      );
    } on Exception {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the book.')));
    }
  }

  Future<void> _deleteBook(BuildContext context, LocalPdfBook book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete book?'),
        content: Text('Remove "${book.title}" and its saved progress?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;

    await context.read<PdfLibraryNotifier>().deleteBook(book);
  }

  Widget _bookTile(BuildContext context, LocalPdfBook book, bool busy) {
    return ListTile(
      leading: const Icon(Icons.picture_as_pdf_outlined, size: 36),
      title: Text(book.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          LinearProgressIndicator(value: book.progress),
          const SizedBox(height: 6),
          Text(
            '${book.progressPercent}% read'
            ' · ${book.bookmarks.length} bookmarks',
          ),
        ],
      ),
      onTap: busy ? null : () => unawaited(_openBook(context, book)),
      trailing: IconButton(
        tooltip: 'Delete book',
        onPressed: busy ? null : () => unawaited(_deleteBook(context, book)),
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  Widget _content(BuildContext context, PdfLibraryNotifier state) {
    if (state.loading) return const LoadingView();

    if (state.books.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_stories_outlined, size: 70),
              SizedBox(height: 16),
              Text('Your PDF library is empty.'),
              SizedBox(height: 8),
              Text('Import a PDF to start reading.'),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.books.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) =>
          _bookTile(context, state.books[index], state.busy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PdfLibraryNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('PDF Library')),
      body: SafeArea(
        child: Column(
          children: [
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(state.error ?? ''),
              ),
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: state.loading || state.busy
            ? null
            : () => unawaited(state.importPdf()),
        icon: state.busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
        label: Text(state.busy ? 'Please wait...' : 'Import PDF'),
      ),
    );
  }
}
