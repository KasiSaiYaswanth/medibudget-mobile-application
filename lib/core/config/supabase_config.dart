import 'package:supabase_flutter/supabase_flutter.dart';

/// MediBudget — Supabase Configuration & Initialization
class SupabaseConfig {
  SupabaseConfig._();

  static const String _url = 'https://azxywnvtmqgecgnwjqjq.supabase.co';
  static const String _anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF6eHl3bnZ0bXFnZWNnbndqcWpxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcwMDM1MjAsImV4cCI6MjA5MjU3OTUyMH0.7aQQ0kKgfrG2gZmDGV5UQIT4dVEKZ_hIeaRBEGihiDM';
  static const String _geminiApiKey = 'AIzaSyCI26CJZwTYIDKdFl5CVoUxsX9fa4M_S48';

  static String get supabaseUrl => _url;
  static String get supabaseKey => _anonKey;
  static String get geminiApiKey => _geminiApiKey;

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: _url,
      anonKey: _anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
  }

  /// Current authenticated user
  static User? get currentUser => client.auth.currentUser;

  /// Current session
  static Session? get currentSession => client.auth.currentSession;

  /// Auth state changes stream
  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  /// Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;
}
