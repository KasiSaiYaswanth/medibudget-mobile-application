import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_spacing.dart';

/// MediBudget — About Screen
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))]),
              child: const Center(child: Text('M', style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold))),
            ),
            const SizedBox(height: 24),
            const Text(AppStrings.appName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Version 1.0.0', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 40),
            Text(
              'MediBudget is an enterprise-grade healthcare platform dedicated to transparency in medical costs. Leveraging AI for symptom triage and comprehensive database mapping for Indian health schemes, we empower patients with the intelligence they need for better care.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.6, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            ),
            const SizedBox(height: 48),
            const Divider(),
            const _LinkTile(title: 'Website', value: 'www.medibudget.in'),
            const _LinkTile(title: 'Privacy Policy', value: 'View'),
            const _LinkTile(title: 'Open Source Licenses', value: 'View'),
            const SizedBox(height: 40),
            const Text('© 2026 MediBudget Inc. All rights reserved.', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final String title, value;
  const _LinkTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(title, style: const TextStyle(fontSize: 14)), trailing: Text(value, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)), contentPadding: EdgeInsets.zero);
  }
}
