import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/config/router.dart';
import '../../../../core/shared/widgets/app_logo.dart';

/// MediBudget — Welcome Screen
/// First screen users see after splash — premium hero layout with CTA
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background Gradient ──
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [const Color(0xFF0B1120), const Color(0xFF0D1B3E)]
                    : [const Color(0xFFE8F0FE), AppColors.white],
              ),
            ),
          ),

          // ── Decorative Blobs ──
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), shape: BoxShape.circle),
            ),
          ).animate().fadeIn(duration: 1.seconds).scale(begin: const Offset(0.5, 0.5)),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // ── Hero Illustration Area ──
                  Center(
                    child: Container(
                      width: size.width * 0.75,
                      height: size.width * 0.75,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary.withOpacity(0.08),
                            AppColors.secondary.withOpacity(0.08),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                           BoxShadow(color: AppColors.primary.withOpacity(0.05), blurRadius: 40, spreadRadius: 10),
                        ],
                      ),
                      child: const Center(
                        child: Logo(variant: LogoVariant.full, size: 180),
                      ),
                    ),
                  ).animate().fadeIn(duration: 800.ms).scale(curve: Curves.elasticOut, duration: 1200.ms),

                  const Spacer(flex: 1),

                  // ── Welcome Text ──
                  Column(
                    children: [
                      Text(
                        'Welcome to\n${AppStrings.appName}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: -1.0,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                      const SizedBox(height: 16),
                      Text(
                        'Your personal healthcare cost advisor.\nEstimate costs, check symptoms, and find care.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          fontWeight: FontWeight.w400,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ).animate().fadeIn(delay: 600.ms),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // ── CTA Buttons ──
                  Column(
                    children: [
                      AppButton(
                        text: AppStrings.getStarted,
                        onPressed: () => context.go(AppRoutes.onboarding),
                        trailingIcon: Icons.arrow_forward_rounded,
                      ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5),
                      const SizedBox(height: 12),
                      AppButton(
                        text: 'Sign In to your account',
                        variant: AppButtonVariant.ghost,
                        onPressed: () => context.go(AppRoutes.login),
                      ).animate().fadeIn(delay: 1000.ms),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
