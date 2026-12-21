import 'package:flutter/material.dart';
import '../models/order_models.dart';

/// Small coloured pill: Preparing / Shipped / Received.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    switch (status) {
      case OrderStatus.preparing:
        bg = const Color(0xFFFFE08A);
        break;
      case OrderStatus.shipped:
        bg = const Color(0xFFBFE0F5);
        break;
      case OrderStatus.received:
        bg = const Color(0xFFC8EBCB);
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        status.label,
        style: const TextStyle(color: Color(0xFF1E4D3F), fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
  }
}
