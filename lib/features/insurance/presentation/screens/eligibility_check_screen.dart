import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/app_text_field.dart';
import '../../../cost_estimation/domain/models/cost_models.dart';
import '../../data/local/schemes_db.dart';

class EligibilityCheckScreen extends ConsumerStatefulWidget {
  const EligibilityCheckScreen({super.key});

  @override
  ConsumerState<EligibilityCheckScreen> createState() => _EligibilityCheckScreenState();
}

class _EligibilityCheckScreenState extends ConsumerState<EligibilityCheckScreen> {
  final _incomeController = TextEditingController();
  
  String _state = '';
  String _hasRationCard = 'no';
  String _rationCardType = '';
  String _employment = '';
  String _category = 'general';
  
  List<SchemeResult>? _results;
  bool _isCalculating = false;

  void _checkEligibility() {
    setState(() => _isCalculating = true);

    // Simulate slight delay for UX
    Future.delayed(const Duration(milliseconds: 600), () {
      final annualIncome = double.tryParse(_incomeController.text) ?? 0.0;
      final isGovEmployee = _employment == 'government';
      final isBPL = _rationCardType == 'white' || _rationCardType == 'yellow' || _rationCardType == 'antyodaya';

      final List<SchemeResult> eligibilityResults = [];

      // 1. PM-JAY
      final pmjayEligible = annualIncome <= 300000 && _hasRationCard == 'yes' && isBPL;
      eligibilityResults.add(SchemeResult(
        name: "Ayushman Bharat (PM-JAY)",
        eligible: pmjayEligible,
        coverage: "₹5,00,000 per family/year",
        reason: pmjayEligible
            ? "Income below ₹3L and BPL/eligible ration card holder"
            : annualIncome > 300000
                ? "Income exceeds ₹3,00,000 limit"
                : "BPL ration card (White/Yellow/Antyodaya) required",
        details: "National health protection covering 1,949 procedures at empanelled hospitals across India. Cashless and paperless at point of care.",
      ));

      // 2. ESI
      final esiEligible = _employment == 'private' && annualIncome <= 252000;
      eligibilityResults.add(SchemeResult(
        name: "ESI (Employee State Insurance)",
        eligible: esiEligible,
        coverage: "Full medical coverage for employee & family",
        reason: esiEligible
            ? "Private sector employee with qualifying salary (≤ ₹21,000/month)"
            : _employment != 'private'
                ? "Only for organized private sector employees"
                : "Salary exceeds ₹21,000/month limit",
        details: "Covers medical, sickness, maternity, disability, and dependent benefits.",
      ));

      // 3. CGHS
      eligibilityResults.add(SchemeResult(
        name: "CGHS (Central Gov Health Scheme)",
        eligible: isGovEmployee,
        coverage: "Comprehensive healthcare + ₹5,00,000 empanelled hospitals",
        reason: isGovEmployee
            ? "Central government employee – eligible for CGHS"
            : "Only for central government employees, pensioners, and their dependents",
        details: "Covers OPD, specialists, diagnostics, hospitalization. Available in 76 cities. CGHS card required.",
      ));

      // 4. ECHS
      eligibilityResults.add(SchemeResult(
        name: "ECHS (Ex-Servicemen Contributory Health Scheme)",
        eligible: _employment == 'defence',
        coverage: "Comprehensive medical cover for veterans",
        reason: _employment == 'defence'
            ? "Defence personnel / ex-serviceman eligible"
            : "Only for ex-servicemen and their dependents",
        details: "Free treatment at 433 ECHS polyclinics and empanelled hospitals for defence personnel.",
      ));

      // 5. SC/ST Specific
      if (_category == 'sc' || _category == 'st') {
        final scstEligible = annualIncome <= 250000;
        eligibilityResults.add(SchemeResult(
          name: "Post-Matric Scholarship Health Benefits",
          eligible: scstEligible,
          coverage: "Health coverage under scholarship scheme",
          reason: scstEligible
              ? "SC/ST category with income within limit"
              : "Income exceeds limit for scholarship health benefits",
          details: "Additional health benefits available under post-matric scholarship for SC/ST students and families.",
        ));
      }

      // 6. State Specific
      final stateSpecific = SchemesDb.stateSchemes[_state] ?? [];
      for (final scheme in stateSpecific) {
        bool eligible = scheme.maxIncome == 0 ? true : annualIncome <= scheme.maxIncome;
        String reason = "";

        if (scheme.name.toLowerCase().contains("employee") && !isGovEmployee) {
          eligible = false;
          reason = "Only for state government employees";
        } else if (scheme.maxIncome > 0 && annualIncome > scheme.maxIncome) {
          eligible = false;
          reason = "Income exceeds ₹${(scheme.maxIncome / 100000).toStringAsFixed(1)}L limit";
        } else {
          eligible = true;
          reason = scheme.maxIncome == 0
              ? "Universal scheme / eligible based on criteria"
              : "Income within ₹${(scheme.maxIncome / 100000).toStringAsFixed(1)}L limit";
        }

        eligibilityResults.add(SchemeResult(
          name: scheme.name,
          eligible: eligible,
          coverage: scheme.coverage,
          reason: reason,
          details: scheme.details,
        ));
      }

      // 7. Jan Aushadhi
      eligibilityResults.add(const SchemeResult(
        name: "Pradhan Mantri Bhartiya Janaushadhi Pariyojana (PMBJP)",
        eligible: true,
        coverage: "50-90% discount on medicines",
        reason: "Available to all Indian citizens – no income criteria",
        details: "9,500+ Jan Aushadhi Kendras providing quality generic medicines at 50-90% lower prices than branded equivalents.",
      ));

      if (mounted) {
        setState(() {
          _results = eligibilityResults;
          _isCalculating = false;
        });
      }
    });
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // State
        const Text('State', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _state.isEmpty ? null : _state,
          decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
          items: SchemesDb.indianStates.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _state = v ?? ''),
          hint: const Text('Select your state'),
        ),
        const SizedBox(height: 16),

        // Income
        const Text('Annual Household Income (₹)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        AppTextField(
          controller: _incomeController,
          hint: 'e.g. 250000',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),

        // Ration Card
        const Text('Ration Card', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _hasRationCard,
          decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
          items: const [
            DropdownMenuItem(value: 'yes', child: Text('Yes')),
            DropdownMenuItem(value: 'no', child: Text('No')),
          ],
          onChanged: (v) => setState(() => _hasRationCard = v ?? 'no'),
        ),
        const SizedBox(height: 16),

        if (_hasRationCard == 'yes') ...[
          const Text('Ration Card Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _rationCardType.isEmpty ? null : _rationCardType,
            decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
            items: const [
              DropdownMenuItem(value: 'antyodaya', child: Text('Antyodaya (AAY) - Poorest')),
              DropdownMenuItem(value: 'white', child: Text('White / BPL Card')),
              DropdownMenuItem(value: 'yellow', child: Text('Yellow Card')),
              DropdownMenuItem(value: 'orange', child: Text('Orange / Priority Card')),
              DropdownMenuItem(value: 'pink', child: Text('Pink / APL Card')),
            ],
            onChanged: (v) => setState(() => _rationCardType = v ?? ''),
            hint: const Text('Select ration card type'),
          ),
          const SizedBox(height: 16),
        ],

        // Employment
        const Text('Employment Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _employment.isEmpty ? null : _employment,
          decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
          items: const [
            DropdownMenuItem(value: 'government', child: Text('Central Government Employee')),
            DropdownMenuItem(value: 'state-government', child: Text('State Government Employee')),
            DropdownMenuItem(value: 'defence', child: Text('Defence / Ex-Serviceman')),
            DropdownMenuItem(value: 'private', child: Text('Private Sector (Organized)')),
            DropdownMenuItem(value: 'unorganized', child: Text('Unorganized Sector / Daily Wage')),
            DropdownMenuItem(value: 'self-employed', child: Text('Self-Employed / Business')),
            DropdownMenuItem(value: 'farmer', child: Text('Farmer / Agriculture')),
            DropdownMenuItem(value: 'student', child: Text('Student')),
            DropdownMenuItem(value: 'unemployed', child: Text('Unemployed')),
            DropdownMenuItem(value: 'retired', child: Text('Retired / Pensioner')),
          ],
          onChanged: (v) => setState(() => _employment = v ?? ''),
          hint: const Text('Select employment type'),
        ),
        const SizedBox(height: 16),

        // Category
        const Text('Social Category', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _category,
          decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
          items: const [
            DropdownMenuItem(value: 'general', child: Text('General')),
            DropdownMenuItem(value: 'obc', child: Text('OBC')),
            DropdownMenuItem(value: 'sc', child: Text('SC (Scheduled Caste)')),
            DropdownMenuItem(value: 'st', child: Text('ST (Scheduled Tribe)')),
            DropdownMenuItem(value: 'ews', child: Text('EWS (Economically Weaker Section)')),
          ],
          onChanged: (v) => setState(() => _category = v ?? 'general'),
        ),
        const SizedBox(height: 32),

        AppButton(
          text: 'Check Eligibility',
          isLoading: _isCalculating,
          onPressed: _state.isEmpty || _incomeController.text.isEmpty || _employment.isEmpty ? null : _checkEligibility,
        ),
      ],
    );
  }

  Widget _buildResults() {
    if (_results == null) return const SizedBox.shrink();

    final eligible = _results!.where((r) => r.eligible).toList();
    final notEligible = _results!.where((r) => !r.eligible).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 48),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Results', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('${eligible.length} of ${_results!.length} schemes eligible', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 16),

        if (eligible.isNotEmpty) ...[
          const Text('✅ Eligible Schemes', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...eligible.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              variant: AppCardVariant.outlined,
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(r.reason, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 8),
                        Text('Coverage: ${r.coverage}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
                        if (r.details != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: AppColors.grey50, borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline, size: 14, color: Colors.grey),
                                const SizedBox(width: 8),
                                Expanded(child: Text(r.details!, style: const TextStyle(fontSize: 12, color: Colors.grey))),
                              ],
                            ),
                          )
                        ]
                      ],
                    ),
                  )
                ],
              ),
            ),
          )),
        ],

        if (notEligible.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('❌ Not Eligible', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...notEligible.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Opacity(
              opacity: 0.7,
              child: AppCard(
                variant: AppCardVariant.outlined,
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.cancel, color: Colors.grey, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(r.reason, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          )),
        ]
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scheme Eligibility')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your Information', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Fill in your details to check eligibility across all central and state schemes.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            _buildForm(),
            _buildResults(),
          ],
        ),
      ),
    );
  }
}
