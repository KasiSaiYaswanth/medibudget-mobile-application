import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Defines the variant of the MediBudget logo to display.
enum LogoVariant {
  /// Full logo (shield, wallet, and text)
  full,
  /// Icon only (usually circular clipped version of the logo for compact spaces)
  icon,
  /// Smaller compact version
  compact,
}

/// A unified, responsive logo component for the MediBudget application.
class Logo extends StatelessWidget {
  final LogoVariant variant;
  final double size;
  final bool animate;

  const Logo({
    super.key,
    this.variant = LogoVariant.full,
    this.size = 180,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;

    switch (variant) {
      case LogoVariant.icon:
        content = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A73E8).withOpacity(0.22),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.cover,
              alignment: const Alignment(0.0, -0.85),
              errorBuilder: (_, __, ___) => _errorFallback(size * 0.5),
            ),
          ),
        );
        break;

      case LogoVariant.compact:
        content = Image.asset(
          'assets/images/logo.png',
          width: size * 0.7,
          height: size * 0.7,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _errorFallback(size * 0.7),
        );
        break;

      case LogoVariant.full:
      default:
        content = Image.asset(
          'assets/images/logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _errorFallback(size),
        );
        break;
    }

    if (!animate) return content;

    return content
        .animate()
        .fadeIn(duration: 800.ms)
        .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack);
  }

  Widget _errorFallback(double iconSize) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
      child: Icon(Icons.health_and_safety_rounded, color: Colors.blue, size: iconSize),
    );
  }
}
