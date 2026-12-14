import 'package:flutter/material.dart';
import '../models/library_models.dart';
import 'book_cover.dart';
import 'favorite_icon.dart';

/// "Recommended" style row: cover, title, author, bookmark.
class BookRow extends StatelessWidget {
  const BookRow({super.key, required this.book, this.onTap, this.trailing});
  final Book book;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 12, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BookCover(book: book, width: 72, height: 104, radius: 6, shadow: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 2),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                'Author: ${book.author}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                book.available ? 'In stock: ${book.quantity}' : 'Out of stock',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const SizedBox(height: 2),
              FavoriteIcon(book: book, size: 20),
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      ),
    );
  }
}
