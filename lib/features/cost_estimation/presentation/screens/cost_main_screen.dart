import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/utils/location_helper.dart';
import '../../../../core/config/router.dart';
import '../providers/cost_provider.dart';
import '../../data/local/cost_estimation_db.dart';

class CostMainScreen extends ConsumerStatefulWidget {
  final String? initialCondition;
  const CostMainScreen({super.key, this.initialCondition});

  @override
  ConsumerState<CostMainScreen> createState() => _CostMainScreenState();
}

class _CostMainScreenState extends ConsumerState<CostMainScreen> {
  int _step = 1;
  String? _selectedCity;
  String? _selectedHospitalType;
  String? _selectedCondition;
  bool _isDetectingLocation = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialCondition != null) {
      // Find matching condition key from label or key
      final search = widget.initialCondition!.toLowerCase();
      for (var c in CostEstimationDb.conditions) {
        if (search.contains(c.key) || c.label.toLowerCase().contains(search) || search.contains(c.label.toLowerCase())) {
          _selectedCondition = c.key;
          break;
        }
      }
    }
  }

  void _calculate() async {
    if (_selectedCondition == null || _selectedCity == null || _selectedHospitalType == null) return;
    
    await ref.read(costNotifierProvider.notifier).calculateEstimate(
      _selectedCondition!,
      _selectedCity!,
      _selectedHospitalType!,
    );

    if (mounted) {
      context.push(AppRoutes.costBreakdown);
    }
  }

  Future<void> _detectLocation() async {
    setState(() => _isDetectingLocation = true);
    final city = await LocationHelper.getCurrentCity();
    setState(() => _isDetectingLocation = false);

    if (city != null) {
      // Find matching city in DB to auto-select
      final cityLower = city.toLowerCase();
      bool found = false;
      for (var c in CostEstimationDb.cities) {
        if (c.label.toLowerCase() == cityLower || c.value == cityLower || cityLower.contains(c.value)) {
          setState(() {
            _selectedCity = c.value;
            _step = 2; // Auto-advance to hospital type
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Location detected: ${c.label}')));
          found = true;
          break;
        }
      }

      if (!found) {
        // If not in DB, we use it as a custom entry
        setState(() {
          _selectedCity = cityLower;
          _step = 2; // Auto-advance
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Location fixed: $city')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to detect location.')));
    }
  }

  Widget _buildStepProgress() {
    return Row(
      children: [1, 2, 3].map((s) {
        return Expanded(
          child: Container(
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: s <= _step ? AppColors.primary : AppColors.grey300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStep1() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.location_on, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Select your city', style: TextStyle(color: Colors.grey)),
              ],
            )
          ],
        ),
        const SizedBox(height: 24),
        AppButton(
          text: _isDetectingLocation ? 'Detecting...' : 'Detect My Location',
          icon: Icons.my_location,
          variant: AppButtonVariant.outline,
          onPressed: _isDetectingLocation ? () {} : _detectLocation,
        ),
        const SizedBox(height: 16),
        const Center(child: Text('OR', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedCity,
          decoration: const InputDecoration(
            labelText: 'City',
            border: OutlineInputBorder(),
          ),
          items: [
            ...CostEstimationDb.cities.map((c) {
              return DropdownMenuItem(value: c.value, child: Text('${c.label}, ${c.state}'));
            }),
            if (_selectedCity != null && !CostEstimationDb.cities.any((c) => c.value == _selectedCity))
              DropdownMenuItem(
                value: _selectedCity, 
                child: Text('${_selectedCity![0].toUpperCase()}${_selectedCity!.substring(1)} (Detected)'),
              ),
          ],
          onChanged: (val) => setState(() => _selectedCity = val),
        ),
        const SizedBox(height: 32),
        AppButton(
          text: 'Next',
          icon: Icons.arrow_forward,
          onPressed: _selectedCity == null ? () {} : () => setState(() => _step = 2),
        )
      ],
    );
  }

  Widget _buildStep2() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.local_hospital, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hospital Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Choose the facility type', style: TextStyle(color: Colors.grey)),
              ],
            )
          ],
        ),
        const SizedBox(height: 24),
        ...CostEstimationDb.hospitalTypes.map((h) {
          final isSelected = _selectedHospitalType == h.value;
          return GestureDetector(
            onTap: () => setState(() => _selectedHospitalType = h.value),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : (isDark ? AppColors.cardDark : AppColors.grey50),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? AppColors.primary : (isDark ? AppColors.dividerDark : AppColors.grey300)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(h.label, style: TextStyle(color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black), fontWeight: FontWeight.bold)),
                  Text('${h.multiplier}x cost', style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey)),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: AppButton(text: 'Back', variant: AppButtonVariant.outline, onPressed: () => setState(() => _step = 1))),
            const SizedBox(width: 16),
            Expanded(child: AppButton(text: 'Next', onPressed: _selectedHospitalType == null ? () {} : () => setState(() => _step = 3))),
          ],
        )
      ],
    );
  }

  Widget _buildStep3() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(costNotifierProvider);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.medical_services, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Condition', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Select the treatment', style: TextStyle(color: Colors.grey)),
              ],
            )
          ],
        ),
        const SizedBox(height: 24),
        DropdownButtonFormField<String>(
          value: _selectedCondition,
          decoration: const InputDecoration(
            labelText: 'Medical Condition',
            border: OutlineInputBorder(),
          ),
          items: CostEstimationDb.conditions.map((c) {
            return DropdownMenuItem(value: c.key, child: Text(c.label));
          }).toList(),
          onChanged: (val) => setState(() => _selectedCondition = val),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(child: AppButton(text: 'Back', variant: AppButtonVariant.outline, onPressed: () => setState(() => _step = 2))),
            const SizedBox(width: 16),
            Expanded(child: AppButton(
              text: 'Calculate', 
              icon: Icons.calculate, 
              isLoading: state.isLoading,
              onPressed: _selectedCondition == null ? () {} : _calculate,
            )),
          ],
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cost Estimator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepProgress(),
            const SizedBox(height: 32),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _step == 1
                  ? _buildStep1()
                  : _step == 2
                      ? _buildStep2()
                      : _buildStep3(),
            ),
          ],
        ),
      ),
    );
  }
}
