import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';

/// MediBudget — Skeleton Loader / Shimmer Effect
/// Premium loading placeholders for content loading states
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const SkeletonLoader({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 8.0,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.grey800 : AppColors.grey200,
      highlightColor: isDark ? AppColors.grey700 : AppColors.grey100,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: isDark ? AppColors.grey800 : AppColors.grey200,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Card skeleton for list items
class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(
            height: 120,
            borderRadius: AppSpacing.radiusLg,
          ),
          SizedBox(height: AppSpacing.md),
          SkeletonLoader(
            width: 200,
            height: 16,
          ),
          SizedBox(height: AppSpacing.sm),
          SkeletonLoader(
            width: 140,
            height: 14,
          ),
        ],
      ),
    );
  }
}

/// List tile skeleton for settings-style lists
class ListTileSkeleton extends StatelessWidget {
  const ListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          SkeletonLoader(
            width: 44,
            height: 44,
            borderRadius: 12,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(width: 160, height: 14),
                SizedBox(height: AppSpacing.sm),
                SkeletonLoader(width: 100, height: 12),
              ],
            ),
          ),
          SkeletonLoader(width: 24, height: 24, borderRadius: 12),
        ],
      ),
    );
  }
}

/// Dashboard stat skeleton
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting skeleton
          const SkeletonLoader(width: 180, height: 20),
          const SizedBox(height: AppSpacing.xs),
          const SkeletonLoader(width: 240, height: 14),
          const SizedBox(height: AppSpacing.xl),

          // Stats row
          const Row(
            children: [
              Expanded(
                child: SkeletonLoader(
                  height: 100,
                  borderRadius: AppSpacing.radiusLg,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: SkeletonLoader(
                  height: 100,
                  borderRadius: AppSpacing.radiusLg,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Quick actions grid
          const SkeletonLoader(width: 140, height: 18),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: 8,
            itemBuilder: (context, index) => const SkeletonLoader(
              height: 80,
              borderRadius: AppSpacing.radiusMd,
            ),
          ),
        ],
      ),
    );
  }
}
