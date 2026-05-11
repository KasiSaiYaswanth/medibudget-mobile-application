import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medibudget/features/auth/presentation/screens/login_screen.dart';
import 'package:medibudget/core/shared/widgets/app_button.dart';
import 'package:medibudget/core/shared/widgets/app_text_field.dart';

void main() {
  testWidgets('LoginScreen renders and elements function properly', (WidgetTester tester) async {
    // Build the LoginScreen within a ProviderScope and MaterialApp
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );

    // Verify UI elements are present
    expect(find.text('Login'), findsWidgets); // Appears in title and button
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);
    expect(find.byType(AppTextField), findsNWidgets(2)); // Email and Password fields

    // Verify Social Login Buttons are present
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Biometric'), findsOneWidget);

    // Verify Sign Up link
    expect(find.text('Sign Up'), findsOneWidget);

    // Test form validation (empty submission should trigger validators)
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    // Verify validation error messages appear
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // Test entering valid text
    await tester.enterText(find.widgetWithText(AppTextField, 'Email Address'), 'test@example.com');
    await tester.enterText(find.widgetWithText(AppTextField, 'Password'), 'securepassword123');
    await tester.pump();

    // Verify text was entered
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('securepassword123'), findsOneWidget);

    // Test password visibility toggle
    final obscureIcon = find.byIcon(Icons.visibility_off_outlined);
    expect(obscureIcon, findsOneWidget);
    await tester.tap(obscureIcon);
    await tester.pump();
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget); // Icon changed to visible

    // We cannot fully test GoRouter navigation or Supabase without mocks,
    // but this verifies the entire UI structure and functionality up to the submission point.
  });
}
