import '../core/config.dart';
import '../models/library_models.dart';
import 'api_client.dart';

abstract class CatalogRepository {
  Future<List<BookCategory>> categories();
  Future<List<Book>> books({int? categoryId, String? search});
  Future<Book> book(int id);
  Future<Book> createBook(Book b);
  Future<Book> updateBook(Book b);
  Future<void> deleteBook(int id);
  Future<List<Book>> favorites();
  Future<void> addFavorite(int bookId);
  Future<void> removeFavorite(int bookId);
}

/// Real implementation against the Laravel API.
class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._api);
  final ApiClient _api;

  dynamic _unwrap(dynamic d) => (d is Map && d.containsKey('data')) ? d['data'] : d;

  List<dynamic> _list(dynamic d) {
    final u = _unwrap(d);
    if (u is List) return u;
    if (u is Map && u['data'] is List) return u['data'] as List;
    return const [];
  }

  Map<String, dynamic> _map(dynamic d) {
    final u = _unwrap(d);
    return Map<String, dynamic>.from(u as Map);
  }

  @override
  Future<List<BookCategory>> categories() async {
    final r = await _api.dio.get(ApiEndpoints.categories);
    return _list(r.data)
        .map((e) => BookCategory.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<Book>> books({int? categoryId, String? search}) async {
    final r = await _api.dio.get(ApiEndpoints.books, queryParameters: {
      if (categoryId != null) 'category_id': categoryId,
      if (search != null && search.isNotEmpty) 'search': search,
    });
    return _list(r.data).map((e) => Book.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<Book> book(int id) async => Book.fromJson(_map((await _api.dio.get(ApiEndpoints.book(id))).data));

  @override
  Future<Book> createBook(Book b) async =>
      Book.fromJson(_map((await _api.dio.post(ApiEndpoints.books, data: b.toJson())).data));

  @override
  Future<Book> updateBook(Book b) async =>
      Book.fromJson(_map((await _api.dio.put(ApiEndpoints.book(b.id), data: b.toJson())).data));

  @override
  Future<void> deleteBook(int id) async {
    await _api.dio.delete(ApiEndpoints.book(id));
  }

  @override
  Future<List<Book>> favorites() async {
    final r = await _api.dio.get(ApiEndpoints.favorites);
    return _list(r.data).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      final inner = m['book'];
      return Book.fromJson(inner is Map ? Map<String, dynamic>.from(inner) : m);
    }).toList();
  }

  @override
  Future<void> addFavorite(int bookId) async {
    await _api.dio.post(ApiEndpoints.favorites, data: {'book_id': bookId});
  }

  @override
  Future<void> removeFavorite(int bookId) async {
    await _api.dio.delete(ApiEndpoints.favorite(bookId));
  }
}
