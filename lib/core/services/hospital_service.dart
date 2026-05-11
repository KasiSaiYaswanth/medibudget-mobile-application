import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/providers/supabase_provider.dart';
import '../../features/cost_estimation/domain/models/hospital_model.dart';
import './geoapify_service.dart';

class HospitalService {
  final SupabaseClient _client;
  final GeoapifyService _geoapify;

  HospitalService(this._client, this._geoapify);

  /// Discover hospitals near a specific location
  Future<List<Hospital>> discoverNearbyHospitals({
    required double latitude,
    required double longitude,
    double radiusInKm = 10,
    List<String> categories = const ['healthcare.hospital'],
    String? searchQuery,
  }) async {
    // 1. Fetch from Geoapify (The primary external real-time data source)
    List<Hospital> results = await _geoapify.getNearbyPlaces(
      latitude: latitude,
      longitude: longitude,
      radiusInKm: radiusInKm,
      categories: categories,
      limit: 50,
    );

    // 2. Perform local filtering if search query exists
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      results = results.where((h) => 
        h.name.toLowerCase().contains(query) || 
        h.address.toLowerCase().contains(query) ||
        h.city.toLowerCase().contains(query)
      ).toList();
    }

    // 3. Sort by distance (Geoapify bias already does this, but we reinforce it)
    results.sort((a, b) => (a.distanceInKm ?? 999).compareTo(b.distanceInKm ?? 999));

    return results;
  }

  /// Emergency quick fetch (Priority: Emergency Hospitals within 5km)
  Future<List<Hospital>> getEmergencyHospitals(double lat, double lon) async {
    return discoverNearbyHospitals(
      latitude: lat,
      longitude: lon,
      radiusInKm: 5,
      categories: ['healthcare.hospital'],
    ).then((list) => list.where((h) => h.hasEmergency).toList());
  }

  /// Compatibility alias for the emergency module
  Future<List<Hospital>> getNearbyHospitals({
    required double latitude,
    required double longitude,
    double radiusInKm = 10,
    String? type,
    bool? emergencyOnly,
    String? specialty,
  }) async {
    final list = await discoverNearbyHospitals(
      latitude: latitude,
      longitude: longitude,
      radiusInKm: radiusInKm,
      searchQuery: specialty,
    );
    
    var results = list;
    if (emergencyOnly == true) {
      results = results.where((h) => h.hasEmergency).toList();
    }
    if (type != null) {
      results = results.where((h) => h.type.toLowerCase() == type.toLowerCase()).toList();
    }
    return results;
  }

  /// Logs an emergency signal (Restored)
  Future<void> logEmergency({
    required double latitude,
    required double longitude,
    String? reason,
  }) async {
    final user = _client.auth.currentUser;
    await _client.from('emergency_logs').insert({
      'user_id': user?.id,
      'latitude': latitude,
      'longitude': longitude,
      'reason': reason ?? 'SOS Triggered',
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}

final hospitalServiceProvider = Provider<HospitalService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return HospitalService(client, GeoapifyService());
});
