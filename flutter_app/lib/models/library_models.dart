int _int(dynamic v) => v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);
double _dbl(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

class BookCategory {
  const BookCategory({
    required this.id,
    required this.name,
    this.booksCount = 0,
    this.imageUrl,
  });

  final int id;
  final String name;
  final int booksCount;

  /// Optional picture sent by the backend; if absent, the bundled picture
  /// for the category name is used (see core/category_art.dart).
  final String? imageUrl;

  factory BookCategory.fromJson(Map<String, dynamic> j) => BookCategory(
        id: _int(j['id']),
        name: (j['name'] ?? '').toString(),
        booksCount: _int(j['books_count']),
        imageUrl: (j['image_url'] ?? j['image'])?.toString(),
      );
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryId,
    this.categoryName = '',
    required this.quantity,
    required this.price,
    this.description = '',
    this.coverUrl,
  });

  final int id;
  final String title;
  final String author;
  final int categoryId;
  final String categoryName;
  final int quantity;
  final double price;
  final String description;
  final String? coverUrl;

  bool get available => quantity > 0;

  factory Book.fromJson(Map<String, dynamic> j) {
    final cat = j['category'];
    final Map catMap = cat is Map ? cat : const {};
    return Book(
      id: _int(j['id']),
      title: (j['title'] ?? j['name'] ?? '').toString(),
      author: (j['author'] ?? '').toString(),
      categoryId: _int(j['category_id'] ?? catMap['id']),
      categoryName: (catMap['name'] ?? j['category_name'] ?? '').toString(),
      quantity: _int(j['quantity']),
      price: _dbl(j['price']),
      description: (j['description'] ?? '').toString(),
      coverUrl: (j['cover_url'] ?? j['image'])?.toString(),
    );
  }

  /// Body sent to POST /books and PUT /books/{id}.
  Map<String, dynamic> toJson() => {
        'title': title,
        'category_id': categoryId,
        'author': author,
        'quantity': quantity,
        'price': price,
        'description': description,
      };
}
