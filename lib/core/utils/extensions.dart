import 'package:flutter/material.dart';

/// MediBudget — Dart Extensions
/// Convenience extensions on built-in types

// ── BuildContext Extensions ──
extension ContextExtensions on BuildContext {
  /// Get theme
  ThemeData get theme => Theme.of(this);

  /// Get color scheme
  ColorScheme get colorScheme => theme.colorScheme;

  /// Get text theme
  TextTheme get textTheme => theme.textTheme;

  /// Check if dark mode
  bool get isDark => theme.brightness == Brightness.dark;

  /// Screen dimensions
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Safe area padding
  EdgeInsets get safePadding => MediaQuery.of(this).padding;

  /// Show snackbar
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red[700] : null,
        duration: Duration(seconds: isError ? 4 : 2),
      ),
    );
  }

  /// Show success snackbar
  void showSuccess(String message) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green[700],
      ),
    );
  }

  /// Show loading dialog
  Future<void> showLoadingDialog({String message = 'Loading...'}) {
    return showDialog(
      context: this,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Text(message),
            ],
          ),
        ),
      ),
    );
  }
}

// ── String Extensions ──
extension StringExtensions on String {
  /// Capitalize first letter
  String get capitalizeFirst {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Is valid email
  bool get isValidEmail {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(this);
  }

  /// Is valid phone (Indian)
  bool get isValidPhone {
    return RegExp(r'^[6-9]\d{9}$').hasMatch(replaceAll(RegExp(r'[\s\-+]'), ''));
  }

  /// Truncate with ellipsis
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

// ── Number Extensions ──
extension NumberExtensions on num {
  /// Format as Indian currency
  String get toCurrency {
    if (this >= 10000000) {
      return '₹${(this / 10000000).toStringAsFixed(1)} Cr';
    } else if (this >= 100000) {
      return '₹${(this / 100000).toStringAsFixed(1)} L';
    } else if (this >= 1000) {
      return '₹${(this / 1000).toStringAsFixed(1)} K';
    }
    return '₹${toStringAsFixed(0)}';
  }

  /// Spacing widget
  SizedBox get h => SizedBox(height: toDouble());
  SizedBox get w => SizedBox(width: toDouble());
}

// ── DateTime Extensions ──
extension DateTimeExtensions on DateTime {
  /// Is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Age from date of birth
  int get age {
    final now = DateTime.now();
    int age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age;
  }
}

// ── List Extensions ──
extension ListExtensions<T> on List<T> {
  /// Safe element at index
  T? safeAt(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }
}
