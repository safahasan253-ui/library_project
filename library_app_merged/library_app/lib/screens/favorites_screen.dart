import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/book_row.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';
import 'book_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();

    Widget content;
    if (fav.loading && fav.items.isEmpty) {
      content = const LoadingView();
    } else if (fav.error != null && fav.items.isEmpty) {
      content = ErrorView(message: fav.error!, onRetry: fav.load);
    } else if (fav.items.isEmpty) {
      content = RefreshIndicator(
        onRefresh: fav.load,
        child: ListView(children: const [
          SizedBox(
            height: 360,
            child: EmptyView(
              icon: Icons.bookmark_border_rounded,
              message: 'You have no saved books yet',
            ),
          ),
        ]),
      );
    } else {
      content = RefreshIndicator(
        onRefresh: fav.load,
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: fav.items.length,
          itemBuilder: (context, i) {
            final b = fav.items[i];
            return BookRow(
              book: b,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BookDetailsScreen(book: b)),
              ),
            );
          },
        ),
      );
    }

    return Column(children: [
      const TabHeader(title: 'Saved Books'),
      Expanded(child: content),
    ]);
  }
}
