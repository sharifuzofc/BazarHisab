import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/theme_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/backup_provider.dart';
import '../services/settings_service.dart';
import '../models/expense.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../providers/expense_provider.dart';
import '../providers/category_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFF0D9488),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSection(context, isDark, [
            _SettingsTile(
              icon: Icons.dark_mode_rounded,
              iconColor: const Color(0xFF0D9488),
              title: 'Dark Mode',
              subtitle: 'Switch between light and dark theme',
              trailing: Switch(
                value: context.watch<ThemeProvider>().isDarkMode,
                onChanged: (v) => context.read<ThemeProvider>().setDarkMode(v),
                activeTrackColor: const Color(0xFF0D9488).withValues(alpha: 0.5),
              ),
            ),
            _SettingsTile(
              icon: Icons.currency_exchange_rounded,
              iconColor: const Color(0xFFD97706),
              title: 'Currency',
              subtitle: context.watch<SettingsProvider>().currencyCode,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showCurrencyPicker(context),
            ),
            _SettingsTile(
              icon: Icons.notifications_active_rounded,
              iconColor: const Color(0xFFEC4899),
              title: 'Expense reminders',
              subtitle: context.watch<SettingsProvider>().remindersEnabled
                  ? 'Daily reminder on'
                  : 'Daily reminder off',
              trailing: Switch(
                value: context.watch<SettingsProvider>().remindersEnabled,
                onChanged: (v) => context.read<SettingsProvider>().setRemindersEnabled(v),
                activeTrackColor: const Color(0xFF0D9488).withValues(alpha: 0.5),
              ),
            ),
            if (context.watch<AuthProvider>().isLoggedIn)
              _SettingsTile(
                icon: Icons.cloud_sync_rounded,
                iconColor: const Color(0xFF06B6D4),
                title: 'Backup to Google Drive',
                subtitle: context.watch<SettingsProvider>().backupSyncEnabled
                    ? 'Auto-backup on'
                    : 'Auto-backup off',
                trailing: Switch(
                  value: context.watch<SettingsProvider>().backupSyncEnabled,
                  onChanged: (v) => context.read<SettingsProvider>().setBackupSyncEnabled(v),
                  activeTrackColor: const Color(0xFF0D9488).withValues(alpha: 0.5),
                ),
              ),
            if (context.watch<AuthProvider>().isLoggedIn)
              _SettingsTile(
                icon: Icons.restore_rounded,
                iconColor: const Color(0xFF7C3AED),
                title: 'Restore from Google Drive',
                subtitle: 'Load backup from Drive',
                trailing: context.watch<BackupProvider>().isBackingUp
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right_rounded),
                onTap: context.watch<BackupProvider>().isBackingUp
                    ? null
                    : () => _restoreFromDrive(context),
              ),
            _SettingsTile(
              icon: Icons.delete_forever_rounded,
              iconColor: const Color(0xFFDC2626),
              title: 'Reset All Data',
              subtitle: 'Delete all expenses, categories & budgets',
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _confirmResetData(context),
            ),
            _SettingsTile(
              icon: Icons.privacy_tip_outlined,
              iconColor: const Color(0xFF64748B),
              title: 'Privacy policy',
              subtitle: 'View our privacy policy',
              trailing: const Icon(Icons.open_in_new),
              onTap: () => launchUrl(
                Uri.parse('https://sites.google.com/view/bazarhisab-privacy'),
                mode: LaunchMode.externalApplication,
              ),
            ),
            _SettingsTile(
              icon: Icons.info_outline_rounded,
              iconColor: const Color(0xFF7C3AED),
              title: 'About',
              subtitle: 'Bazar Hisab v$appVersion',
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Bazar Hisab',
                applicationVersion: appVersion,
                applicationIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF0D9488), size: 32),
                ),
                applicationLegalese: 'Smart Expense & Budget Manager – Daily expense tracking, budgets, and Google Drive backup. Offline-first; data stored locally.',
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, bool isDark, List<Widget> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(children: tiles),
    );
  }

  void _showCurrencyPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Select Currency', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
          ...SettingsService.supportedCurrencies.map((c) {
            final code = c['code']!;
            final name = c['name']!;
            final symbol = c['symbol']!;
            return ListTile(
              title: Text('$symbol $name'),
              subtitle: Text(code),
              onTap: () {
                context.read<SettingsProvider>().setCurrencyCode(code);
                Navigator.pop(ctx);
              },
            );
          }),
        ],
      ),
    );
  }

  void _restoreFromDrive(BuildContext context) async {
    final ok = await context.read<BackupProvider>().restoreFromDrive(context);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Data restored from Google Drive' : (context.read<BackupProvider>().lastError ?? 'Restore failed')),
          behavior: SnackBarBehavior.floating,
          backgroundColor: ok ? const Color(0xFF0D9488) : const Color(0xFFDC2626),
        ),
      );
    }
  }

  void _confirmResetData(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text(
          'This will permanently delete all expenses, categories, and budgets. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _resetAllData();
              if (context.mounted) {
                await context.read<ExpenseProvider>().refresh();
                await context.read<CategoryProvider>().load();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All data has been reset'), behavior: SnackBarBehavior.floating),
                );
              }
            },
            child: const Text('Reset', style: TextStyle(color: Color(0xFFDC2626))),
          ),
        ],
      ),
    );
  }

  Future<void> _resetAllData() async {
    final expenseBox = await Hive.openBox<Expense>('expenses');
    final catBox = await Hive.openBox<CategoryModel>('categories');
    final budgetBox = await Hive.openBox<BudgetModel>('budgets');
    await expenseBox.clear();
    await catBox.clear();
    await budgetBox.clear();
    final defaults = [
      CategoryModel(id: 'cat_1', name: 'Grocery', iconCodePoint: Icons.shopping_cart.codePoint, sortOrder: 0),
      CategoryModel(id: 'cat_2', name: 'Food', iconCodePoint: Icons.restaurant.codePoint, sortOrder: 1),
      CategoryModel(id: 'cat_3', name: 'Transport', iconCodePoint: Icons.directions_car.codePoint, sortOrder: 2),
      CategoryModel(id: 'cat_4', name: 'Medicine', iconCodePoint: Icons.medical_services.codePoint, sortOrder: 3),
      CategoryModel(id: 'cat_5', name: 'Bills', iconCodePoint: Icons.receipt_long.codePoint, sortOrder: 4),
      CategoryModel(id: 'cat_6', name: 'Other', iconCodePoint: Icons.category.codePoint, sortOrder: 5),
    ];
    for (final c in defaults) {
      await catBox.put(c.id, c);
    }
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 13)),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
