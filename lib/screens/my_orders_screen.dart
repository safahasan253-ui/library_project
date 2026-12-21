import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../models/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/common.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/state_views.dart';
import 'order_details_screen.dart';

/// The borrower's orders, newest first. Pull down to check the latest status.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OrdersProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();

    Widget content;
    if (orders.loading && orders.items.isEmpty) {
      content = const LoadingView();
    } else if (orders.error != null && orders.items.isEmpty) {
      content = ErrorView(message: orders.error!, onRetry: orders.load);
    } else if (orders.items.isEmpty) {
      content = RefreshIndicator(
        onRefresh: orders.load,
        child: ListView(children: const [
          SizedBox(
            height: 360,
            child: EmptyView(
              icon: Icons.receipt_long_outlined,
              message: 'You have no orders yet.\nBorrow a book to see it here.',
            ),
          ),
        ]),
      );
    } else {
      content = RefreshIndicator(
        onRefresh: orders.load,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: orders.items.length,
          itemBuilder: (context, i) => _OrderCard(order: orders.items[i]),
        ),
      );
    }

    return GradientScaffold(title: 'My Orders', compact: true, body: content);
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final BookOrder order;

  @override
  Widget build(BuildContext context) {
    final names = order.items.map((i) => '${i.title} x${i.quantity}').join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: order.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(
                    'Order #${order.id}',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                OrderStatusChip(status: order.status),
              ]),
              const SizedBox(height: 6),
              if (order.createdAt != null)
                Text(
                  formatDate(order.createdAt!),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              const SizedBox(height: 8),
              Text(
                names.isEmpty ? '${order.copies} copies' : names,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Icon(
                  order.isPaid ? Icons.check_circle_outline : Icons.schedule,
                  size: 16,
                  color: Colors.white70,
                ),
                const SizedBox(width: 6),
                Text(
                  order.isPaid ? 'Paid' : 'Payment pending',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded, color: Colors.white70),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
