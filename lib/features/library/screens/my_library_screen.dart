import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../models/library_item.dart';
import '../state/library_notifier.dart';
import '../widgets/library_item_card.dart';

class MyLibraryScreen extends StatelessWidget {
  const MyLibraryScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, LibraryItem item) async {
    final notifier = context.read<LibraryNotifier>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete book?'),
          content: Text('Remove "${item.title}" from your library?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final success = await notifier.deleteItem(item.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Book removed from your library.'
              : notifier.errorMessage ?? 'Unable to delete the book.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryNotifier>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Library'),
        actions: [
          if (library.isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          IconButton(
            tooltip: 'Refresh library',
            onPressed: library.isLoading || library.isSaving
                ? null
                : () async {
                    await context.read<LibraryNotifier>().refresh();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your reading collection',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const _LibraryCounter(),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _filterChip(context, 'All', 'all', library.filter),
                  _filterChip(
                    context,
                    'Want to Read',
                    'planned',
                    library.filter,
                  ),
                  _filterChip(context, 'Reading', 'reading', library.filter),
                  _filterChip(context, 'Finished', 'completed', library.filter),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildContent(context, library)),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(
    BuildContext context,
    String label,
    String value,
    String selected,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected == value,
        onSelected: (_) {
          context.read<LibraryNotifier>().setFilter(value);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, LibraryNotifier library) {
    if (library.status == LibraryStatus.initial || library.isLoading) {
      return const LoadingView();
    }

    if (library.status == LibraryStatus.error) {
      return ErrorView(
        error: library.error ?? const BadResponseException(),
        onRetry: () => unawaited(library.load()),
      );
    }

    final items = library.filteredItems;

    if (items.isEmpty) {
      final isEmpty = library.items.isEmpty;

      return EmptyView(
        message: isEmpty
            ? 'Your library is empty.'
            : 'No books match this filter.',
        actionLabel: isEmpty ? 'Refresh' : 'Show All Books',
        onAction: () {
          if (isEmpty) {
            unawaited(library.refresh());
          } else {
            library.setFilter('all');
          }
        },
      );
    }

    return RefreshIndicator(
      onRefresh: library.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];

          return LibraryItemCard(
            key: ValueKey(item.id),
            item: item,
            onDelete: library.isSaving
                ? null
                : () async {
                    await _confirmDelete(context, item);
                  },
          );
        },
      ),
    );
  }
}

class _LibraryCounter extends StatelessWidget {
  const _LibraryCounter();

  @override
  Widget build(BuildContext context) {
    final count = context.select<LibraryNotifier, int>(
      (notifier) => notifier.itemCount,
    );

    return Chip(label: Text('$count books'));
  }
}
