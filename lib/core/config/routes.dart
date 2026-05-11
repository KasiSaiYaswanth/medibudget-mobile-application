/// MediBudget — Route Names
/// Centralized route constants to avoid circular dependencies
class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String otpVerification = '/otp-verification';
  static const String mfaVerification = '/mfa-verification';
  static const String privacyPolicy = '/privacy-policy';
  static const String terms = '/terms';
  static const String medicalDisclaimer = '/medical-disclaimer';

  // Dashboard (bottom nav shell)
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String settings = '/settings';
  static const String securitySettings = '/settings/security';
  static const String notificationSettings = '/settings/notifications';
  static const String helpSupport = '/help-support';
  static const String notifications = '/notifications';

  // Symptom AI
  static const String symptomInput = '/symptom-input';
  static const String aiChatbot = '/ai-chatbot';
  static const String predictedConditions = '/predicted-conditions';
  static const String emergencyTrigger = '/emergency-trigger';

  // Cost Estimation
  static const String costEstimation = '/cost-estimation';
  static const String hospitalFinder = '/hospital-finder';
  static const String costBreakdown = '/cost-breakdown';
  static const String recommendedHospitals = '/recommended-hospitals';

  // Insurance & Govt Schemes
  static const String insuranceCalculator = '/insurance-calculator';
  static const String govtSchemes = '/govt-schemes';
  static const String eligibilityCheck = '/eligibility-check';
  static const String finalPayable = '/final-payable';

  // Medicine Scanner
  static const String medicineScanner = '/medicine-scanner';
  static const String medicineScannerCamera = '/medicine-scanner/camera';
  static const String medicineDetails = '/medicine-details';
  static const String medicineSearchResults = '/medicine-search-results';
  static const String medicineScanHistory = '/medicine-scanner/history';
  static const String medicineGuide = '/medicine-guide';
  static const String diseaseGuideDetails = '/disease-guide-details';

  // Health Dashboard
  static const String healthDashboard = '/health-dashboard';

  // Emergency
  static const String emergencyMode = '/emergency-mode';

  // Reports
  static const String reports = '/reports';

  // Advanced
  static const String about = '/about';
  static const String faq = '/faq';
  static const String feedback = '/feedback';
  static const String changePassword = '/settings/security/change-password';
  static const String deleteAccount = '/settings/security/delete-account';
}
