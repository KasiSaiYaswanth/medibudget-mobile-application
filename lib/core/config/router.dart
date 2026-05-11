import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Feature screens — will be filled in as modules are built
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/symptom_ai/domain/models/symptom_models.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/mfa_verification_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/auth/presentation/screens/delete_account_screen.dart';
import '../../features/auth/presentation/screens/privacy_policy_screen.dart';
import '../../features/auth/presentation/screens/terms_screen.dart';
import '../../features/auth/presentation/screens/medical_disclaimer_screen.dart';
import '../../features/dashboard/presentation/screens/main_shell.dart';
import '../../features/dashboard/presentation/screens/home_screen.dart';
import '../../features/dashboard/presentation/screens/profile_screen.dart';
import '../../features/dashboard/presentation/screens/edit_profile_screen.dart';
import '../../features/dashboard/presentation/screens/settings_screen.dart';
import '../../features/auth/presentation/screens/security_settings_screen.dart';
import '../../features/dashboard/presentation/screens/notification_settings_screen.dart';
import '../../features/dashboard/presentation/screens/help_support_screen.dart';
import '../../features/dashboard/presentation/screens/notifications_screen.dart';
import '../../features/symptom_ai/presentation/screens/symptom_input_screen.dart';
import '../../features/symptom_ai/presentation/screens/ai_chatbot_screen.dart';
import '../../features/symptom_ai/presentation/screens/predicted_conditions_screen.dart';
import '../../features/symptom_ai/presentation/screens/emergency_trigger_screen.dart';
import '../../features/cost_estimation/presentation/screens/cost_main_screen.dart';
import '../../features/cost_estimation/presentation/screens/hospital_finder_screen.dart';
import '../../features/cost_estimation/presentation/screens/cost_breakdown_screen.dart';
import '../../features/cost_estimation/presentation/screens/recommended_hospitals_screen.dart';
import '../../features/cost_estimation/domain/models/cost_models.dart';
import '../../features/insurance/presentation/screens/insurance_calculator_screen.dart';
import '../../features/insurance/presentation/screens/govt_scheme_screen.dart';
import '../../features/insurance/presentation/screens/eligibility_check_screen.dart';
import '../../features/insurance/presentation/screens/final_payable_screen.dart';
import '../../features/medicine_scanner/presentation/screens/scanner_screen.dart';
import '../../features/medicine_scanner/presentation/screens/medicine_scanner_landing_screen.dart';
import '../../features/medicine_scanner/presentation/screens/medicine_details_screen.dart';
import '../../features/medicine_scanner/presentation/screens/medicine_search_results_screen.dart';
import '../../features/medicine_scanner/presentation/screens/scan_history_screen.dart';
import '../../features/health_dashboard/presentation/screens/health_dashboard_screen.dart';
import '../../features/emergency/presentation/screens/emergency_mode_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/advanced/presentation/screens/about_screen.dart';
import '../../features/advanced/presentation/screens/faq_screen.dart';
import '../../features/advanced/presentation/screens/feedback_screen.dart';
import '../../features/medicine_scanner/presentation/screens/medicine_guide_screen.dart';
import '../../features/medicine_scanner/presentation/screens/disease_guide_details_screen.dart';
import '../../features/medicine_scanner/presentation/providers/medicine_guide_provider.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

/// MediBudget — Application Router (go_router)
/// Defines all routes and navigation structure

import 'routes.dart';

export 'routes.dart';

// ── Navigator Keys ──
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

// ── Router Provider ──
final routerProvider = Provider<GoRouter>((ref) {
  // Watch auth state to trigger redirects
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final status = authState.status;
      final path = state.uri.path;

      // Public paths that don't require auth
      final isAuthPath = path == AppRoutes.login || 
                         path == AppRoutes.signup || 
                         path == AppRoutes.welcome || 
                         path == AppRoutes.onboarding ||
                         path == AppRoutes.splash;

      if (status == AuthStatus.loading) return null;

      // If authenticated and trying to access auth screens, go home
      if (status == AuthStatus.authenticated) {
        if (isAuthPath) return AppRoutes.home;
        return null;
      }

      // If unauthenticated and trying to access protected screens, go welcome
      if (status == AuthStatus.unauthenticated) {
        if (!isAuthPath) return AppRoutes.welcome;
        return null;
      }

      return null;
    },
    routes: [
      // ── Auth & Onboarding ──
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        builder: (context, state) {
          final email = state.extra as String?;
          return OtpVerificationScreen(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.mfaVerification,
        builder: (context, state) => const MfaVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacyPolicy,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: AppRoutes.medicalDisclaimer,
        builder: (context, state) => const MedicalDisclaimerScreen(),
      ),

      // ── Main App Shell (Bottom Navigation) ──
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.healthDashboard,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HealthDashboardScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.reports,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ReportsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),

      // ── Profile & Settings ──
      GoRoute(
        path: AppRoutes.editProfile,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.securitySettings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SecuritySettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.helpSupport,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),

      // ── Symptom AI ──
      GoRoute(
        path: AppRoutes.symptomInput,
        builder: (context, state) => const SymptomInputScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiChatbot,
        builder: (context, state) {
          final message = state.extra as String?;
          return AiChatbotScreen(initialMessage: message);
        },
      ),
      GoRoute(
        path: AppRoutes.predictedConditions,
        builder: (context, state) {
          final predictions = state.extra as List<PredictedCondition>;
          return PredictedConditionsScreen(predictions: predictions);
        },
      ),
      GoRoute(
        path: AppRoutes.emergencyTrigger,
        builder: (context, state) => EmergencyTriggerScreen(symptomName: state.extra as String? ?? 'General Emergency'),
      ),

      // ── Cost Estimation ──
      GoRoute(
        path: AppRoutes.costEstimation,
        builder: (context, state) {
          final condition = state.extra as String?;
          return CostMainScreen(initialCondition: condition);
        },
      ),
      GoRoute(
        path: AppRoutes.hospitalFinder,
        builder: (context, state) => const HospitalFinderScreen(),
      ),
      GoRoute(
        path: AppRoutes.costBreakdown,
        builder: (context, state) => const CostBreakdownScreen(),
      ),
      GoRoute(
        path: AppRoutes.recommendedHospitals,
        builder: (context, state) => RecommendedHospitalsScreen(estimate: state.extra as EstimationResult),
      ),

      // ── Insurance & Govt Schemes ──
      GoRoute(
        path: AppRoutes.insuranceCalculator,
        builder: (context, state) => const InsuranceCalculatorScreen(),
      ),
      GoRoute(
        path: AppRoutes.govtSchemes,
        builder: (context, state) => const GovtSchemeScreen(),
      ),
      GoRoute(
        path: AppRoutes.eligibilityCheck,
        builder: (context, state) => const EligibilityCheckScreen(),
      ),
      GoRoute(
        path: AppRoutes.finalPayable,
        builder: (context, state) => const FinalPayableScreen(),
      ),

      GoRoute(
        path: AppRoutes.medicineScanner,
        builder: (context, state) => const MedicineScannerLandingScreen(),
      ),
      GoRoute(
        path: AppRoutes.medicineScannerCamera,
        builder: (context, state) => const ScannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.medicineDetails,
        builder: (context, state) => const MedicineDetailsScreen(),
      ),
      GoRoute(
        path: AppRoutes.medicineSearchResults,
        builder: (context, state) => const MedicineSearchResultsScreen(),
      ),
      GoRoute(
        path: AppRoutes.medicineScanHistory,
        builder: (context, state) => const ScanHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.medicineGuide,
        builder: (context, state) => const MedicineGuideScreen(),
      ),
      GoRoute(
        path: AppRoutes.diseaseGuideDetails,
        builder: (context, state) {
          final guide = state.extra as DiseaseGuide;
          return DiseaseGuideDetailsScreen(guide: guide);
        },
      ),

      // ── Emergency ──
      GoRoute(
        path: AppRoutes.emergencyMode,
        builder: (context, state) => const EmergencyModeScreen(),
      ),

      // ── Advanced ──
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.faq,
        builder: (context, state) => const FaqScreen(),
      ),
      GoRoute(
        path: AppRoutes.feedback,
        builder: (context, state) => const FeedbackScreen(),
      ),
    ],
  );
});
