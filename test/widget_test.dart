import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bazar_hisab/main.dart';
import 'package:bazar_hisab/models/expense.dart';

void main() {
  setUpAll(() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ExpenseAdapter());
  });

  testWidgets('App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const BazarHisabApp());
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Bazar Hisab'), findsWidgets);
  });
}
