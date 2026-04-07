import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/user_model.dart';

Future<void> initHive() async {
  await Hive.initFlutter();
  Hive.registerAdapter(ExpenseAdapter());
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(BudgetModelAdapter());
  Hive.registerAdapter(UserModelAdapter());
}
