import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../providers/catalog_provider.dart';
import '../providers/favorites_provider.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'inventory_screen.dart';
import 'profile_screen.dart';

class _Tab {
  const _Tab(this.icon, this.selectedIcon, this.compact, this.builder);
  final IconData icon;
  final IconData selectedIcon;
  final bool compact; // list-style tabs use the faster-darkening gradient
  final Widget Function() builder;
}

/// 4-tab shell like the design: Home | Categories | Saved (or Inventory) | Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // The shell is created fresh after every login, so this loads the new
    // user's data (and nothing from the previous user is left, see logout).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogProvider>().loadCategories();
      context.read<FavoritesProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final owner = context.watch<SessionProvider>().isOwner;

    final tabs = <_Tab>[
      _Tab(Icons.home_outlined, Icons.home_rounded, false,
          () => HomeScreen(onOpenProfile: () => setState(() => _index = 3))),
      _Tab(Icons.grid_view_outlined, Icons.grid_view_rounded, false, () => const CategoriesScreen()),
      if (owner)
        _Tab(Icons.inventory_2_outlined, Icons.inventory_2, true, () => const InventoryScreen())
      else
        _Tab(Icons.bookmark_border_rounded, Icons.bookmark_rounded, true, () => const FavoritesScreen()),
      _Tab(Icons.person_outline_rounded, Icons.person_rounded, false, () => const ProfileScreen()),
    ];
    final index = _index.clamp(0, tabs.length - 1);

    return Scaffold(
      backgroundColor: AppColors.deepGreen,
      body: DecoratedBox(
        decoration: screenGradient(compact: tabs[index].compact),
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: index,
            children: [for (final t in tabs) t.builder()],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: AppColors.cream,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 58,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < tabs.length; i++)
                  IconButton(
                    iconSize: 26,
                    onPressed: () => setState(() => _index = i),
                    icon: Icon(
                      i == index ? tabs[i].selectedIcon : tabs[i].icon,
                      color: i == index ? AppColors.darkGreen : AppColors.navIdle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
