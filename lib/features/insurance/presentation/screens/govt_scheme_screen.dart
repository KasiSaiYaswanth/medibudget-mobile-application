import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../cost_estimation/domain/models/cost_models.dart';
import '../../../cost_estimation/presentation/providers/cost_provider.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/skeleton_loader.dart';
import '../../../../core/utils/formatters.dart';

/// MediBudget — Govt Schemes Screen
class GovtSchemeScreen extends ConsumerWidget {
  const GovtSchemeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final costRepo = ref.watch(costRepositoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Government Schemes')),
      body: FutureBuilder<List<GovtScheme>>(
        future: costRepo.getEligibleSchemes({}),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoading();
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final schemes = snapshot.data ?? <GovtScheme>[];

          return CustomScrollView(
            slivers: [
              // ── Header ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Medical Assistance Schemes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Explore government benefits you might be eligible for.', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                    ],
                  ),
                ),
              ),

              // ── Eligibility Checker CTA ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: AppCard(
                    variant: AppCardVariant.elevated,
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.fact_check_rounded, color: AppColors.primary),
                            SizedBox(width: 12),
                            Text('Quick Eligibility Check', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Answer 3 simple questions to see which schemes you can claim.', style: TextStyle(fontSize: 13, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                        const SizedBox(height: 16),
                        AppButton(
                          text: 'Start Check', 
                          onPressed: () => context.push(AppRoutes.eligibilityCheck),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              // ── Schemes List ──
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final scheme = schemes[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _SchemeCard(scheme: scheme),
                      );
                    },
                    childCount: schemes.length,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemCount: 4,
      itemBuilder: (context, _) => const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: SkeletonLoader(height: 140, width: double.infinity),
      ),
    );
  }
}

class _SchemeCard extends StatelessWidget {
  final GovtScheme scheme;

  const _SchemeCard({required this.scheme});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      variant: AppCardVariant.outlined,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(scheme.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
              const Icon(Icons.verified_rounded, color: AppColors.success, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(scheme.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Max Coverage', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(Formatters.currencyCompact(scheme.coverageAmount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.secondary)),
                ],
              ),
              AppButton(
                text: 'View Details',
                variant: AppButtonVariant.ghost,
                isFullWidth: false,
                size: AppButtonSize.medium,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
