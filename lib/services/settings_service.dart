import 'package:hive_flutter/hive_flutter.dart';

class SettingsService {
  static const String _boxName = 'settings';
  static const String keyCurrency = 'currency_code';
  static const String keyBackupSync = 'backup_sync_enabled';
  static const String keyBackupLastAt = 'backup_last_at';
  static const String keyRemindersEnabled = 'expense_reminders_enabled';
  static const String defaultCurrency = 'BDT';

  Future<Box> get _box async => await Hive.openBox(_boxName);

  Future<String> getCurrencyCode() async {
    final box = await _box;
    return box.get(keyCurrency, defaultValue: defaultCurrency) as String;
  }

  Future<void> setCurrencyCode(String code) async {
    final box = await _box;
    await box.put(keyCurrency, code);
  }

  Future<bool> getBackupSyncEnabled() async {
    final box = await _box;
    return box.get(keyBackupSync, defaultValue: true) as bool;
  }

  Future<void> setBackupSyncEnabled(bool value) async {
    final box = await _box;
    await box.put(keyBackupSync, value);
  }

  Future<String?> getBackupLastAt() async {
    final box = await _box;
    return box.get(keyBackupLastAt) as String?;
  }

  Future<void> setBackupLastAt(String? value) async {
    final box = await _box;
    await box.put(keyBackupLastAt, value);
  }

  Future<bool> getRemindersEnabled() async {
    final box = await _box;
    return box.get(keyRemindersEnabled, defaultValue: false) as bool;
  }

  Future<void> setRemindersEnabled(bool value) async {
    final box = await _box;
    await box.put(keyRemindersEnabled, value);
  }

  static const List<Map<String, String>> supportedCurrencies = [
    {'code': 'BDT', 'symbol': '৳', 'name': 'Bangladeshi Taka'},
    {'code': 'USD', 'symbol': '\$', 'name': 'US Dollar'},
    {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
    {'code': 'INR', 'symbol': '₹', 'name': 'Indian Rupee'},
    {'code': 'GBP', 'symbol': '£', 'name': 'British Pound'},
  ];

  static String symbolFor(String code) {
    final c = supportedCurrencies.firstWhere(
      (e) => e['code'] == code,
      orElse: () => {'code': code, 'symbol': code, 'name': code},
    );
    return c['symbol'] ?? code;
  }
}
