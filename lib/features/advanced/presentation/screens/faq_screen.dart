import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

/// MediBudget — FAQ Screen
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final faqs = [
      {
        'q': 'How accurate are the cost estimates?',
        'a': 'Our estimates are based on anonymized historical billing data from thousands of hospitals. However, the final bill depends on specific hospital infrastructure, length of stay, and complications.'
      },
      {
        'q': 'Can I use MediBudget for medical emergencies?',
        'a': 'MediBudget has an Emergency Mode to help you find nearby trauma centers and call for help. However, always prioritize professional emergency services (112) in life-threatening situations.'
      },
      {
        'q': 'What government schemes are covered?',
        'a': 'We currently support Ayushman Bharat (PM-JAY), CGHS, state-specific health cards (like Mahatma Jyotiba Phule), and several employee insurance schemes.'
      },
      {
        'q': 'How does the medicine scanner work?',
        'a': 'The scanner uses Google ML Kit OCR to identify the primary salt in your medicine and then cross-references our database to find generic or cheaper substitutes with the same efficacy.'
      },
      {
        'q': 'Is my medical data shared with anyone?',
        'a': 'No. We use Row Level Security (RLS) on Supabase, meaning your records are only accessible to you. We do not sell your health data to third parties.'
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Frequently Asked Questions')),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.xl),
        itemCount: faqs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return ExpansionTile(
            title: Text(
              faqs[index]['q']!,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedAlignment: Alignment.topLeft,
            children: [
              Text(
                faqs[index]['a']!,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
