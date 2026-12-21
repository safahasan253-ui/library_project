import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/library_models.dart';
import '../models/order_models.dart';
import '../providers/orders_provider.dart';
import '../services/api_client.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'my_orders_screen.dart';

/// "Borrow Now": the borrower chooses how many copies, the return date,
/// where to deliver and how to pay, then the order is sent to the library.
class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({super.key, required this.book});
  final Book book;

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _location = TextEditingController();
  final _reference = TextEditingController();

  int _quantity = 1;
  String _payment = PaymentMethod.cash;
  late DateTime _returnDate = _today().add(const Duration(days: 7));
  bool _submitting = false;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _location.dispose();
    _reference.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final tomorrow = _today().add(const Duration(days: 1)); // the server needs a date after today
    final picked = await showDatePicker(
      context: context,
      initialDate: _returnDate.isBefore(tomorrow) ? tomorrow : _returnDate,
      firstDate: tomorrow,
      lastDate: tomorrow.add(const Duration(days: 180)),
      helpText: 'Return date',
    );
    if (picked != null) setState(() => _returnDate = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final orders = context.read<OrdersProvider>();

    setState(() => _submitting = true);
    try {
      await orders.create(NewOrder(
        location: _location.text.trim(),
        paymentMethod: _payment,
        paymentReference: _payment == PaymentMethod.cash ? null : _reference.text.trim(),
        items: [
          NewOrderItem(book: widget.book, quantity: _quantity, returnDate: _returnDate),
        ],
      ));
      messenger.showSnackBar(const SnackBar(content: Text('Order sent to the library')));
      if (!mounted) return;
      // Show the order's status right away.
      navigator.pushReplacement(MaterialPageRoute(builder: (_) => const MyOrdersScreen()));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.book;
    final maxQty = b.quantity < 1 ? 1 : b.quantity;
    return GradientScaffold(
      title: 'Borrow Book',
      compact: true,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          children: [
            Row(children: [
              BookCover(book: b, width: 64, height: 92, radius: 6, shadow: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    b.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text('Author: ${b.author}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('\$${b.price.toStringAsFixed(2)} per copy',
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ),
            ]),
            const SizedBox(height: 22),
            const _Label('Copies'),
            Row(children: [
              _RoundButton(
                icon: Icons.remove,
                onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
              ),
              SizedBox(
                width: 56,
                child: Text(
                  '$_quantity',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              _RoundButton(
                icon: Icons.add,
                onPressed: _quantity < maxQty ? () => setState(() => _quantity++) : null,
              ),
              const SizedBox(width: 12),
              Text('${b.quantity} available', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
            const SizedBox(height: 18),
            const _Label('Return date'),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white70, width: 1.2),
                ),
                child: Row(children: [
                  const Icon(Icons.event_outlined, color: Colors.white70),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(formatDate(_returnDate), style: const TextStyle(color: Colors.white, fontSize: 15)),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            const _Label('Delivery location'),
            TextFormField(
              controller: _location,
              minLines: 1,
              maxLines: 3,
              cursorColor: Colors.white,
              style: const TextStyle(color: Colors.white),
              textInputAction: TextInputAction.next,
              decoration: lightField('Address', icon: Icons.location_on_outlined),
              validator: (v) =>
                  (v == null || v.trim().length < 5) ? 'Please enter your delivery address' : null,
            ),
            const SizedBox(height: 18),
            const _Label('Payment method'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final m in PaymentMethod.all)
                ChoiceChip(
                  label: Text(m.label),
                  selected: _payment == m.value,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _payment = m.value),
                  backgroundColor: Colors.transparent,
                  selectedColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  labelStyle: TextStyle(
                    color: _payment == m.value ? AppColors.darkGreen : Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ]),
            if (_payment != PaymentMethod.cash) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _reference,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                decoration: lightField('Payment reference (optional)', icon: Icons.tag),
              ),
            ],
            const SizedBox(height: 22),
            Row(children: [
              const Expanded(
                child: Text('Total',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              Text(
                '\$${(b.price * _quantity).toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ]),
            const SizedBox(height: 18),
            WhiteButton(label: 'Confirm Order', loading: _submitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
      );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.darkGreen,
          disabledBackgroundColor: const Color(0x44FFFFFF),
          disabledForegroundColor: const Color(0x88FFFFFF),
        ),
      );
}
