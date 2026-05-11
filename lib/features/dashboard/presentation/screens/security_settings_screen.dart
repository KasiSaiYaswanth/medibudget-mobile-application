import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';

/// MediBudget — Security Settings Screen
class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _biometricEnabled = true;
  bool _mfaEnabled = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Security')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.base),
        children: [
          _SecurityCard(
            icon: Icons.fingerprint_rounded,
            title: 'Biometric Login',
            subtitle: 'Use Fingerprint or Face ID',
            trailing: Switch(
              value: _biometricEnabled,
              onChanged: (v) => setState(() => _biometricEnabled = v),
            ),
          ),
          const SizedBox(height: 12),
          _SecurityCard(
            icon: Icons.phonelink_lock_rounded,
            title: 'Two-Factor Auth (MFA)',
            subtitle: 'Extra layer of security',
            trailing: Switch(
              value: _mfaEnabled,
              onChanged: (v) => setState(() => _mfaEnabled = v),
            ),
          ),
          const SizedBox(height: 12),
          _SecurityCard(
            icon: Icons.password_rounded,
            title: 'Change Password',
            subtitle: 'Last updated 2 months ago',
            onTap: () {},
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              'Devices',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ),
          const _SecurityCard(
            icon: Icons.smartphone_rounded,
            title: 'iPhone 15 Pro (Current)',
            subtitle: 'Mumbai, India • Active now',
            trailing: Icon(Icons.check_circle, color: AppColors.success, size: 20),
          ),
          const SizedBox(height: 48),
          AppButton(
            text: 'Sign out of all other devices',
            variant: AppButtonVariant.ghost,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _SecurityCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SecurityCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
        trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded) : null),
      ),
    );
  }
}
