import '../model/book.dart';

/// Abstract contract for accessing book data.
///
/// Lives in the domain layer. The data layer provides the implementation via
/// [BookRepositoryImpl]. The UI layer depends only on this interface, never
/// on the concrete implementation.
abstract interface class BookRepository {
  /// Returns all available books, merging remote metadata with locally
  /// persisted read-status.
  Future<List<Book>> getBooks();

  /// Returns a single book identified by [id].
  ///
  /// Throws an [Exception] if no book with [id] exists.
  Future<Book> getBook(String id);

  /// Flips the read status of the book identified by [id] and returns the
  /// updated [Book].
  ///
  /// If the book was unread it becomes read, and vice-versa.
  Future<Book> toggleRead(String id);
}
