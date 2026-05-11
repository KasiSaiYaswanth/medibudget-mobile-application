/// MediBudget — API Endpoints
/// Centralized endpoint definitions for Supabase and external APIs
class ApiEndpoints {
  ApiEndpoints._();

  // ── Supabase Base ──
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  // ── Supabase Tables ──
  static const String usersTable = 'users';
  static const String symptomReportsTable = 'symptom_reports';
  static const String chatbotConversationsTable = 'chatbot_conversations';
  static const String predictedConditionsTable = 'predicted_conditions';
  static const String hospitalsTable = 'hospitals';
  static const String medicinesTable = 'medicines';
  static const String insuranceProvidersTable = 'insurance_providers';
  static const String userInsuranceTable = 'user_insurance';
  static const String govtSchemesTable = 'government_schemes';
  static const String schemeEligibilityTable = 'scheme_eligibility';
  static const String costEstimationsTable = 'cost_estimations';
  static const String notificationsTable = 'notifications';
  static const String reportsTable = 'symptom_reports';
  static const String emergencyLogsTable = 'emergency_logs';
  static const String adminLogsTable = 'admin_logs';
  static const String medicineRemindersTable = 'medicine_reminders';
  static const String feedbackTable = 'feedback';
  static const String userNotificationsTable = 'user_notifications';
  static const String supportMessagesTable = 'support_messages';

  // ── Supabase Storage Buckets ──
  static const String avatarsBucket = 'avatars';
  static const String reportsBucket = 'reports';
  static const String medicineImagesBucket = 'medicine-images';

  // ── External APIs (placeholders for AI services) ──
  static const String symptomAiEndpoint = '/functions/v1/symptom-ai';
  static const String costEstimationEndpoint = '/functions/v1/cost-estimation';
  static const String medicineSearchEndpoint = '/functions/v1/medicine-search';

  // ── Geoapify ──
  static const String geoapifyApiKey = String.fromEnvironment(
    'GEOAPIFY_API_KEY',
    defaultValue: '7179a32c258d4a6597793d404b9015c9', // Placeholder
  );
  static const String geoapifyPlacesUrl = 'https://api.geoapify.com/v2/places';
}
