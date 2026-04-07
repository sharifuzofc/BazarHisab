import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';

/// Service for all database operations - add, update, delete, fetch expenses
class ExpenseService {
  static const String _boxName = 'expenses';

  Future<Box<Expense>> get _box async => await Hive.openBox<Expense>(_boxName);

  /// Add a new expense
  Future<void> addExpense(Expense expense) async {
    final box = await _box;
    await box.put(expense.id, expense);
  }

  /// Update an existing expense
  Future<void> updateExpense(Expense expense) async {
    final box = await _box;
    await box.put(expense.id, expense);
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  /// Get all expenses
  Future<List<Expense>> getAllExpenses() async {
    final box = await _box;
    return box.values.toList();
  }

  /// Get expenses stream for reactive updates
  Stream<List<Expense>> watchExpenses() async* {
    final box = await _box;
    yield box.values.toList();
    await for (final _ in box.watch()) {
      yield box.values.toList();
    }
  }

  /// Search expenses by keyword (item name or note)
  Future<List<Expense>> searchExpenses(String query) async {
    final all = await getAllExpenses();
    if (query.isEmpty) return all;
    final lowerQuery = query.toLowerCase();
    return all.where((e) {
      return e.itemName.toLowerCase().contains(lowerQuery) ||
          e.note.toLowerCase().contains(lowerQuery) ||
          e.category.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get expenses filtered by date range
  Future<List<Expense>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final all = await getAllExpenses();
    return all.where((e) {
      final date = DateTime(e.date.year, e.date.month, e.date.day);
      final startDate = DateTime(start.year, start.month, start.day);
      final endDate = DateTime(end.year, end.month, end.day);
      return !date.isBefore(startDate) && !date.isAfter(endDate);
    }).toList();
  }

  /// Get today's expenses
  Future<List<Expense>> getTodayExpenses() async {
    final now = DateTime.now();
    return getExpensesByDateRange(now, now);
  }

  /// Get this week's expenses
  Future<List<Expense>> getThisWeekExpenses() async {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: now.weekday - 1));
    return getExpensesByDateRange(start, now);
  }

  /// Get this month's expenses
  Future<List<Expense>> getThisMonthExpenses() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    return getExpensesByDateRange(start, now);
  }

  /// Get total amount from a list of expenses
  double getTotal(List<Expense> expenses) {
    return expenses.fold(0, (sum, e) => sum + e.amount);
  }

  /// Get expenses grouped by category
  Map<String, double> getExpensesByCategory(List<Expense> expenses) {
    final map = <String, double>{};
    for (final e in expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }
}
