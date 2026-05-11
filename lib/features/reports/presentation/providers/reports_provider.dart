import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/shared/providers/supabase_provider.dart';
import '../../data/repositories/reports_repository_impl.dart';
import '../../domain/models/report_models.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ReportsRepositoryImpl(client);
});

final medicalReportsProvider = FutureProvider<List<MedicalReport>>((ref) {
  return ref.watch(reportsRepositoryProvider).getReports();
});
