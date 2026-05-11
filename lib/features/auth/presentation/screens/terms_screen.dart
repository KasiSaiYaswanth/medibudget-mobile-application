import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';

/// MediBudget — Terms of Service Screen
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Terms of Service', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Text('Effective Date: April 2026', style: TextStyle(fontSize: 13, color: Colors.grey)),
            SizedBox(height: 24),
            Text('By using MediBudget, you agree to these terms. MediBudget provides healthcare cost estimations and symptom guidance for informational purposes. Our service is not a substitute for professional medical advice. Users must be 18+ to create an account. You are responsible for maintaining account security. We reserve the right to modify or discontinue features. Cost estimates are approximations and may vary from actual hospital charges.', style: TextStyle(fontSize: 14, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
