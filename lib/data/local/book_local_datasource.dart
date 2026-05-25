import 'book_local_model.dart';

/// Abstract interface for the local book data source.
///
/// Persists book read-status locally. In a production app this would wrap
/// `shared_preferences` or a SQLite database; here it is backed by an
/// in-memory [Map].
abstract interface class BookLocalDataSource {
  /// Returns the persisted [BookLocalModel] for [bookId], or `null` if no
  /// status has been saved yet.
  BookLocalModel? getReadStatus(String bookId);

  /// Saves or updates the read status for the book identified by [bookId].
  void setReadStatus(String bookId, bool isRead);
}

/// In-memory implementation of [BookLocalDataSource].
///
/// Stores read status in a plain [Map]. Data is lost when the app restarts —
/// sufficient for a reference implementation; replace with `SharedPreferences`
/// or Hive in production.
class InMemoryBookLocalDataSource implements BookLocalDataSource {
  final Map<String, bool> _store = {};

  @override
  BookLocalModel? getReadStatus(String bookId) {
    if (!_store.containsKey(bookId)) return null;
    return BookLocalModel(id: bookId, isRead: _store[bookId]!);
  }

  @override
  void setReadStatus(String bookId, bool isRead) {
    _store[bookId] = isRead;
  }
}
