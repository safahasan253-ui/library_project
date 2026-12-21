import 'package:flutter/foundation.dart';
import '../models/order_models.dart';
import '../services/api_client.dart';
import '../services/order_repository.dart';

/// The logged-in borrower's orders (list + status tracking).
class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._repo);
  final OrderRepository _repo;

  List<BookOrder> items = [];
  bool loading = false;
  String? error;

  BookOrder? byId(int id) {
    for (final o in items) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Called on logout so the next user doesn't see the previous user's orders.
  void clear() {
    items = [];
    error = null;
    loading = false;
    notifyListeners();
  }

  /// Loads the orders again - this is also how the user checks an order's status.
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.myOrders();
    } catch (e) {
      error = errorMessage(e);
    }
    loading = false;
    notifyListeners();
  }

  /// Sends the order; throws if the server refuses it (the screen shows the message).
  Future<void> create(NewOrder order) async {
    await _repo.createOrder(order);
    await load();
  }
}
