class FreeBook {
  final int id;
  final String title;
  final List<String> authors;
  final List<String> languages;
  final String? coverUrl;
  final String? epubUrl;
  final bool? copyright;
  final int downloadCount;

  const FreeBook({
    required this.id,
    required this.title,
    required this.authors,
    required this.languages,
    this.coverUrl,
    this.epubUrl,
    required this.copyright,
    required this.downloadCount,
  });

  String get authorLabel =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  String get bookKey => 'gutenberg:$id';

  bool get canDownload => copyright == false && epubUrl != null;

  static T _read<T>(Map<String, dynamic> json, String field) {
    final value = json[field];

    if (value is T) return value;

    throw FormatException('Invalid free book field: $field');
  }

  static String? _httpsUrl(dynamic value) {
    if (value is! String) return null;

    final uri = Uri.tryParse(value);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return null;
    }

    return value;
  }

  factory FreeBook.fromJson(Map<String, dynamic> json) {
    final rawAuthors = _read<List>(json, 'authors');
    final rawLanguages = _read<List>(json, 'languages');
    final formats = _read<Map<String, dynamic>>(json, 'formats');

    final authors = <String>[];

    for (final author in rawAuthors) {
      if (author is! Map<String, dynamic> || author['name'] is! String) {
        throw const FormatException('Invalid free book field: authors');
      }

      authors.add(author['name'] as String);
    }

    final languages = <String>[];

    for (final language in rawLanguages) {
      if (language is! String) {
        throw const FormatException('Invalid free book field: languages');
      }

      languages.add(language);
    }

    final id = _read<num>(json, 'id').toInt();
    final title = _read<String>(json, 'title');
    final downloadCount = _read<num>(json, 'download_count').toInt();

    if (id <= 0 || title.trim().isEmpty || downloadCount < 0) {
      throw const FormatException('Invalid free book metadata');
    }

    return FreeBook(
      id: id,
      title: title,
      authors: List.unmodifiable(authors),
      languages: List.unmodifiable(languages),
      coverUrl: _httpsUrl(formats['image/jpeg']),
      epubUrl: _httpsUrl(formats['application/epub+zip']),
      copyright: _read<bool?>(json, 'copyright'),
      downloadCount: downloadCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'authors': [
        for (final author in authors) {'name': author},
      ],
      'languages': languages,
      'copyright': copyright,
      'download_count': downloadCount,
      'formats': {
        if (coverUrl != null) 'image/jpeg': coverUrl,
        if (epubUrl != null) 'application/epub+zip': epubUrl,
      },
    };
  }

  FreeBook copyWith({
    String? title,
    List<String>? authors,
    List<String>? languages,
    String? coverUrl,
    String? epubUrl,
    bool? copyright,
    int? downloadCount,
    bool clearCoverUrl = false,
    bool clearEpubUrl = false,
    bool clearCopyright = false,
  }) {
    return FreeBook(
      id: id,
      title: title ?? this.title,
      authors: List.unmodifiable(authors ?? this.authors),
      languages: List.unmodifiable(languages ?? this.languages),
      coverUrl: clearCoverUrl ? null : coverUrl ?? this.coverUrl,
      epubUrl: clearEpubUrl ? null : epubUrl ?? this.epubUrl,
      copyright: clearCopyright ? null : copyright ?? this.copyright,
      downloadCount: downloadCount ?? this.downloadCount,
    );
  }
}
