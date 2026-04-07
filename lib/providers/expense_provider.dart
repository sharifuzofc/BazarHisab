import 'dart:async';
import '../models/expense.dart';
import '../services/expense_service.dart';

/// Provider for managing expense state across the app
class ExpenseProvider {
  final ExpenseService _service = ExpenseService();
  final _expensesController = StreamController<List<Expense>>.broadcast();
  List<Expense> _allExpenses = [];
  String _searchQuery = '';
  String _filterType = 'all'; // all, today, week, month, custom
  DateTime? _customStart;
  DateTime? _customEnd;

  Stream<List<Expense>> get expensesStream => _expensesController.stream;
  List<Expense> get allExpenses => _allExpenses;

  ExpenseProvider() {
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    _allExpenses = await _service.getAllExpenses();
    _notify();
  }

  void _notify() {
    _expensesController.add(_getFilteredExpenses());
  }

  List<Expense> _getFilteredExpenses() {
    List<Expense> filtered = List.from(_allExpenses);

    // Apply date filter
    switch (_filterType) {
      case 'today':
        final now = DateTime.now();
        filtered = filtered.where((e) {
          return e.date.year == now.year &&
              e.date.month == now.month &&
              e.date.day == now.day;
        }).toList();
        break;
      case 'week':
        final now = DateTime.now();
        final start = now.subtract(Duration(days: now.weekday - 1));
        filtered = filtered.where((e) {
          final d = e.date;
          return !DateTime(d.year, d.month, d.day)
              .isBefore(DateTime(start.year, start.month, start.day)) &&
              !DateTime(d.year, d.month, d.day)
                  .isAfter(DateTime(now.year, now.month, now.day));
        }).toList();
        break;
      case 'month':
        final now = DateTime.now();
        filtered = filtered.where((e) {
          return e.date.year == now.year && e.date.month == now.month;
        }).toList();
        break;
      case 'custom':
        if (_customStart != null && _customEnd != null) {
          filtered = filtered.where((e) {
            final d = DateTime(e.date.year, e.date.month, e.date.day);
            return !d.isBefore(_customStart!) && !d.isAfter(_customEnd!);
          }).toList();
        }
        break;
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((e) {
        return e.itemName.toLowerCase().contains(q) ||
            e.note.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q);
      }).toList();
    }

    // Sort by date descending
    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  List<Expense> get filteredExpenses => _getFilteredExpenses();

  void setSearchQuery(String query) {
    _searchQuery = query;
    _notify();
  }

  void setFilter(String type, {DateTime? start, DateTime? end}) {
    _filterType = type;
    _customStart = start;
    _customEnd = end;
    _notify();
  }

  Future<void> addExpense(Expense expense) async {
    await _service.addExpense(expense);
    await _loadExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await _service.updateExpense(expense);
    await _loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    await _service.deleteExpense(id);
    await _loadExpenses();
  }

  Future<void> refresh() async => _loadExpenses();

  double get todayTotal {
    final now = DateTime.now();
    return _allExpenses
        .where((e) =>
            e.date.year == now.year &&
            e.date.month == now.month &&
            e.date.day == now.day)
        .fold(0, (sum, e) => sum + e.amount);
  }

  double get weekTotal {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: now.weekday - 1));
    return _allExpenses.where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      final s = DateTime(start.year, start.month, start.day);
      final n = DateTime(now.year, now.month, now.day);
      return !d.isBefore(s) && !d.isAfter(n);
    }).fold(0, (sum, e) => sum + e.amount);
  }

  double get monthTotal {
    final now = DateTime.now();
    return _allExpenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0, (sum, e) => sum + e.amount);
  }

  List<Expense> get recentExpenses {
    final sorted = List<Expense>.from(_allExpenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  Map<String, double> get categoryTotals =>
      _service.getExpensesByCategory(_allExpenses);

  /// Last 7 days total spending (index 0 = 6 days ago, 6 = today)
  List<double> get last7DaysTotals {
    final now = DateTime.now();
    final list = <double>[];
    for (int i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final total = _allExpenses
          .where((e) =>
              e.date.year == d.year &&
              e.date.month == d.month &&
              e.date.day == d.day)
          .fold(0.0, (sum, e) => sum + e.amount);
      list.add(total);
    }
    return list;
  }

  void dispose() {
    _expensesController.close();
  }
}
