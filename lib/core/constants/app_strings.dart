/// MediBudget — Application String Constants
/// Centralized strings for easy localization in the future.
class AppStrings {
  AppStrings._();

  // ── App Info ──
  static const String appName = 'MediBudget';
  static const String appTagline = 'Estimate Before You Visit';
  static const String appVersion = '1.0.0';

  // ── Onboarding ──
  static const String onboard1Title = 'Know Your Cost Before You Go';
  static const String onboard1Desc =
      'Get accurate treatment cost estimates based on your location, hospital type, and medical condition.';
  static const String onboard2Title = 'AI-Powered Symptom Intelligence';
  static const String onboard2Desc =
      'Describe your symptoms and let our AI guide you to the right specialist with severity assessment.';
  static const String onboard3Title = 'Scan, Compare & Save';
  static const String onboard3Desc =
      'Scan medicines, find cheaper alternatives, check insurance coverage, and discover government schemes.';

  // ── Auth ──
  static const String login = 'Log In';
  static const String signup = 'Sign Up';
  static const String forgotPassword = 'Forgot Password?';
  static const String resetPassword = 'Reset Password';
  static const String email = 'Email Address';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String phone = 'Phone Number';
  static const String loginSubtitle = 'Welcome back! Let\'s manage your health smartly.';
  static const String signupSubtitle = 'Create your account and start saving on healthcare.';
  static const String otpTitle = 'Verify Your Identity';
  static const String otpSubtitle = 'Enter the 6-digit code sent to your email.';
  static const String mfaTitle = 'Two-Factor Authentication';
  static const String mfaSubtitle = 'Enter the code from your authenticator app.';
  static const String orContinueWith = 'Or continue with';
  static const String dontHaveAccount = 'Don\'t have an account? ';
  static const String alreadyHaveAccount = 'Already have an account? ';

  // ── Dashboard ──
  static const String dashboard = 'Dashboard';
  static const String welcomeBack = 'Welcome Back';
  static const String quickActions = 'Quick Actions';
  static const String recentActivity = 'Recent Activity';
  static const String healthScore = 'Health Score';

  // ── Symptom AI ──
  static const String symptomChecker = 'Symptom Checker';
  static const String aiChatbot = 'AI Health Assistant';
  static const String describeSymptoms = 'Describe your symptoms...';
  static const String predictedConditions = 'Predicted Conditions';
  static const String severityAssessment = 'Severity Assessment';
  static const String doctorRecommendation = 'Recommended Specialist';

  // ── Cost Estimation ──
  static const String costEstimation = 'Cost Estimation';
  static const String selectCondition = 'Select Condition';
  static const String selectHospitalType = 'Select Hospital Type';
  static const String selectLocality = 'Select Locality';
  static const String nearbyHospitals = 'Nearby Hospitals';
  static const String costBreakdown = 'Cost Breakdown';
  static const String totalEstimated = 'Total Estimated Cost';

  // ── Insurance ──
  static const String insurance = 'Insurance';
  static const String insuranceCalculator = 'Insurance Calculator';
  static const String coverageAmount = 'Coverage Amount';
  static const String copayPercentage = 'Co-Pay Percentage';
  static const String insuranceSavings = 'Insurance Savings';

  // ── Government Schemes ──
  static const String govtSchemes = 'Govt Schemes';
  static const String checkEligibility = 'Check Eligibility';
  static const String eligibleSchemes = 'Eligible Schemes';
  static const String schemeDetails = 'Scheme Details';
  static const String annualIncome = 'Annual Income';
  static const String rationCardType = 'Ration Card Type';
  static const String finalPayable = 'Final Payable Amount';

  // ── Medicine Scanner ──
  static const String medicineScan = 'Medicine Scanner';
  static const String scanMedicine = 'Scan Medicine';
  static const String medicineDetails = 'Medicine Details';
  static const String alternatives = 'Generic Alternatives';
  static const String drugInteractions = 'Drug Interactions';

  // ── Emergency ──
  static const String emergency = 'Emergency';
  static const String emergencyMode = 'Emergency Mode Activated';
  static const String callAmbulance = 'Call Ambulance';
  static const String nearestEmergency = 'Nearest Emergency Hospital';

  // ── Reports ──
  static const String reports = 'Reports';
  static const String downloadReport = 'Download Report';
  static const String shareReport = 'Share Report';

  // ── Settings ──
  static const String profile = 'Profile';
  static const String settings = 'Settings';
  static const String security = 'Security';
  static const String notifications = 'Notifications';
  static const String language = 'Language';
  static const String darkMode = 'Dark Mode';
  static const String deleteAccount = 'Delete Account';
  static const String helpSupport = 'Help & Support';
  static const String about = 'About MediBudget';
  static const String logout = 'Logout';

  // ── General ──
  static const String next = 'Next';
  static const String skip = 'Skip';
  static const String getStarted = 'Get Started';
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String submit = 'Submit';
  static const String retry = 'Retry';
  static const String searchHint = 'Search...';
  static const String noData = 'No data found';
  static const String loading = 'Loading...';
  static const String error = 'Something went wrong';
  static const String success = 'Success!';

  // ── Medical Disclaimer ──
  static const String medicalDisclaimer =
      'MediBudget provides cost estimations and symptom guidance for informational purposes only. '
      'This is NOT a substitute for professional medical advice, diagnosis, or treatment. '
      'Always seek the advice of your physician or other qualified health provider with any questions '
      'you may have regarding a medical condition. In case of a medical emergency, call your local '
      'emergency services immediately.';
}
