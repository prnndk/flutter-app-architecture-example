import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/model/book.dart';
import 'book_detail_viewmodel.dart';

/// Screen that shows the full details of a single book.
///
/// Receives [bookId] as a constructor argument (passed via route arguments)
/// and delegates all data loading to [BookDetailViewModel].
class BookDetailScreen extends StatefulWidget {
  /// Creates a [BookDetailScreen] for the given [bookId].
  const BookDetailScreen({super.key, required this.bookId});

  /// The ID of the book to display.
  final String bookId;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BookDetailViewModel>().loadBook(widget.bookId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Detail'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<BookDetailViewModel>(
        builder: (context, viewModel, _) {
          return switch (viewModel.status) {
            BookDetailStatus.initial || BookDetailStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            BookDetailStatus.failure => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    viewModel.error ?? 'Failed to load book.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            BookDetailStatus.success when viewModel.book != null =>
              _BookDetailView(
                book: viewModel.book!,
                onToggleRead: viewModel.toggleRead,
              ),
            _ => const Center(child: Text('Book not found.')),
          };
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Private sub-widgets
// ---------------------------------------------------------------------------

class _BookDetailView extends StatelessWidget {
  const _BookDetailView({
    required this.book,
    required this.onToggleRead,
  });

  final Book book;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover placeholder
          Center(
            child: Container(
              width: 140,
              height: 200,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  book.title[0].toUpperCase(),
                  style: textTheme.displayLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Title
          Text(book.title, style: textTheme.headlineSmall),

          const SizedBox(height: 4),

          // Author
          Text(
            book.author,
            style: textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
          ),

          const SizedBox(height: 16),

          // Read status chip
          Chip(
            avatar: Icon(
              book.isRead ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 18,
              color: book.isRead ? Colors.green : Colors.grey,
            ),
            label: Text(book.isRead ? 'Read' : 'Unread'),
          ),

          const SizedBox(height: 16),

          // Description
          Text('About this book', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(book.description, style: textTheme.bodyMedium),

          const SizedBox(height: 32),

          // Toggle read action
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onToggleRead,
              icon: Icon(
                book.isRead
                    ? Icons.radio_button_unchecked
                    : Icons.check_circle_outline,
              ),
              label: Text(
                book.isRead ? 'Mark as Unread' : 'Mark as Read',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
