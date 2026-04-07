import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/category_provider.dart';
import '../providers/budget_provider.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToHistory;
  final VoidCallback? onNavigateToStatistics;
  final VoidCallback? onNavigateToBudget;
  final VoidCallback? onNavigateToCategories;

  const HomeScreen({
    super.key,
    this.onNavigateToHistory,
    this.onNavigateToStatistics,
    this.onNavigateToBudget,
    this.onNavigateToCategories,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ExpenseProvider _expenseProvider;

  @override
  void initState() {
    super.initState();
    _expenseProvider = context.read<ExpenseProvider>();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Bazar Hisab'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFF0D9488),
      ),
      body: StreamBuilder<List<Expense>>(
        stream: _expenseProvider.expensesStream,
        initialData: _expenseProvider.filteredExpenses,
        builder: (context, snapshot) {
          final todayTotal = _expenseProvider.todayTotal;
          final weekTotal = _expenseProvider.weekTotal;
          final monthTotal = _expenseProvider.monthTotal;
          final recentExpenses = _expenseProvider.recentExpenses;
          final symbol = context.watch<SettingsProvider>().currencySymbol;

          final budgetProvider = context.read<BudgetProvider>();
          return RefreshIndicator(
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 500));
            },
            color: const Color(0xFF0D9488),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryCards(context, todayTotal, weekTotal, monthTotal, symbol, isDark),
                  FutureBuilder<double?>(
                    future: budgetProvider.getMonthlyBudget(budgetProvider.currentMonthKey),
                    builder: (context, budgetSnap) {
                      final budget = budgetSnap.data;
                      if (budget == null || budget <= 0) return const SizedBox.shrink();
                      final remaining = budget - monthTotal;
                      final isOver = remaining < 0;
                      return Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: _SummaryCard(
                          title: 'Budget remaining',
                          amount: '$symbol${NumberFormat('#,##0').format(remaining)}',
                          icon: Icons.account_balance_wallet_rounded,
                          gradient: isOver
                              ? const [Color(0xFFDC2626), Color(0xFFEF4444)]
                              : const [Color(0xFF059669), Color(0xFF10B981)],
                          isDark: isDark,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  _buildQuickActions(context, isDark),
                  const SizedBox(height: 28),
                  _buildRecentTransactions(context, recentExpenses, symbol, isDark),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddExpense(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Expense'),
        backgroundColor: const Color(0xFF0D9488),
      ),
    );
  }

  Widget _buildSummaryCards(
    BuildContext context,
    double todayTotal,
    double weekTotal,
    double monthTotal,
    String symbol,
    bool isDark,
  ) {
    final format = NumberFormat.currency(locale: 'en_BD', symbol: symbol);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: "Today's Total",
                amount: format.format(todayTotal),
                icon: Icons.today_rounded,
                gradient: const [Color(0xFF0D9488), Color(0xFF14B8A6)],
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SummaryCard(
                title: "This Week",
                amount: format.format(weekTotal),
                icon: Icons.date_range_rounded,
                gradient: const [Color(0xFF7C3AED), Color(0xFFA78BFA)],
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SummaryCard(
          title: "This Month's Total",
          amount: format.format(monthTotal),
          icon: Icons.calendar_month_rounded,
          gradient: const [Color(0xFFD97706), Color(0xFFF59E0B)],
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.add_rounded,
                label: 'Add Expense',
                color: const Color(0xFF0D9488),
                isDark: isDark,
                onTap: () => _navigateToAddExpense(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.history_rounded,
                label: 'History',
                color: const Color(0xFF0D9488),
                isDark: isDark,
                onTap: widget.onNavigateToHistory ?? () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.bar_chart_rounded,
                label: 'Statistics',
                color: const Color(0xFFD97706),
                isDark: isDark,
                onTap: widget.onNavigateToStatistics ?? () {},
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.account_balance_wallet_rounded,
                label: 'Budget',
                color: const Color(0xFF7C3AED),
                isDark: isDark,
                onTap: widget.onNavigateToBudget ?? () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.category_rounded,
                label: 'Categories',
                color: const Color(0xFFEC4899),
                isDark: isDark,
                onTap: widget.onNavigateToCategories ?? () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentTransactions(
    BuildContext context,
    List<Expense> recentExpenses,
    String symbol,
    bool isDark,
  ) {
    final currencyFormat = NumberFormat.currency(locale: 'en_BD', symbol: symbol);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
            ),
            TextButton(
              onPressed: widget.onNavigateToHistory,
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (recentExpenses.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 56,
                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No expenses yet',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap + Add Expense to get started',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...recentExpenses.map((e) => _ExpenseTile(
                expense: e,
                currencyFormat: currencyFormat,
                isDark: isDark,
                onTap: () => _navigateToAddExpense(context, expense: e),
              )),
      ],
    );
  }

  void _navigateToAddExpense(BuildContext context, {Expense? expense}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(expense: expense),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final List<Color> gradient;
  final bool isDark;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.gradient,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final Expense expense;
  final NumberFormat currencyFormat;
  final bool isDark;
  final VoidCallback onTap;

  const _ExpenseTile({
    required this.expense,
    required this.currencyFormat,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cat = context.read<CategoryProvider>().getByName(expense.category);
    final icon = cat?.iconData ?? Icons.receipt_rounded;
    return Container(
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
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.15),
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
                      Text(
                        expense.itemName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${expense.category} • ${DateFormat.yMd().format(expense.date)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  currencyFormat.format(expense.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
