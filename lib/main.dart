import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/local/book_local_datasource.dart';
import 'data/remote/book_remote_datasource.dart';
import 'data/repository/book_repository_impl.dart';
import 'domain/repository/book_repository.dart';

/// Application entry point.
///
/// All dependencies are wired here using **constructor injection only** —
/// no global singletons, no service locators. The dependency graph is:
///
/// ```
/// MockBookRemoteDataSource ─┐
///                            ├─► BookRepositoryImpl ─► Provider<BookRepository>
/// InMemoryBookLocalDataSource┘
/// ```
///
/// [MultiProvider] exposes the wired dependencies to the entire widget tree.
void main() {
  // Step 1 — create leaf-level data sources (no dependencies of their own).
  final remoteDataSource = MockBookRemoteDataSource();
  final localDataSource = InMemoryBookLocalDataSource();

  // Step 2 — create the repository, injecting both data sources.
  final BookRepository bookRepository = BookRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );

  // Step 3 — expose dependencies via MultiProvider and launch the app.
  runApp(
    MultiProvider(
      providers: [
        // Register against the abstract interface so the UI layer never
        // couples to the concrete implementation.
        Provider<BookRepository>(create: (_) => bookRepository),
      ],
      child: const App(),
    ),
  );
}
