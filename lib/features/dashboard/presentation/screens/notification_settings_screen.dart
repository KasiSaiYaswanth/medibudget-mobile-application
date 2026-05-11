import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_settings_provider.dart';

/// MediBudget — Notification Settings Screen
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: settingsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) => ListView(
          children: [
            SwitchListTile(
              title: const Text('Medicine Reminders'),
              subtitle: const Text('Get notified for medication schedules'),
              value: settings.medicineReminder,
              onChanged: (v) => notifier.updateToggle('medicine_reminder', v),
            ),
            SwitchListTile(
              title: const Text('Health Checkup Reminders'),
              subtitle: const Text('Periodic health check notifications'),
              value: settings.checkupReminder,
              onChanged: (v) => notifier.updateToggle('checkup_reminder', v),
            ),
            SwitchListTile(
              title: const Text('Emergency Alerts'),
              subtitle: const Text('Critical health alerts'),
              value: settings.emergencyAlerts,
              onChanged: (v) => notifier.updateToggle('emergency_alerts', v),
            ),
            SwitchListTile(
              title: const Text('Scheme Updates'),
              subtitle: const Text('New government scheme notifications'),
              value: settings.schemeUpdates,
              onChanged: (v) => notifier.updateToggle('scheme_updates', v),
            ),
            SwitchListTile(
              title: const Text('Promotional'),
              subtitle: const Text('Health tips and offers'),
              value: settings.promotional,
              onChanged: (v) => notifier.updateToggle('promotional', v),
            ),
          ],
        ),
      ),
    );
  }
}
