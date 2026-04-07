import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget_model.dart';

class BudgetService {
  static const String _boxName = 'budgets';

  Future<Box<BudgetModel>> get _box async =>
      await Hive.openBox<BudgetModel>(_boxName);

  static String monthKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';

  Future<void> setMonthlyBudget(String monthKey, double amount) async {
    final box = await _box;
    final id = '${monthKey}_total';
    await box.put(id, BudgetModel(id: id, monthKey: monthKey, categoryName: '', amount: amount));
  }

  Future<void> setCategoryBudget(String monthKey, String categoryName, double amount) async {
    final box = await _box;
    final id = '${monthKey}_$categoryName';
    await box.put(id, BudgetModel(id: id, monthKey: monthKey, categoryName: categoryName, amount: amount));
  }

  Future<double?> getMonthlyBudget(String monthKey) async {
    final box = await _box;
    for (final b in box.values) {
      if (b.monthKey == monthKey && b.categoryName.isEmpty) return b.amount;
    }
    return null;
  }

  Future<Map<String, double>> getCategoryBudgets(String monthKey) async {
    final box = await _box;
    final map = <String, double>{};
    for (final b in box.values) {
      if (b.monthKey == monthKey && b.categoryName.isNotEmpty) {
        map[b.categoryName] = b.amount;
      }
    }
    return map;
  }

  Future<BudgetModel?> getBudget(String id) async {
    final box = await _box;
    return box.get(id);
  }

  Future<void> deleteBudget(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Stream<Map<String, double>> watchMonthlyBudgets() async* {
    final box = await _box;
    yield _toMap(box.values);
    await for (final _ in box.watch()) {
      yield _toMap(box.values);
    }
  }

  Map<String, double> _toMap(Iterable<BudgetModel> values) {
    final map = <String, double>{};
    for (final b in values) {
      if (b.categoryName.isEmpty) {
        map[b.monthKey] = b.amount;
      }
    }
    return map;
  }
}
