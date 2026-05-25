import 'package:flutter/foundation.dart';

import '../../domain/model/book.dart';
import '../../domain/repository/book_repository.dart';

/// Represents the loading lifecycle of the book list screen.
enum BookListStatus {
  /// No load has been attempted yet.
  initial,

  /// A load is in progress.
  loading,

  /// Data was loaded successfully.
  success,

  /// The load failed with an error.
  failure,
}

/// ViewModel for [BookListScreen].
///
/// Retrieves books from [BookRepository] and exposes read-only UI state.
/// Extends [ChangeNotifier] so that the view rebuilds automatically when
/// state changes. Contains no Flutter widgets or [BuildContext] references.
class BookListViewModel extends ChangeNotifier {
  /// Creates a [BookListViewModel], injecting the required [BookRepository].
  BookListViewModel({required BookRepository bookRepository})
      : _repository = bookRepository;

  final BookRepository _repository;

  BookListStatus _status = BookListStatus.initial;
  List<Book> _books = [];
  String? _error;

  /// The current loading status of the book list.
  BookListStatus get status => _status;

  /// The loaded books. Returns an unmodifiable view to prevent external mutation.
  List<Book> get books => List.unmodifiable(_books);

  /// The error message if [status] is [BookListStatus.failure], otherwise null.
  String? get error => _error;

  /// Loads all books from the repository.
  ///
  /// Sets [status] to [BookListStatus.loading] immediately, then resolves to
  /// [BookListStatus.success] or [BookListStatus.failure].
  Future<void> loadBooks() async {
    _status = BookListStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _books = await _repository.getBooks();
      _status = BookListStatus.success;
    } catch (e) {
      _error = e.toString();
      _status = BookListStatus.failure;
    }

    notifyListeners();
  }

  /// Toggles the read status of the book identified by [bookId].
  ///
  /// Updates the book in-place in [books] so the list re-renders only the
  /// changed item rather than fully reloading.
  Future<void> toggleRead(String bookId) async {
    try {
      final updated = await _repository.toggleRead(bookId);
      final index = _books.indexWhere((b) => b.id == bookId);
      if (index != -1) {
        _books = List.of(_books)..[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
