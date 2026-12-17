import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../models/library_models.dart';
import '../providers/favorites_provider.dart';
import '../services/api_client.dart';
import '../services/catalog_repository.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import '../widgets/favorite_icon.dart';
import '../widgets/state_views.dart';
import 'book_form_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key, required this.book});
  final Book book;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late Future<Book> _future = _load();

  Future<Book> _load() => context.read<CatalogRepository>().book(widget.book.id);

  void _reload() => setState(() => _future = _load());

  Future<void> _edit(Book b) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BookFormScreen(book: b)),
    );
    if (changed == true && mounted) _reload();
  }

  Future<void> _delete(Book b) async {
    if (!await confirmDelete(context) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final repo = context.read<CatalogRepository>();
    final favs = context.read<FavoritesProvider>();
    try {
      await repo.deleteBook(b.id);
      favs.load();
      messenger.showSnackBar(const SnackBar(content: Text('Book deleted')));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = context.watch<SessionProvider>().isOwner;
    return GradientScaffold(
      actions: [
        FavoriteIcon(book: widget.book, color: AppColors.darkGreen, size: 24),
        const SizedBox(width: 8),
      ],
      body: AsyncBody<Book>(
        future: _future,
        initialData: widget.book,
        onRetry: _reload,
        builder: (b) => ListView(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
          children: [
            Center(child: BookCover(book: b, width: 170, height: 250, radius: 10, shadow: true)),
            const SizedBox(height: 20),
            Text(
              b.title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Author: ${b.author}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            IntrinsicHeight(
              child: Row(children: [
                Expanded(child: _Stat(label: 'Price', value: '\$${b.price.toStringAsFixed(2)}')),
                const VerticalDivider(color: Colors.white, width: 1, thickness: 1),
                Expanded(child: _Stat(label: 'Available', value: b.available ? '${b.quantity} copies' : 'Out of stock')),
                const VerticalDivider(color: Colors.white, width: 1, thickness: 1),
                Expanded(child: _Stat(label: 'Category', value: b.categoryName.isEmpty ? '-' : b.categoryName)),
              ]),
            ),
            const SizedBox(height: 20),
            Text(
              b.description.isEmpty ? 'No description.' : b.description,
              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.55),
            ),
            const SizedBox(height: 26),
            if (isOwner)
              Row(children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () => _delete(b),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white, width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: WhiteButton(label: 'Edit', icon: Icons.edit_outlined, onPressed: () => _edit(b)),
                ),
              ])
            else
              // TODO(Frontend 3): add this book to the cart / new-order screen.
              WhiteButton(
                label: 'Borrow Now',
                onPressed: b.available
                    ? () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Will be connected to the order screen (Frontend 3)')),
                        )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ]),
      );
}
