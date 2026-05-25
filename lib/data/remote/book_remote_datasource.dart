import 'book_api_model.dart';

/// Abstract interface for the remote book data source.
///
/// Wraps the network layer. The repository uses this interface so that tests
/// can substitute a fake without touching real HTTP.
abstract interface class BookRemoteDataSource {
  /// Fetches the full list of books from the remote API.
  Future<List<BookApiModel>> getBooks();

  /// Fetches a single book by [id] from the remote API.
  ///
  /// Throws an [Exception] if the book is not found.
  Future<BookApiModel> getBook(String id);
}

/// Mock implementation of [BookRemoteDataSource].
///
/// Returns hard-coded data after a simulated network delay — no real HTTP calls
/// are made. Swap this with a real HTTP implementation in production.
class MockBookRemoteDataSource implements BookRemoteDataSource {
  static const _delay = Duration(milliseconds: 800);

  static const List<Map<String, dynamic>> _mockData = [
    {
      'id': '1',
      'title': 'Clean Code',
      'author': 'Robert C. Martin',
      'cover_url': 'https://via.placeholder.com/150/0000FF/FFFFFF?text=CC',
      'description':
          'A handbook of agile software craftsmanship. Teaches how to write '
          'readable, maintainable code through principles, patterns and practices.',
    },
    {
      'id': '2',
      'title': 'The Pragmatic Programmer',
      'author': 'Andrew Hunt & David Thomas',
      'cover_url': 'https://via.placeholder.com/150/FF0000/FFFFFF?text=PP',
      'description':
          'From journeyman to master. A collection of lessons and insights '
          'from decades of practical software development experience.',
    },
    {
      'id': '3',
      'title': 'Design Patterns',
      'author': 'Gang of Four',
      'cover_url': 'https://via.placeholder.com/150/00FF00/FFFFFF?text=DP',
      'description':
          'Elements of reusable object-oriented software. The classic '
          'reference for 23 foundational software design patterns.',
    },
    {
      'id': '4',
      'title': 'Refactoring',
      'author': 'Martin Fowler',
      'cover_url': 'https://via.placeholder.com/150/FF00FF/FFFFFF?text=RF',
      'description':
          'Improving the design of existing code. A catalogue of refactoring '
          'techniques to restructure code without changing observable behavior.',
    },
    {
      'id': '5',
      'title': 'Working Effectively with Legacy Code',
      'author': 'Michael Feathers',
      'cover_url': 'https://via.placeholder.com/150/FFFF00/000000?text=LC',
      'description':
          'Techniques for working with large, untested legacy code bases. '
          'Covers seams, dependency breaking, and characterisation testing.',
    },
  ];

  @override
  Future<List<BookApiModel>> getBooks() async {
    await Future.delayed(_delay);
    return _mockData.map(BookApiModel.fromJson).toList();
  }

  @override
  Future<BookApiModel> getBook(String id) async {
    await Future.delayed(_delay);
    final json = _mockData.firstWhere(
      (b) => b['id'] == id,
      orElse: () => throw Exception('Book not found: $id'),
    );
    return BookApiModel.fromJson(json);
  }
}
