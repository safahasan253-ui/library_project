import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/library_models.dart';
import '../providers/favorites_provider.dart';

/// Bookmark icon = add / remove from favorites.
class FavoriteIcon extends StatelessWidget {
  const FavoriteIcon({super.key, required this.book, this.color = Colors.white, this.size = 22});
  final Book book;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fav = context.select<FavoritesProvider, bool>((p) => p.isFav(book.id));
    return IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      iconSize: size,
      icon: Icon(fav ? Icons.bookmark : Icons.bookmark_border, color: color),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final ok = await context.read<FavoritesProvider>().toggle(book);
        if (!ok) {
          messenger.showSnackBar(const SnackBar(content: Text('Something went wrong, try again')));
        }
      },
    );
  }
}
