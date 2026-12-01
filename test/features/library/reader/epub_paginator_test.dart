import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/features/library/models/reader_chapter.dart';
import 'package:litbook/features/library/reader/epub_paginator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final content = List.filled(
    200,
    'This is an example paragraph for testing.',
  ).join(' ');

  List<ReaderChapter> chapters() => [
    ReaderChapter(title: 'Chapter One', text: content),
    ReaderChapter(title: 'Chapter Two', text: content),
  ];

  test('pagination preserves the complete text', () {
    final pages = EpubPaginator.paginate(
      chapters: chapters(),
      width: 300,
      height: 400,
      style: const TextStyle(fontSize: 18),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );

    expect(pages.length, greaterThan(2));

    expect(pages.map((page) => page.text).join(), content + content);
  });

  test('larger font produces more pages', () {
    final small = EpubPaginator.paginate(
      chapters: chapters(),
      width: 300,
      height: 400,
      style: const TextStyle(fontSize: 14),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );

    final large = EpubPaginator.paginate(
      chapters: chapters(),
      width: 300,
      height: 400,
      style: const TextStyle(fontSize: 28),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );

    expect(large.length, greaterThan(small.length));
  });

  test('saved offset resolves to the correct page', () {
    final pages = EpubPaginator.paginate(
      chapters: chapters(),
      width: 300,
      height: 400,
      style: const TextStyle(fontSize: 18),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );

    final target = pages[2];

    final found = EpubPaginator.findPage(
      pages,
      target.chapterIndex,
      target.startOffset,
    );

    expect(found, 2);
  });

  test('empty chapters produce no pages', () {
    final pages = EpubPaginator.paginate(
      chapters: [],
      width: 300,
      height: 400,
      style: const TextStyle(fontSize: 18),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );

    expect(pages, isEmpty);
  });
}
