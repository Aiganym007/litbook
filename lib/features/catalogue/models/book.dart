class Book {
  final String id;
  final String title;
  final List<String> authors;
  final int? coverId;
  final int? firstPublishYear;

  const Book({
    required this.id,
    required this.title,
    required this.authors,
    this.coverId,
    this.firstPublishYear,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: (json['key'] as String).split('/').last,
      title: json['title'] as String,
      authors: List<String>.unmodifiable(
        (json['author_name'] as List<dynamic>? ?? []).cast<String>(),
      ),
      coverId: (json['cover_i'] as num?)?.toInt(),
      firstPublishYear: (json['first_publish_year'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': '/works/$id',
      'title': title,
      'author_name': authors,
      'cover_i': coverId,
      'first_publish_year': firstPublishYear,
    };
  }

  Book copyWith({
    String? id,
    String? title,
    List<String>? authors,
    int? coverId,
    int? firstPublishYear,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      authors: List<String>.unmodifiable(authors ?? this.authors),
      coverId: coverId ?? this.coverId,
      firstPublishYear: firstPublishYear ?? this.firstPublishYear,
    );
  }

  String get authorText =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  String? get coverUrl => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

  String get externalUrl => 'https://openlibrary.org/works/$id';
}
