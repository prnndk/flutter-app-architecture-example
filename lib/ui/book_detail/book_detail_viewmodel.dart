import 'package:flutter/foundation.dart';

import '../../domain/model/book.dart';
import '../../domain/repository/book_repository.dart';

/// Represents the loading lifecycle of the book detail screen.
enum BookDetailStatus {
  /// No load has been attempted yet.
  initial,

  /// A load is in progress.
  loading,

  /// Data was loaded successfully.
  success,

  /// The load failed with an error.
  failure,
}

/// ViewModel for [BookDetailScreen].
///
/// Loads a single [Book] by ID and exposes commands for user interactions.
/// Contains no Flutter widgets or [BuildContext] references.
class BookDetailViewModel extends ChangeNotifier {
  /// Creates a [BookDetailViewModel], injecting the required [BookRepository].
  BookDetailViewModel({required BookRepository bookRepository})
      : _repository = bookRepository;

  final BookRepository _repository;

  BookDetailStatus _status = BookDetailStatus.initial;
  Book? _book;
  String? _error;

  /// The current loading status.
  BookDetailStatus get status => _status;

  /// The loaded book, or null while loading or on error.
  Book? get book => _book;

  /// The error message if [status] is [BookDetailStatus.failure], otherwise null.
  String? get error => _error;

  /// Loads the book identified by [bookId] from the repository.
  Future<void> loadBook(String bookId) async {
    _status = BookDetailStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _book = await _repository.getBook(bookId);
      _status = BookDetailStatus.success;
    } catch (e) {
      _error = e.toString();
      _status = BookDetailStatus.failure;
    }

    notifyListeners();
  }

  /// Toggles the read status of the currently loaded book.
  ///
  /// Does nothing if no book is loaded.
  Future<void> toggleRead() async {
    final current = _book;
    if (current == null) return;

    try {
      _book = await _repository.toggleRead(current.id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
