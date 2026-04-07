import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsService _service = SettingsService();
  String _currencyCode = SettingsService.defaultCurrency;
  bool _backupSyncEnabled = true;
  String? _backupLastAt;
  bool _remindersEnabled = false;

  String get currencyCode => _currencyCode;
  String get currencySymbol => SettingsService.symbolFor(_currencyCode);
  bool get backupSyncEnabled => _backupSyncEnabled;
  String? get backupLastAt => _backupLastAt;
  bool get remindersEnabled => _remindersEnabled;

  SettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    _currencyCode = await _service.getCurrencyCode();
    _backupSyncEnabled = await _service.getBackupSyncEnabled();
    _backupLastAt = await _service.getBackupLastAt();
    _remindersEnabled = await _service.getRemindersEnabled();
    notifyListeners();
  }

  /// Reload from storage (e.g. after restore from backup).
  Future<void> load() async => _load();

  Future<void> setCurrencyCode(String code) async {
    await _service.setCurrencyCode(code);
    _currencyCode = code;
    notifyListeners();
  }

  Future<void> setBackupSyncEnabled(bool value) async {
    await _service.setBackupSyncEnabled(value);
    _backupSyncEnabled = value;
    notifyListeners();
  }

  Future<void> setBackupLastAt(String? value) async {
    await _service.setBackupLastAt(value);
    _backupLastAt = value;
    notifyListeners();
  }

  Future<void> setRemindersEnabled(bool value) async {
    await _service.setRemindersEnabled(value);
    _remindersEnabled = value;
    notifyListeners();
  }
}
