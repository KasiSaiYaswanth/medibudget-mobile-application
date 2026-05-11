import 'package:equatable/equatable.dart';

/// MediBudget — Symptom Model
class Symptom extends Equatable {
  final String name;
  final String severity; // mild, moderate, severe
  final String? duration;
  final String? bodyPart;

  const Symptom({
    required this.name,
    this.severity = 'mild',
    this.duration,
    this.bodyPart,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'severity': severity,
    'duration': duration,
    'body_part': bodyPart,
  };

  @override
  List<Object?> get props => [name, severity, duration, bodyPart];
}

/// MediBudget — Predicted Condition Model
class PredictedCondition extends Equatable {
  final String name;
  final double probability;
  final String description;
  final String severity;
  final String recommendedSpecialist;
  final List<String> recommendedTests;

  const PredictedCondition({
    required this.name,
    required this.probability,
    required this.description,
    required this.severity,
    required this.recommendedSpecialist,
    this.recommendedTests = const [],
  });

  factory PredictedCondition.fromJson(Map<String, dynamic> json) {
    return PredictedCondition(
      name: json['name'],
      probability: (json['probability'] as num).toDouble(),
      description: json['description'] ?? '',
      severity: json['severity'] ?? 'low',
      recommendedSpecialist: json['recommended_specialist'] ?? 'General Physician',
      recommendedTests: List<String>.from(json['recommended_tests'] ?? []),
    );
  }

  @override
  List<Object?> get props => [name, probability, severity];
}
