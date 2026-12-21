import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../models/library_models.dart';
import '../services/catalog_repository.dart';
import '../widgets/book_row.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';
import '../widgets/top_picks.dart';
import 'book_details_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenProfile});
  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Book>> _future = _load();

  Future<List<Book>> _load() => context.read<CatalogRepository>().books();

  void _reload() => setState(() => _future = _load());

  Future<void> _refresh() async {
    _reload();
    try {
      await _future;
    } catch (_) {}
  }

  Future<void> _open(Book b) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailsScreen(book: b)));
    if (mounted) _reload();
  }

  void _search() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<SessionProvider>().userName;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
        child: Row(children: [
          GestureDetector(
            onTap: widget.onOpenProfile,
            child: const Icon(Icons.menu_rounded, size: 20, color: AppColors.darkGreen),
          ),
          const SizedBox(width: 8),
          Text('Hi, $name',
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              )),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SearchBarButton(onTap: _search),
      ),
      const SizedBox(height: 6),
      Expanded(
        child: AsyncBody<List<Book>>(
          future: _future,
          onRetry: _reload,
          builder: (books) {
            if (books.isEmpty) {
              return const EmptyView(icon: Icons.menu_book_outlined, message: 'No books here yet');
            }
            final picks = books.take(5).toList();
            final recommended = books.length > 5 ? books.skip(5).toList() : books;
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 10, 20, 8),
                    child: Text('Top Picks For You',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        )),
                  ),
                  TopPicks(books: picks, onTap: _open),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Text('Recommended',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        )),
                  ),
                  for (final b in recommended) BookRow(book: b, onTap: () => _open(b)),
                ],
              ),
            );
          },
        ),
      ),
    ]);
  }
}
