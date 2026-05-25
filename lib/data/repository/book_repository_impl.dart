import '../../domain/model/book.dart';
import '../../domain/repository/book_repository.dart';
import '../local/book_local_datasource.dart';
import '../remote/book_api_model.dart';
import '../remote/book_remote_datasource.dart';

/// Concrete implementation of [BookRepository].
///
/// Merges data from [BookRemoteDataSource] (the network API) with
/// [BookLocalDataSource] (persisted read status) and maps both to the
/// domain [Book] model. This class is the single source of truth for book data.
class BookRepositoryImpl implements BookRepository {
  /// Creates a [BookRepositoryImpl] with the required data sources injected.
  BookRepositoryImpl({
    required BookRemoteDataSource remoteDataSource,
    required BookLocalDataSource localDataSource,
  })  : _remote = remoteDataSource,
        _local = localDataSource;

  final BookRemoteDataSource _remote;
  final BookLocalDataSource _local;

  @override
  Future<List<Book>> getBooks() async {
    final apiModels = await _remote.getBooks();
    return apiModels.map(_toBook).toList();
  }

  @override
  Future<Book> getBook(String id) async {
    final api = await _remote.getBook(id);
    return _toBook(api);
  }

  @override
  Future<Book> toggleRead(String id) async {
    final current = await getBook(id);
    final newStatus = !current.isRead;
    _local.setReadStatus(id, newStatus);
    return current.copyWith(isRead: newStatus);
  }

  /// Maps a remote DTO to a domain [Book], merging local read status.
  Book _toBook(BookApiModel api) {
    final local = _local.getReadStatus(api.id);
    return Book(
      id: api.id,
      title: api.title,
      author: api.author,
      coverUrl: api.coverUrl,
      description: api.description,
      isRead: local?.isRead ?? false,
    );
  }
}
