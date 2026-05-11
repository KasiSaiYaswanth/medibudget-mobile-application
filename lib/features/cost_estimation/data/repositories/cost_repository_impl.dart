import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/health_service.dart';
import '../../domain/models/cost_models.dart';
import '../../domain/repositories/cost_repository.dart';
import '../local/cost_estimation_db.dart';

class CostRepositoryImpl implements CostRepository {
  final SupabaseClient _client;
  final HealthService _healthService;

  CostRepositoryImpl(this._client, this._healthService);

  @override
  Future<EstimationResult?> getEstimate(String condition, String city, String hospitalType) async {
    // 1. Try fetching from Supabase
    try {
      final response = await _client
          .from(ApiEndpoints.costEstimationsTable)
          .select()
          .ilike('treatment_name', '%$condition%')
          .eq('hospital_type', hospitalType)
          .maybeSingle();

      if (response != null) {
         final avgCost = (response['avg_cost'] as num).toDouble();
         return EstimationResult(
           condition: response['treatment_name'],
           city: city,
           hospitalType: hospitalType,
           consultation: avgCost * 0.1, // Fallback distribution if components missing
           tests: avgCost * 0.3,
           medicines: avgCost * 0.2,
           treatment: avgCost * 0.4,
           total: avgCost,
           cityMultiplier: 1.0,
           hospitalMultiplier: 1.0,
           isOfflineEstimate: false,
         );
      }
    } catch (e) {
      debugPrint('Supabase cost estimation failed, falling back to offline engine: $e');
    }

    // 2. Fallback to Offline Engine
    return _calculateOfflineEstimate(condition, city, hospitalType);
  }

  EstimationResult? _calculateOfflineEstimate(String conditionQuery, String cityQuery, String hospitalTypeQuery) {
    final queryLower = conditionQuery.toLowerCase();
    OfflineCondition? matchedCondition;
    for (var c in CostEstimationDb.conditions) {
      if (c.label.toLowerCase().contains(queryLower) || c.key.contains(queryLower)) {
        matchedCondition = c;
        break;
      }
    }
    
    // Default to first condition if no exact match (or return null)
    matchedCondition ??= CostEstimationDb.conditions.first;

    final cityLower = cityQuery.toLowerCase();
    CityMultiplier? matchedCity;
    for (var c in CostEstimationDb.cities) {
      if (c.label.toLowerCase().contains(cityLower) || c.value.contains(cityLower)) {
        matchedCity = c;
        break;
      }
    }

    final hospLower = hospitalTypeQuery.toLowerCase();
    HospitalTypeMultiplier? matchedHosp;
    for (var h in CostEstimationDb.hospitalTypes) {
      if (h.label.toLowerCase().contains(hospLower) || h.value.contains(hospLower)) {
        matchedHosp = h;
        break;
      }
    }

    final cm = matchedCity?.multiplier ?? 1.0;
    final hm = matchedHosp?.multiplier ?? 1.0;

    final consultation = (matchedCondition.baseCost.consultation * cm * hm).roundToDouble();
    final tests = (matchedCondition.baseCost.tests * cm * hm).roundToDouble();
    final medicines = (matchedCondition.baseCost.medicines * cm * hm).roundToDouble();
    final treatment = (matchedCondition.baseCost.treatment * cm * hm).roundToDouble();
    final total = consultation + tests + medicines + treatment;

    return EstimationResult(
      condition: matchedCondition.label,
      city: matchedCity?.label ?? cityQuery,
      hospitalType: matchedHosp?.label ?? hospitalTypeQuery,
      consultation: consultation,
      tests: tests,
      medicines: medicines,
      treatment: treatment,
      total: total,
      cityMultiplier: cm,
      hospitalMultiplier: hm,
      recommendedTests: matchedCondition.recommendedTests,
      recommendedMedicines: matchedCondition.recommendedMedicines,
      isOfflineEstimate: true,
    );
  }

  @override
  Future<List<GovtScheme>> getEligibleSchemes(Map<String, dynamic> userProfile) async {
    final response = await _client.from(ApiEndpoints.govtSchemesTable).select();
    
    return response.map<GovtScheme>((s) => GovtScheme(
      id: s['id'].toString(),
      name: s['name'],
      description: s['description'],
      coverageAmount: (s['coverage_amount'] as num).toDouble(),
      benefits: List<String>.from(s['benefits'] ?? []),
      eligibilityCriteria: List<String>.from(s['eligibility_criteria'] ?? []),
      howToApply: s['how_to_apply'] ?? '',
      incomeLimit: s['income_limit'] != null ? (s['income_limit'] as num).toDouble() : null,
      state: s['state'],
      isBplRequired: s['is_bpl_required'] ?? false,
    )).toList();
  }

  @override
  Future<void> saveEligibilityResult({
    required String userId,
    required List<String> matchedSchemeIds,
    required Map<String, dynamic> criteria,
  }) async {
    await _client.from(ApiEndpoints.schemeEligibilityTable).insert({
      'user_id': userId,
      'matched_schemes': matchedSchemeIds,
      'criteria_data': criteria,
      'checked_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<List<String>> getSuggestedHospitals(String city, String condition) async {
    return ['City Care Hospital', 'MediPlus Medical Center', 'Global Healthcare'];
  }
}
