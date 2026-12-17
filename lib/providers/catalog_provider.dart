import 'package:flutter/foundation.dart';
import '../models/library_models.dart';
import '../services/api_client.dart';
import '../services/catalog_repository.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this._repo);
  final CatalogRepository _repo;

  List<BookCategory> categories = [];
  bool loading = false;
  String? error;

  Future<void> loadCategories() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      categories = await _repo.categories();
    } catch (e) {
      error = errorMessage(e);
    }
    loading = false;
    notifyListeners();
  }
}
