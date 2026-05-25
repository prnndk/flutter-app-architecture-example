import 'package:arch_implementation/data/repository/book_repository_impl.dart';
import 'package:arch_implementation/domain/model/book.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/fake_book_datasource.dart';

void main() {
  late BookRepositoryImpl repository;
  late FakeBookRemoteDataSource fakeRemote;
  late FakeBookLocalDataSource fakeLocal;

  setUp(() {
    fakeRemote = FakeBookRemoteDataSource();
    fakeLocal = FakeBookLocalDataSource();
    repository = BookRepositoryImpl(
      remoteDataSource: fakeRemote,
      localDataSource: fakeLocal,
    );
  });

  group('BookRepositoryImpl.getBooks', () {
    test('maps remote DTOs to domain Book models', () async {
      final books = await repository.getBooks();

      expect(books, isA<List<Book>>());
      expect(books.length, equals(kTestBookApiModels.length));
    });

    test('all books default to isRead = false when local has no stored status',
        () async {
      final books = await repository.getBooks();

      expect(books.every((b) => b.isRead == false), isTrue);
    });

    test('reflects a pre-seeded local read status', () async {
      fakeLocal.setReadStatus('test-1', true);

      final books = await repository.getBooks();
      final book1 = books.firstWhere((b) => b.id == 'test-1');

      expect(book1.isRead, isTrue);
    });

    test('propagates remote exception', () async {
      fakeRemote.shouldThrow = true;

      expect(repository.getBooks(), throwsA(isA<Exception>()));
    });
  });

  group('BookRepositoryImpl.getBook', () {
    test('returns a single Book for a valid id', () async {
      final book = await repository.getBook('test-1');

      expect(book.id, equals('test-1'));
      expect(book.title, equals('Test Book One'));
    });

    test('throws for an unknown id', () {
      expect(
        () => repository.getBook('nonexistent-id'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('BookRepositoryImpl.toggleRead', () {
    test('marks an unread book as read', () async {
      final updated = await repository.toggleRead('test-1');

      expect(updated.isRead, isTrue);
      expect(fakeLocal.store['test-1'], isTrue);
    });

    test('marks a read book as unread', () async {
      fakeLocal.setReadStatus('test-1', true);

      final updated = await repository.toggleRead('test-1');

      expect(updated.isRead, isFalse);
      expect(fakeLocal.store['test-1'], isFalse);
    });

    test('persists the new status so subsequent getBook reflects it', () async {
      await repository.toggleRead('test-1');
      final book = await repository.getBook('test-1');

      expect(book.isRead, isTrue);
    });
  });
}
