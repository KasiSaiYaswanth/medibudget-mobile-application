import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/api_endpoints.dart';

class NotificationSettings {
  final bool medicineReminder;
  final bool checkupReminder;
  final bool emergencyAlerts;
  final bool schemeUpdates;
  final bool promotional;

  NotificationSettings({
    required this.medicineReminder,
    required this.checkupReminder,
    required this.emergencyAlerts,
    required this.schemeUpdates,
    required this.promotional,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      medicineReminder: json['medicine_reminder'] ?? true,
      checkupReminder: json['checkup_reminder'] ?? true,
      emergencyAlerts: json['emergency_alerts'] ?? true,
      schemeUpdates: json['scheme_updates'] ?? true,
      promotional: json['promotional'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicine_reminder': medicineReminder,
      'checkup_reminder': checkupReminder,
      'emergency_alerts': emergencyAlerts,
      'scheme_updates': schemeUpdates,
      'promotional': promotional,
    };
  }
}

class NotificationSettingsService {
  final SupabaseClient _client;

  NotificationSettingsService(this._client);

  Future<NotificationSettings> getSettings(String userId) async {
    try {
      final response = await _client
          .from(ApiEndpoints.userNotificationsTable)
          .select()
          .eq('user_id', userId)
          .single();
      return NotificationSettings.fromJson(response);
    } catch (e) {
      // If no settings exist, return defaults
      return NotificationSettings(
        medicineReminder: true,
        checkupReminder: true,
        emergencyAlerts: true,
        schemeUpdates: true,
        promotional: false,
      );
    }
  }

  Future<void> updateSettings(String userId, NotificationSettings settings) async {
    await _client.from(ApiEndpoints.userNotificationsTable).upsert({
      'user_id': userId,
      ...settings.toJson(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
