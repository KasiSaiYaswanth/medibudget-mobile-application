import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class LocationState {
  final Position? position;
  final bool isLoading;
  final String? error;
  final bool isPermissionDenied;
  final bool isGpsOff;

  LocationState({
    this.position,
    this.isLoading = false,
    this.error,
    this.isPermissionDenied = false,
    this.isGpsOff = false,
  });

  LocationState copyWith({
    Position? position,
    bool? isLoading,
    String? error,
    bool? isPermissionDenied,
    bool? isGpsOff,
  }) {
    return LocationState(
      position: position ?? this.position,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isPermissionDenied: isPermissionDenied ?? this.isPermissionDenied,
      isGpsOff: isGpsOff ?? this.isGpsOff,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState());

  Future<void> getCurrentLocation() async {
    if (state.isLoading) return;
    
    state = state.copyWith(isLoading: true, error: null, isPermissionDenied: false, isGpsOff: false);
    
    try {
      // 1. Check if GPS service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(isLoading: false, isGpsOff: true, error: 'GPS is turned off. Please enable it to find nearby hospitals.');
        return;
      }

      // 2. Check and Request permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = state.copyWith(isLoading: false, isPermissionDenied: true, error: 'Location permissions are denied.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(isLoading: false, isPermissionDenied: true, error: 'Location permissions are permanently denied. Please enable them in settings.');
        return;
      }

      // 3. Fetch Position with high accuracy & timeout
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      
      state = state.copyWith(isLoading: false, position: position, error: null);
    } catch (e) {
      debugPrint('Location Error: $e');
      
      // Attempt to get last known position if current fails
      try {
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          state = state.copyWith(isLoading: false, position: lastPosition, error: 'Using last known location due to signal issues.');
          return;
        }
      } catch (_) {}

      state = state.copyWith(
        isLoading: false, 
        error: e.toString().contains('timeout') 
            ? 'Location request timed out. Please try again in an open area.' 
            : 'Could not fetch location. Tap to retry.'
      );
    }
  }

  void reset() => state = LocationState();
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier();
});
