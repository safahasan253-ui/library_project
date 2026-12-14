import 'package:flutter/material.dart';
import '../models/library_models.dart';
import 'book_cover.dart';

/// Horizontal carousel: the centered book is large, neighbours are smaller.
class TopPicks extends StatefulWidget {
  const TopPicks({super.key, required this.books, required this.onTap});
  final List<Book> books;
  final void Function(Book) onTap;

  @override
  State<TopPicks> createState() => _TopPicksState();
}

class _TopPicksState extends State<TopPicks> {
  late final PageController _controller = PageController(
    viewportFraction: 0.42,
    initialPage: widget.books.length > 1 ? 1 : 0,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _page() {
    if (_controller.hasClients && _controller.position.haveDimensions) {
      return _controller.page ?? _controller.initialPage.toDouble();
    }
    return _controller.initialPage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: PageView.builder(
        controller: _controller,
        itemCount: widget.books.length,
        itemBuilder: (context, i) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final scale = (1 - (_page() - i).abs() * 0.28).clamp(0.7, 1.0).toDouble();
              return Center(
                child: Transform.scale(
                  scale: scale,
                  child: GestureDetector(
                    onTap: () => widget.onTap(widget.books[i]),
                    child: BookCover(
                      book: widget.books[i],
                      width: 140,
                      height: 205,
                      radius: 10,
                      shadow: true,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
