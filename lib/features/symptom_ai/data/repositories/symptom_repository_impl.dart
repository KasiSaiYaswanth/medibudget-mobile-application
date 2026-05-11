import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../domain/models/symptom_models.dart';
import '../../domain/repositories/symptom_repository.dart';
import '../../domain/services/symptom_ai_service.dart';

class SymptomRepositoryImpl implements SymptomRepository {
  final SupabaseClient _client;
  final SymptomAiService _aiService;

  SymptomRepositoryImpl(this._client, this._aiService);

  @override
  Future<List<PredictedCondition>> analyzeSymptoms(List<Symptom> symptoms, {String? conversation}) async {
    if (conversation != null && conversation.isNotEmpty) {
      return await _aiService.analyzeSymptoms(conversation);
    }
    // Construct a context string from the symptoms
    final context = symptoms.map((s) => '${s.name} (${s.severity})').join(', ');
    return await _aiService.analyzeSymptoms('User reported symptoms: $context');
  }

  @override
  Future<void> saveSymptomReport(List<Symptom> symptoms, String severity) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    await _client.from(ApiEndpoints.symptomReportsTable).insert({
      'user_id': user.id,
      'symptoms': symptoms.map((e) => e.toJson()).toList(),
      'severity': severity,
      'is_emergency': severity == 'critical' || severity == 'high',
    });
  }

  @override
  Future<String> getAiResponse(String message, List<Map<String, String>> history) async {
    return await _aiService.getChatResponse(message, history);
  }
}
