import 'package:equatable/equatable.dart';
import 'medicine_models.dart';

class Symptom extends Equatable {
  final String id;
  final String name;
  final String iconName;

  const Symptom({
    required this.id,
    required this.name,
    required this.iconName,
  });

  @override
  List<Object?> get props => [id, name];

  factory Symptom.fromJson(Map<String, dynamic> json) {
    return Symptom(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      iconName: json['icon_name'] ?? 'medication',
    );
  }
}

class SymptomMedicine extends Equatable {
  final String id;
  final Medicine medicine;
  final String strength;
  final bool isOtc;
  final String commonDosage;
  final String usageNotes;
  final List<String> diseasesTreated;

  const SymptomMedicine({
    required this.id,
    required this.medicine,
    required this.strength,
    this.isOtc = true,
    required this.commonDosage,
    required this.usageNotes,
    this.diseasesTreated = const [],
  });

  @override
  List<Object?> get props => [id, medicine];

  factory SymptomMedicine.fromJson(Map<String, dynamic> json) {
    return SymptomMedicine(
      id: json['id'] ?? '',
      medicine: Medicine.fromJson(json['medicines'] ?? {}),
      strength: json['strength'] ?? '',
      isOtc: json['is_otc'] ?? true,
      commonDosage: json['common_dosage'] ?? '',
      usageNotes: json['usage_notes'] ?? '',
      diseasesTreated: List<String>.from(json['diseases_treated'] ?? []),
    );
  }
}
