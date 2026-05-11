import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medibudget/core/services/hospital_service.dart';
import 'package:medibudget/core/shared/providers/location_provider.dart';
import 'package:medibudget/features/cost_estimation/domain/models/hospital_model.dart';

final emergencyHospitalsProvider = FutureProvider<List<Hospital>>((ref) async {
  final location = ref.watch(locationProvider);
  final service = ref.watch(hospitalServiceProvider);

  if (location.position == null && !location.isLoading && location.error == null) {
    // Trigger location fetch without awaiting here to avoid blocking and loops
    Future.microtask(() => ref.read(locationProvider.notifier).getCurrentLocation());
  }

  if (location.position == null) {
    // If we have an error, we should probably stop and show it, but for now we return empty
    // The UI can watch locationProvider separately if it needs to show location errors
    return [];
  }

  final pos = location.position!;
  return service.getNearbyHospitals(
    latitude: pos.latitude,
    longitude: pos.longitude,
    emergencyOnly: true,
  );
});
