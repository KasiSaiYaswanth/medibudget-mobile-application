import 'package:flutter/material.dart';

/// MediBudget Design System — Color Palette
/// Premium healthcare-grade color system with light & dark variants
class AppColors {
  AppColors._();

  // ── Primary Brand Colors ──
  static const Color primary = Color(0xFF0D6EFD);
  static const Color primaryLight = Color(0xFF4D94FF);
  static const Color primaryDark = Color(0xFF233B5A);
  static const Color primarySurface = Color(0xFFE3F2FD);

  // ── Secondary / Accent ──
  static const Color secondary = Color(0xFF1B5E20);
  static const Color secondaryLight = Color(0xFFE8F5E9);
  static const Color secondaryDark = Color(0xFF0D3D14);

  // ── Semantic / Status Colors ──
  static const Color success = Color(0xFF1B5E20);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFBAE17);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0D6EFD);
  static const Color infoLight = Color(0xFFE3F2FD);

  // ── Emergency ──
  static const Color emergency = Color(0xFFDC2626);
  static const Color emergencyGlow = Color(0x40DC2626);

  // ── Neutral Colors ──
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey800 = Color(0xFF1F2937);
  static const Color grey900 = Color(0xFF111827);

  // ── Light Theme Surface ──
  static const Color backgroundLight = Color(0xFFF7F9FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color secondaryBackgroundLight = Color(0xFFEDF2F7);
  static const Color accentLight = Color(0xFFE3F2FD);
  static const Color dividerLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textTertiaryLight = Color(0xFF94A3B8);

  // ── Dark Theme Surface ──
  static const Color backgroundDark = Color(0xFF0D1117);
  static const Color surfaceDark = Color(0xFF161B22);
  static const Color cardDark = Color(0xFF161B22);
  static const Color secondaryBackgroundDark = Color(0xFF1E2633);
  static const Color accentDark = Color(0xFF233B5A);
  static const Color dividerDark = Color(0xFF334155);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);

  // ── Premium Healthcare Palette (Dark) ──
  static const Color hospitalBackground = Color(0xFF081120);
  static const Color hospitalSurface = Color(0xFF101B2D);
  static const Color hospitalCard = Color(0xFF14243A);
  static const Color hospitalAccentBlue = Color(0xFF2D8CFF);
  static const Color hospitalAccentCyan = Color(0xFF00C2FF);
  static const Color hospitalSuccessGreen = Color(0xFF22C55E);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D6EFD), Color(0xFF233B5A)], // Brand Blue to Dark Blue
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)], // Brand Green
  );

  static const LinearGradient emergencyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDC2626), Color(0xFFB91C1C)], // Red
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF161B22), Color(0xFF0D1117)], // Dark Surface Gradient
  );

  static const LinearGradient healthGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B5E20), Color(0xFFE8F5E9)], // Success Green Gradient
  );

  // ── Glassmorphism ──
  static Color glassWhite = Colors.white.withOpacity(0.15);
  static Color glassBorder = Colors.white.withOpacity(0.2);
  static Color glassOverlay = Colors.black.withOpacity(0.05);
}
