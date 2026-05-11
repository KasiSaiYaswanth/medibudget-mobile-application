import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_endpoints.dart';
import '../../features/cost_estimation/domain/models/hospital_model.dart';

class GeoapifyService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.geoapify.com/v2',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<List<Hospital>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    double radiusInKm = 10,
    List<String> categories = const ['healthcare.hospital'],
    int limit = 20,
  }) async {
    final radiusInMeters = (radiusInKm * 1000).toInt();
    final String categoryString = categories.join(',');

    try {
      final response = await _dio.get(
        '/places',
        queryParameters: {
          'categories': categoryString,
          'filter': 'circle:$longitude,$latitude,$radiusInMeters',
          'bias': 'proximity:$longitude,$latitude',
          'limit': limit,
          'apiKey': ApiEndpoints.geoapifyApiKey,
        },
      );

      if (response.statusCode == 200) {
        final List features = response.data['features'] ?? [];
        return features
            .map((f) => Hospital.fromGeoapify(f as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('GeoapifyService Error: $e');
      if (e is DioException) {
        debugPrint('Dio error details: ${e.response?.data}');
      }
      return [];
    }
  }

  /// Optional: Use Geoapify Routing API for more accurate travel distance/time
  Future<Map<String, dynamic>?> getRouteMetadata({
    required double startLat,
    required double startLon,
    required double endLat,
    required double endLon,
    String mode = 'drive',
  }) async {
    try {
      final response = await _dio.get(
        '/routing',
        queryParameters: {
          'waypoints': '$startLat,$startLon|$endLat,$endLon',
          'mode': mode,
          'apiKey': ApiEndpoints.geoapifyApiKey,
        },
      );

      if (response.statusCode == 200) {
        final features = response.data['features'] as List;
        if (features.isNotEmpty) {
          final props = features.first['properties'];
          return {
            'distance': props['distance'], // in meters
            'time': props['time'], // in seconds
          };
        }
      }
      return null;
    } catch (e) {
      debugPrint('Geoapify Routing Error: $e');
      return null;
    }
  }
}
