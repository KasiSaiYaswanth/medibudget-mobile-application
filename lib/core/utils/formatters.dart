import 'package:intl/intl.dart';

/// MediBudget — Formatters
/// Centralized formatting utilities for currency, dates, and text
class Formatters {
  Formatters._();

  // ── Currency ──
  static String currency(double amount, {String symbol = '₹'}) {
    final formatter = NumberFormat('#,##,###.##', 'en_IN');
    return '$symbol${formatter.format(amount)}';
  }

  static String currencyCompact(double amount, {String symbol = '₹'}) {
    if (amount >= 10000000) {
      return '$symbol${(amount / 10000000).toStringAsFixed(1)} Cr';
    } else if (amount >= 100000) {
      return '$symbol${(amount / 100000).toStringAsFixed(1)} L';
    } else if (amount >= 1000) {
      return '$symbol${(amount / 1000).toStringAsFixed(1)} K';
    }
    return currency(amount, symbol: symbol);
  }

  // ── Date & Time ──
  static String dateShort(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String dateLong(DateTime date) {
    return DateFormat('dd MMMM yyyy').format(date);
  }

  static String dateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  static String timeOnly(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  static String relative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return dateShort(date);
  }

  // ── Percentage ──
  static String percentage(double value, {int decimals = 1}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  // ── Phone ──
  static String phone(String number) {
    if (number.length == 10) {
      return '+91 ${number.substring(0, 5)} ${number.substring(5)}';
    }
    return number;
  }

  // ── Name ──
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) => word.isNotEmpty
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '')
        .join(' ');
  }

  static String initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, 2).toUpperCase();
  }

  // ── Medical ──
  static String severity(String level) {
    switch (level.toLowerCase()) {
      case 'mild':
        return '🟢 Mild';
      case 'moderate':
        return '🟡 Moderate';
      case 'severe':
        return '🟠 Severe';
      case 'emergency':
      case 'critical':
        return '🔴 Emergency';
      default:
        return level;
    }
  }

  /// Format dosage for medicine display
  static String dosage(String? form, String? strength) {
    if (form == null && strength == null) return 'N/A';
    return [form, strength].where((e) => e != null).join(' • ');
  }
}
