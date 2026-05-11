import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../constants/app_typography.dart';

/// MediBudget — Premium Reusable Button
/// Supports primary, secondary, outline, ghost, and emergency variants
enum AppButtonVariant { primary, secondary, outline, ghost, emergency }
enum AppButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final IconData? trailingIcon;
  final LinearGradient? gradient;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.trailingIcon,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isFullWidth ? double.infinity : null,
      height: _getHeight(),
      decoration: _shouldUseGradient()
          ? BoxDecoration(
              gradient: gradient ?? AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              boxShadow: onPressed != null
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            )
          : null,
      child: Material(
        color: _shouldUseGradient() ? Colors.transparent : _getBackgroundColor(isDark),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: _getPaddingH(),
              vertical: 0,
            ),
            decoration: variant == AppButtonVariant.outline
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                      width: 1.5,
                    ),
                  )
                : null,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getTextColor(isDark),
                        ),
                      ),
                    )
                  : Row(
                      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: _getIconSize(), color: _getTextColor(isDark)),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Text(
                          text,
                          style: _getTextStyle().copyWith(color: _getTextColor(isDark)),
                        ),
                        if (trailingIcon != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Icon(trailingIcon, size: _getIconSize(), color: _getTextColor(isDark)),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  bool _shouldUseGradient() =>
      variant == AppButtonVariant.primary || variant == AppButtonVariant.emergency;

  double _getHeight() {
    switch (size) {
      case AppButtonSize.small:
        return AppSpacing.buttonSm;
      case AppButtonSize.medium:
        return AppSpacing.buttonMd;
      case AppButtonSize.large:
        return AppSpacing.buttonLg;
    }
  }

  double _getPaddingH() {
    switch (size) {
      case AppButtonSize.small:
        return AppSpacing.md;
      case AppButtonSize.medium:
        return AppSpacing.base;
      case AppButtonSize.large:
        return AppSpacing.xl;
    }
  }

  double _getIconSize() {
    switch (size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 18;
      case AppButtonSize.large:
        return 20;
    }
  }

  Color _getBackgroundColor(bool isDark) {
    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.primary;
      case AppButtonVariant.secondary:
        return isDark ? AppColors.cardDark : AppColors.primarySurface;
      case AppButtonVariant.outline:
      case AppButtonVariant.ghost:
        return Colors.transparent;
      case AppButtonVariant.emergency:
        return AppColors.emergency;
    }
  }

  Color _getTextColor(bool isDark) {
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.emergency:
        return AppColors.white;
      case AppButtonVariant.secondary:
        return isDark ? AppColors.primaryLight : AppColors.primary;
      case AppButtonVariant.outline:
      case AppButtonVariant.ghost:
        return isDark ? AppColors.primaryLight : AppColors.primary;
    }
  }

  TextStyle _getTextStyle() {
    switch (size) {
      case AppButtonSize.small:
        return AppTypography.buttonSmall;
      case AppButtonSize.medium:
        return AppTypography.buttonMedium;
      case AppButtonSize.large:
        return AppTypography.buttonLarge;
    }
  }
}
