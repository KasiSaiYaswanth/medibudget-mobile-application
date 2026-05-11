import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/config/router.dart';
import '../providers/auth_provider.dart';

/// MediBudget — Security Settings Screen
/// Handles MFA, Biometrics, and Account Deletion (Google Play Compliance)
class SecuritySettingsScreen extends ConsumerWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          // ── Biometric Auth ──
          _SecuritySection(
            title: 'Biometric Security',
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Fingerprint / Face ID'),
                subtitle: const Text('Unlock app using biometrics'),
                value: user?.biometricEnabled ?? false,
                activeColor: AppColors.primary,
                onChanged: (val) => ref.read(authNotifierProvider.notifier).enableBiometric(val),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Multi-Factor Authentication ──
          _SecuritySection(
            title: 'Two-Step Verification',
            children: [
              _SecurityTile(
                icon: Icons.phonelink_lock_rounded,
                title: 'Authenticator App',
                subtitle: user?.mfaEnabled ?? false ? 'Enabled' : 'Disabled',
                trailing: Icon(
                  user?.mfaEnabled ?? false ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                  color: user?.mfaEnabled ?? false ? AppColors.success : AppColors.primary,
                ),
                onTap: () {
                  // TODO: Start MFA Enrollment flow
                },
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Account Management ──
          _SecuritySection(
            title: 'Account Actions',
            children: [
              _SecurityTile(
                icon: Icons.password_rounded,
                title: 'Change Password',
                onTap: () => context.push(AppRoutes.changePassword),
              ),
              _SecurityTile(
                icon: Icons.devices_rounded,
                title: 'Active Sessions',
                subtitle: 'Manage devices logged into your account',
                onTap: () {
                   // TODO: Implementation for active sessions list
                },
              ),
              const Divider(height: 32),
              _SecurityTile(
                icon: Icons.delete_forever_rounded,
                title: 'Delete Account',
                subtitle: 'Permanently remove all your healthcare data',
                isDestructive: true,
                onTap: () => context.push(AppRoutes.deleteAccount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SecuritySection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SecuritySection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _SecurityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SecurityTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: (isDestructive ? AppColors.error : AppColors.primary).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isDestructive ? AppColors.error : AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isDestructive ? AppColors.error : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
        ),
      ),
      subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 12)) : null,
      trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.grey700 : AppColors.grey400),
    );
  }
}
