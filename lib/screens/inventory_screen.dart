import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/library_models.dart';
import '../providers/catalog_provider.dart';
import '../services/api_client.dart';
import '../services/catalog_repository.dart';
import '../widgets/book_row.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import '../widgets/state_views.dart';
import 'book_details_screen.dart';
import 'book_form_screen.dart';

/// Library owner: stock list with add / edit / delete.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late Future<List<Book>> _future = _load();

  Future<List<Book>> _load() => context.read<CatalogRepository>().books();

  void _reload() {
    setState(() => _future = _load());
    context.read<CatalogProvider>().loadCategories();
  }

  Future<void> _openForm([Book? book]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BookFormScreen(book: book)),
    );
    if (changed == true && mounted) _reload();
  }

  Future<void> _openDetails(Book b) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailsScreen(book: b)));
    if (mounted) _reload();
  }

  Future<void> _delete(Book b) async {
    if (!await confirmDelete(context) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final repo = context.read<CatalogRepository>();
    try {
      await repo.deleteBook(b.id);
      messenger.showSnackBar(const SnackBar(content: Text('Book deleted')));
      if (mounted) _reload();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      TabHeader(
        title: 'Inventory',
        trailing: TextButton.icon(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Book', style: TextStyle(fontWeight: FontWeight.w700)),
          style: TextButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.darkGreen,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
      Expanded(
        child: AsyncBody<List<Book>>(
          future: _future,
          onRetry: _reload,
          builder: (books) {
            if (books.isEmpty) {
              return const EmptyView(icon: Icons.inventory_2_outlined, message: 'No books in stock yet');
            }
            final copies = books.fold<int>(0, (sum, b) => sum + b.quantity);
            return RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: books.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                      child: Text(
                        '${books.length} titles  |  $copies copies in total',
                        style: const TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }
                  final b = books[i - 1];
                  return BookRow(
                    book: b,
                    onTap: () => _openDetails(b),
                    trailing: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onSelected: (v) {
                        if (v == 'edit') {
                          _openForm(b);
                        } else {
                          _delete(b);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                        PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    ]);
  }
}
