class Quote {
  const Quote({required this.text, required this.author, this.zh});

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
    text: json['text'] as String,
    author: json['author'] as String,
    zh: json['zh'] as String?,
  );

  final String text;
  final String author;

  /// The Chinese translation, if there is one.
  final String? zh;
}
