import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/category_art.dart';
import '../core/theme.dart';
import '../models/library_models.dart';
import '../providers/catalog_provider.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';
import 'books_list_screen.dart';
import 'search_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();

    Widget content;
    if (cat.loading && cat.categories.isEmpty) {
      content = const LoadingView();
    } else if (cat.error != null && cat.categories.isEmpty) {
      content = ErrorView(message: cat.error!, onRetry: cat.loadCategories);
    } else {
      content = RefreshIndicator(
        onRefresh: cat.loadCategories,
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          itemCount: cat.categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 18,
            crossAxisSpacing: 16,
            childAspectRatio: 2.1,
          ),
          itemBuilder: (context, i) {
            final c = cat.categories[i];
            return CategoryTile(
              category: c,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BooksListScreen(category: c)),
              ),
            );
          },
        ),
      );
    }

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: SearchBarButton(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          ),
        ),
      ),
      Expanded(child: content),
    ]);
  }
}

class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});
  final BookCategory category;
  final VoidCallback onTap;

  Widget _picture() {
    final url = category.imageUrl;
    if (url != null && url.startsWith('http')) {
      return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _bundled());
    }
    return _bundled();
  }

  Widget _bundled() {
    final art = categoryArtFor(category.name);
    if (art == null) return const SizedBox.shrink();
    return Image.asset(
      art.asset,
      fit: BoxFit.cover,
      alignment: art.alignment,
      cacheWidth: 700,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = coverColor(category.id);
    final dark = Color.lerp(base, Colors.black, 0.45)!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(fit: StackFit.expand, children: [
            // Fallback gradient (visible if there is no picture).
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [base, dark],
                ),
              ),
            ),
            _picture(),
            // Dark veil so the white label stays readable on any picture.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x33000000), Color(0x99000000)],
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    shadows: [Shadow(color: Color(0xCC000000), blurRadius: 6)],
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
