import 'author.dart';

class BookDetails {
  final String id;
  final String title;
  final String? description;
  final List<Author> authors;
  final List<String> subjects;
  final List<int> covers;

  const BookDetails({
    required this.id,
    required this.title,
    this.description,
    required this.authors,
    required this.subjects,
    required this.covers,
  });

  factory BookDetails.fromJson(Map<String, dynamic> json) {
    final rawDescription = json['description'];

    final description = switch (rawDescription) {
      String value => value,
      Map<String, dynamic> value => value['value'] as String?,
      null => null,
      _ => throw const FormatException('Invalid description'),
    };

    return BookDetails(
      id: (json['key'] as String).split('/').last,
      title: json['title'] as String,
      description: description,
      authors: List<Author>.unmodifiable(
        (json['authors'] as List<dynamic>? ?? []).map(
          (item) => Author.fromJson(item as Map<String, dynamic>),
        ),
      ),
      subjects: List<String>.unmodifiable(
        (json['subjects'] as List<dynamic>? ?? []).cast<String>(),
      ),
      covers: List<int>.unmodifiable(
        (json['covers'] as List<dynamic>? ?? []).map(
          (item) => (item as num).toInt(),
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': '/works/$id',
      'title': title,
      'description': description,
      'authors': authors.map((item) => item.toJson()).toList(),
      'subjects': subjects,
      'covers': covers,
    };
  }

  BookDetails copyWith({
    String? id,
    String? title,
    String? description,
    List<Author>? authors,
    List<String>? subjects,
    List<int>? covers,
  }) {
    return BookDetails(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      authors: List<Author>.unmodifiable(authors ?? this.authors),
      subjects: List<String>.unmodifiable(subjects ?? this.subjects),
      covers: List<int>.unmodifiable(covers ?? this.covers),
    );
  }

  String get externalUrl => 'https://openlibrary.org/works/$id';
}
