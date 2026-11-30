import 'package:flutter/material.dart';

import '../models/book.dart';
import 'book_cover.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final bool gridMode;

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.gridMode = false,
  });

  Widget _information(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(book.authorText, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (book.firstPublishYear != null)
          Text(
            '${book.firstPublishYear}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: gridMode
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: BookCover(book: book)),
                  const SizedBox(height: 8),
                  _information(context),
                ],
              )
            : Row(
                children: [
                  SizedBox(width: 78, child: BookCover(book: book)),
                  const SizedBox(width: 16),
                  Expanded(child: _information(context)),
                  const Icon(Icons.chevron_right),
                ],
              ),
      ),
    );
  }
}
