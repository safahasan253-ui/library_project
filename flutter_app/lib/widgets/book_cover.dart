import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/library_models.dart';

/// Shows the cover image; while it loads (or if it fails) a generated
/// cover with the title is visible underneath.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.width = 70,
    this.height = 100,
    this.radius = 6,
    this.shadow = false,
  });
  final Book book;
  final double width;
  final double height;
  final double radius;
  final bool shadow;

  Widget _fallback() {
    final c = coverColor(book.id);
    return Container(
      padding: const EdgeInsets.all(6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c, Color.lerp(c, Colors.black, 0.35)!],
        ),
      ),
      child: Text(
        book.title,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          height: 1.15,
          fontSize: (width / 9).clamp(8.0, 18.0).toDouble(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = book.coverUrl;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow
            ? const [BoxShadow(color: AppColors.shadow, blurRadius: 12, offset: Offset(0, 6))]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(fit: StackFit.expand, children: [
          _fallback(),
          if (url != null && url.isNotEmpty)
            Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
        ]),
      ),
    );
  }
}
