class LocalPdfBook {
  final String id;
  final String title;
  final String fileName;
  final int currentPage;
  final int totalPages;
  final List<int> bookmarks;

  const LocalPdfBook({
    required this.id,
    required this.title,
    required this.fileName,
    this.currentPage = 1,
    this.totalPages = 0,
    this.bookmarks = const [],
  });

  factory LocalPdfBook.fromJson(Map<String, dynamic> json) {
    return LocalPdfBook(
      id: json['id'] as String,
      title: json['title'] as String,
      fileName: json['fileName'] as String,
      currentPage: (json['currentPage'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      bookmarks: List<int>.unmodifiable(
        (json['bookmarks'] as List<dynamic>).map(
          (page) => (page as num).toInt(),
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'fileName': fileName,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'bookmarks': bookmarks,
    };
  }

  LocalPdfBook copyWith({
    String? id,
    String? title,
    String? fileName,
    int? currentPage,
    int? totalPages,
    List<int>? bookmarks,
  }) {
    return LocalPdfBook(
      id: id ?? this.id,
      title: title ?? this.title,
      fileName: fileName ?? this.fileName,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      bookmarks: List<int>.unmodifiable(bookmarks ?? this.bookmarks),
    );
  }

  double get progress {
    if (totalPages <= 0) return 0;

    return (currentPage / totalPages).clamp(0.0, 1.0).toDouble();
  }

  int get progressPercent => (progress * 100).round();

  bool get isFinished => totalPages > 0 && currentPage >= totalPages;
}
