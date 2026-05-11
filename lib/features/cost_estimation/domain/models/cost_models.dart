import 'package:equatable/equatable.dart';

/// MediBudget — Treatment Cost Model
class TreatmentCost extends Equatable {
  final String conditionName;
  final String hospitalType; // Govt, Private, Corporate
  final String cityTier; // Tier 1, Tier 2, Tier 3
  final double minCost;
  final double maxCost;
  final double averageCost;
  final List<CostComponent> components;

  const TreatmentCost({
    required this.conditionName,
    required this.hospitalType,
    required this.cityTier,
    required this.minCost,
    required this.maxCost,
    required this.averageCost,
    this.components = const [],
  });

  @override
  List<Object?> get props => [conditionName, hospitalType, cityTier];
}

class CostComponent {
  final String name;
  final double amount;
  final String? description;

  const CostComponent({required this.name, required this.amount, this.description});
}

/// MediBudget — Govt Scheme Model
class GovtScheme extends Equatable {
  final String id;
  final String name;
  final String description;
  final double coverageAmount;
  final List<String> eligibilityCriteria;
  final List<String> benefits;
  final String howToApply;
  final double? incomeLimit;
  final String? state;
  final bool isBplRequired;

  const GovtScheme({
    required this.id,
    required this.name,
    required this.description,
    required this.coverageAmount,
    this.eligibilityCriteria = const [],
    this.benefits = const [],
    required this.howToApply,
    this.incomeLimit,
    this.state,
    this.isBplRequired = false,
  });

  @override
  List<Object?> get props => [id];
}

/// MediBudget — Detailed Estimation Result Model
class EstimationResult extends Equatable {
  final String condition;
  final String city;
  final String hospitalType;
  final double consultation;
  final double tests;
  final double medicines;
  final double treatment;
  final double total;
  final double cityMultiplier;
  final double hospitalMultiplier;
  final List<String> recommendedTests;
  final List<String> recommendedMedicines;
  final bool isOfflineEstimate;

  const EstimationResult({
    required this.condition,
    required this.city,
    required this.hospitalType,
    required this.consultation,
    required this.tests,
    required this.medicines,
    required this.treatment,
    required this.total,
    required this.cityMultiplier,
    required this.hospitalMultiplier,
    this.recommendedTests = const [],
    this.recommendedMedicines = const [],
    this.isOfflineEstimate = false,
  });

  @override
  List<Object?> get props => [condition, city, hospitalType, total];
}

/// MediBudget — Scheme Result Model
class SchemeResult extends Equatable {
  final String name;
  final bool eligible;
  final String coverage;
  final String reason;
  final String? details;

  const SchemeResult({
    required this.name,
    required this.eligible,
    required this.coverage,
    required this.reason,
    this.details,
  });

  @override
  List<Object?> get props => [name, eligible, coverage, reason];
}

