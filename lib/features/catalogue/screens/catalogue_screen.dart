import '../../account/state/auth_notifier.dart';
import '../../library/reader/reader_account_scope.dart';

import '../../free_books/repositories/free_books_repository_factory.dart';
import '../../free_books/screens/free_books_screen.dart';
import '../../free_books/state/free_books_notifier.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';

import '../../library/models/catalogue_library_entry.dart';
import '../../library/state/library_notifier.dart';
import '../../library/reader/epub_library_screen.dart';
import '../../library/reader/pdf_library_screen.dart';

import '../../settings/state/settings_notifier.dart';
import '../models/book.dart';
import '../state/catalogue_notifier.dart';
import '../widgets/book_card.dart';
import 'book_details_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final TextEditingController _searchController = TextEditingController();

  late String _searchBy;
  Timer? _searchDebounce;

  static const _debounceDuration = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();

    _searchBy = context.read<SettingsNotifier?>()?.defaultSearchFilter ?? 'all';
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(_debounceDuration, () {
      if (!mounted) return;

      _searchDebounce = null;
      _search(unfocus: false);
    });
  }

  void _search({bool unfocus = true}) {
    _searchDebounce?.cancel();
    _searchDebounce = null;

    if (unfocus) {
      FocusScope.of(context).unfocus();
    }

    unawaited(
      context.read<CatalogueNotifier>().load(
        query: _searchController.text,
        searchBy: _searchBy,
      ),
    );
  }

  void _clear() {
    _searchController.clear();
    _search();
  }

  void _openFreeBooks() {
    final userId = context.read<AuthNotifier?>()?.user?.id;

    final scope = userId == null
        ? 'unassigned'
        : ReaderAccountScope.forUser(userId);

    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider(
            create: (_) {
              final state = FreeBooksNotifier(
                FreeBooksRepositoryFactory.createCatalogue(),
              );

              unawaited(state.load());

              return state;
            },
            child: FreeBooksScreen(
              downloader: FreeBooksRepositoryFactory.createDownloader(
                accountScope: scope,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openBook(Book book) {
    final notifier = context.read<CatalogueNotifier>();

    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              BookDetailsScreen(book: book, loadDetails: notifier.getDetails),
        ),
      ),
    );
  }

  Widget _searchField(bool loading) {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _onSearchChanged,
      onSubmitted: (_) => _search(),
      decoration: InputDecoration(
        hintText: 'Search books...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          onPressed: loading ? null : () => _search(),
          icon: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.arrow_forward),
        ),
      ),
    );
  }

  Widget _filters(bool loading) {
    return Wrap(
      spacing: 8,
      children: [
        for (final option in ['all', 'title', 'author'])
          ChoiceChip(
            label: Text(option[0].toUpperCase() + option.substring(1)),
            selected: _searchBy == option,
            onSelected: loading
                ? null
                : (_) {
                    setState(() => _searchBy = option);

                    _search();
                  },
          ),
      ],
    );
  }

  Widget _bookList(CatalogueNotifier state) {
    final library = context.watch<LibraryNotifier?>();

    final entries = CatalogueLibraryEntry.join(
      state.books,
      library?.status == LibraryStatus.loaded ? library?.items ?? [] : [],
    );

    return RefreshIndicator(
      onRefresh: state.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.62,
              ),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final book = entry.book;

                return BookCard(
                  book: book,
                  libraryEntry: entry,
                  gridMode: true,
                  onTap: () => _openBook(book),
                );
              },
            );
          }

          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final book = entry.book;

              return BookCard(
                book: book,
                libraryEntry: entry,
                onTap: () => _openBook(book),
              );
            },
          );
        },
      ),
    );
  }

  Widget _content(CatalogueNotifier state) {
    if (state.loading) {
      return const LoadingView();
    }

    final error = state.error;

    if (error != null) {
      return ErrorView(error: error, onRetry: () => unawaited(state.refresh()));
    }

    if (state.books.isEmpty) {
      return EmptyView(
        message: 'No books found. Try another search.',
        actionLabel: 'Clear search',
        onAction: _clear,
      );
    }

    return _bookList(state);
  }

  Widget _header(CatalogueNotifier state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discover',
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(fontFamily: 'serif'),
        ),
        const Text('Find your next favourite book.'),
        const SizedBox(height: 20),
        _searchField(state.loading),
        const SizedBox(height: 12),
        _filters(state.loading),
        const SizedBox(height: 12),
        if (state.isStale)
          const MaterialBanner(
            content: Text('Offline - showing the last saved results'),
            actions: [SizedBox.shrink()],
          ),
        const _BookCount(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogueNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('LitBook'),
        actions: [
          TextButton.icon(
            onPressed: _openFreeBooks,
            icon: const Icon(Icons.auto_stories_outlined),
            label: const Text('Free to Read'),
          ),

          IconButton(
            tooltip: 'EPUB Library',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () {
              unawaited(
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const EpubLibraryScreen(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'PDF Library',
            icon: const Icon(Icons.local_library_outlined),
            onPressed: () {
              unawaited(
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const PdfLibraryScreen(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              _header(state),
              const SizedBox(height: 12),
              Expanded(child: _content(state)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }
}

class _BookCount extends StatelessWidget {
  const _BookCount();

  @override
  Widget build(BuildContext context) {
    final count = context.select<CatalogueNotifier, int>(
      (state) => state.count,
    );

    return Align(alignment: Alignment.centerLeft, child: Text('$count books'));
  }
}
