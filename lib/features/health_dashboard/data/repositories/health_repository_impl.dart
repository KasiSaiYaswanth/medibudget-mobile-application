import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../../domain/models/health_models.dart';
import '../../../symptom_ai/domain/models/symptom_models.dart';

abstract class HealthRepository {
  Future<List<HealthRecord>> getHistory();
  Future<double> getHealthScore();
  Future<double> getTotalSavings();
  Future<Map<String, dynamic>?> getUserInsurance();
}

class HealthRepositoryImpl implements HealthRepository {
  final SupabaseClient _client;

  HealthRepositoryImpl(this._client);
  
  @override
  Future<Map<String, dynamic>?> getUserInsurance() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final response = await _client
          .from('user_insurance')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint('HealthRepository: Error fetching insurance: $e');
      return null;
    }
  }

  @override
  Future<List<HealthRecord>> getHistory() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _client
        .from('symptom_reports')
        .select('*, predicted_conditions(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((data) {
      final predictions = (data['predicted_conditions'] as List)
          .map((p) => PredictedCondition.fromJson(p))
          .toList();
      
      final symptomsJson = data['symptoms'] as List;
      final symptoms = symptomsJson.map((s) => Symptom(
        name: s['name'],
        severity: s['severity'] ?? 'mild',
        duration: s['duration'],
        bodyPart: s['body_part'],
      )).toList();

      return HealthRecord(
        id: data['id'],
        title: symptoms.isNotEmpty ? symptoms.first.name : 'Health Checkup',
        date: DateTime.parse(data['created_at']),
        severity: data['severity'] ?? 'mild',
        symptoms: symptoms,
        predictions: predictions,
      );
    }).toList();
  }

  @override
  Future<double> getHealthScore() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 0.0;

    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30)).toIso8601String();
    
    final response = await _client
        .from('symptom_reports')
        .select('severity')
        .eq('user_id', userId)
        .gte('created_at', thirtyDaysAgo);

    final List reports = response as List;
    if (reports.isEmpty) return 100.0; // Perfect score if no recent issues

    // Deduct points based on severity of issues in last 30 days
    double deduction = 0;
    for (var report in reports) {
      switch (report['severity']) {
        case 'severe': deduction += 20; break;
        case 'moderate': deduction += 10; break;
        case 'mild': deduction += 5; break;
      }
    }

    double score = 100 - deduction;
    return score < 0 ? 0 : score;
  }

  @override
  Future<double> getTotalSavings() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 0.0;

    // Savings are calculated from scan history where is_saved = true
    final response = await _client
        .from('scan_history')
        .select('medicine_data')
        .eq('user_id', userId)
        .eq('is_saved', true);

    double total = 0;
    for (var row in response as List) {
      final medData = row['medicine_data'];
      if (medData != null && medData['cheaper_alternatives'] != null) {
        final alts = medData['cheaper_alternatives'] as List;
        if (alts.isNotEmpty) {
          // Calculate potential savings (simplified: MRP - Cheaper Alt Price)
          // We assume saving is at least 30% of MRP if alternatives exist
          final mrpStr = medData['mrp']?.toString() ?? '0';
          final mrp = double.tryParse(mrpStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
          if (mrp > 0) total += (mrp * 0.4); // Average 40% saving
        }
      }
    }

    return total;
  }
}
