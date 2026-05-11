import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/insurance_models.dart';
import 'dart:math';

class InsuranceState {
  final InsuranceCalculationResult? result;

  InsuranceState({this.result});

  InsuranceState copyWith({InsuranceCalculationResult? result}) {
    return InsuranceState(
      result: result ?? this.result,
    );
  }
}

class InsuranceNotifier extends StateNotifier<InsuranceState> {
  InsuranceNotifier() : super(InsuranceState());

  void calculate({
    required double treatmentCost,
    required double coveragePercent,
    required double maxClaimLimit,
    required double coPayPercent,
    required double deductible,
    required String providerName,
    required String policyType,
  }) {
    final tc = treatmentCost;
    final cv = coveragePercent;
    final cl = maxClaimLimit;
    final coPayPct = coPayPercent;
    final ded = deductible;

    // Step 1: Raw coverage
    final rawCoverage = tc * (cv / 100);

    // Step 2: Apply claim limit
    final limitExceeded = rawCoverage > cl;
    double finalCoverage = limitExceeded ? cl : rawCoverage;

    // Step 3: Apply deductible
    final deductibleAmount = min(ded, tc);
    final costAfterDeductible = max(0.0, tc - deductibleAmount);

    // Recalculate coverage on cost after deductible
    final rawCoverageAfterDed = costAfterDeductible * (cv / 100);
    finalCoverage = min(rawCoverageAfterDed, cl);

    // Step 4: Apply co-payment
    final coPaymentAmount = (finalCoverage * (coPayPct / 100)).roundToDouble();
    finalCoverage = (finalCoverage - coPaymentAmount).roundToDouble();

    // Patient payable
    final patientPayable = (tc - finalCoverage).roundToDouble();

    state = state.copyWith(
      result: InsuranceCalculationResult(
        treatmentCost: tc,
        coveragePercent: cv,
        maxClaimLimit: cl,
        rawCoverage: rawCoverage.roundToDouble(),
        finalCoverage: finalCoverage,
        patientPayable: patientPayable,
        coPaymentAmount: coPaymentAmount,
        deductibleAmount: deductibleAmount.roundToDouble(),
        limitExceeded: limitExceeded,
        providerName: providerName,
        policyType: policyType,
      ),
    );
  }

  void reset() {
    state = InsuranceState(result: null);
  }
}

final insuranceNotifierProvider = StateNotifierProvider<InsuranceNotifier, InsuranceState>((ref) {
  return InsuranceNotifier();
});
