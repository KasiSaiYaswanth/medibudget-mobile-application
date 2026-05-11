import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/shared/providers/supabase_provider.dart';
import '../../../../core/services/health_service.dart';
import '../../domain/models/symptom_models.dart';
import '../../domain/repositories/symptom_repository.dart';
import '../../domain/services/symptom_ai_service.dart';
import '../../data/repositories/symptom_repository_impl.dart';

/// Message model for the UI
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, DateTime? timestamp})
      : timestamp = timestamp ?? DateTime.now();
}

/// Chat state holding messages and results
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final List<PredictedCondition> predictions;
  final bool isAnalyzing;

  ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.predictions = const [],
    this.isAnalyzing = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    List<PredictedCondition>? predictions,
    bool? isAnalyzing,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      predictions: predictions ?? this.predictions,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
    );
  }
}

/// Provider for SymptomAiService
final symptomAiServiceProvider = Provider<SymptomAiService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SymptomAiService(client);
});

/// Provider for SymptomRepository
final symptomRepositoryProvider = Provider<SymptomRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final aiService = ref.watch(symptomAiServiceProvider);
  return SymptomRepositoryImpl(client, aiService);
});

/// Notifier to manage AI Chatbot state
class ChatNotifier extends StateNotifier<ChatState> {
  final SymptomRepository _repository;
  final HealthService _healthService;

  ChatNotifier(this._repository, this._healthService) : super(ChatState()) {
    // Initial greeting
    _addBotMessage("Hello! I'm your MediBot AI assistant. How can I help you today? Please describe any symptoms you're experiencing.");
  }

  void _addBotMessage(String text) {
    state = state.copyWith(
      messages: [...state.messages, ChatMessage(text: text, isUser: false)],
    );
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    state = state.copyWith(
      messages: [...state.messages, ChatMessage(text: text, isUser: true)],
      isLoading: true,
    );

    try {
      final history = state.messages.map((m) => {
        'role': m.isUser ? 'user' : 'assistant',
        'content': m.text,
      }).toList();

      final response = await _repository.getAiResponse(text, history);
      state = state.copyWith(isLoading: false);
      _addBotMessage(response);
      
      // Auto-trigger analysis if enough context or critical symptoms
      final lowerText = text.toLowerCase();
      if (lowerText.contains('chest pain') || 
          lowerText.contains('difficulty breathing') || 
          state.messages.length >= 6) {
        analyze();
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      _addBotMessage("I'm sorry, I'm having trouble connecting right now. Please try again.");
    }
  }

  Future<void> analyze() async {
    if (state.isAnalyzing) return;
    
    state = state.copyWith(isAnalyzing: true);
    try {
      // Use the full conversation history for analysis
      final conversation = state.messages.map((m) => '${m.isUser ? "User" : "AI"}: ${m.text}').join('\n');
      
      final results = await _repository.analyzeSymptoms([], conversation: conversation);
      
      state = state.copyWith(
        predictions: results,
        isAnalyzing: false,
      );

      if (results.isNotEmpty) {
        if (results.any((p) => p.severity == 'critical' || p.severity == 'high')) {
          _addBotMessage("Based on our conversation, I've noticed some symptoms that may require urgent medical attention. Please review the analysis report below.");
        } else {
          _addBotMessage("I've analyzed your symptoms. You can view the most likely conditions in the report below.");
        }

        // Persist to Supabase
        await _healthService.saveSymptomReport(
          symptoms: [const Symptom(name: 'General Assessment')], // Placeholder for structural consistency
          predictions: results,
          overallSeverity: results.first.severity,
        );
      }
    } catch (e) {
      state = state.copyWith(isAnalyzing: false);
    }
  }
}

final chatNotifierProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(
    ref.watch(symptomRepositoryProvider),
    ref.watch(healthServiceProvider),
  );
});
