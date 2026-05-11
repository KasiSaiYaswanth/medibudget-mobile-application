import 'package:equatable/equatable.dart';

class InsuranceCalculationResult extends Equatable {
  final double treatmentCost;
  final double coveragePercent;
  final double maxClaimLimit;
  final double rawCoverage;
  final double finalCoverage;
  final double patientPayable;
  final double coPaymentAmount;
  final double deductibleAmount;
  final bool limitExceeded;
  final String providerName;
  final String policyType;

  const InsuranceCalculationResult({
    required this.treatmentCost,
    required this.coveragePercent,
    required this.maxClaimLimit,
    required this.rawCoverage,
    required this.finalCoverage,
    required this.patientPayable,
    required this.coPaymentAmount,
    required this.deductibleAmount,
    required this.limitExceeded,
    required this.providerName,
    required this.policyType,
  });

  @override
  List<Object?> get props => [
        treatmentCost,
        coveragePercent,
        maxClaimLimit,
        rawCoverage,
        finalCoverage,
        patientPayable,
        coPaymentAmount,
        deductibleAmount,
        limitExceeded,
        providerName,
        policyType,
      ];
}
