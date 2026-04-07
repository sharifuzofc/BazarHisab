import 'package:flutter/material.dart';
import '../services/budget_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _service = BudgetService();

  String get currentMonthKey =>
      BudgetService.monthKey(DateTime.now());

  Future<double?> getMonthlyBudget(String monthKey) =>
      _service.getMonthlyBudget(monthKey);

  Future<Map<String, double>> getCategoryBudgets(String monthKey) =>
      _service.getCategoryBudgets(monthKey);

  Future<void> setMonthlyBudget(String monthKey, double amount) async {
    await _service.setMonthlyBudget(monthKey, amount);
    notifyListeners();
  }

  Future<void> setCategoryBudget(String monthKey, String categoryName, double amount) async {
    await _service.setCategoryBudget(monthKey, categoryName, amount);
    notifyListeners();
  }
}
