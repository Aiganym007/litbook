class EpubPage {
  final int chapterIndex;
  final int startOffset;
  final int endOffset;
  final int globalEndOffset;
  final String text;

  const EpubPage({
    required this.chapterIndex,
    required this.startOffset,
    required this.endOffset,
    required this.globalEndOffset,
    required this.text,
  });
}
