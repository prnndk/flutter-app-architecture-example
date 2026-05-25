import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/model/book.dart';
import 'book_list_viewmodel.dart';

/// Screen that displays the user's book list.
///
/// Reads its state from [BookListViewModel] via [Consumer]. All business
/// logic is delegated to the ViewModel — this widget contains only layout
/// and conditional rendering.
class BookListScreen extends StatefulWidget {
  /// Creates a [BookListScreen].
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger the initial data load after the first frame so that
    // context.read() is safe and the ViewModel is already in the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BookListViewModel>().loadBooks();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BookShelf'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<BookListViewModel>(
        builder: (context, viewModel, _) {
          return switch (viewModel.status) {
            BookListStatus.initial || BookListStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            BookListStatus.failure => _ErrorView(
                message: viewModel.error ?? 'An unexpected error occurred.',
                onRetry: viewModel.loadBooks,
              ),
            BookListStatus.success => _BookListView(
                books: viewModel.books,
                onToggleRead: viewModel.toggleRead,
              ),
          };
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Private sub-widgets
// ---------------------------------------------------------------------------

class _BookListView extends StatelessWidget {
  const _BookListView({
    required this.books,
    required this.onToggleRead,
  });

  final List<Book> books;
  final void Function(String bookId) onToggleRead;

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return const Center(child: Text('No books available.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: books.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final book = books[index];
        return _BookListItem(
          book: book,
          onTap: () => Navigator.of(context).pushNamed(
            '/detail',
            arguments: book.id,
          ),
          onToggleRead: () => onToggleRead(book.id),
        );
      },
    );
  }
}

class _BookListItem extends StatelessWidget {
  const _BookListItem({
    required this.book,
    required this.onTap,
    required this.onToggleRead,
  });

  final Book book;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Text(
          book.title[0].toUpperCase(),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        book.title,
        style: TextStyle(
          decoration: book.isRead ? TextDecoration.lineThrough : null,
          color: book.isRead ? Colors.grey : null,
        ),
      ),
      subtitle: Text(book.author),
      trailing: IconButton(
        icon: Icon(
          book.isRead ? Icons.check_circle : Icons.radio_button_unchecked,
          color: book.isRead
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
        ),
        tooltip: book.isRead ? 'Mark as unread' : 'Mark as read',
        onPressed: onToggleRead,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
