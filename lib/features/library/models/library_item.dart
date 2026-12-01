class LibraryItem {
  final String id;
  final String bookKey;
  final String title;
  final String author;
  final String? coverUrl;
  final String status;
  final int totalPages;
  final int pagesRead;
  final int? rating;
  final String notes;
  final DateTime createdAt;

  static const List<String> statuses = ['planned', 'reading', 'completed'];

  const LibraryItem({
    required this.id,
    required this.bookKey,
    required this.title,
    required this.author,
    this.coverUrl,
    required this.status,
    required this.totalPages,
    required this.pagesRead,
    this.rating,
    required this.notes,
    required this.createdAt,
  });

  double get progress {
    if (totalPages <= 0) return 0.0;

    return (pagesRead / totalPages).clamp(0.0, 1.0).toDouble();
  }

  int get progressPercent => (progress * 100).round();

  String get statusLabel => switch (status) {
    'planned' => 'Want to Read',
    'reading' => 'Currently Reading',
    'completed' => 'Finished',
    _ => 'Unknown',
  };

  static T _read<T>(Map<String, dynamic> json, String field) {
    final value = json[field];

    if (value is T) return value;

    throw FormatException('Invalid library field: $field');
  }

  factory LibraryItem.fromJson(Map<String, dynamic> json) {
    final status = _read<String>(json, 'status');

    if (!statuses.contains(status)) {
      throw const FormatException('Invalid library field: status');
    }

    final totalPages = _read<num>(json, 'totalPages').toInt();

    final pagesRead = _read<num>(json, 'pagesRead').toInt();

    final rating = _read<num?>(json, 'rating')?.toInt();

    final createdAt = DateTime.tryParse(_read<String>(json, 'createdAt'));

    if (createdAt == null) {
      throw const FormatException('Invalid library field: createdAt');
    }

    if (totalPages < 0) {
      throw const FormatException('Invalid library field: totalPages');
    }

    if (pagesRead < 0 || pagesRead > totalPages) {
      throw const FormatException('Invalid library field: pagesRead');
    }

    if (rating != null && (rating < 1 || rating > 5)) {
      throw const FormatException('Invalid library field: rating');
    }

    return LibraryItem(
      id: _read<String>(json, 'id'),
      bookKey: _read<String>(json, 'bookKey'),
      title: _read<String>(json, 'title'),
      author: _read<String>(json, 'author'),
      coverUrl: _read<String?>(json, 'coverUrl'),
      status: status,
      totalPages: totalPages,
      pagesRead: pagesRead,
      rating: rating,
      notes: _read<String>(json, 'notes'),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookKey': bookKey,
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
      'status': status,
      'totalPages': totalPages,
      'pagesRead': pagesRead,
      'rating': rating,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  LibraryItem copyWith({
    String? id,
    String? bookKey,
    String? title,
    String? author,
    String? coverUrl,
    bool clearCoverUrl = false,
    String? status,
    int? totalPages,
    int? pagesRead,
    int? rating,
    bool clearRating = false,
    String? notes,
    DateTime? createdAt,
  }) {
    return LibraryItem(
      id: id ?? this.id,
      bookKey: bookKey ?? this.bookKey,
      title: title ?? this.title,
      author: author ?? this.author,
      coverUrl: clearCoverUrl ? null : coverUrl ?? this.coverUrl,
      status: status ?? this.status,
      totalPages: totalPages ?? this.totalPages,
      pagesRead: pagesRead ?? this.pagesRead,
      rating: clearRating ? null : rating ?? this.rating,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
