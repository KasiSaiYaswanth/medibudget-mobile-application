import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/hospital_service.dart';
import '../../../../core/shared/providers/location_provider.dart';
import '../../domain/models/hospital_model.dart';

/// Legacy provider kept for compatibility with RecommendedHospitalsScreen
/// while using the new discovery logic.
final nearbyHospitalsProvider = FutureProvider.family<List<Hospital>, String?>((ref, specialty) async {
  final location = ref.watch(locationProvider);
  final service = ref.watch(hospitalServiceProvider);

  if (location.position == null && !location.isLoading && location.error == null) {
    Future.microtask(() => ref.read(locationProvider.notifier).getCurrentLocation());
  }

  if (location.position == null) return [];

  final pos = location.position!;
  return service.discoverNearbyHospitals(
    latitude: pos.latitude,
    longitude: pos.longitude,
    searchQuery: specialty,
    categories: ['healthcare.hospital', 'healthcare.clinic'],
  );
});
