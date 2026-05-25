import 'package:arch_implementation/data/local/book_local_datasource.dart';
import 'package:arch_implementation/data/local/book_local_model.dart';
import 'package:arch_implementation/data/remote/book_api_model.dart';
import 'package:arch_implementation/data/remote/book_remote_datasource.dart';

/// Fixture book DTOs used across multiple tests.
final kTestBookApiModels = [
  BookApiModel.fromJson(const {
    'id': 'test-1',
    'title': 'Test Book One',
    'author': 'Author A',
    'cover_url': 'https://example.com/1.jpg',
    'description': 'First test book description.',
  }),
  BookApiModel.fromJson(const {
    'id': 'test-2',
    'title': 'Test Book Two',
    'author': 'Author B',
    'cover_url': 'https://example.com/2.jpg',
    'description': 'Second test book description.',
  }),
];

/// Fake remote data source for use in tests.
///
/// Returns [kTestBookApiModels] synchronously (no delay) unless
/// [shouldThrow] is set to true, in which case every call throws an [Exception].
class FakeBookRemoteDataSource implements BookRemoteDataSource {
  /// When true, all calls throw an [Exception] to simulate network failure.
  bool shouldThrow = false;

  @override
  Future<List<BookApiModel>> getBooks() async {
    if (shouldThrow) throw Exception('Fake network error');
    return List.of(kTestBookApiModels);
  }

  @override
  Future<BookApiModel> getBook(String id) async {
    if (shouldThrow) throw Exception('Fake network error');
    return kTestBookApiModels.firstWhere(
      (b) => b.id == id,
      orElse: () => throw Exception('Book not found: $id'),
    );
  }
}

/// Fake local data source for use in tests.
///
/// Exposes [store] directly so tests can pre-seed or inspect persisted values.
class FakeBookLocalDataSource implements BookLocalDataSource {
  /// Internal storage — readable by tests.
  final Map<String, bool> store = {};

  @override
  BookLocalModel? getReadStatus(String bookId) {
    if (!store.containsKey(bookId)) return null;
    return BookLocalModel(id: bookId, isRead: store[bookId]!);
  }

  @override
  void setReadStatus(String bookId, bool isRead) {
    store[bookId] = isRead;
  }
}
