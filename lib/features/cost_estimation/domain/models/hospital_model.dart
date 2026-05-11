import 'package:equatable/equatable.dart';

class Hospital extends Equatable {
  final String id;
  final String name;
  final String address;
  final String city;
  final double rating;
  final String type; // Public, Private, Corporate, Clinic, Pharmacy
  final bool hasEmergency;
  final String? phoneNumber;
  final String? email;
  final String? website;
  final double latitude;
  final double longitude;
  final List<String> specialties;
  final double? distanceInKm;
  final String? openingHours;
  final bool isOpen;
  final String? houseNumber;
  final String? street;
  final String? suburb;
  final String? postcode;

  const Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.rating,
    required this.type,
    this.hasEmergency = false,
    this.phoneNumber,
    this.email,
    this.website,
    required this.latitude,
    required this.longitude,
    this.specialties = const [],
    this.distanceInKm,
    this.openingHours,
    this.isOpen = true,
    this.houseNumber,
    this.street,
    this.suburb,
    this.postcode,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      type: json['type'] ?? 'Private',
      hasEmergency: json['is_emergency_available'] ?? false,
      phoneNumber: json['phone_number'],
      email: json['email'],
      website: json['website'],
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      specialties: List<String>.from(json['specialties'] ?? []),
      distanceInKm: (json['distance'] as num?)?.toDouble(),
      openingHours: json['opening_hours'],
      isOpen: json['is_open'] ?? true,
    );
  }

  factory Hospital.fromGeoapify(Map<String, dynamic> feature) {
    final props = feature['properties'];
    final geometry = feature['geometry'];
    final coords = geometry['coordinates'];
    final categories = List<String>.from(props['categories'] ?? []);

    return Hospital(
      id: props['place_id'] ?? props['osm_id']?.toString() ?? '',
      name: props['name'] ?? props['street'] ?? 'Medical Center',
      address: props['formatted'] ?? '',
      city: props['city'] ?? '',
      rating: 4.2, // Geoapify doesn't provide rating easily
      type: _inferType(categories),
      hasEmergency: _checkEmergency(categories),
      phoneNumber: props['contact:phone'] ?? props['phone'],
      email: props['contact:email'] ?? props['email'],
      website: props['contact:website'] ?? props['website'],
      latitude: coords[1].toDouble(),
      longitude: coords[0].toDouble(),
      specialties: _extractSpecialties(categories),
      distanceInKm: (props['distance'] as num?)?.toDouble() != null 
          ? (props['distance'] as num).toDouble() / 1000 
          : null,
      openingHours: props['opening_hours'],
      isOpen: props['opening_hours_status'] == 'open',
      houseNumber: props['housenumber'],
      street: props['street'],
      suburb: props['suburb'],
      postcode: props['postcode'],
    );
  }

  static String _inferType(List<String> categories) {
    if (categories.contains('healthcare.hospital.public')) return 'Public';
    if (categories.contains('healthcare.hospital.private')) return 'Private';
    if (categories.contains('healthcare.clinic')) return 'Clinic';
    if (categories.contains('healthcare.pharmacy')) return 'Pharmacy';
    return 'General';
  }

  static bool _checkEmergency(List<String> categories) {
    return categories.contains('healthcare.hospital.emergency') || 
           categories.any((c) => c.contains('emergency'));
  }

  static List<String> _extractSpecialties(List<String> categories) {
    return categories
        .where((c) => c.startsWith('healthcare.'))
        .map((c) => c.split('.').last)
        .where((s) => s != 'hospital' && s != 'clinic' && s != 'pharmacy')
        .toList();
  }

  Hospital copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    double? rating,
    String? type,
    bool? hasEmergency,
    String? phoneNumber,
    String? email,
    String? website,
    double? latitude,
    double? longitude,
    List<String>? specialties,
    double? distanceInKm,
    String? openingHours,
    bool? isOpen,
  }) {
    return Hospital(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      rating: rating ?? this.rating,
      type: type ?? this.type,
      hasEmergency: hasEmergency ?? this.hasEmergency,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      website: website ?? this.website,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      specialties: specialties ?? this.specialties,
      distanceInKm: distanceInKm ?? this.distanceInKm,
      openingHours: openingHours ?? this.openingHours,
      isOpen: isOpen ?? this.isOpen,
    );
  }

  @override
  List<Object?> get props => [id, name, type, specialties, distanceInKm];
}
