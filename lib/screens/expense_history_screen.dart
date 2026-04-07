import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/category_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/backup_provider.dart';
import '../utils/app_theme.dart';
import 'add_expense_screen.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  final _searchController = TextEditingController();
  String _filter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Group expenses by date (yyyy-MM-dd)
  Map<String, List<Expense>> _groupByDate(List<Expense> expenses) {
    final map = <String, List<Expense>>{};
    for (final e in expenses) {
      final key = DateFormat('yyyy-MM-dd').format(e.date);
      map.putIfAbsent(key, () => []).add(e);
    }
    final keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return Map.fromEntries(keys.map((k) => MapEntry(k, map[k]!)));
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final expenses = expenseProvider.filteredExpenses;
    final symbol = context.watch<SettingsProvider>().currencySymbol;
    final currencyFormat = NumberFormat.currency(locale: 'en_BD', symbol: symbol);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final grouped = _groupByDate(expenses);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Expense History'),
        backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFF0D9488),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by item or category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) => expenseProvider.setSearchQuery(v),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(label: 'All', selected: _filter == 'all', isDark: isDark, onTap: () { setState(() => _filter = 'all'); expenseProvider.setFilter('all'); }),
                      _FilterChip(label: 'Today', selected: _filter == 'today', isDark: isDark, onTap: () { setState(() => _filter = 'today'); expenseProvider.setFilter('today'); }),
                      _FilterChip(label: 'This Week', selected: _filter == 'week', isDark: isDark, onTap: () { setState(() => _filter = 'week'); expenseProvider.setFilter('week'); }),
                      _FilterChip(label: 'This Month', selected: _filter == 'month', isDark: isDark, onTap: () { setState(() => _filter = 'month'); expenseProvider.setFilter('month'); }),
                      _FilterChip(label: 'Custom', selected: _filter == 'custom', isDark: isDark, onTap: () => _showDateRangePicker(context, expenseProvider)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: expenses.isEmpty
          ? _buildEmptyState(context, isDark)
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: grouped.length,
              itemBuilder: (context, index) {
                final dateKey = grouped.keys.elementAt(index);
                final dayExpenses = grouped[dateKey]!;
                final date = DateTime.parse(dateKey);
                final dateLabel = dateKey == DateFormat('yyyy-MM-dd').format(DateTime.now())
                    ? 'Today'
                    : (dateKey == DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 1)))
                        ? 'Yesterday'
                        : DateFormat.yMMMd().format(date));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 8, top: index == 0 ? 0 : 16),
                      child: Text(
                        dateLabel,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                      ),
                    ),
                    ...dayExpenses.map((expense) => _ExpenseCard(
                          expense: expense,
                          currencyFormat: currencyFormat,
                          isDark: isDark,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense))),
                          onDelete: () => _confirmDelete(context, expense, expenseProvider),
                        )),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_rounded, size: 72, color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
          const SizedBox(height: 20),
          Text('No expenses found', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Try adjusting your search or filter', style: TextStyle(color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Expense expense, ExpenseProvider provider) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Delete "${expense.itemName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Color(0xFFDC2626)))),
        ],
      ),
    );
    if (ok == true) {
      await provider.deleteExpense(expense.id);
      if (context.mounted) {
        await context.read<BackupProvider>().triggerBackupIfNeeded(context);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense deleted'), behavior: SnackBarBehavior.floating));
        }
      }
    }
  }

  Future<void> _showDateRangePicker(BuildContext context, ExpenseProvider provider) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );
    if (range != null) {
      setState(() => _filter = 'custom');
      provider.setFilter('custom', start: range.start, end: range.end);
    }
  }
}

class _ExpenseCard extends StatelessWidget {
  final Expense expense;
  final NumberFormat currencyFormat;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ExpenseCard({
    required this.expense,
    required this.currencyFormat,
    required this.isDark,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = context.read<CategoryProvider>().getByName(expense.category);
    final icon = cat?.iconData ?? Icons.receipt_rounded;
    return Slidable(
      key: ValueKey(expense.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Delete',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.chartColors[expense.category.hashCode.abs() % AppTheme.chartColors.length].withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, color: const Color(0xFF0D9488), size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(expense.itemName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(
                          '${expense.category}${expense.note.isNotEmpty ? ' • ${expense.note}' : ''}',
                          style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(currencyFormat.format(expense.amount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(DateFormat.yMd().format(expense.date), style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        selectedColor: const Color(0xFF0D9488),
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : (isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A)),
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }
}
