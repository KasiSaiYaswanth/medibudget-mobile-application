import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../../domain/models/report_models.dart';

abstract class ReportsRepository {
  Future<List<MedicalReport>> getReports();
  Future<void> saveReport(String title, ReportType type, String fileType, {String? fileUrl});
}

class ReportsRepositoryImpl implements ReportsRepository {
  final SupabaseClient _client;

  ReportsRepositoryImpl(this._client);

  @override
  Future<List<MedicalReport>> getReports() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      // Fetch from medical_reports table
      final response = await _client
          .from('medical_reports')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      
      return (response as List).map((data) => MedicalReport(
        id: data['id'].toString(),
        title: data['title'] ?? 'Medical Report',
        date: DateTime.parse(data['created_at']),
        fileType: data['file_type'] ?? 'PDF',
        type: _parseType(data['type']),
        fileUrl: data['file_url'],
      )).toList();
    } catch (e) {
      // Fallback to symptom_reports if table doesn't exist yet
      final response = await _client.from('symptom_reports').select().eq('user_id', userId);
      return (response as List).map((data) => MedicalReport(
        id: data['id'].toString(),
        title: 'Symptom Analysis',
        date: DateTime.parse(data['created_at']),
        fileType: 'PDF',
        type: ReportType.symptom,
      )).toList();
    }
  }

  @override
  Future<void> saveReport(String title, ReportType type, String fileType, {String? fileUrl}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await _client.from('medical_reports').insert({
        'user_id': userId,
        'title': title,
        'type': type.name,
        'file_type': fileType,
        'file_url': fileUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('ReportsRepository: Error saving report record: $e');
    }
  }

  ReportType _parseType(String? type) {
    switch (type) {
      case 'symptom': return ReportType.symptom;
      case 'cost': return ReportType.cost;
      case 'insurance': return ReportType.insurance;
      case 'fullHealth': return ReportType.fullHealth;
      default: return ReportType.unknown;
    }
  }
}
