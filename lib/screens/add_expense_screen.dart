import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/category_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/backup_provider.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  static const List<String> _paymentMethods = ['Cash', 'Card', 'UPI', 'Bank Transfer', 'Other'];

  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedCategory = '';
  String _paymentMethod = 'Cash';
  DateTime _selectedDate = DateTime.now();
  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      final e = widget.expense!;
      _itemController.text = e.itemName;
      _amountController.text = e.amount.toStringAsFixed(0);
      _noteController.text = e.note;
      _locationController.text = e.location;
      _selectedCategory = e.category;
      _paymentMethod = e.paymentMethod.isNotEmpty ? e.paymentMethod : 'Cash';
      _selectedDate = e.date;
    }
  }

  String _effectiveCategory(CategoryProvider cp) {
    if (_selectedCategory.isNotEmpty && cp.categoryNames.contains(_selectedCategory)) {
      return _selectedCategory;
    }
    return cp.categoryNames.isNotEmpty ? cp.categoryNames.first : 'Other';
  }

  @override
  void dispose() {
    _itemController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    final expenseProvider = context.read<ExpenseProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final id = _isEditing ? widget.expense!.id : DateTime.now().millisecondsSinceEpoch.toString();

    final category = context.read<CategoryProvider>().categoryNames.contains(_selectedCategory)
        ? _selectedCategory
        : (context.read<CategoryProvider>().categoryNames.isNotEmpty
            ? context.read<CategoryProvider>().categoryNames.first
            : 'Other');
    final expense = Expense(
      id: id,
      itemName: _itemController.text.trim(),
      amount: amount,
      category: category,
      date: _selectedDate,
      note: _noteController.text.trim(),
      paymentMethod: _paymentMethod,
      location: _locationController.text.trim(),
    );

    if (_isEditing) {
      await expenseProvider.updateExpense(expense);
    } else {
      await expenseProvider.addExpense(expense);
    }

    if (!mounted) return;
    await context.read<BackupProvider>().triggerBackupIfNeeded(context);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Expense updated' : 'Expense added'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0D9488),
      ),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cp = context.watch<CategoryProvider>();
    if (_selectedCategory.isEmpty && cp.categoryNames.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedCategory = cp.categoryNames.first);
      });
    }
    final categoryName = _effectiveCategory(cp);
    if (_selectedCategory.isEmpty) _selectedCategory = categoryName;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Expense' : 'Add Expense'),
        backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFF0D9488),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_rounded),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Text('Delete Expense'),
                    content: const Text(
                      'Are you sure you want to delete this expense?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete', style: TextStyle(color: Color(0xFFDC2626))),
                      ),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  await context.read<ExpenseProvider>().deleteExpense(widget.expense!.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Expense deleted'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Color(0xFFDC2626),
                      ),
                    );
                    Navigator.pop(context);
                  }
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInputCard(
                context,
                isDark,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _itemController,
                      decoration: const InputDecoration(
                        labelText: 'Item Name',
                        hintText: 'e.g. Rice, Vegetables, Milk',
                        prefixIcon: Icon(Icons.shopping_basket_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Amount (${context.watch<SettingsProvider>().currencySymbol})',
                  hintText: 'Enter amount',
                  prefixIcon: const Icon(Icons.currency_exchange_rounded),
                ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        final n = double.tryParse(v);
                        if (n == null || n <= 0) return 'Enter valid amount';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: cp.categoryNames.contains(_selectedCategory) ? _selectedCategory : (cp.categoryNames.isNotEmpty ? cp.categoryNames.first : null),
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_rounded),
                ),
                items: cp.categories
                    .map((c) => DropdownMenuItem(
                          value: c.name,
                          child: Row(
                            children: [
                              Icon(c.iconData, size: 20, color: const Color(0xFF0D9488)),
                              const SizedBox(width: 8),
                              Text(c.name),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCategory = v);
                },
              ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Date',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                  ),
                                ),
                                Text(
                                  DateFormat.yMd().format(_selectedDate),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _paymentMethods.contains(_paymentMethod) ? _paymentMethod : _paymentMethods.first,
                      decoration: const InputDecoration(
                        labelText: 'Payment method',
                        prefixIcon: Icon(Icons.payment_rounded),
                      ),
                      items: _paymentMethods
                          .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _paymentMethod = v);
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        hintText: 'Add a note...',
                        prefixIcon: Icon(Icons.note_rounded),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location (optional)',
                        hintText: 'e.g. Market, Store name',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Update Expense' : 'Add Expense'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: const Color(0xFF0D9488),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(
    BuildContext context,
    bool isDark, {
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }
}
