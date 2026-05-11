import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// MediBudget — Gemini AI Service (v4 — Secure)
///
/// All Gemini calls now go through Supabase Edge Functions.
/// The Gemini API key is NEVER exposed on the client.
///
/// Edge functions used:
///   • medicine-scan     → Vision scan (image → medicine data)
///   • medicine-knowledge → Knowledge lookup (name → medicine data)
///
/// Security:
///   • JWT auth on every call (Supabase auto-attaches session token)
///   • API key lives in Supabase environment variables only
///   • RLS on scan_history ensures user-data isolation
class GeminiDirectService {
  final SupabaseClient _client;

  GeminiDirectService(this._client);

  // ── Vision Scan: Identify medicine from image ─────────────────────────────
  //
  // Calls the `medicine-scan` Supabase edge function.
  // Image bytes are base64-encoded and sent to the server where Gemini
  // analyzes them with gemini-2.5-flash using structured tool calling.

  Future<Map<String, dynamic>?> scanMedicineImage(
    Uint8List imageBytes, {
    String scanMode = 'front',
  }) async {
    try {
      final imageBase64 = base64Encode(imageBytes);

      final response = await _client.functions.invoke(
        'medicine-scan',
        body: {
          'imageBase64': imageBase64,
          'scanMode': scanMode,
        },
      );

      if (response.status == 429) {
        throw GeminiScanException('Too many requests. Please wait a moment.');
      }
      if (response.status == 413) {
        throw GeminiScanException(
            'Image too large. Please try a closer crop.');
      }
      if (response.status != 200) {
        debugPrint(
            'GeminiDirectService: medicine-scan returned ${response.status}');
        return null;
      }

      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      debugPrint(
          'GeminiDirectService: unexpected response type: ${data.runtimeType}');
      return null;
    } on GeminiScanException {
      rethrow;
    } catch (e) {
      debugPrint('GeminiDirectService.scanMedicineImage error: $e');
      return null;
    }
  }

  // ── Knowledge Search: Get medicine info by name ───────────────────────────
  //
  // Calls the `medicine-knowledge` Supabase edge function.
  // Used as a "web search" equivalent when a medicine is not found in the
  // local DB. Returns Gemini's pharmaceutical knowledge about the medicine.

  Future<Map<String, dynamic>?> searchMedicineByName(
      String medicineName) async {
    if (medicineName.trim().isEmpty) return null;

    try {
      final response = await _client.functions.invoke(
        'medicine-knowledge',
        body: {'medicineName': medicineName.trim()},
      );

      if (response.status == 429) {
        debugPrint(
            'GeminiDirectService: knowledge lookup rate-limited');
        return null;
      }
      if (response.status != 200) {
        debugPrint(
            'GeminiDirectService: medicine-knowledge returned ${response.status}');
        return null;
      }

      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      return null;
    } catch (e) {
      debugPrint('GeminiDirectService.searchMedicineByName error: $e');
      return null;
    }
  }
}

/// Typed exception for user-facing Gemini errors
class GeminiScanException implements Exception {
  final String message;
  GeminiScanException(this.message);

  @override
  String toString() => message;
}
