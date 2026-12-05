import 'package:flutter/material.dart';

import '../models/epub_page.dart';
import '../models/reader_chapter.dart';

abstract final class ResponsiveEpubPaginator {
  static Future<List<EpubPage>> paginate({
    required List<ReaderChapter> chapters,
    required double width,
    required double height,
    required TextStyle style,
    required TextScaler textScaler,
    required TextDirection textDirection,
    required bool Function() isCancelled,
  }) async {
    final pages = <EpubPage>[];
    final stopwatch = Stopwatch()..start();

    var globalOffset = 0;

    final painter = TextPainter(
      textDirection: textDirection,
      textScaler: textScaler,
    );

    try {
      for (var i = 0; i < chapters.length; i++) {
        final text = chapters[i].text;

        var start = 0;

        while (start < text.length) {
          if (isCancelled()) return [];

          final end = _findEnd(text, start, painter, width, height, style);

          pages.add(
            EpubPage(
              chapterIndex: i,
              startOffset: start,
              endOffset: end,
              globalEndOffset: globalOffset + end,
              text: text.substring(start, end),
            ),
          );

          start = end;

          if (stopwatch.elapsedMilliseconds >= 8) {
            await Future<void>.delayed(const Duration(milliseconds: 1));

            stopwatch.reset();
          }
        }

        globalOffset += text.length;
      }

      return List.unmodifiable(pages);
    } finally {
      painter.dispose();
    }
  }

  static int _findEnd(
    String text,
    int start,
    TextPainter painter,
    double width,
    double height,
    TextStyle style,
  ) {
    var low = start + 1;

    var high = (start + 2048).clamp(start + 1, text.length).toInt();

    var best = start + 1;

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

    if (best < text.length) {
      final space = text.lastIndexOf(' ', best - 1);

      if (space > start + (best - start) * 0.7) {
        best = space + 1;
      }

      if (best > start &&
          text.codeUnitAt(best - 1) >= 0xD800 &&
          text.codeUnitAt(best - 1) <= 0xDBFF) {
        best--;

        if (best == start) {
          best = (start + 2).clamp(start + 1, text.length).toInt();
        }
      }
    }

    return best;
  }

  static int findPage(List<EpubPage> pages, int chapter, int offset) {
    var fallback = 0;

    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];

      if (page.chapterIndex == chapter) {
        fallback = i;

        if (offset < page.endOffset) {
          return i;
        }
      }
    }

    return fallback;
  }
}
