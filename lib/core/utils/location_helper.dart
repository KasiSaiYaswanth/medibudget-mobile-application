import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationHelper {
  /// Request permission and get current city
  static Future<String?> getCurrentCity() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null; // Location services are not enabled
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null; // Location permissions are denied
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null; // Location permissions are permanently denied
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low, // Lower accuracy is faster and sufficient for city
      );

      // Get placemarks from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        // locality usually contains the city name
        // subAdministrativeArea can also contain the district/city
        String? city = place.locality;
        if (city == null || city.isEmpty) {
          city = place.subAdministrativeArea;
        }
        return city;
      }
    } catch (e) {
      // Ignore errors (fallback to manual)
    }
    return null;
  }
}
