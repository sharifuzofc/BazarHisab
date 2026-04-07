import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import 'expense_service.dart';
import 'category_service.dart';

/// Builds backup JSON and applies restore from JSON.
class BackupDataService {
  final ExpenseService _expenseService = ExpenseService();
  final CategoryService _categoryService = CategoryService();

  Future<Map<String, dynamic>> collectBackupData() async {
    final expenses = await _expenseService.getAllExpenses();
    final categories = await _categoryService.getAll();
    final budgetBox = await Hive.openBox<BudgetModel>('budgets');
    final settingsBox = await Hive.openBox('settings');

    final budgetList = budgetBox.values.map((b) => {
      'id': b.id,
      'monthKey': b.monthKey,
      'categoryName': b.categoryName,
      'amount': b.amount,
    }).toList();

    final settingsMap = <String, dynamic>{};
    for (final key in settingsBox.keys) {
      settingsMap[key.toString()] = settingsBox.get(key);
    }

    final totalAmount = expenses.fold<double>(0, (s, e) => s + e.amount);
    final userStats = {
      'totalTransactions': expenses.length,
      'totalAmount': totalAmount,
      'lastBackupAt': DateTime.now().toIso8601String(),
    };

    return {
      'expenses': expenses.map((e) => {
        'id': e.id,
        'itemName': e.itemName,
        'amount': e.amount,
        'category': e.category,
        'date': e.date.toIso8601String(),
        'note': e.note,
        'paymentMethod': e.paymentMethod,
        'location': e.location,
      }).toList(),
      'categories': categories.map((c) => {
        'id': c.id,
        'name': c.name,
        'iconCodePoint': c.iconCodePoint,
        'sortOrder': c.sortOrder,
        if (c.colorValue != null) 'colorValue': c.colorValue,
      }).toList(),
      'budgets': budgetList,
      'settings': settingsMap,
      'userStatistics': userStats,
    };
  }

  Future<void> applyRestoreData(Map<String, dynamic> data) async {
    final expenseBox = await Hive.openBox<Expense>('expenses');
    final catBox = await Hive.openBox<CategoryModel>('categories');
    final budgetBox = await Hive.openBox<BudgetModel>('budgets');
    final settingsBox = await Hive.openBox('settings');

    await expenseBox.clear();
    await catBox.clear();
    await budgetBox.clear();

    final expenses = data['expenses'] as List<dynamic>? ?? [];
    for (final e in expenses) {
      final map = e as Map<String, dynamic>;
      final expense = Expense(
        id: map['id'] as String,
        itemName: map['itemName'] as String,
        amount: (map['amount'] as num).toDouble(),
        category: map['category'] as String,
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String? ?? '',
        paymentMethod: map['paymentMethod'] as String? ?? 'Cash',
        location: map['location'] as String? ?? '',
      );
      await expenseBox.put(expense.id, expense);
    }

    final categories = data['categories'] as List<dynamic>? ?? [];
    for (final c in categories) {
      final map = c as Map<String, dynamic>;
      final cat = CategoryModel(
        id: map['id'] as String,
        name: map['name'] as String,
        iconCodePoint: map['iconCodePoint'] as int,
        sortOrder: map['sortOrder'] as int? ?? 0,
        colorValue: map['colorValue'] as int?,
      );
      await catBox.put(cat.id, cat);
    }

    final budgets = data['budgets'] as List<dynamic>? ?? [];
    for (final b in budgets) {
      final map = b as Map<String, dynamic>;
      final budget = BudgetModel(
        id: map['id'] as String,
        monthKey: map['monthKey'] as String,
        categoryName: map['categoryName'] as String,
        amount: (map['amount'] as num).toDouble(),
      );
      await budgetBox.put(budget.id, budget);
    }

    final settings = data['settings'] as Map<String, dynamic>? ?? {};
    for (final entry in settings.entries) {
      await settingsBox.put(entry.key, entry.value);
    }
  }
}
