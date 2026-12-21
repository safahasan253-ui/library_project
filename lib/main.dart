import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/config.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'providers/catalog_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/orders_provider.dart';
import 'screens/splash_screen.dart';
import 'services/api_client.dart';
import 'services/catalog_repository.dart';
import 'services/mock_repository.dart';
import 'services/order_repository.dart';

void main() => runApp(const LibraryApp());

class LibraryApp extends StatefulWidget {
  const LibraryApp({super.key});

  @override
  State<LibraryApp> createState() => _LibraryAppState();
}

class _LibraryAppState extends State<LibraryApp> {
  final SessionProvider _session = SessionProvider();

  late final CatalogRepository _repo = AppConfig.useMock
      ? MockCatalogRepository()
      : ApiCatalogRepository(ApiClient(
          token: () => _session.token,
          onUnauthorized: _session.signOut,
        ));

  late final CatalogProvider _catalog = CatalogProvider(_repo);
  late final FavoritesProvider _favorites = FavoritesProvider(_repo);

  // Orders (borrow a book + track the order status).
  late final OrderRepository _orderRepo = AppConfig.useMock
      ? MockOrderRepository()
      : ApiOrderRepository(ApiClient(
          token: () => _session.token,
          onUnauthorized: _session.signOut,
        ));
  late final OrdersProvider _orders = OrdersProvider(_orderRepo);

  bool _wasLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSessionChanged);
    // With REQUIRE_LOGIN the data is loaded after login (the API needs the token).
    if (!AppConfig.requireLogin) {
      _catalog.loadCategories();
      _favorites.load();
    }
  }

  /// Login -> load data with the new token. Logout -> forget user data.
  void _onSessionChanged() {
    final now = _session.isLoggedIn;
    if (now == _wasLoggedIn) return;
    _wasLoggedIn = now;
    if (now) {
      _catalog.loadCategories();
      _favorites.load();
    } else {
      _favorites.clear();
      _orders.clear();
    }
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _session.dispose();
    _catalog.dispose();
    _favorites.dispose();
    _orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionProvider>.value(value: _session),
        Provider<CatalogRepository>.value(value: _repo),
        ChangeNotifierProvider<CatalogProvider>.value(value: _catalog),
        ChangeNotifierProvider<FavoritesProvider>.value(value: _favorites),
        Provider<OrderRepository>.value(value: _orderRepo),
        ChangeNotifierProvider<OrdersProvider>.value(value: _orders),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'E-Shelf Library',
        theme: buildTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
