import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/common.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/state_views.dart';

/// One order: the status tracker (Preparing -> Shipped -> Received),
/// the delivery / payment details and the books with their return dates.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});
  final int orderId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrdersProvider>();
    final order = provider.byId(orderId);

    return GradientScaffold(
      title: 'Order #$orderId',
      compact: true,
      body: order == null
          ? const EmptyView(icon: Icons.receipt_long_outlined, message: 'Order not found')
          : RefreshIndicator(
              onRefresh: provider.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
                children: [
                  Row(children: [
                    const Expanded(
                      child: Text('Order status',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                    OrderStatusChip(status: order.status),
                  ]),
                  const SizedBox(height: 16),
                  for (final s in OrderStatus.values)
                    _Step(step: s, current: order.status, last: s == OrderStatus.values.last),
                  const SizedBox(height: 8),
                  WhiteButton(
                    label: 'Check order status',
                    icon: Icons.refresh_rounded,
                    loading: provider.loading,
                    onPressed: provider.load,
                  ),
                  if (provider.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        provider.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 24),
                  const _Title('Books'),
                  for (final i in order.items) _ItemRow(item: i),
                  if (order.total > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _Line(label: 'Total', value: '\$${order.total.toStringAsFixed(2)}', bold: true),
                    ),
                  const SizedBox(height: 22),
                  const _Title('Details'),
                  if (order.createdAt != null) _Line(label: 'Placed on', value: formatDate(order.createdAt!)),
                  _Line(label: 'Delivery location', value: order.location),
                  _Line(label: 'Payment method', value: PaymentMethod.labelOf(order.paymentMethod)),
                  _Line(label: 'Payment status', value: order.isPaid ? 'Paid' : 'Not paid yet'),
                  if (order.paymentReference != null)
                    _Line(label: 'Payment reference', value: order.paymentReference!),
                ],
              ),
            ),
    );
  }
}

/// One step of the tracker. Done = filled, current = highlighted, next = faded.
class _Step extends StatelessWidget {
  const _Step({required this.step, required this.current, required this.last});
  final OrderStatus step;
  final OrderStatus current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final done = step.index < current.index;
    final isCurrent = step == current;
    final reached = done || isCurrent;
    final color = reached ? Colors.white : Colors.white38;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: last ? 30 : 68),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 30,
          child: Column(children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: reached ? Colors.white : Colors.transparent,
                border: Border.all(color: color, width: 1.6),
              ),
              child: Icon(
                done ? Icons.check_rounded : _iconOf(step),
                size: 16,
                color: reached ? AppColors.darkGreen : Colors.white38,
              ),
            ),
            if (!last)
              Container(width: 2, height: 40, color: done ? Colors.white : Colors.white24),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                step.label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(step.description, style: TextStyle(color: reached ? Colors.white70 : Colors.white30, fontSize: 12)),
            ]),
          ),
        ),
      ]),
    );
  }

  IconData _iconOf(OrderStatus s) {
    switch (s) {
      case OrderStatus.preparing:
        return Icons.inventory_2_outlined;
      case OrderStatus.shipped:
        return Icons.local_shipping_outlined;
      case OrderStatus.received:
        return Icons.home_outlined;
    }
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
      );
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});
  final BookOrderItem item;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.menu_book_outlined, size: 18, color: Colors.white70),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                item.returnDate == null
                    ? '${item.quantity} copies'
                    : '${item.quantity} ${item.quantity == 1 ? 'copy' : 'copies'} - return by ${formatDate(item.returnDate!)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ]),
          ),
        ]),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ]),
      );
}
