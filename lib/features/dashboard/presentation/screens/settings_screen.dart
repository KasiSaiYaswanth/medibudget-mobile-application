import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/config/router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/theme/theme_provider.dart';

/// MediBudget — Settings Screen
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.base),
        children: [
          _SettingsSection(title: 'Appearance', tiles: [
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Enable dark theme'),
              value: isDark,
              onChanged: (v) {
                ref.read(themeProvider.notifier).setTheme(v ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ]),
          _SettingsSection(title: 'Language', tiles: [
            ListTile(
              title: const Text('App Language'),
              subtitle: const Text('English (Default)'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                // Future: Open language picker
              },
            ),
          ]),
          _SettingsSection(title: 'Account', tiles: [
            ListTile(
              title: const Text('Change Password'),
              leading: const Icon(Icons.lock_outline),
              onTap: () => context.push(AppRoutes.changePassword),
            ),
            ListTile(
              title: const Text('Delete Account'),
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              textColor: AppColors.error,
              onTap: () => context.push(AppRoutes.deleteAccount),
            ),
            const Divider(),
            ListTile(
              title: const Text('Logout'),
              leading: const Icon(Icons.logout_rounded, color: AppColors.error),
              textColor: AppColors.error,
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout', style: TextStyle(color: AppColors.error))),
                    ],
                  ),
                );
                
                if (confirm == true) {
                  await ref.read(authNotifierProvider.notifier).logout();
                  if (context.mounted) context.go(AppRoutes.welcome);
                }
              },
            ),
          ]),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> tiles;
  const _SettingsSection({required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
        ),
        Card(child: Column(children: tiles)),
      ],
    );
  }
}
