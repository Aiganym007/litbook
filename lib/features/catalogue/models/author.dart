class Author {
  final String id;

  const Author({required this.id});

  factory Author.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>;

    return Author(id: (author['key'] as String).split('/').last);
  }

  Map<String, dynamic> toJson() {
    return {
      'author': {'key': '/authors/$id'},
    };
  }

  Author copyWith({String? id}) {
    return Author(id: id ?? this.id);
  }

  String get externalUrl => 'https://openlibrary.org/authors/$id';
}
