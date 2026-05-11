import 'dart:ui';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';

/// MediBudget — Premium Card Widget
/// Supports default, elevated, outlined, gradient, and glass variants
enum AppCardVariant { flat, elevated, outlined, gradient, glass }

class AppCard extends StatelessWidget {
  final Widget child;
  final AppCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final LinearGradient? gradient;
  final BorderRadius? borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.flat,
    this.padding,
    this.margin,
    this.onTap,
    this.width,
    this.height,
    this.gradient,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.cardRadius);

    Widget cardContent = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: _getBackgroundColor(isDark),
        gradient: variant == AppCardVariant.gradient
            ? (gradient ?? AppColors.primaryGradient)
            : null,
        borderRadius: radius,
        border: _getBorder(isDark),
        boxShadow: _getShadow(isDark),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            highlightColor: AppColors.primary.withOpacity(0.05),
            splashColor: AppColors.primary.withOpacity(0.1),
            borderRadius: radius,
            child: Padding(
              padding: padding ?? const EdgeInsets.all(AppSpacing.base),
              child: child,
            ),
          ),
        ),
      ),
    );

    if (variant == AppCardVariant.glass) {
      return ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }

  Color? _getBackgroundColor(bool isDark) {
    switch (variant) {
      case AppCardVariant.flat:
      case AppCardVariant.outlined:
        return isDark ? AppColors.cardDark : AppColors.cardLight;
      case AppCardVariant.elevated:
        return isDark ? const Color(0xFF1E293B) : AppColors.white;
      case AppCardVariant.gradient:
        return null;
      case AppCardVariant.glass:
        return isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.white.withOpacity(0.6);
    }
  }

  Border? _getBorder(bool isDark) {
    switch (variant) {
      case AppCardVariant.outlined:
        return Border.all(
          color: isDark ? const Color(0xFF334155) : AppColors.grey200,
          width: 0.8,
        );
      case AppCardVariant.glass:
        return Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.3),
          width: 1,
        );
      case AppCardVariant.elevated:
        if (isDark) return Border.all(color: Colors.white.withOpacity(0.05));
        return null;
      default:
        return null;
    }
  }

  List<BoxShadow>? _getShadow(bool isDark) {
    switch (variant) {
      case AppCardVariant.elevated:
        return [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.4)
                : Colors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ];
      case AppCardVariant.glass:
        return [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ];
      default:
        return null;
    }
  }
}

/// Generic quick action used on dashboard
class QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const QuickActionCard({
    super.key,
    required this.icon,
    required this.label,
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(isDark ? 0.2 : 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              letterSpacing: -0.2,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Stat card for health dashboard
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      variant: AppCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(isDark ? 0.2 : 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
