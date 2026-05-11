import '../models/symptom_models.dart';

abstract class SymptomRepository {
  Future<List<PredictedCondition>> analyzeSymptoms(List<Symptom> symptoms, {String? conversation});
  Future<void> saveSymptomReport(List<Symptom> symptoms, String severity);
  Future<String> getAiResponse(String message, List<Map<String, String>> history);
}
