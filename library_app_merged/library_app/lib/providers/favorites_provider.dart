import 'package:flutter/foundation.dart';
import '../models/library_models.dart';
import '../services/api_client.dart';
import '../services/catalog_repository.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._repo);
  final CatalogRepository _repo;

  List<Book> items = [];
  final Set<int> ids = {};
  bool loading = false;
  String? error;

  bool isFav(int id) => ids.contains(id);

  /// Called on logout so the next user doesn't see the previous user's list.
  void clear() {
    items = [];
    ids.clear();
    error = null;
    loading = false;
    notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.favorites();
      ids
        ..clear()
        ..addAll(items.map((b) => b.id));
    } catch (e) {
      error = errorMessage(e);
    }
    loading = false;
    notifyListeners();
  }

  /// Optimistic toggle; returns false (and reverts) if the request fails.
  Future<bool> toggle(Book b) async {
    final was = ids.contains(b.id);
    if (was) {
      ids.remove(b.id);
      items.removeWhere((x) => x.id == b.id);
    } else {
      ids.add(b.id);
      items.insert(0, b);
    }
    notifyListeners();
    try {
      if (was) {
        await _repo.removeFavorite(b.id);
      } else {
        await _repo.addFavorite(b.id);
      }
      return true;
    } catch (_) {
      if (was) {
        ids.add(b.id);
        items.insert(0, b);
      } else {
        ids.remove(b.id);
        items.removeWhere((x) => x.id == b.id);
      }
      notifyListeners();
      return false;
    }
  }
}
