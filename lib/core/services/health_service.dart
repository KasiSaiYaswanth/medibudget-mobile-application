import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medibudget/core/shared/providers/supabase_provider.dart';
import 'package:medibudget/features/symptom_ai/domain/models/symptom_models.dart';
import 'package:medibudget/features/cost_estimation/domain/models/cost_models.dart';
import 'package:medibudget/core/constants/api_endpoints.dart';

/// HealthService — Manages symptom analysis, AI triage, and cost estimation
class HealthService {
  final SupabaseClient _client;

  HealthService(this._client);

  /// ── Symptom AI Logic ──

  /// Fetches analysis for symptoms
  Future<List<PredictedCondition>> analyzeSymptoms(String description) async {
    // Calling Edge Function or using structured triage logic
    // For now, using direct database/service logic
    final response = await _client.rpc('analyze_symptoms_v1', params: {
      'description': description,
    });
    
    if (response == null || response is! List) return [];
    
    return response.map((data) => PredictedCondition.fromJson(data)).toList();
  }

  /// Persists a symptom report for the user
  Future<void> saveSymptomReport({
    required List<Symptom> symptoms,
    required List<PredictedCondition> predictions,
    required String overallSeverity,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    await _client.from(ApiEndpoints.symptomReportsTable).insert({
      'user_id': user.id,
      'symptoms': symptoms.map((e) => e.toJson()).toList(),
      'predictions': predictions.map((e) => {
        'name': e.name,
        'probability': e.probability,
        'severity': e.severity,
      }).toList(),
      'overall_severity': overallSeverity,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// ── Cost Estimation Logic ──

  /// Fetches cost estimation for a treatment/condition
  Future<TreatmentCost?> getTreatmentEstimate({
    required String condition,
    required String city,
    required String hospitalType,
  }) async {
    final response = await _client
        .from(ApiEndpoints.costEstimationsTable)
        .select()
        .ilike('treatment_name', '%$condition%')
        .eq('hospital_type', hospitalType)
        .maybeSingle();

    if (response == null) return null;

    return TreatmentCost(
      conditionName: response['treatment_name'],
      hospitalType: response['hospital_type'],
      cityTier: 'Tier 1', // Derived in real app
      minCost: (response['min_cost'] as num).toDouble(),
      maxCost: (response['max_cost'] as num).toDouble(),
      averageCost: (response['avg_cost'] as num).toDouble(),
      components: _parseCostComponents(response['components']),
    );
  }

  List<CostComponent> _parseCostComponents(dynamic components) {
    if (components == null || components is! List) return [];
    return components.map<CostComponent>((c) => CostComponent(
      name: c['name'],
      amount: (c['amount'] as num).toDouble(),
      description: c['description'],
    )).toList();
  }
}

/// Provider for HealthService
final healthServiceProvider = Provider<HealthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return HealthService(client);
});
