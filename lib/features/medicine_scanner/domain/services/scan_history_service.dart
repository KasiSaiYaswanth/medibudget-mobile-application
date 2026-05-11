import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/medicine_models.dart';
import '../models/scan_history_model.dart';

class ScanHistoryService {
  final SupabaseClient _client;

  ScanHistoryService(this._client);

  /// Saves a scan result to the user's history
  Future<void> saveScan(Medicine medicine, {String scanMode = 'front'}) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return;

      // Create a dummy history entry just to use its JSON serialization
      final entry = ScanHistoryEntry(
        id: '', // ignored on insert
        userId: user.id,
        medicineName: medicine.brandName,
        genericName: medicine.genericName,
        confidence: medicine.confidence ?? 'unknown',
        scanMode: scanMode,
        scannedAt: DateTime.now(),
        medicineData: medicine,
      );

      final insertData = entry.toJson()
        ..remove('id') // let Supabase generate UUID
        ..remove('scanned_at'); // let Supabase use NOW()

      await _client.from('scan_history').insert(insertData);
    } catch (e) {
      debugPrint('ScanHistoryService.saveScan error: $e');
      throw Exception('Failed to save scan history');
    }
  }

  /// Fetches the user's scan history
  Future<List<ScanHistoryEntry>> getHistory({int limit = 20}) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return [];

      final response = await _client
          .from('scan_history')
          .select()
          .eq('user_id', user.id)
          .order('scanned_at', ascending: false)
          .limit(limit);

      final data = response as List<dynamic>;
      return data.map((json) => ScanHistoryEntry.fromJson(json)).toList();
    } catch (e) {
      debugPrint('ScanHistoryService.getHistory error: $e');
      return [];
    }
  }

  /// Fetches ONLY the user's saved records
  Future<List<ScanHistoryEntry>> getSavedRecords() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return [];

      final response = await _client
          .from('scan_history')
          .select()
          .eq('user_id', user.id)
          .eq('is_saved', true)
          .order('scanned_at', ascending: false);

      final data = response as List<dynamic>;
      return data.map((json) => ScanHistoryEntry.fromJson(json)).toList();
    } catch (e) {
      debugPrint('ScanHistoryService.getSavedRecords error: $e');
      return [];
    }
  }

  /// Marks a specific scan as saved to records
  Future<void> markSaved(String historyId) async {
    try {
      await _client
          .from('scan_history')
          .update({'is_saved': true})
          .eq('id', historyId);
    } catch (e) {
      debugPrint('ScanHistoryService.markSaved error: $e');
      throw Exception('Failed to save to records');
    }
  }

  /// Deletes a specific scan from history
  Future<void> deleteScan(String historyId) async {
    try {
      await _client.from('scan_history').delete().eq('id', historyId);
    } catch (e) {
      debugPrint('ScanHistoryService.deleteScan error: $e');
      throw Exception('Failed to delete history record');
    }
  }
}
