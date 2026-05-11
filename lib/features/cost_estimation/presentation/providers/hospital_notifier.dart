import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/hospital_service.dart';
import '../../../../core/shared/providers/location_provider.dart';
import '../../domain/models/hospital_model.dart';

class HospitalLocatorState {
  final List<Hospital> hospitals;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final List<String> activeFilters;
  final double searchRadius;

  HospitalLocatorState({
    this.hospitals = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.activeFilters = const ['healthcare.hospital'],
    this.searchRadius = 10,
  });

  HospitalLocatorState copyWith({
    List<Hospital>? hospitals,
    bool? isLoading,
    String? error,
    String? searchQuery,
    List<String>? activeFilters,
    double? searchRadius,
  }) {
    return HospitalLocatorState(
      hospitals: hospitals ?? this.hospitals,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      searchQuery: searchQuery ?? this.searchQuery,
      activeFilters: activeFilters ?? this.activeFilters,
      searchRadius: searchRadius ?? this.searchRadius,
    );
  }
}

class HospitalNotifier extends StateNotifier<HospitalLocatorState> {
  final HospitalService _hospitalService;
  final Ref _ref;
  Timer? _debounce;

  HospitalNotifier(this._hospitalService, this._ref) : super(HospitalLocatorState()) {
    // Automatically fetch when position becomes available
    _ref.listen(locationProvider, (previous, next) {
      if (next.position != null && previous?.position == null) {
        fetchHospitals();
      }
    });
  }

  Future<void> fetchHospitals() async {
    final location = _ref.read(locationProvider);
    if (location.position == null) {
      await _ref.read(locationProvider.notifier).getCurrentLocation();
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final results = await _hospitalService.discoverNearbyHospitals(
        latitude: location.position!.latitude,
        longitude: location.position!.longitude,
        radiusInKm: state.searchRadius,
        categories: state.activeFilters,
        searchQuery: state.searchQuery,
      );

      state = state.copyWith(
        isLoading: false,
        hospitals: results,
        error: results.isEmpty ? 'No hospitals found in this area.' : null,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load hospitals. Tap to retry.');
    }
  }

  void updateSearch(String query) {
    state = state.copyWith(searchQuery: query);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchHospitals();
    });
  }

  void toggleFilter(String filter) {
    List<String> filters = List.from(state.activeFilters);
    if (filters.contains(filter)) {
      if (filters.length > 1) filters.remove(filter);
    } else {
      filters.add(filter);
    }
    state = state.copyWith(activeFilters: filters);
    fetchHospitals();
  }

  void updateRadius(double radius) {
    state = state.copyWith(searchRadius: radius);
    fetchHospitals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final hospitalLocatorProvider = StateNotifierProvider<HospitalNotifier, HospitalLocatorState>((ref) {
  final service = ref.watch(hospitalServiceProvider);
  return HospitalNotifier(service, ref);
});
