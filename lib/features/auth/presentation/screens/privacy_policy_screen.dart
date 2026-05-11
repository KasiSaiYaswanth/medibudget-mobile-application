import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';

/// MediBudget — Privacy Policy Screen
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy Policy', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Text('Last Updated: April 2026', style: TextStyle(fontSize: 13, color: Colors.grey)),
            SizedBox(height: 24),
            Text('1. Information We Collect', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('We collect information you provide directly, including: name, email, phone number, health symptoms, location data, insurance details, and medicine scan data. This information is used solely to provide healthcare cost estimation and medical guidance services.', style: TextStyle(fontSize: 14, height: 1.6)),
            SizedBox(height: 16),
            Text('2. How We Use Your Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('Your data is used to: provide symptom analysis and cost estimates, connect you with nearby hospitals, check insurance coverage and government scheme eligibility, and send health reminders. We never sell your data to third parties.', style: TextStyle(fontSize: 14, height: 1.6)),
            SizedBox(height: 16),
            Text('3. Data Security', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('All data is encrypted in transit (TLS/HTTPS) and at rest. We implement Row Level Security (RLS) so users can only access their own data. Biometric authentication and secure token storage protect your account.', style: TextStyle(fontSize: 14, height: 1.6)),
            SizedBox(height: 16),
            Text('4. Data Retention', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('We retain your data as long as your account is active. You may request deletion of your account and all associated data at any time through the app settings.', style: TextStyle(fontSize: 14, height: 1.6)),
            SizedBox(height: 16),
            Text('5. Contact Us', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('For privacy concerns, contact us at privacy@medibudget.in', style: TextStyle(fontSize: 14, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
