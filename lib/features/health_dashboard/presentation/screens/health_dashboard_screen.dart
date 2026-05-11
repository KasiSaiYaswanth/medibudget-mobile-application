import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/config/router.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/health_provider.dart';

/// MediBudget — Health Dashboard Screen
/// Detailed tracking of health history, symptom records, and insurance usage
class HealthDashboardScreen extends ConsumerWidget {
  const HealthDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final historyAsync = ref.watch(healthHistoryProvider);
    final scoreAsync = ref.watch(healthScoreProvider);
    final savingsAsync = ref.watch(healthSavingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Health Tracker'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ── Health Score Header ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: AppCard(
                variant: AppCardVariant.gradient,
                gradient: AppColors.healthGradient,
                child: Row(
                  children: [
                    Container(
                      width: 60, height: 60,
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                      child: const Center(child: Icon(Icons.favorite_rounded, color: Colors.white, size: 30)),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Health Activity Score', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('Keep tracking to improve your insights', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                        ],
                      ),
                    ),
                    scoreAsync.when(
                      data: (score) => Text('${score.toInt()}%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                      loading: () => const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                      error: (_, __) => const Text('--', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Stats Row ──
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            sliver: SliverGrid(
              delegate: SliverChildListDelegate([
                historyAsync.when(
                  data: (history) => StatCard(
                    title: 'Symptoms', 
                    value: history.length.toString(), 
                    icon: Icons.monitor_heart_rounded, 
                    color: AppColors.primary,
                    onTap: () => context.push(AppRoutes.reports),
                  ),
                  loading: () => const StatCard(title: 'Symptoms', value: '...', icon: Icons.monitor_heart_rounded, color: AppColors.primary),
                  error: (_, __) => const StatCard(title: 'Symptoms', value: '!', icon: Icons.monitor_heart_rounded, color: AppColors.primary),
                ),
                savingsAsync.when(
                  data: (savings) => StatCard(
                    title: 'Savings', 
                    value: Formatters.currency(savings), 
                    icon: Icons.savings_rounded, 
                    color: AppColors.success,
                    onTap: () => context.push(AppRoutes.medicineScanHistory),
                  ),
                  loading: () => const StatCard(title: 'Savings', value: '...', icon: Icons.savings_rounded, color: AppColors.success),
                  error: (_, __) => const StatCard(title: 'Savings', value: '!', icon: Icons.savings_rounded, color: AppColors.success),
                ),
              ]),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
            ),
          ),

          // ── History Section ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxl, AppSpacing.xl, AppSpacing.base),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text('Symptom History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                   TextButton(
                     onPressed: () {
                       ref.invalidate(healthHistoryProvider);
                       ref.invalidate(healthScoreProvider);
                       ref.invalidate(healthSavingsProvider);
                     }, 
                     child: const Text('Refresh'),
                   ),
                ],
              ),
            ),
          ),

          // ── Recent Activity List ──
          historyAsync.when(
            data: (history) {
              if (history.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: Center(child: Text('No health records found yet.')),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final record = history[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HistoryCard(
                          title: record.title,
                          date: record.date,
                          severity: record.severity,
                          onTap: () {
                            if (record.predictions.isNotEmpty) {
                              context.push(AppRoutes.predictedConditions, extra: record.predictions);
                            } else {
                              context.push(AppRoutes.aiChatbot, extra: 'Tell me about my symptoms from ${Formatters.dateShort(record.date)}');
                            }
                          },
                        ),
                      );
                    },
                    childCount: history.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, __) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Center(child: Text('Error: $e')),
              ),
            ),
          ),

          // ── Insurance Usage ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.base),
              child: Text('Insurance & Schemes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            sliver: SliverToBoxAdapter(
              child: ref.watch(userInsuranceProvider).when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const SizedBox(),
                data: (insurance) {
                  final hasInsurance = insurance != null;
                  return AppCard(
                    variant: AppCardVariant.outlined,
                    onTap: () => context.push(AppRoutes.govtSchemes),
                    child: Row(
                      children: [
                        Icon(
                          hasInsurance ? Icons.verified_user_rounded : Icons.gpp_bad_rounded, 
                          color: hasInsurance ? AppColors.secondary : Colors.grey, 
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasInsurance ? insurance['scheme_name'] ?? 'Active Policy' : 'No Active Insurance', 
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                hasInsurance 
                                  ? 'Coverage: ${Formatters.currency((insurance['coverage_amount'] as num?)?.toDouble() ?? 0)}' 
                                  : 'Check eligibility for govt schemes', 
                                style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const StatCard({
    super.key, 
    required this.title, 
    required this.value, 
    required this.icon, 
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AppCard(
      variant: AppCardVariant.elevated,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 20),
              ),
              if (onTap != null) const Icon(Icons.arrow_outward_rounded, size: 14, color: Colors.grey),
            ],
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          Text(title, style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.grey, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final String title;
  final DateTime date;
  final String severity;
  final VoidCallback onTap;

  const _HistoryCard({required this.title, required this.date, required this.severity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AppCard(
      variant: AppCardVariant.elevated,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: _getSeverityColor().withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.history_rounded, color: _getSeverityColor()),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(Formatters.dateShort(date), style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: _getSeverityColor().withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
            child: Text(severity.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _getSeverityColor())),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor() {
    switch (severity) {
      case 'mild': return AppColors.success;
      case 'moderate': return AppColors.warning;
      case 'severe': return AppColors.error;
      default: return AppColors.primary;
    }
  }
}
