import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/library_models.dart';
import '../providers/catalog_provider.dart';
import '../services/api_client.dart';
import '../services/catalog_repository.dart';
import '../widgets/book_row.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';
import 'book_details_screen.dart';
import 'books_list_screen.dart';

/// Search books by title / author / category, and categories by name.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  Future<List<Book>>? _future;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _run(v.trim());
    });
  }

  void _run(String q) {
    setState(() {
      _query = q;
      _future = q.isEmpty ? null : context.read<CatalogRepository>().books(search: q);
    });
  }

  Future<void> _openBook(Book b) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailsScreen(book: b)));
    if (mounted && _query.isNotEmpty) _run(_query);
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CatalogProvider>().categories;
    final q = _query.toLowerCase();
    final matchingCats =
        q.isEmpty ? <BookCategory>[] : cats.where((c) => c.name.toLowerCase().contains(q)).toList();

    return GradientScaffold(
      compact: true,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: TextField(
            controller: _controller,
            autofocus: true,
            onChanged: _onChanged,
            onSubmitted: (v) => _run(v.trim()),
            textInputAction: TextInputAction.search,
            cursorColor: AppColors.darkGreen,
            style: const TextStyle(color: Colors.black87, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search by title, author or category',
              hintStyle: const TextStyle(fontSize: 13, color: Colors.black54),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.darkGreen),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18, color: Colors.black54),
                      onPressed: () {
                        _controller.clear();
                        _run('');
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: _future == null
              ? const EmptyView(
                  icon: Icons.manage_search_rounded,
                  message: 'Type to search for a book or category',
                )
              : FutureBuilder<List<Book>>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return ErrorView(
                        message: errorMessage(snap.error),
                        onRetry: () => _run(_query),
                      );
                    }
                    if (!snap.hasData) return const LoadingView();
                    final books = snap.data!;
                    if (books.isEmpty && matchingCats.isEmpty) {
                      return const EmptyView(icon: Icons.search_off_rounded, message: 'No results found');
                    }
                    return ListView(
                      padding: const EdgeInsets.only(top: 8, bottom: 24),
                      children: [
                        if (matchingCats.isNotEmpty) ...[
                          const _Title('Categories'),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Wrap(
                              spacing: 8,
                              children: [
                                for (final c in matchingCats)
                                  ActionChip(
                                    label: Text(c.name),
                                    backgroundColor: Colors.white,
                                    side: BorderSide.none,
                                    labelStyle: const TextStyle(color: AppColors.darkGreen),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => BooksListScreen(category: c)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (books.isNotEmpty) ...[
                          const _Title('Books'),
                          for (final b in books) BookRow(book: b, onTap: () => _openBook(b)),
                        ],
                      ],
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
        child: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
      );
}
