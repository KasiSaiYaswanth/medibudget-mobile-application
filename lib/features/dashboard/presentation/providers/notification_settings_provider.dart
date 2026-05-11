import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/notification_settings_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final notificationSettingsServiceProvider = Provider<NotificationSettingsService>((ref) {
  return NotificationSettingsService(SupabaseConfig.client);
});

final notificationSettingsProvider = FutureProvider<NotificationSettings>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) throw Exception('Not authenticated');

  final service = ref.read(notificationSettingsServiceProvider);
  return service.getSettings(user.id);
});

class NotificationSettingsNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  NotificationSettingsNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> updateToggle(String key, bool value) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final currentSettings = _ref.read(notificationSettingsProvider).value;
    if (currentSettings == null) return;

    // Optimistic UI update could be done here if needed
    
    final newSettingsMap = currentSettings.toJson();
    newSettingsMap[key] = value;
    final newSettings = NotificationSettings.fromJson(newSettingsMap);

    state = const AsyncValue.loading();
    try {
      final service = _ref.read(notificationSettingsServiceProvider);
      await service.updateSettings(user.id, newSettings);
      
      _ref.invalidate(notificationSettingsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final notificationSettingsNotifierProvider = StateNotifierProvider<NotificationSettingsNotifier, AsyncValue<void>>((ref) {
  return NotificationSettingsNotifier(ref);
});
