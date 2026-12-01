import '../../account/state/auth_notifier.dart';
import 'reader_account_scope.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/local_epub_book.dart';
import 'epub_library_notifier.dart';
import 'epub_reader_screen.dart';
import 'epub_storage.dart';

class EpubLibraryScreen extends StatelessWidget {
  const EpubLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthNotifier?>()?.user?.id;

    final scope = userId == null
        ? 'unassigned'
        : ReaderAccountScope.forUser(userId);

    return ChangeNotifierProvider(
      create: (_) {
        final state = EpubLibraryNotifier(EpubStorage(accountScope: scope));
        unawaited(state.load());
        return state;
      },
      child: const _EpubLibraryContent(),
    );
  }
}

class _EpubLibraryContent extends StatelessWidget {
  const _EpubLibraryContent();

  void _openBook(BuildContext context, LocalEpubBook book) {
    final state = context.read<EpubLibraryNotifier>();

    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider.value(
            value: state,
            child: EpubReaderScreen(book: book),
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, LocalEpubBook book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete book?'),
        content: Text('Remove "${book.title}"?'),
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

    await context.read<EpubLibraryNotifier>().deleteBook(book);
  }

  Widget _bookTile(BuildContext context, LocalEpubBook book, bool busy) {
    return ListTile(
      leading: const Icon(Icons.menu_book, size: 36),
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
      onTap: busy ? null : () => _openBook(context, book),
      trailing: IconButton(
        onPressed: busy ? null : () => unawaited(_delete(context, book)),
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  Widget _content(BuildContext context, EpubLibraryNotifier state) {
    if (state.busy && state.books.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.books.isEmpty) {
      return const Center(child: Text('Your EPUB library is empty.'));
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
    final state = context.watch<EpubLibraryNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('EPUB Library')),
      body: SafeArea(
        child: Column(
          children: [
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(state.error ?? ''),
              ),
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'import_epub',
        onPressed: state.busy ? null : () => unawaited(state.importEpub()),
        icon: const Icon(Icons.add),
        label: Text(state.busy ? 'Please wait...' : 'Import EPUB'),
      ),
    );
  }
}
