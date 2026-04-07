import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/category_provider.dart';
import '../providers/settings_provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _monthlyController = TextEditingController();
  String _monthKey = '';

  @override
  void initState() {
    super.initState();
    _monthKey = context.read<BudgetProvider>().currentMonthKey;
    _loadBudget();
  }

  Future<void> _loadBudget() async {
    final bp = context.read<BudgetProvider>();
    final amount = await bp.getMonthlyBudget(_monthKey);
    if (amount != null && mounted) {
      _monthlyController.text = amount.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _monthlyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseProvider = context.watch<ExpenseProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final symbol = settingsProvider.currencySymbol;
    final monthTotal = expenseProvider.monthTotal;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Budget Manager'),
        backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFF0D9488),
      ),
      body: FutureBuilder<double?>(
        future: context.read<BudgetProvider>().getMonthlyBudget(_monthKey),
        builder: (context, snapshot) {
          final budget = snapshot.data;
          final used = monthTotal;
          final remaining = (budget ?? 0) - used;
          final isOver = remaining < 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isOver)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Budget exceeded by ${symbol}${NumberFormat('#,##0').format(-remaining)}. Consider adjusting your spending.',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                _buildMonthlyCard(
                  context,
                  isDark,
                  budget: budget,
                  used: used,
                  remaining: remaining,
                  isOver: isOver,
                  symbol: symbol,
                ),
                const SizedBox(height: 24),
                Text(
                  'Set Monthly Budget',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _monthlyController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Amount',
                          prefixText: '$symbol ',
                          filled: true,
                          fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () async {
                        final amount = double.tryParse(_monthlyController.text);
                        if (amount != null && amount > 0) {
                          await context.read<BudgetProvider>().setMonthlyBudget(_monthKey, amount);
                          setState(() {});
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Monthly budget updated'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0D9488),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      ),
                      child: const Text('Save'),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'Category Budgets (this month)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      ),
                ),
                const SizedBox(height: 12),
                _CategoryBudgetList(monthKey: _monthKey, isDark: isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthlyCard(
    BuildContext context,
    bool isDark, {
    required double? budget,
    required double used,
    required double remaining,
    required bool isOver,
    required String symbol,
  }) {
    final currencyFormat = NumberFormat.currency(locale: 'en_BD', symbol: symbol);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isOver
              ? [const Color(0xFFDC2626), const Color(0xFFEF4444)]
              : [const Color(0xFF0D9488), const Color(0xFF14B8A6)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isOver ? const Color(0xFFDC2626) : const Color(0xFF0D9488))
                .withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _monthKey,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Spent: ${currencyFormat.format(used)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (budget != null) ...[
            const SizedBox(height: 4),
            Text(
              'Budget: ${currencyFormat.format(budget)}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isOver
                  ? 'Exceeded by ${currencyFormat.format(-remaining)}'
                  : 'Remaining: ${currencyFormat.format(remaining)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          if (isOver)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'âš  Budget exceeded!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryBudgetList extends StatelessWidget {
  final String monthKey;
  final bool isDark;

  const _CategoryBudgetList({required this.monthKey, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final symbol = settingsProvider.currencySymbol;
    final categoryTotals = expenseProvider.categoryTotals;

    return FutureBuilder<Map<String, double>>(
      future: context.read<BudgetProvider>().getCategoryBudgets(monthKey),
      builder: (context, snapshot) {
        final budgets = snapshot.data ?? {};
        final categories = categoryProvider.categories;

        if (categories.isEmpty) {
          return const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('No categories')));
        }

        return Column(
          children: [
            ...categories.map((cat) {
              final spent = categoryTotals[cat.name] ?? 0;
              final budget = budgets[cat.name];
              final remaining = (budget ?? 0) - spent;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: Icon(cat.iconData, color: const Color(0xFF0D9488)),
                  title: Text(cat.name),
                  subtitle: budget != null
                      ? Text(
                          'Spent: $symbol${spent.toStringAsFixed(0)} / Budget: $symbol${budget.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: remaining < 0 ? const Color(0xFFDC2626) : null,
                          ),
                        )
                      : null,
                  trailing: budget != null
                      ? Text(
                          remaining >= 0 ? '$symbol${remaining.toStringAsFixed(0)} left' : 'Over',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: remaining < 0 ? const Color(0xFFDC2626) : const Color(0xFF0D9488),
                          ),
                        )
                      : TextButton(
                          onPressed: () => _showSetCategoryBudget(context, cat.name, monthKey),
                          child: const Text('Set'),
                        ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  void _showSetCategoryBudget(BuildContext context, String categoryName, String monthKey) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Budget for $categoryName', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final amount = double.tryParse(controller.text);
                if (amount != null && amount > 0) {
                  await ctx.read<BudgetProvider>().setCategoryBudget(
                        monthKey,
                        categoryName,
                        amount,
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
