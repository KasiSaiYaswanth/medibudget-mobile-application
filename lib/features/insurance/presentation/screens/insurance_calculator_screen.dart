import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/app_text_field.dart';
import '../../../../core/config/router.dart';
import '../../../cost_estimation/presentation/providers/cost_provider.dart';
import '../providers/insurance_provider.dart';

class InsuranceCalculatorScreen extends ConsumerStatefulWidget {
  const InsuranceCalculatorScreen({super.key});

  @override
  ConsumerState<InsuranceCalculatorScreen> createState() => _InsuranceCalculatorScreenState();
}

class _InsuranceCalculatorScreenState extends ConsumerState<InsuranceCalculatorScreen> {
  late final TextEditingController _treatmentCostController;
  final _customCoverageController = TextEditingController();
  final _customClaimLimitController = TextEditingController();
  final _coPayController = TextEditingController();
  final _deductibleController = TextEditingController();

  String _provider = '';
  String _policyType = 'individual';
  String _coveragePercent = '';
  String _maxClaimLimit = '';
  bool _showAdvanced = false;

  final _insuranceProviders = [
    {'value': 'star_health', 'label': 'Star Health Insurance'},
    {'value': 'icici_lombard', 'label': 'ICICI Lombard'},
    {'value': 'hdfc_ergo', 'label': 'HDFC Ergo'},
    {'value': 'bajaj_allianz', 'label': 'Bajaj Allianz'},
    {'value': 'niva_bupa', 'label': 'Niva Bupa (Max Bupa)'},
    {'value': 'care_health', 'label': 'Care Health Insurance'},
    {'value': 'tata_aig', 'label': 'Tata AIG'},
    {'value': 'sbi_general', 'label': 'SBI General Insurance'},
    {'value': 'new_india', 'label': 'New India Assurance'},
    {'value': 'oriental', 'label': 'Oriental Insurance'},
    {'value': 'united_india', 'label': 'United India Insurance'},
    {'value': 'national', 'label': 'National Insurance'},
    {'value': 'manipal_cigna', 'label': 'ManipalCigna'},
    {'value': 'aditya_birla', 'label': 'Aditya Birla Health'},
    {'value': 'reliance_general', 'label': 'Reliance General'},
    {'value': 'digit', 'label': 'Go Digit Insurance'},
    {'value': 'acko', 'label': 'Acko General Insurance'},
    {'value': 'chola_ms', 'label': 'Cholamandalam MS'},
    {'value': 'iffco_tokio', 'label': 'IFFCO Tokio'},
    {'value': 'other', 'label': 'Other Provider'},
  ];

  final _policyTypes = [
    {'value': 'individual', 'label': 'Individual'},
    {'value': 'family_floater', 'label': 'Family Floater'},
    {'value': 'group', 'label': 'Group / Employer'},
    {'value': 'top_up', 'label': 'Super Top-Up'},
  ];

  final _coveragePresets = [
    {'value': '60', 'label': '60%'},
    {'value': '70', 'label': '70%'},
    {'value': '75', 'label': '75%'},
    {'value': '80', 'label': '80%'},
    {'value': '90', 'label': '90%'},
    {'value': '100', 'label': '100%'},
  ];

  final _claimLimitPresets = [
    {'value': '100000', 'label': '₹1 Lakh'},
    {'value': '200000', 'label': '₹2 Lakh'},
    {'value': '300000', 'label': '₹3 Lakh'},
    {'value': '500000', 'label': '₹5 Lakh'},
    {'value': '1000000', 'label': '₹10 Lakh'},
    {'value': '2500000', 'label': '₹25 Lakh'},
    {'value': '5000000', 'label': '₹50 Lakh'},
  ];

  @override
  void initState() {
    super.initState();
    final estimateState = ref.read(costNotifierProvider);
    _treatmentCostController = TextEditingController(
      text: estimateState.estimate?.total != null ? estimateState.estimate!.total.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _treatmentCostController.dispose();
    _customCoverageController.dispose();
    _customClaimLimitController.dispose();
    _coPayController.dispose();
    _deductibleController.dispose();
    super.dispose();
  }

  double _getCoverageValue() {
    if (_coveragePercent == 'custom') return double.tryParse(_customCoverageController.text) ?? 0;
    return double.tryParse(_coveragePercent) ?? 0;
  }

  double _getClaimLimitValue() {
    if (_maxClaimLimit == 'custom') return double.tryParse(_customClaimLimitController.text) ?? 0;
    return double.tryParse(_maxClaimLimit) ?? 0;
  }

  bool _isValid() {
    final cv = _getCoverageValue();
    final cl = _getClaimLimitValue();
    final tc = double.tryParse(_treatmentCostController.text) ?? 0;
    return _provider.isNotEmpty && cv > 0 && cv <= 100 && cl > 0 && tc > 0;
  }

  void _calculate() {
    final providerObj = _insuranceProviders.firstWhere((p) => p['value'] == _provider);
    final policyObj = _policyTypes.firstWhere((p) => p['value'] == _policyType);

    ref.read(insuranceNotifierProvider.notifier).calculate(
          treatmentCost: double.tryParse(_treatmentCostController.text) ?? 0,
          coveragePercent: _getCoverageValue(),
          maxClaimLimit: _getClaimLimitValue(),
          coPayPercent: double.tryParse(_coPayController.text) ?? 0,
          deductible: double.tryParse(_deductibleController.text) ?? 0,
          providerName: providerObj['label']!,
          policyType: policyObj['label']!,
        );
    
    context.push(AppRoutes.finalPayable);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insurance Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Insurance Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Enter your policy information to understand your out-of-pocket costs.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),

            // Treatment Cost
            AppCard(
              variant: AppCardVariant.elevated,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Treatment Cost', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Enter estimated cost', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _treatmentCostController,
                    hint: 'e.g. 50000',
                    prefixIcon: Icons.currency_rupee,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Provider & Policy Type
            AppCard(
              variant: AppCardVariant.elevated,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Policy Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  
                  const Text('Insurance Provider', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _provider.isEmpty ? null : _provider,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
                    items: _insuranceProviders.map((p) => DropdownMenuItem(value: p['value'], child: Text(p['label']!))).toList(),
                    onChanged: (v) => setState(() => _provider = v ?? ''),
                    hint: const Text('Select your insurer'),
                  ),
                  const SizedBox(height: 16),

                  const Text('Policy Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _policyType,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
                    items: _policyTypes.map((p) => DropdownMenuItem(value: p['value'], child: Text(p['label']!))).toList(),
                    onChanged: (v) => setState(() => _policyType = v ?? 'individual'),
                  ),
                  const SizedBox(height: 16),

                  const Text('Coverage Percentage', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _coveragePercent.isEmpty ? null : _coveragePercent,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
                    items: [
                      ..._coveragePresets.map((p) => DropdownMenuItem(value: p['value'], child: Text(p['label']!))),
                      const DropdownMenuItem(value: 'custom', child: Text('Custom %')),
                    ],
                    onChanged: (v) => setState(() => _coveragePercent = v ?? ''),
                    hint: const Text('Select coverage %'),
                  ),
                  if (_coveragePercent == 'custom') ...[
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _customCoverageController,
                      hint: 'Enter percentage (1-100)',
                      keyboardType: TextInputType.number,
                    ),
                  ],
                  const SizedBox(height: 16),

                  const Text('Maximum Claim Limit', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _maxClaimLimit.isEmpty ? null : _maxClaimLimit,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 16)),
                    items: [
                      ..._claimLimitPresets.map((p) => DropdownMenuItem(value: p['value'], child: Text(p['label']!))),
                      const DropdownMenuItem(value: 'custom', child: Text('Custom Amount')),
                    ],
                    onChanged: (v) => setState(() => _maxClaimLimit = v ?? ''),
                    hint: const Text('Select claim limit'),
                  ),
                  if (_maxClaimLimit == 'custom') ...[
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _customClaimLimitController,
                      hint: 'Enter claim limit',
                      prefixIcon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Advanced Options
            AppCard(
              variant: AppCardVariant.elevated,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.info_outline, size: 20, color: Colors.grey),
                          SizedBox(width: 8),
                          Text('Advanced Options', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      Switch(value: _showAdvanced, onChanged: (v) => setState(() => _showAdvanced = v)),
                    ],
                  ),
                  if (_showAdvanced) ...[
                    const SizedBox(height: 16),
                    const Text('Co-payment Percentage', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _coPayController,
                      hint: 'e.g. 10 (for 10%)',
                      keyboardType: TextInputType.number,
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 4, bottom: 16),
                      child: Text('Percentage you pay from the insured amount', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),

                    const Text('Deductible Amount', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _deductibleController,
                      hint: 'e.g. 5000',
                      prefixIcon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('Initial amount you pay before insurance kicks in', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 40),

            AppButton(
              text: 'Calculate Coverage',
              icon: Icons.calculate_rounded,
              onPressed: _isValid() ? _calculate : null,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
