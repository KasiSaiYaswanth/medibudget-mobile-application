import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/insurance_provider.dart';

class FinalPayableScreen extends ConsumerWidget {
  const FinalPayableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insuranceState = ref.watch(insuranceNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final result = insuranceState.result;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Coverage Breakdown')),
        body: const Center(child: Text('No calculation data found.')),
      );
    }

    final coveragePercentage = ((result.finalCoverage / result.treatmentCost) * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Coverage Breakdown')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            // Provider Info Tags
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTag(result.providerName),
                const SizedBox(width: 8),
                _buildTag(result.policyType),
                const SizedBox(width: 8),
                _buildTag('${result.coveragePercent.toInt()}% Coverage'),
              ],
            ),
            const SizedBox(height: 24),

            // Limit Warning
            if (result.limitExceeded)
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Claim Limit Exceeded', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            'Your calculated coverage (${Formatters.currency(result.rawCoverage)}) exceeds your policy limit (${Formatters.currency(result.maxClaimLimit)}). Coverage is capped at the limit.',
                            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Big Numbers
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.05),
                      border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text('Insurance Covers', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(Formatters.currencyCompact(result.finalCoverage), style: const TextStyle(color: AppColors.primary, fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('$coveragePercentage% of total', style: TextStyle(color: AppColors.primary.withOpacity(0.7), fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.05),
                      border: Border.all(color: AppColors.error.withOpacity(0.1)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text('You Pay', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(Formatters.currencyCompact(result.patientPayable), style: const TextStyle(color: AppColors.error, fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('${100 - coveragePercentage}% of total', style: TextStyle(color: AppColors.error.withOpacity(0.7), fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Progress Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Coverage', style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text('$coveragePercentage%', style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: coveragePercentage / 100,
              backgroundColor: isDark ? AppColors.grey800 : AppColors.grey200,
              color: AppColors.primary,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 40),

            // Pie Chart
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 50,
                  sections: [
                    PieChartSectionData(
                      color: AppColors.primary,
                      value: result.finalCoverage,
                      title: '',
                      radius: 30,
                    ),
                    PieChartSectionData(
                      color: AppColors.error,
                      value: result.patientPayable,
                      title: '',
                      radius: 30,
                    ),
                    if (result.coPaymentAmount > 0)
                      PieChartSectionData(
                        color: Colors.orange,
                        value: result.coPaymentAmount,
                        title: '',
                        radius: 30,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Detailed Breakdown
            AppCard(
              variant: AppCardVariant.elevated,
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Detailed Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  const Divider(height: 1),
                  _Row(label: 'Total Treatment Cost', value: Formatters.currency(result.treatmentCost)),
                  if (result.deductibleAmount > 0) ...[
                    const Divider(height: 1),
                    _Row(label: 'Deductible (you pay first)', value: '- ${Formatters.currency(result.deductibleAmount)}', isMuted: true),
                  ],
                  const Divider(height: 1),
                  _Row(label: 'Coverage (${result.coveragePercent.toInt()}%)', value: Formatters.currency(result.rawCoverage)),
                  if (result.limitExceeded) ...[
                    const Divider(height: 1),
                    _Row(label: 'Capped at Policy Limit', value: Formatters.currency(result.maxClaimLimit), highlight: true),
                  ],
                  if (result.coPaymentAmount > 0) ...[
                    const Divider(height: 1),
                    _Row(label: 'Co-payment Deduction', value: '- ${Formatters.currency(result.coPaymentAmount)}', isMuted: true),
                  ],
                  const Divider(height: 1, thickness: 2),
                  _Row(label: 'Final Insurance Coverage', value: Formatters.currency(result.finalCoverage), isBold: true, color: AppColors.primary),
                  const Divider(height: 1),
                  _Row(label: 'Patient Out-of-Pocket', value: Formatters.currency(result.patientPayable), isBold: true, color: AppColors.error),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Status Message
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.grey800 : AppColors.grey100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.grey700 : AppColors.grey300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      coveragePercentage >= 80
                          ? "Great news! Your insurance covers most of the treatment cost."
                          : coveragePercentage >= 50
                              ? "Your insurance covers a significant portion. Consider checking government schemes for additional support."
                              : "Your out-of-pocket cost is significant. We recommend checking government schemes for additional coverage.",
                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 48),

            // Actions
            AppButton(
              text: 'Save for Later',
              variant: AppButtonVariant.outline,
              onPressed: () {},
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Share Report (PDF)',
              icon: Icons.picture_as_pdf_outlined,
              onPressed: () {},
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11)),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final bool isMuted;
  final bool highlight;
  final Color? color;

  const _Row({
    required this.label,
    required this.value,
    this.isBold = false,
    this.isMuted = false,
    this.highlight = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: highlight ? AppColors.error.withOpacity(0.05) : Colors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isMuted ? Colors.grey : (isDark ? Colors.white : Colors.black87),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: color ?? (isDark ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
