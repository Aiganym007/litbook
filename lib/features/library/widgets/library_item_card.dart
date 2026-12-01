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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 92,
              decoration: BoxDecoration(
                color: theme.colorScheme
                    .primaryContainer,
                borderRadius:
                BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 32,
                color: theme.colorScheme
                    .onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.author,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(item.statusLabel),
                    visualDensity:
                    VisualDensity.compact,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.pagesRead} / '
                              '${item.totalPages} pages',
                        ),
                      ),
                      Text(
                        '${item.progressPercent}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: item.progress,
                    borderRadius:
                    BorderRadius.circular(8),
                  ),
                  if (item.rating != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: List.generate(
                        5,
                            (index) => Icon(
                          index < (item.rating ?? 0)
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 20,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                  ],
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
            PopupMenuButton<String>(
              enabled:
              onEdit != null || onDelete != null,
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
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                if (onDelete != null)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}