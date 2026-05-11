import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/shared/providers/supabase_provider.dart';
import '../../data/repositories/health_repository_impl.dart';
import '../../domain/models/health_models.dart';

final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return HealthRepositoryImpl(client);
});

final healthHistoryProvider = FutureProvider<List<HealthRecord>>((ref) {
  return ref.watch(healthRepositoryProvider).getHistory();
});

final healthScoreProvider = FutureProvider<double>((ref) {
  return ref.watch(healthRepositoryProvider).getHealthScore();
});

final healthSavingsProvider = FutureProvider<double>((ref) {
  return ref.watch(healthRepositoryProvider).getTotalSavings();
});

final userInsuranceProvider = FutureProvider<Map<String, dynamic>?>((ref) {
  return ref.watch(healthRepositoryProvider).getUserInsurance();
});
