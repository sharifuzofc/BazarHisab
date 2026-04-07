import '../models/expense.dart';
import '../services/expense_service.dart';

/// Repository for expense data (clean architecture layer).
class ExpenseRepository {
  final ExpenseService _service = ExpenseService();

  Future<List<Expense>> getAll() => _service.getAllExpenses();
  Future<void> add(Expense expense) => _service.addExpense(expense);
  Future<void> update(Expense expense) => _service.updateExpense(expense);
  Future<void> delete(String id) => _service.deleteExpense(id);
}
