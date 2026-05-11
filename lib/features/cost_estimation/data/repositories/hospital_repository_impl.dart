import '../../domain/models/hospital_model.dart';
import '../../../../core/services/hospital_service.dart';

abstract class HospitalRepository {
  Future<List<Hospital>> getNearbyHospitals({
    required double lat,
    required double lon,
    double radius = 10,
    List<String> categories = const ['healthcare.hospital'],
    String? query,
  });
}

class HospitalRepositoryImpl implements HospitalRepository {
  final HospitalService _service;

  HospitalRepositoryImpl(this._service);

  @override
  Future<List<Hospital>> getNearbyHospitals({
    required double lat,
    required double lon,
    double radius = 10,
    List<String> categories = const ['healthcare.hospital'],
    String? query,
  }) {
    return _service.discoverNearbyHospitals(
      latitude: lat,
      longitude: lon,
      radiusInKm: radius,
      categories: categories,
      searchQuery: query,
    );
  }
}
