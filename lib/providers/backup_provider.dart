import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/backup_data_service.dart';
import '../services/drive_backup_service.dart';
import 'auth_provider.dart';
import 'settings_provider.dart';
import 'expense_provider.dart';
import 'category_provider.dart';
import 'budget_provider.dart';

class BackupProvider extends ChangeNotifier {
  final BackupDataService _backupData = BackupDataService();
  final DriveBackupService _driveBackup = DriveBackupService();
  bool _isBackingUp = false;
  String? _lastError;

  bool get isBackingUp => _isBackingUp;
  String? get lastError => _lastError;

  /// Call after expense add/update/delete when user is signed in and backup sync is on.
  Future<void> triggerBackupIfNeeded(
    BuildContext context,
  ) async {
    final auth = context.read<AuthProvider>();
    final settings = context.read<SettingsProvider>();
    if (!auth.isLoggedIn || !settings.backupSyncEnabled) return;

    final token = await auth.getAccessToken();
    if (token == null) return;

    _isBackingUp = true;
    _lastError = null;
    notifyListeners();

    try {
      final data = await _backupData.collectBackupData();
      await _driveBackup.uploadBackup(token, data);
      await settings.setBackupLastAt(DateTime.now().toIso8601String());
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isBackingUp = false;
      notifyListeners();
    }
  }

  /// Restore from Google Drive. Call from Settings when user taps Restore.
  Future<bool> restoreFromDrive(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) return false;

    final token = await auth.getAccessToken();
    if (token == null) return false;

    _isBackingUp = true;
    _lastError = null;
    notifyListeners();

    try {
      final data = await _driveBackup.restoreBackup(token);
      if (data == null) {
        _lastError = 'No backup found';
        return false;
      }
      await _backupData.applyRestoreData(data);
      if (context.mounted) {
        await context.read<ExpenseProvider>().refresh();
        await context.read<CategoryProvider>().load();
        await context.read<SettingsProvider>().load();
        context.read<BudgetProvider>().notifyListeners();
      }
      return true;
    } catch (e) {
      _lastError = e.toString();
      return false;
    } finally {
      _isBackingUp = false;
      notifyListeners();
    }
  }
}
