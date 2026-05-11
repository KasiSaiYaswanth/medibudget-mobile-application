import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/providers/supabase_provider.dart';
import '../../features/cost_estimation/domain/models/cost_models.dart';
import '../constants/api_endpoints.dart';

/// InsuranceService — Manages insurance calculations, providers, and govt schemes
class InsuranceService {
  final SupabaseClient _client;

  InsuranceService(this._client);

  /// ── Insurance Logic ──

  /// Calculates final payable amount after insurance
  double calculatePayable({
    required double totalCost,
    required double sumInsured,
    required double copayPercentage,
    double? roomRentLimit,
    double actualRoomRent = 0,
  }) {
    double payable = totalCost;

    // Apply room rent limit if applicable
    if (roomRentLimit != null && actualRoomRent > roomRentLimit) {
      // Pro-rata deduction usually applies in India for room rent excess
      // Simple deduction for now
      payable -= (actualRoomRent - roomRentLimit);
    }

    // Apply co-pay
    final copayAmount = payable * (copayPercentage / 100);
    payable -= copayAmount;

    // Max limit check
    if (payable > sumInsured) {
      payable = sumInsured;
    }

    return payable;
  }

  /// ── Govt Schemes Logic ──

  /// Fetches eligible schemes based on criteria
  Future<List<GovtScheme>> getEligibleSchemes({
    double? income,
    String? state,
    bool isBpl = false,
  }) async {
    var query = _client.from(ApiEndpoints.govtSchemesTable).select();

    if (state != null) {
      query = query.eq('state', state);
    }
    
    final response = await query;
    if (response.isEmpty) return [];

    final schemes = response.map<GovtScheme>((s) => GovtScheme(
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

    // Filter locally for complex logic
    return schemes.where((s) {
      if (s.isBplRequired && !isBpl) return false;
      if (s.incomeLimit != null && income != null && income > s.incomeLimit!) return false;
      return true;
    }).toList();
  }

  /// Saves eligibility check result
  Future<void> saveEligibilityResult({
    required List<String> matchedSchemeIds,
    required Map<String, dynamic> criteria,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    await _client.from(ApiEndpoints.schemeEligibilityTable).insert({
      'user_id': user.id,
      'matched_schemes': matchedSchemeIds,
      'criteria_data': criteria,
      'checked_at': DateTime.now().toIso8601String(),
    });
  }
}

/// Provider for InsuranceService
final insuranceServiceProvider = Provider<InsuranceService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return InsuranceService(client);
});
