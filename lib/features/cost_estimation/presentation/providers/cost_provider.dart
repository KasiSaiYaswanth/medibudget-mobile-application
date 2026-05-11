import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/shared/providers/supabase_provider.dart';
import '../../../../core/services/health_service.dart';
import '../../domain/models/cost_models.dart';
import '../../domain/repositories/cost_repository.dart';
import '../../data/repositories/cost_repository_impl.dart';

/// Provider for CostRepository
final costRepositoryProvider = Provider<CostRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final healthService = ref.watch(healthServiceProvider);
  return CostRepositoryImpl(client, healthService);
});

/// State for cost estimation
class CostEstimationState {
  final EstimationResult? estimate;
  final bool isLoading;
  final String? error;

  CostEstimationState({this.estimate, this.isLoading = false, this.error});

  CostEstimationState copyWith({EstimationResult? estimate, bool? isLoading, String? error}) {
    return CostEstimationState(
      estimate: estimate ?? this.estimate,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Notifier for cost estimation
class CostNotifier extends StateNotifier<CostEstimationState> {
  final CostRepository _repository;

  CostNotifier(this._repository) : super(CostEstimationState());

  Future<void> calculateEstimate(String condition, String city, String hospitalType) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final estimate = await _repository.getEstimate(condition, city, hospitalType);
      state = state.copyWith(estimate: estimate, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final costNotifierProvider = StateNotifierProvider<CostNotifier, CostEstimationState>((ref) {
  return CostNotifier(ref.watch(costRepositoryProvider));
});
