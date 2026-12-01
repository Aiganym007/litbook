import 'package:flutter/material.dart';

import '../models/epub_page.dart';
import '../models/reader_chapter.dart';

abstract final class EpubPaginator {
  static List<EpubPage> paginate({
    required List<ReaderChapter> chapters,
    required double width,
    required double height,
    required TextStyle style,
    required TextScaler textScaler,
    required TextDirection textDirection,
  }) {
    final pages = <EpubPage>[];

    if (width <= 0 || height <= 0) return pages;

    var globalOffset = 0;

    for (var index = 0; index < chapters.length; index++) {
      final text = chapters[index].text;

      final chapterPages = _paginateChapter(
        text: text,
        chapterIndex: index,
        globalOffset: globalOffset,
        width: width,
        height: height,
        style: style,
        textScaler: textScaler,
        textDirection: textDirection,
      );

      pages.addAll(chapterPages);
      globalOffset += text.length;
    }

    return List.unmodifiable(pages);
  }

  static List<EpubPage> _paginateChapter({
    required String text,
    required int chapterIndex,
    required int globalOffset,
    required double width,
    required double height,
    required TextStyle style,
    required TextScaler textScaler,
    required TextDirection textDirection,
  }) {
    final pages = <EpubPage>[];

    final painter = TextPainter(
      textDirection: textDirection,
      textScaler: textScaler,
    );

    var start = 0;

    try {
      while (start < text.length) {
        var low = start + 1;

        var high = (start + 8000).clamp(0, text.length).toInt();

        var best = start;

        while (low <= high) {
          final middle = (low + high) ~/ 2;

          painter.text = TextSpan(
            text: text.substring(start, middle),
            style: style,
          );

          painter.layout(maxWidth: width);

          if (painter.height <= height) {
            best = middle;
            low = middle + 1;
          } else {
            high = middle - 1;
          }
        }

        if (best <= start) {
          best = start + 1;
        }

        if (best < text.length) {
          final boundary = text.lastIndexOf(' ', best - 1);

          if (boundary > start && boundary - start > (best - start) * 0.7) {
            best = boundary + 1;
          }

          final lastUnit = text.codeUnitAt(best - 1);

          if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF) {
            if (best - 1 > start) {
              best--;
            } else {
              best++;
            }
          }
        }

        pages.add(
          EpubPage(
            chapterIndex: chapterIndex,
            startOffset: start,
            endOffset: best,
            globalEndOffset: globalOffset + best,
            text: text.substring(start, best),
          ),
        );

        start = best;
      }
    } finally {
      painter.dispose();
    }

    return pages;
  }

  static int findPage(
    List<EpubPage> pages,
    int chapterIndex,
    int characterOffset,
  ) {
    if (pages.isEmpty) return 0;

    var fallback = 0;

    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];

      if (page.chapterIndex != chapterIndex) continue;

      fallback = i;

      if (characterOffset < page.endOffset) {
        return i;
      }
    }

    return fallback;
  }
}
