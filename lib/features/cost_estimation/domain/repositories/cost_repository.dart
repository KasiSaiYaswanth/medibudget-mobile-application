import '../models/cost_models.dart';

abstract class CostRepository {
  Future<EstimationResult?> getEstimate(String condition, String city, String hospitalType);
  Future<List<GovtScheme>> getEligibleSchemes(Map<String, dynamic> userProfile);
  Future<List<String>> getSuggestedHospitals(String city, String condition);
  Future<void> saveEligibilityResult({
    required String userId,
    required List<String> matchedSchemeIds,
    required Map<String, dynamic> criteria,
  });
}
