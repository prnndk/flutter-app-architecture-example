/// Local storage model representing a book's persisted read status.
///
/// Kept separate from the domain [Book] model so that local storage schema
/// changes do not ripple through to the UI layer.
class BookLocalModel {
  /// Creates a [BookLocalModel] for the book with [id].
  const BookLocalModel({
    required this.id,
    required this.isRead,
  });

  /// The book identifier this status belongs to.
  final String id;

  /// Whether the user has marked this book as read.
  final bool isRead;
}
