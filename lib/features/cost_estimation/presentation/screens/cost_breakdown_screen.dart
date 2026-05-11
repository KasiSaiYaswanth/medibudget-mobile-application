import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/config/router.dart';
import '../providers/cost_provider.dart';

import '../../../../core/services/pdf_service.dart';
import '../../../reports/presentation/providers/reports_provider.dart';
import '../../../reports/domain/models/report_models.dart';
import 'package:open_file/open_file.dart';

class CostBreakdownScreen extends ConsumerWidget {
  const CostBreakdownScreen({super.key});

  Future<void> _downloadPdf(BuildContext context, WidgetRef ref, dynamic estimate) async {
    try {
      final file = await PdfService.generateCostReport(estimate);
      
      await ref.read(reportsRepositoryProvider).saveReport(
        'Cost Estimate: ${estimate.condition}', 
        ReportType.cost, 
        'PDF'
      );
      
      await OpenFile.open(file.path);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to download PDF: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(costNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.estimate == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cost Breakdown')),
        body: const Center(child: Text('No data found.')),
      );
    }

    final estimate = state.estimate!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cost Breakdown'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () => _downloadPdf(context, ref, estimate),
            tooltip: 'Download PDF',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        estimate.condition,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          const SizedBox(width: 4),
                          Text(
                            estimate.city,
                            style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.local_hospital, size: 14, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          const SizedBox(width: 4),
                          Text(
                            estimate.hospitalType,
                            style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (estimate.isOfflineEstimate)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Offline Mode', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // Total Cost Card
            AppCard(
              variant: AppCardVariant.gradient,
              gradient: AppColors.primaryGradient,
              child: Column(
                children: [
                  const Text('Estimated Total Cost', style: TextStyle(color: Colors.white, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(
                    Formatters.currency(estimate.total),
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Detailed Breakdown
            Text(
              'Cost Breakdown',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
            ),
            const SizedBox(height: 16),
            _buildCostRow('Doctor Consultation', estimate.consultation, Icons.person),
            _buildCostRow('Diagnostic Tests', estimate.tests, Icons.science),
            _buildCostRow('Medicines', estimate.medicines, Icons.medication),
            _buildCostRow('Surgery / Treatment', estimate.treatment, Icons.healing),

            const Divider(height: 48),

            // Recommendations
            if (estimate.recommendedTests.isNotEmpty) ...[
              const Text('Recommended Tests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: estimate.recommendedTests.map((t) => Chip(
                  label: Text(t, style: const TextStyle(fontSize: 12)),
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  side: BorderSide.none,
                )).toList(),
              ),
              const SizedBox(height: 24),
            ],

            if (estimate.recommendedMedicines.isNotEmpty) ...[
              const Text('Common Medicines', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: estimate.recommendedMedicines.map((m) => Chip(
                  label: Text(m, style: const TextStyle(fontSize: 12)),
                  backgroundColor: Colors.green.withOpacity(0.1),
                  side: BorderSide.none,
                )).toList(),
              ),
              const SizedBox(height: 32),
            ],

            // Actions
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Find Hospitals',
                    icon: Icons.local_hospital_rounded,
                    variant: AppButtonVariant.outline,
                    onPressed: () => context.push(AppRoutes.recommendedHospitals, extra: estimate),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Add Insurance',
                    icon: Icons.shield_rounded,
                    onPressed: () => context.push(AppRoutes.insuranceCalculator),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Check Govt Scheme Eligibility',
              icon: Icons.account_balance_rounded,
              variant: AppButtonVariant.ghost,
              onPressed: () => context.push(AppRoutes.govtSchemes),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostRow(String title, double amount, IconData icon) {
    if (amount <= 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.grey100, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
          Text(Formatters.currency(amount), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
