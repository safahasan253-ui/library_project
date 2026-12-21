import 'library_models.dart';
import '../core/format.dart';

int _int(dynamic v) => v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);
double _dbl(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

/// Order status as stored by the backend (orders.status):
/// preparing -> shipped -> received. Only the library owner changes it.
enum OrderStatus { preparing, shipped, received }

OrderStatus parseOrderStatus(Object? v) {
  switch ('$v') {
    case 'shipped':
      return OrderStatus.shipped;
    case 'received':
      return OrderStatus.received;
    default:
      return OrderStatus.preparing;
  }
}

extension OrderStatusText on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.received:
        return 'Received';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.preparing:
        return 'The library is getting your books ready';
      case OrderStatus.shipped:
        return 'Your order is on its way to you';
      case OrderStatus.received:
        return 'Your order was delivered';
    }
  }
}

/// payment_method values sent to POST /orders (the backend accepts any text).
class PaymentMethod {
  const PaymentMethod(this.value, this.label);
  final String value;
  final String label;

  static const cash = 'cash';
  static const bank = 'bank_transfer';
  static const wallet = 'mobile_wallet';

  static const all = <PaymentMethod>[
    PaymentMethod(cash, 'Cash on delivery'),
    PaymentMethod(bank, 'Bank transfer'),
    PaymentMethod(wallet, 'Mobile wallet'),
  ];

  static String labelOf(String value) {
    for (final m in all) {
      if (m.value == value) return m.label;
    }
    return value;
  }
}

class BookOrderItem {
  const BookOrderItem({
    required this.bookId,
    required this.title,
    required this.quantity,
    this.returnDate,
    this.price = 0,
  });

  final int bookId;
  final String title;
  final int quantity;
  final DateTime? returnDate;
  final double price;

  factory BookOrderItem.fromJson(Map<String, dynamic> j) {
    final book = j['book'];
    final Map b = book is Map ? book : const {};
    final bookId = _int(j['book_id'] ?? b['id']);
    final title = (b['name'] ?? b['title'] ?? '').toString();
    return BookOrderItem(
      bookId: bookId,
      title: title.isEmpty ? 'Book #$bookId' : title,
      quantity: _int(j['quantity']),
      // Laravel may send "2026-12-25" or "2026-12-25T00:00:00.000000Z":
      // we only keep the calendar day, so no time-zone shifting.
      returnDate: _day(j['return_date']),
      price: _dbl(b['price']),
    );
  }
}

DateTime? _day(dynamic v) {
  if (v == null) return null;
  final d = DateTime.tryParse('$v');
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

class BookOrder {
  const BookOrder({
    required this.id,
    required this.status,
    required this.isPaid,
    required this.location,
    required this.paymentMethod,
    this.paymentReference,
    this.createdAt,
    this.items = const [],
  });

  final int id;
  final OrderStatus status;
  final bool isPaid;
  final String location;
  final String paymentMethod;
  final String? paymentReference;
  final DateTime? createdAt;
  final List<BookOrderItem> items;

  double get total => items.fold(0.0, (sum, i) => sum + i.price * i.quantity);
  int get copies => items.fold(0, (sum, i) => sum + i.quantity);

  factory BookOrder.fromJson(Map<String, dynamic> j) {
    final raw = j['items'];
    final items = raw is List
        ? raw.map((e) => BookOrderItem.fromJson(Map<String, dynamic>.from(e as Map))).toList()
        : <BookOrderItem>[];
    final created = DateTime.tryParse('${j['created_at']}');
    final ref = j['payment_reference'];
    return BookOrder(
      id: _int(j['id']),
      status: parseOrderStatus(j['status']),
      isPaid: '${j['payment_status']}' == 'paid',
      location: (j['location'] ?? '').toString(),
      paymentMethod: (j['payment_method'] ?? '').toString(),
      paymentReference: (ref == null || '$ref'.isEmpty) ? null : '$ref',
      createdAt: created?.toLocal(),
      items: items,
    );
  }
}

/// One book line of a new order.
class NewOrderItem {
  const NewOrderItem({required this.book, required this.quantity, required this.returnDate});
  final Book book;
  final int quantity;
  final DateTime returnDate;
}

/// Body of POST /orders.
class NewOrder {
  const NewOrder({
    required this.location,
    required this.paymentMethod,
    this.paymentReference,
    required this.items,
  });

  final String location;
  final String paymentMethod;
  final String? paymentReference;
  final List<NewOrderItem> items;

  Map<String, dynamic> toJson() => {
        'location': location,
        'payment_method': paymentMethod,
        if (paymentReference != null && paymentReference!.isNotEmpty)
          'payment_reference': paymentReference,
        'items': [
          for (final i in items)
            {
              'book_id': i.book.id,
              'quantity': i.quantity,
              'return_date': apiDate(i.returnDate),
            },
        ],
      };
}
