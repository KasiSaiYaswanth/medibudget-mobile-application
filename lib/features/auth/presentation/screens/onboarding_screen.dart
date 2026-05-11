import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/shared/widgets/app_logo.dart';
import '../../../../core/config/router.dart';

/// MediBudget — Onboarding Screen
/// Premium 3-step onboarding with shield logo, animated icons, proper routing.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingData> _items = [
    _OnboardingData(
      title: 'Know Your Cost\nBefore You Go',
      description:
          'Get accurate treatment cost estimates before visiting any hospital. Compare prices across facilities in your city.',
      icon: Icons.account_balance_wallet_rounded,
      accentColor: Color(0xFF2563EB),
      bgColor: Color(0xFF1E3A8A),
    ),
    _OnboardingData(
      title: 'AI-Powered Symptom\nIntelligence',
      description:
          'Describe your symptoms and our AI instantly identifies possible conditions with a preliminary health assessment.',
      icon: Icons.psychology_rounded,
      accentColor: Color(0xFF7C3AED),
      bgColor: Color(0xFF4C1D95),
    ),
    _OnboardingData(
      title: 'Scan, Compare\n& Save',
      description:
          'Scan medicines, check insurance coverage, and discover government schemes that can reduce your healthcare costs.',
      icon: Icons.qr_code_scanner_rounded,
      accentColor: Color(0xFF059669),
      bgColor: Color(0xFF064E3B),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // ── After last slide → Welcome screen (has Login + Get Started buttons)
      context.go(AppRoutes.welcome);
    }
  }

  void _skip() => context.go(AppRoutes.welcome);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final item = _items[_currentPage];

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header: Shield Logo + Skip ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Logo(variant: LogoVariant.icon, size: 48),
                  if (_currentPage < _items.length - 1)
                    TextButton(
                      onPressed: _skip,
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── PageView ────────────────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _items.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final data = _items[index];
                  return _OnboardingPage(data: data, screenWidth: size.width);
                },
              ),
            ),

            // ── Footer: Dots + Button ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_items.length, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.only(right: 6),
                        height: 6,
                        width: active ? 28 : 6,
                        decoration: BoxDecoration(
                          color: active ? item.accentColor : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),

                  // Primary action button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: item.accentColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPage == _items.length - 1 ? 'Get Started' : 'Next',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _currentPage == _items.length - 1
                                ? Icons.rocket_launch_rounded
                                : Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Individual page widget ─────────────────────────────────────────────────
class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;
  final double screenWidth;

  const _OnboardingPage({required this.data, required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // ── Illustration Container ──────────────────────────────────────
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    data.bgColor.withOpacity(0.6),
                    data.bgColor.withOpacity(0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: data.accentColor.withOpacity(0.2)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Pulsing icon circle ──
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: data.accentColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(data.icon, size: 56, color: data.accentColor),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(
                        begin: const Offset(1.0, 1.0),
                        end: const Offset(1.05, 1.05),
                        duration: 2000.ms,
                        curve: Curves.easeInOut,
                      ),

                  const SizedBox(height: 32),

                  // ── Feature chips ──
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: _getChips(data.accentColor),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms)
                .slideY(begin: 0.1, curve: Curves.easeOut),
          ),

          const SizedBox(height: 28),

          // ── Text ──────────────────────────────────────────────────────────
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: -0.5,
                  ),
                ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.15),
                const SizedBox(height: 12),
                Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withOpacity(0.6),
                    height: 1.5,
                  ),
                ).animate().fadeIn(delay: 250.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _getChips(Color color) {
    final labels = {
      Icons.account_balance_wallet_rounded: ['Hospital Compare', 'Cost Estimator', 'Price Tracker'],
      Icons.psychology_rounded: ['AI Diagnosis', 'Symptom Checker', 'Health Reports'],
      Icons.qr_code_scanner_rounded: ['Medicine Scan', 'Insurance Check', 'Govt Schemes'],
    };
    final chips = labels[data.icon] ?? [];
    return chips
        .map(
          (label) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        )
        .toList();
  }
}

class _OnboardingData {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;

  const _OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
  });
}
