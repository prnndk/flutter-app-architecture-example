import 'package:arch_implementation/data/repository/book_repository_impl.dart';
import 'package:arch_implementation/domain/model/book.dart';
import 'package:arch_implementation/ui/book_list/book_list_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/fake_book_datasource.dart';

void main() {
  late BookListViewModel viewModel;
  late FakeBookRemoteDataSource fakeRemote;
  late FakeBookLocalDataSource fakeLocal;

  setUp(() {
    fakeRemote = FakeBookRemoteDataSource();
    fakeLocal = FakeBookLocalDataSource();
    final repository = BookRepositoryImpl(
      remoteDataSource: fakeRemote,
      localDataSource: fakeLocal,
    );
    viewModel = BookListViewModel(bookRepository: repository);
  });

  tearDown(() => viewModel.dispose());

  group('BookListViewModel — initial state', () {
    test('status is initial before any load', () {
      expect(viewModel.status, equals(BookListStatus.initial));
    });

    test('books list is empty before any load', () {
      expect(viewModel.books, isEmpty);
    });

    test('error is null before any load', () {
      expect(viewModel.error, isNull);
    });
  });

  group('BookListViewModel.loadBooks — success path', () {
    test('emits loading then success status', () async {
      final emittedStatuses = <BookListStatus>[];
      viewModel.addListener(() => emittedStatuses.add(viewModel.status));

      await viewModel.loadBooks();

      expect(emittedStatuses, containsAllInOrder([
        BookListStatus.loading,
        BookListStatus.success,
      ]));
    });

    test('populates books after successful load', () async {
      await viewModel.loadBooks();

      expect(viewModel.books, isNotEmpty);
      expect(viewModel.books.length, equals(kTestBookApiModels.length));
    });

    test('error remains null after successful load', () async {
      await viewModel.loadBooks();

      expect(viewModel.error, isNull);
    });

    test('books list is unmodifiable', () async {
      await viewModel.loadBooks();

      const fakeBook = Book(
        id: 'x',
        title: 'X',
        author: 'X',
        coverUrl: '',
        description: '',
        isRead: false,
      );
      expect(
        () => (viewModel.books as dynamic).add(fakeBook),
        throwsA(isA<UnsupportedError>()),
      );
    });
  });

  group('BookListViewModel.loadBooks — failure path', () {
    setUp(() => fakeRemote.shouldThrow = true);

    test('emits loading then failure status', () async {
      final emittedStatuses = <BookListStatus>[];
      viewModel.addListener(() => emittedStatuses.add(viewModel.status));

      await viewModel.loadBooks();

      expect(emittedStatuses, containsAllInOrder([
        BookListStatus.loading,
        BookListStatus.failure,
      ]));
    });

    test('sets error message on failure', () async {
      await viewModel.loadBooks();

      expect(viewModel.error, isNotNull);
      expect(viewModel.error, contains('Fake network error'));
    });
  });

  group('BookListViewModel.toggleRead', () {
    setUp(() async => viewModel.loadBooks());

    test('flips isRead from false to true', () async {
      expect(viewModel.books.first.isRead, isFalse);

      await viewModel.toggleRead('test-1');

      expect(viewModel.books.first.isRead, isTrue);
    });

    test('flips isRead from true to false', () async {
      await viewModel.toggleRead('test-1'); // now true
      await viewModel.toggleRead('test-1'); // back to false

      expect(viewModel.books.first.isRead, isFalse);
    });

    test('notifies listeners after toggle', () async {
      var notified = false;
      viewModel.addListener(() => notified = true);

      await viewModel.toggleRead('test-1');

      expect(notified, isTrue);
    });
  });
}
