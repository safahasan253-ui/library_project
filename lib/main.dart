import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'core/config.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'providers/catalog_provider.dart';
import 'providers/favorites_provider.dart';
import 'screens/splash_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/catalog_repository.dart';
import 'services/mock_auth_service.dart';
import 'services/mock_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LibraryApp());
}

class LibraryApp extends StatefulWidget {
  const LibraryApp({super.key});

  @override
  State<LibraryApp> createState() => _LibraryAppState();
}

class _LibraryAppState extends State<LibraryApp> {
  // Built once. AppConfig.useMock picks demo data or the real API for both
  // login and the catalog, so the two halves can never disagree.
  late final CatalogRepository _catalog =
      AppConfig.useMock ? MockCatalogRepository() : ApiCatalogRepository(ApiClient.instance);
  late final AuthService _authService =
      AppConfig.useMock ? MockAuthService() : ApiAuthService(ApiClient.instance);

  final SessionProvider _session = SessionProvider();
  late final CatalogProvider _catalogProvider = CatalogProvider(_catalog);
  late final FavoritesProvider _favorites = FavoritesProvider(_catalog);
  late final AuthController _auth = AuthController(
    service: _authService,
    session: _session,
    favorites: _favorites,
  );

  @override
  void initState() {
    super.initState();
    // The server rejected our token (expired / revoked): go back to login.
    ApiClient.instance.onUnauthorized = _auth.expireSession;
  }

  @override
  void dispose() {
    ApiClient.instance.onUnauthorized = null;
    _session.dispose();
    _catalogProvider.dispose();
    _favorites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionProvider>.value(value: _session),
        ChangeNotifierProvider<CatalogProvider>.value(value: _catalogProvider),
        ChangeNotifierProvider<FavoritesProvider>.value(value: _favorites),
        Provider<CatalogRepository>.value(value: _catalog),
        Provider<AuthController>.value(value: _auth),
      ],
      child: MaterialApp(
        title: 'BookNest',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
