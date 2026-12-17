import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/library_models.dart';
import '../providers/catalog_provider.dart';
import '../services/api_client.dart';
import '../services/catalog_repository.dart';
import '../widgets/common.dart';

/// Add / edit a book. The six fields: title, category, author,
/// quantity, price, description.
class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key, this.book});
  final Book? book;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.book?.title ?? '');
  late final TextEditingController _author = TextEditingController(text: widget.book?.author ?? '');
  late final TextEditingController _quantity =
      TextEditingController(text: widget.book == null ? '' : widget.book!.quantity.toString());
  late final TextEditingController _price =
      TextEditingController(text: widget.book == null ? '' : widget.book!.price.toString());
  late final TextEditingController _description =
      TextEditingController(text: widget.book?.description ?? '');
  late int? _categoryId = widget.book?.categoryId;
  bool _saving = false;

  bool get _isEdit => widget.book != null;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _quantity.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final repo = context.read<CatalogRepository>();
    final book = Book(
      id: widget.book?.id ?? 0,
      title: _title.text.trim(),
      author: _author.text.trim(),
      categoryId: _categoryId!,
      quantity: int.parse(_quantity.text.trim()),
      price: double.parse(_price.text.trim().replaceAll(',', '.')),
      description: _description.text.trim(),
    );
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await repo.updateBook(book);
      } else {
        await repo.createBook(book);
      }
      messenger.showSnackBar(const SnackBar(content: Text('Saved successfully')));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    const fieldStyle = TextStyle(color: Colors.white);

    return GradientScaffold(
      compact: true,
      title: _isEdit ? 'Edit Book' : 'Add Book',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            TextFormField(
              controller: _title,
              validator: _required,
              style: fieldStyle,
              cursorColor: Colors.white,
              textInputAction: TextInputAction.next,
              decoration: lightField('Book title', icon: Icons.menu_book_outlined),
            ),
            const SizedBox(height: 14),
            if (cat.categories.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white70, width: 1.2),
                ),
                child: Row(children: [
                  const Expanded(
                    child: Text('Could not load categories', style: TextStyle(color: Colors.white)),
                  ),
                  TextButton(
                    onPressed: cat.loadCategories,
                    child: const Text('Retry', style: TextStyle(color: Colors.white)),
                  ),
                ]),
              )
            else
              DropdownButtonFormField<int>(
                value: cat.categories.any((c) => c.id == _categoryId) ? _categoryId : null,
                isExpanded: true,
                dropdownColor: AppColors.deepGreen,
                iconEnabledColor: Colors.white,
                style: fieldStyle,
                decoration: lightField('Category', icon: Icons.folder_outlined),
                hint: const Text('Select a category', style: TextStyle(color: Colors.white70)),
                validator: (v) => v == null ? 'This field is required' : null,
                items: [
                  for (final c in cat.categories)
                    DropdownMenuItem<int>(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
              ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _author,
              validator: _required,
              style: fieldStyle,
              cursorColor: Colors.white,
              textInputAction: TextInputAction.next,
              decoration: lightField('Author', icon: Icons.person_outline),
            ),
            const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  controller: _quantity,
                  style: fieldStyle,
                  cursorColor: Colors.white,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: lightField('Quantity', icon: Icons.inventory_2_outlined),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    final n = int.tryParse(v.trim());
                    return (n == null || n < 0) ? 'Invalid number' : null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _price,
                  style: fieldStyle,
                  cursorColor: Colors.white,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: lightField('Price', icon: Icons.attach_money),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    final n = double.tryParse(v.trim().replaceAll(',', '.'));
                    return (n == null || n < 0) ? 'Invalid number' : null;
                  },
                ),
              ),
            ]),
            const SizedBox(height: 14),
            TextFormField(
              controller: _description,
              validator: _required,
              style: fieldStyle,
              cursorColor: Colors.white,
              maxLines: 5,
              decoration: lightField('Description', icon: Icons.notes_rounded),
            ),
            const SizedBox(height: 24),
            WhiteButton(label: 'Save', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
