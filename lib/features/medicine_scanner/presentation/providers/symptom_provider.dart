import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/shared/providers/supabase_provider.dart';
import '../../domain/models/symptom_models.dart';
import '../../domain/services/symptom_service.dart';

final symptomServiceProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SymptomService(client);
});

class SymptomState {
  final List<Symptom> symptoms;
  final String? selectedSymptomId;
  final List<SymptomMedicine> recommendedMedicines;
  final bool isLoading;
  final String? error;

  SymptomState({
    this.symptoms = const [],
    this.selectedSymptomId,
    this.recommendedMedicines = const [],
    this.isLoading = false,
    this.error,
  });

  SymptomState copyWith({
    List<Symptom>? symptoms,
    String? selectedSymptomId,
    List<SymptomMedicine>? recommendedMedicines,
    bool? isLoading,
    String? error,
  }) {
    return SymptomState(
      symptoms: symptoms ?? this.symptoms,
      selectedSymptomId: selectedSymptomId ?? this.selectedSymptomId,
      recommendedMedicines: recommendedMedicines ?? this.recommendedMedicines,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class SymptomNotifier extends StateNotifier<SymptomState> {
  final SymptomService _service;

  SymptomNotifier(this._service) : super(SymptomState()) {
    loadSymptoms();
  }

  Future<void> loadSymptoms() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final symptoms = await _service.getSymptoms();
      state = state.copyWith(symptoms: symptoms, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> selectSymptom(String symptomId) async {
    if (state.selectedSymptomId == symptomId) {
      state = state.copyWith(selectedSymptomId: null, recommendedMedicines: []);
      return;
    }

    state = state.copyWith(selectedSymptomId: symptomId, isLoading: true);
    try {
      final medicines = await _service.getMedicinesBySymptom(symptomId);
      state = state.copyWith(recommendedMedicines: medicines, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final symptomNotifierProvider = StateNotifierProvider<SymptomNotifier, SymptomState>((ref) {
  final service = ref.watch(symptomServiceProvider);
  return SymptomNotifier(service);
});
