/// A pure domain model representing a book in the BookShelf app.
///
/// Contains no Flutter imports, no JSON serialisation, and no platform code.
/// This is the only representation of a "book" that ViewModels ever touch.
class Book {
  /// Creates a [Book] with all required fields.
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.description,
    required this.isRead,
  });

  /// Unique identifier for this book.
  final String id;

  /// Display title.
  final String title;

  /// Author name(s).
  final String author;

  /// URL pointing to the book cover image.
  final String coverUrl;

  /// Short description of the book.
  final String description;

  /// Whether the user has marked this book as read.
  final bool isRead;

  /// Returns a copy of this book with the provided fields replaced.
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? coverUrl,
    String? description,
    bool? isRead,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      coverUrl: coverUrl ?? this.coverUrl,
      description: description ?? this.description,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Book(id: $id, title: $title, isRead: $isRead)';
}
