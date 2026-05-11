import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/api_endpoints.dart';
import 'package:flutter/foundation.dart';

/// SupportService — Handles help, support requests and external communication
class SupportService {
  final SupabaseClient _client;

  // Official Admin Contact Points
  static const String _adminEmail = 'medibudget.support@gmail.com';
  static const String _adminWhatsApp = '919381987307'; // Admin's official number

  SupportService(this._client);

  /// Sends a support message to the database (Support Ticket)
  Future<void> sendSupportMessage({
    required String subject,
    required String message,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Create an industry-grade support ticket record
    await _client.from(ApiEndpoints.supportMessagesTable).insert({
      'user_id': user.id,
      'user_email': user.email,
      'subject': subject,
      'message': message,
      'status': 'pending',
      'priority': _determinePriority(subject, message),
      'created_at': DateTime.now().toIso8601String(),
      'platform': kIsWeb ? 'web' : 'mobile',
    });
  }

  /// Determines priority based on keywords for Admin dashboard
  String _determinePriority(String subject, String message) {
    final content = '$subject $message'.toLowerCase();
    if (content.contains('emergency') || content.contains('urgent') || content.contains('payment')) {
      return 'high';
    }
    return 'normal';
  }

  /// Launches the default email client addressed to the Admin
  Future<void> launchEmailSupport() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: _adminEmail,
      query: _encodeQueryParameters(<String, String>{
        'subject': 'MediBudget Support Ticket: [User Request]',
        'body': 'Hi Support Team,\n\nI need assistance with: \n\n[Describe issue here]\n\nUser ID: ${_client.auth.currentUser?.id ?? 'Guest'}',
      }),
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      throw 'Please install an email client to reach support.';
    }
  }

  /// Launches WhatsApp addressed to the Admin
  Future<void> launchWhatsAppSupport() async {
    final String message = Uri.encodeComponent(
      'Hello MediBudget Admin, I need urgent support regarding my account (ID: ${_client.auth.currentUser?.id ?? 'N/A'}).'
    );
    final Uri whatsappUri = Uri.parse('https://wa.me/$_adminWhatsApp?text=$message');

    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      throw 'WhatsApp is not installed on this device.';
    }
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}
