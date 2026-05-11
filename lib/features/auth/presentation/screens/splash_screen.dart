import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/config/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

import '../../../../core/services/security_service.dart';
import '../../../../core/shared/widgets/app_logo.dart';
/// MediBudget — Splash Screen
/// Premium animated splash with logo, brand reveal, and security sweeps.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;

  final _securityService = SecurityService();

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );

    _initializeLauncher();
  }

  void _initializeLauncher() async {
    // 1. Start animations sequentially for premium feel
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _textController.forward();

    // 2. Parallelize: Security Sweep + Auth Wait
    try {
      final results = await Future.wait([
        _securityService.enforceSecurity(),
        _waitForAuthInitialization(),
      ]);
      
      if (!mounted) return;

      final authState = ref.read(authNotifierProvider);
      final secureStorage = ref.read(secureStorageProvider);

      // 3. Navigation Decision
      if (authState.status == AuthStatus.authenticated) {
        final bioEnabled = await secureStorage.isBiometricEnabled();
        if (!mounted) return;
        
        if (bioEnabled) {
          final localAuth = await _securityService.authenticateWithBiometrics();
          if (!mounted) return;
          if (localAuth) {
            _navigateTo(AppRoutes.home);
          } else {
            await ref.read(authNotifierProvider.notifier).logout();
            _navigateTo(AppRoutes.welcome);
          }
        } else {
          _navigateTo(AppRoutes.home);
        }
      } else {
        _navigateTo(AppRoutes.welcome);
      }
    } catch (e) {
      if (mounted) {
        _showSecurityViolation(e.toString());
      }
    }
  }

  Future<void> _waitForAuthInitialization() async {
    // Wait until state is no longer 'loading'
    int retries = 0;
    while (ref.read(authNotifierProvider).status == AuthStatus.loading && retries < 50) {
      await Future.delayed(const Duration(milliseconds: 100));
      retries++;
    }
    // Minimal display time for brand awareness if auth was instant
    await Future.delayed(const Duration(milliseconds: 800));
  }

  void _navigateTo(String route) {
    if (!mounted) return;
    context.go(route);
  }

  void _showSecurityViolation(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Security Violation'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Logo ──
            AnimatedBuilder(
              animation: _logoController,
              builder: (context, _) => Opacity(
                opacity: _logoOpacity.value,
                child: Transform.scale(
                  scale: _logoScale.value,
                    child: const Logo(
                      variant: LogoVariant.icon,
                      size: 120,
                      animate: false,
                    ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── App Name ──
            AnimatedBuilder(
              animation: _textController,
              builder: (context, _) => Opacity(
                opacity: _textOpacity.value,
                child: Transform.translate(
                  offset: _textSlide.value,
                  child: Column(
                    children: [
                      Text(
                        AppStrings.appName,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.appTagline,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
