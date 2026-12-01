import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';

import '../../library/screens/library_form_screen.dart';
import '../../library/state/library_notifier.dart';

import '../models/book.dart';
import '../models/book_details.dart';
import '../widgets/book_cover.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;
  final Future<BookDetails> Function(String id) loadDetails;

  const BookDetailsScreen({
    super.key,
    required this.book,
    required this.loadDetails,
  });

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late Future<BookDetails> _details;

  @override
  void initState() {
    super.initState();

    _details = widget.loadDetails(widget.book.id);
  }

  void _retry() {
    setState(() {
      _details = widget.loadDetails(widget.book.id);
    });
  }

  Future<void> _addToLibrary() async {
    final library = context.read<LibraryNotifier?>();

    if (library == null) return;

    if (library.status == LibraryStatus.initial ||
        library.status == LibraryStatus.error) {
      await library.load();
    }

    if (!mounted) return;

    if (library.status != LibraryStatus.loaded || library.isSaving) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            library.errorMessage ?? 'Your library is not ready. Try again.',
          ),
        ),
      );

      return;
    }

    final alreadyAdded = library.containsBook(widget.book.id);

    if (alreadyAdded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This book is already in your library.')),
      );

      return;
    }

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => LibraryFormScreen(catalogueBook: widget.book),
      ),
    );

    if (!mounted || saved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Book added to your library.')),
    );
  }

  Future<void> _openExternalLink() async {
    final uri = Uri.parse(widget.book.externalUrl);

    if (uri.scheme != 'https') return;

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!mounted) return;

    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the website.')),
      );
    }
  }

  Widget _bookHeader() {
    final book = widget.book;

    return Column(
      children: [
        SizedBox(width: 160, child: BookCover(book: book)),
        const SizedBox(height: 24),
        Text(
          book.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          book.authorText,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (book.firstPublishYear != null) ...[
          const SizedBox(height: 8),
          Text('First published in ${book.firstPublishYear}'),
        ],
      ],
    );
  }

  Widget _libraryAction() {
    final library = context.watch<LibraryNotifier?>();

    if (library == null) {
      return const SizedBox.shrink();
    }

    final alreadyAdded = library.containsBook(widget.book.id);

    final busy = library.isLoading || library.isSaving;

    return FilledButton.icon(
      onPressed: alreadyAdded || busy ? null : _addToLibrary,
      icon: Icon(
        alreadyAdded ? Icons.check_circle_outline : Icons.bookmark_add_outlined,
      ),
      label: Text(
        alreadyAdded
            ? 'Already in My Library'
            : busy
            ? 'Please wait...'
            : 'Add to My Library',
      ),
    );
  }

  Widget _description(BookDetails details) {
    final description = details.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('About this book', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(
          description != null && description.trim().isNotEmpty
              ? description
              : 'No description available for this book.',
          style: const TextStyle(fontSize: 16, height: 1.6),
        ),
      ],
    );
  }

  Widget _subjects(BookDetails details) {
    if (details.subjects.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Subjects', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final subject in details.subjects.take(8))
              Chip(label: Text(subject)),
          ],
        ),
      ],
    );
  }

  Widget _content(BookDetails details) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _bookHeader(),
        const SizedBox(height: 24),
        _libraryAction(),
        const SizedBox(height: 28),
        const Divider(),
        const SizedBox(height: 20),
        _description(details),
        const SizedBox(height: 24),
        _subjects(details),
        const SizedBox(height: 24),
        if (!widget.book.id.startsWith('sample-'))
          OutlinedButton.icon(
            onPressed: _openExternalLink,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open in Open Library'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: SafeArea(
        child: FutureBuilder<BookDetails>(
          future: _details,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LoadingView();
            }

            if (snapshot.hasError) {
              final error = snapshot.error;

              return ErrorView(
                error: error is ApiException
                    ? error
                    : const BadResponseException(),
                onRetry: _retry,
                onBack: () => Navigator.of(context).pop(),
              );
            }

            final details = snapshot.data;

            if (details == null) {
              return ErrorView(
                error: const BadResponseException(),
                onRetry: _retry,
              );
            }

            return _content(details);
          },
        ),
      ),
    );
  }
}
