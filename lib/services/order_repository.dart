import '../models/order_models.dart';
import 'api_client.dart';

abstract class OrderRepository {
  /// POST /orders (borrower only).
  Future<void> createOrder(NewOrder order);

  /// GET /my-orders (borrower only), newest first.
  Future<List<BookOrder>> myOrders();
}

/// Real backend (Laravel).
class ApiOrderRepository implements OrderRepository {
  ApiOrderRepository(this._api);
  final ApiClient _api;

  @override
  Future<void> createOrder(NewOrder order) async {
    // The response body is not used: the new order shows up in /my-orders.
    await _api.dio.post('/orders', data: order.toJson());
  }

  @override
  Future<List<BookOrder>> myOrders() async {
    final r = await _api.dio.get('/my-orders');
    final d = r.data;
    final list = d is Map ? (d['orders'] ?? d['data']) : d;
    if (list is! List) return const [];
    return list.map((e) => BookOrder.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }
}

/// In-memory demo (USE_MOCK=true). To let you see the tracking screen work,
/// an order moves by itself: Preparing -> Shipped after 20 s -> Received after 40 s.
class MockOrderRepository implements OrderRepository {
  final List<_MockOrder> _orders = [];
  int _nextId = 1;

  @override
  Future<void> createOrder(NewOrder order) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _orders.insert(0, _MockOrder(_nextId++, order, DateTime.now()));
  }

  @override
  Future<List<BookOrder>> myOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _orders.map((o) => o.toOrder()).toList();
  }
}

class _MockOrder {
  _MockOrder(this.id, this.request, this.createdAt);
  final int id;
  final NewOrder request;
  final DateTime createdAt;

  BookOrder toOrder() {
    final seconds = DateTime.now().difference(createdAt).inSeconds;
    final status = seconds >= 40
        ? OrderStatus.received
        : (seconds >= 20 ? OrderStatus.shipped : OrderStatus.preparing);
    return BookOrder(
      id: id,
      status: status,
      isPaid: status == OrderStatus.received,
      location: request.location,
      paymentMethod: request.paymentMethod,
      paymentReference: request.paymentReference,
      createdAt: createdAt,
      items: [
        for (final i in request.items)
          BookOrderItem(
            bookId: i.book.id,
            title: i.book.title,
            quantity: i.quantity,
            returnDate: i.returnDate,
            price: i.book.price,
          ),
      ],
    );
  }
}
