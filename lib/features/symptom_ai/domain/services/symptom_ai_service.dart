import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/symptom_models.dart';

class SymptomAiService {
  final SupabaseClient _client;

  SymptomAiService(this._client);

  Future<String> getChatResponse(String message, List<Map<String, String>> history) async {
    try {
      final List<Map<String, dynamic>> messages = [];

      // Add history
      for (var chat in history) {
        messages.add({
          "role": chat['role'] == 'user' ? 'user' : 'assistant',
          "content": chat['content']
        });
      }

      // Add current message if not already in history
      if (messages.isEmpty || messages.last['content'] != message) {
          messages.add({
            "role": "user",
            "content": message
          });
      }

      final response = await _client.functions.invoke(
        'symptom-chat',
        body: {"messages": messages},
      );

      if (response.status == 429) {
        return "I'm receiving too many requests right now. Please wait a moment.";
      }
      if (response.status != 200) {
        debugPrint('SymptomAiService: symptom-chat returned ${response.status}');
        return "I'm sorry, my medical knowledge base is temporarily offline. Please try again.";
      }

      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('text')) {
        return data['text'];
      }
      
    } catch (e) {
      debugPrint('Gemini Chat Error: $e');
    }
    return "I'm sorry, I encountered an error. Please try again.";
  }

  Future<List<PredictedCondition>> analyzeSymptoms(String conversation) async {
    try {
      final response = await _client.functions.invoke(
        'condition-analyze',
        body: {"conversation": conversation},
      );

      if (response.status != 200) {
        debugPrint('SymptomAiService: condition-analyze returned ${response.status}');
        return [];
      }

      final data = response.data;
      if (data is List) {
        return data.map((json) => PredictedCondition.fromJson(Map<String, dynamic>.from(json))).toList();
      }
      
    } catch (e) {
      debugPrint('Gemini Analysis Error: $e');
    }
    return [];
  }
}
