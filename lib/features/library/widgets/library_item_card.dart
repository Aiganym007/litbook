import 'package:flutter/material.dart';

import '../models/library_item.dart';

class LibraryItemCard extends StatelessWidget {
  final LibraryItem item;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const LibraryItemCard({
    super.key,
    required this.item,
    this.onDelete,
    this.onEdit,
  });

  Widget _cover(ThemeData theme) {
    final url = item.coverUrl;

    final placeholder = Container(
      width: 48,
      height: 70,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.menu_book_rounded,
        size: 28,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );

    if (url == null || url.trim().isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        width: 48,
        height: 70,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }

  Widget _menu() {
    return PopupMenuButton<String>(
      tooltip: 'Book actions',
      enabled: onEdit != null || onDelete != null,
      onSelected: (value) {
        if (value == 'edit') {
          onEdit?.call();
        }

        if (value == 'delete') {
          onDelete?.call();
        }
      },
      itemBuilder: (context) => [
        if (onEdit != null)
          const PopupMenuItem(value: 'edit', child: Text('Edit')),
        if (onDelete != null)
          const PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    );
  }

  Widget _header(ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _cover(theme),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(item.author, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        _menu(),
      ],
    );
  }

  Widget _progress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            Text('${item.pagesRead} / ${item.totalPages} pages'),
            Text(
              '${item.progressPercent}%',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: item.progress,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }

  Widget _rating() {
    final rating = item.rating;

    if (rating == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Semantics(
        label: 'Rating $rating out of 5',
        child: ExcludeSemantics(
          child: Wrap(
            children: List.generate(
              5,
              (index) => Icon(
                index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                size: 20,
                color: Colors.amber,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(theme),
            const SizedBox(height: 8),
            Text(
              item.statusLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            _progress(),
            _rating(),
            if (item.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.notes,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
