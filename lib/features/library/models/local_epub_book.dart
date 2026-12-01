class LocalEpubBook {
  final String id;
  final String title;
  final String fileName;
  final int currentChapter;
  final int totalChapters;
  final int characterOffset;
  final int readCharacters;
  final int totalCharacters;
  final double fontSize;
  final List<int> bookmarks;

  const LocalEpubBook({
    required this.id,
    required this.title,
    required this.fileName,
    this.currentChapter = 0,
    this.totalChapters = 0,
    this.characterOffset = 0,
    this.readCharacters = 0,
    this.totalCharacters = 0,
    this.fontSize = 18,
    this.bookmarks = const [],
  });

  factory LocalEpubBook.fromJson(Map<String, dynamic> json) {
    return LocalEpubBook(
      id: json['id'] as String,
      title: json['title'] as String,
      fileName: json['fileName'] as String,
      currentChapter: (json['currentChapter'] as num).toInt(),
      totalChapters: (json['totalChapters'] as num).toInt(),
      characterOffset: (json['characterOffset'] as num?)?.toInt() ?? 0,
      readCharacters: (json['readCharacters'] as num?)?.toInt() ?? 0,
      totalCharacters: (json['totalCharacters'] as num?)?.toInt() ?? 0,
      fontSize: (json['fontSize'] as num).toDouble(),
      bookmarks: List<int>.unmodifiable(
        (json['bookmarks'] as List<dynamic>).map(
          (value) => (value as num).toInt(),
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'fileName': fileName,
    'currentChapter': currentChapter,
    'totalChapters': totalChapters,
    'characterOffset': characterOffset,
    'readCharacters': readCharacters,
    'totalCharacters': totalCharacters,
    'fontSize': fontSize,
    'bookmarks': bookmarks,
  };

  LocalEpubBook copyWith({
    String? title,
    int? currentChapter,
    int? totalChapters,
    int? characterOffset,
    int? readCharacters,
    int? totalCharacters,
    double? fontSize,
    List<int>? bookmarks,
  }) {
    return LocalEpubBook(
      id: id,
      title: title ?? this.title,
      fileName: fileName,
      currentChapter: currentChapter ?? this.currentChapter,
      totalChapters: totalChapters ?? this.totalChapters,
      characterOffset: characterOffset ?? this.characterOffset,
      readCharacters: readCharacters ?? this.readCharacters,
      totalCharacters: totalCharacters ?? this.totalCharacters,
      fontSize: fontSize ?? this.fontSize,
      bookmarks: List<int>.unmodifiable(bookmarks ?? this.bookmarks),
    );
  }

  double get progress {
    if (totalCharacters > 0) {
      return (readCharacters / totalCharacters).clamp(0.0, 1.0).toDouble();
    }

    if (totalChapters <= 0) return 0;

    return ((currentChapter + 1) / totalChapters).clamp(0.0, 1.0).toDouble();
  }

  int get progressPercent => (progress * 100).round();
}
