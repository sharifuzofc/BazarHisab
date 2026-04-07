import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 2)
class BudgetModel extends HiveObject {
  @HiveField(0)
  String id;

  /// Month key: "yyyy-MM"
  @HiveField(1)
  String monthKey;

  /// Category name, or empty string for monthly total budget
  @HiveField(2)
  String categoryName;

  @HiveField(3)
  double amount;

  BudgetModel({
    required this.id,
    required this.monthKey,
    required this.categoryName,
    required this.amount,
  });
}
