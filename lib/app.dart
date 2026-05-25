import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'domain/repository/book_repository.dart';
import 'ui/book_detail/book_detail_screen.dart';
import 'ui/book_detail/book_detail_viewmodel.dart';
import 'ui/book_list/book_list_screen.dart';
import 'ui/book_list/book_list_viewmodel.dart';

/// Root widget of the BookShelf application.
///
/// Configures [MaterialApp] and the named-route table. ViewModels are created
/// per-route so they are disposed automatically when their route is popped.
class App extends StatelessWidget {
  /// Creates the [App] widget.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookShelf',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // The home route creates the BookListViewModel and injects it.
      home: ChangeNotifierProvider(
        create: (context) => BookListViewModel(
          bookRepository: context.read<BookRepository>(),
        ),
        child: const BookListScreen(),
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/detail') {
          final bookId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => ChangeNotifierProvider(
              create: (context) => BookDetailViewModel(
                bookRepository: context.read<BookRepository>(),
              ),
              child: BookDetailScreen(bookId: bookId),
            ),
          );
        }
        return null;
      },
    );
  }
}
