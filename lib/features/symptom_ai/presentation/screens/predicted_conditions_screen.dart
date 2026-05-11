import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/config/router.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../reports/presentation/providers/reports_provider.dart';
import '../../../reports/domain/models/report_models.dart';
import '../../domain/models/symptom_models.dart';
import 'package:open_file/open_file.dart';

/// MediBudget — Predicted Conditions Analysis Report Screen
class PredictedConditionsScreen extends ConsumerWidget {
  final List<PredictedCondition> predictions;

  const PredictedConditionsScreen({super.key, required this.predictions});

  Future<void> _downloadReport(BuildContext context, WidgetRef ref) async {
    try {
      // 1. Generate PDF
      final file = await PdfService.generateSymptomReport([], predictions);
      
      // 2. Save to DB record
      await ref.read(reportsRepositoryProvider).saveReport(
        'AI Analysis: ${predictions.first.name}', 
        ReportType.symptom, 
        'PDF'
      );
      
      // 3. Open File
      await OpenFile.open(file.path);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report downloaded and saved to your history.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to download report: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () => _downloadReport(context, ref),
            tooltip: 'Download PDF',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Summary ──
            const Text(
              'Possible Conditions',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Based on your reported symptoms.',
              style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            ),
            const SizedBox(height: 24),

            // ── Primary Prediction Card ──
            if (predictions.isNotEmpty) ...[
              _ConditionDetailCard(condition: predictions.first, isPrimary: true),
              const SizedBox(height: AppSpacing.xl),
            ],

            // ── Other Possibilities ──
            if (predictions.length > 1) ...[
              Text(
                'Other Possibilities',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
              ),
              const SizedBox(height: 12),
              ...predictions.skip(1).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ConditionDetailCard(condition: p, isPrimary: false),
              )),
            ],

            const SizedBox(height: 24),

            // ── Recommended Specialist ──
            AppCard(
              variant: AppCardVariant.outlined,
              child: Row(
                children: [
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.medical_services_rounded, color: AppColors.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Recommended Specialist', style: TextStyle(fontSize: 13, color: Colors.grey)),
                        Text(predictions.first.recommendedSpecialist, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  AppButton(
                    text: 'Find',
                    variant: AppButtonVariant.ghost,
                    onPressed: () => context.push(AppRoutes.hospitalFinder),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // ── Next Steps ──
            AppButton(
              text: 'Estimate Treatment Cost',
              icon: Icons.calculate_rounded,
              onPressed: () => context.push(AppRoutes.costEstimation),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              text: 'Talk to a Doctor',
              icon: Icons.chat_bubble_outline_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () {},
            ),

            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}

class _ConditionDetailCard extends StatelessWidget {
  final PredictedCondition condition;
  final bool isPrimary;

  const _ConditionDetailCard({required this.condition, required this.isPrimary});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final severityColor = _getSeverityColor();

    return AppCard(
      variant: isPrimary ? AppCardVariant.elevated : AppCardVariant.outlined,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  condition.name,
                  style: TextStyle(fontSize: isPrimary ? 18 : 16, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: severityColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  '${(condition.probability * 100).toInt()}% Confidence',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: severityColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            condition.description,
            style: TextStyle(fontSize: 14, height: 1.5, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
          ),
          if (isPrimary && condition.recommendedTests.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Suggested Tests:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: condition.recommendedTests.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: isDark ? AppColors.grey800 : AppColors.grey100, borderRadius: BorderRadius.circular(20)),
                child: Text(t, style: const TextStyle(fontSize: 12)),
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Color _getSeverityColor() {
    switch (condition.severity) {
      case 'critical': return AppColors.error;
      case 'high': return AppColors.warning;
      default: return AppColors.success;
    }
  }
}
