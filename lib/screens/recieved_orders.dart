
import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../theme/app_theme.dart';

class ReceivedOrdersPage extends StatefulWidget {
  const ReceivedOrdersPage({super.key});

  @override
  State<ReceivedOrdersPage> createState() => _ReceivedOrdersPageState();
}

class _ReceivedOrdersPageState extends State<ReceivedOrdersPage> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _fetchOrders();
  }

  Future<List<Map<String, dynamic>>> _fetchOrders() async {
    final response = await ApiClient.instance.dio.get('/my-orders');

    final dynamic decoded = response.data;
    final List<dynamic> allOrders = _extractOrderList(decoded);

    return allOrders
        .whereType<Map>()
        .map((order) => Map<String, dynamic>.from(order))
        .where((order) {
          final status = _normalizeStatus(order['status']);

          return status == 'received' || status == 'recieved';
        })
        .toList();
  }

  List<dynamic> _extractOrderList(dynamic data) {
    if (data is List) return data;

    if (data is! Map) return const [];

    for (final key in ['orders', 'data', 'result', 'results']) {
      final value = data[key];

      if (value is List) return value;

      if (value is Map) {
        final nested = _extractOrderList(value);

        if (nested.isNotEmpty) return nested;
      }
    }

    for (final value in data.values) {
      if (value is Map) {
        final nested = _extractOrderList(value);

        if (nested.isNotEmpty) return nested;
      }
    }

    return const [];
  }

  String _normalizeStatus(dynamic status) {
    return status
            ?.toString()
            .toLowerCase()
            .replaceAll(RegExp(r'[\s_-]'), '') ??
        '';
  }

  void _retry() {
    setState(() {
      _ordersFuture = _fetchOrders();
    });
  }

  String _orderId(Map<String, dynamic> order) {
    final id = order['id'] ?? order['order_id'] ?? order['orderId'];

    return id?.toString() ?? '-';
  }

  List<String> _bookNames(Map<String, dynamic> order) {
    final dynamic books =
        order['books'] ??
        order['items'] ??
        order['order_items'] ??
        order['orderItems'] ??
        order['products'];

    if (books is! List) return const [];

    return books
        .take(3)
        .map((item) {
          if (item is String) return item;

          if (item is! Map) return '';

          final map = Map<String, dynamic>.from(item);
          final nestedBook = map['book'];

          if (nestedBook is Map) {
            final book = Map<String, dynamic>.from(nestedBook);

            return (book['name'] ??
                    book['title'] ??
                    book['book_name'] ??
                    book['bookName'] ??
                    '')
                .toString();
          }

          return (map['name'] ??
                  map['title'] ??
                  map['book_name'] ??
                  map['bookName'] ??
                  map['product_name'] ??
                  '')
              .toString();
        })
        .where((name) => name.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepGreen,

      appBar: AppBar(
        title: const Text('Received Orders'),
        centerTitle: true,
        backgroundColor: AppTheme.deepGreen,
        foregroundColor: AppTheme.white,
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),

        child: SafeArea(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _ordersFuture,

            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.white,
                  ),
                );
              }

              if (snapshot.hasError) {
                return _MessageView(
                  message: snapshot.error.toString(),
                  onRetry: _retry,
                );
              }

              final orders = snapshot.data ?? const [];

              if (orders.isEmpty) {
                return _MessageView(
                  message: 'No received orders found.',
                  onRetry: _retry,
                );
              }

              return Padding(
                padding: const EdgeInsets.all(16),
                child: _OrdersTable(
                  orders: orders,
                  orderId: _orderId,
                  bookNames: _bookNames,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Orders Table

class _OrdersTable extends StatelessWidget {
  const _OrdersTable({
    required this.orders,
    required this.orderId,
    required this.bookNames,
  });

  final List<Map<String, dynamic>> orders;

  final String Function(Map<String, dynamic>) orderId;

  final List<String> Function(Map<String, dynamic>) bookNames;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth =
            constraints.maxWidth < 600 ? 600.0 : constraints.maxWidth;

        return ClipRRect(
          borderRadius: BorderRadius.circular(14),

          child: Container(
            color: AppTheme.white,

            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,

              child: SizedBox(
                width: tableWidth,

                child: SingleChildScrollView(
                  child: Table(
                    columnWidths: const {
                      0: FixedColumnWidth(90),
                      1: FlexColumnWidth(),
                      2: FixedColumnWidth(110),
                    },

                    defaultVerticalAlignment:
                        TableCellVerticalAlignment.middle,

                    border: TableBorder(
                      horizontalInside: BorderSide(
                        color: AppTheme.lightGreen.withValues(alpha: 0.45),
                      ),
                    ),

                    children: [
                      TableRow(
                        decoration: const BoxDecoration(
                          color: AppTheme.paleGreen,
                        ),

                        children: [
                          _headerCell('Order ID'),
                          _headerCell('Books'),
                          _headerCell('Status'),
                        ],
                      ),

                      for (final order in orders)
                        TableRow(
                          children: [
                            _bodyCell(
                              Text(orderId(order)),
                            ),

                            _bodyCell(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,

                                children: [
                                  for (final name in bookNames(order))
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Text(name),
                                    ),

                                  if (bookNames(order).isEmpty)
                                    const Text('No books'),
                                ],
                              ),
                            ),

                            _bodyCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),

                                decoration: BoxDecoration(
                                  color: AppTheme.paleGreen,
                                  borderRadius: BorderRadius.circular(20),
                                ),

                                child: const Text(
                                  'Received',
                                  textAlign: TextAlign.center,

                                  style: TextStyle(
                                    color: AppTheme.deepGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _headerCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),

      child: Text(
        text,

        style: const TextStyle(
          color: AppTheme.deepGreen,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _bodyCell(Widget child) {
    return DefaultTextStyle(
      style: const TextStyle(
        color: AppTheme.deepGreen,
      ),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),

        child: child,
      ),
    );
  }
}

// Loading / Error / Empty Message

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Text(
              message,
              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppTheme.white,
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
