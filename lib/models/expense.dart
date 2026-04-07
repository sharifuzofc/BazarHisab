import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String itemName;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String category;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String note;

  @HiveField(6)
  String paymentMethod;

  @HiveField(7)
  String location;

  Expense({
    required this.id,
    required this.itemName,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
    this.paymentMethod = 'Cash',
    this.location = '',
  });

  Expense copyWith({
    String? id,
    String? itemName,
    double? amount,
    String? category,
    DateTime? date,
    String? note,
    String? paymentMethod,
    String? location,
  }) {
    return Expense(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      location: location ?? this.location,
    );
  }
}
