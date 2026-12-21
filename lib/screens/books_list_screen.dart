import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/library_models.dart';
import '../services/catalog_repository.dart';
import '../widgets/book_row.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';
import 'book_details_screen.dart';

class BooksListScreen extends StatefulWidget {
  const BooksListScreen({super.key, required this.category});
  final BookCategory category;

  @override
  State<BooksListScreen> createState() => _BooksListScreenState();
}

class _BooksListScreenState extends State<BooksListScreen> {
  late Future<List<Book>> _future = _load();

  Future<List<Book>> _load() =>
      context.read<CatalogRepository>().books(categoryId: widget.category.id);

  void _reload() => setState(() => _future = _load());

  Future<void> _open(Book b) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailsScreen(book: b)));
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      compact: true,
      title: widget.category.name,
      body: AsyncBody<List<Book>>(
        future: _future,
        onRetry: _reload,
        builder: (books) {
          if (books.isEmpty) {
            return const EmptyView(icon: Icons.menu_book_outlined, message: 'No books here yet');
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 24),
              itemCount: books.length,
              itemBuilder: (_, i) => BookRow(book: books[i], onTap: () => _open(books[i])),
            ),
          );
        },
      ),
    );
  }
}
