import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/backup_provider.dart';
import '../services/user_service.dart';
import '../services/backup_data_service.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String privacyPolicyUrl =
      'https://sites.google.com/view/bazarhisab-privacy';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final backupProvider = context.watch<BackupProvider>();
    final symbol = settingsProvider.currencySymbol;
    final totalExpenses = expenseProvider.allExpenses.length;
    final totalSpent = expenseProvider.allExpenses.fold(0.0, (s, e) => s + e.amount);
    final backupStatus = auth.isLoggedIn && settingsProvider.backupSyncEnabled
        ? (settingsProvider.backupLastAt != null
            ? 'Last: ${settingsProvider.backupLastAt}'
            : 'Backup enabled')
        : (auth.isLoggedIn ? 'Turn on in Settings' : 'Sign in to backup');

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFF0D9488),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (auth.isLoggedIn) ...[
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: const Color(0xFF0D9488).withValues(alpha: 0.2),
                      backgroundImage: auth.photoUrl != null && auth.photoUrl!.isNotEmpty
                          ? NetworkImage(auth.photoUrl!)
                          : null,
                      child: auth.photoUrl == null || auth.photoUrl!.isEmpty
                          ? Text(
                              (auth.displayName ?? '?').isNotEmpty
                                  ? (auth.displayName!.substring(0, 1).toUpperCase())
                                  : '?',
                              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      auth.displayName ?? 'User',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      auth.email ?? '',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              FutureBuilder<String?>(
                future: UserService().getLocalUser().then((u) => u?.accountCreatedAt),
                builder: (context, snap) {
                  if (snap.data == null) return const SizedBox.shrink();
                  DateTime? dt;
                  try {
                    dt = DateTime.tryParse(snap.data!);
                  } catch (_) {}
                  if (dt == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Member since ${DateFormat.yMMM().format(dt)}',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
            ] else
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: const Color(0xFF0D9488).withValues(alpha: 0.2),
                      child: const Icon(Icons.person, size: 50),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Guest',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sign in to backup to Google Drive',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  _StatRow(
                    icon: Icons.receipt_long,
                    label: 'Total expenses recorded',
                    value: '$totalExpenses',
                  ),
                  const Divider(height: 24),
                  _StatRow(
                    icon: Icons.currency_exchange,
                    label: 'Total money spent',
                    value: '$symbol${NumberFormat('#,##0').format(totalSpent)}',
                  ),
                  const Divider(height: 24),
                  _StatRow(
                    icon: Icons.cloud_done,
                    label: 'Backup status',
                    value: backupStatus,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.settings_rounded, color: Color(0xFF0D9488)),
              title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Theme, currency, backup, reset'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            ListTile(
              leading: const Icon(Icons.file_download_rounded, color: Color(0xFF0D9488)),
              title: const Text('Export data', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Download backup JSON'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _exportData(context),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined, color: Color(0xFF0D9488)),
              title: const Text('Privacy policy', style: TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _openPrivacyPolicy(context),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            if (auth.isLoggedIn && settingsProvider.backupSyncEnabled) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: backupProvider.isBackingUp
                      ? null
                      : () async {
                          await context.read<BackupProvider>().triggerBackupIfNeeded(context);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Backup completed'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                  icon: backupProvider.isBackingUp
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload_rounded),
                  label: Text(backupProvider.isBackingUp ? 'Backing up...' : 'Backup now'),
                ),
              ),
            ],
            if (auth.isLoggedIn) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    await auth.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (r) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Log out'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Sign in with Google'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0D9488),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Future<void> _exportData(BuildContext context) async {
    try {
      final data = await BackupDataService().collectBackupData();
      final str = JsonEncoder.withIndent('  ').convert(data);
      // Show dialog with copy option or share intent would go here.
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Export data'),
            content: SelectableText(str, maxLines: 20),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  static void _openPrivacyPolicy(BuildContext context) {
    launchUrl(Uri.parse(privacyPolicyUrl), mode: LaunchMode.externalApplication).catchError((_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link'), behavior: SnackBarBehavior.floating),
        );
      }
      return false;
    });
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF0D9488), size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
