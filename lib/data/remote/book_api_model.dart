/// Data Transfer Object (DTO) representing a book as returned by the remote API.
///
/// Mirrors the JSON wire format exactly. The [BookRepositoryImpl] is responsible
/// for mapping this to the domain [Book] model — the UI layer never sees this class.
class BookApiModel {
  /// Creates a [BookApiModel] from its raw fields.
  const BookApiModel({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.description,
  });

  /// Deserialises a [BookApiModel] from a JSON map.
  factory BookApiModel.fromJson(Map<String, dynamic> json) {
    return BookApiModel(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      coverUrl: json['cover_url'] as String,
      description: json['description'] as String,
    );
  }

  final String id;
  final String title;
  final String author;

  /// Remote URL for the cover image.
  final String coverUrl;

  final String description;

  /// Serialises this model to a JSON map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'cover_url': coverUrl,
        'description': description,
      };
}
