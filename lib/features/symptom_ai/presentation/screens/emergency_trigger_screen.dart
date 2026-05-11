import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../emergency/domain/utils/emergency_utils.dart';
import '../../../emergency/presentation/providers/emergency_provider.dart';
import '../../../cost_estimation/domain/models/hospital_model.dart';

class EmergencyTriggerScreen extends ConsumerStatefulWidget {
  final String symptomName;
  const EmergencyTriggerScreen({super.key, required this.symptomName});

  @override
  ConsumerState<EmergencyTriggerScreen> createState() => _EmergencyTriggerScreenState();
}

class _EmergencyTriggerScreenState extends ConsumerState<EmergencyTriggerScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _launchNavigation(double lat, double lon) async {
    final url = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&travelmode=driving');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tips = EmergencyUtils.getFirstAidTips(widget.symptomName);
    final hospitalsAsync = ref.watch(emergencyHospitalsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              AppCard(
                variant: AppCardVariant.elevated,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) => Container(
                        height: 56, width: 56,
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1 + (_pulseController.value * 0.2)),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 32),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Emergency Detected', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                              children: [
                                const TextSpan(text: 'High-risk symptom: '),
                                TextSpan(text: widget.symptomName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.close, color: Colors.grey), onPressed: () => context.pop()),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Immediate Action Alert
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: const Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.report_problem_rounded, color: AppColors.error, size: 20),
                        SizedBox(width: 12),
                        Text('Immediate Medical Attention Required!', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text('Call emergency services or go to the nearest hospital immediately.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Emergency Contacts
              const Text('Emergency Contacts', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildContactCard('Emergency (India)', '112', Icons.emergency_rounded),
              const SizedBox(height: 12),
              _buildContactCard('Ambulance', '102', Icons.local_hospital_rounded),
              const SizedBox(height: 24),

              // Nearest Hospitals
              const Text('Nearest Emergency Hospitals', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              hospitalsAsync.when(
                data: (hospitals) {
                  if (hospitals.isEmpty) {
                    return const Text('No hospitals found within 10km. Call emergency services.', style: TextStyle(color: Colors.grey, fontSize: 13));
                  }
                  return Column(
                    children: hospitals.take(3).map((h) => _buildHospitalCard(h)).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, __) => Text('Error: $e', style: const TextStyle(color: AppColors.error)),
              ),
              const SizedBox(height: 24),

              // First Aid Tips
              const Text('Emergency Guidance', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              AppCard(
                variant: AppCardVariant.elevated,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: tips.asMap().entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24, height: 24,
                          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                          child: Center(child: Text('${entry.key + 1}', style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(entry.value, style: const TextStyle(color: Colors.white, fontSize: 14))),
                      ],
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 40),

              AppButton(
                text: 'I understand — close alert',
                variant: AppButtonVariant.outline,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(String label, String number, IconData icon) {
    return GestureDetector(
      onTap: () => launchUrl(Uri.parse('tel:$number')),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.error.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(number, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w900, fontSize: 18)),
                ],
              ),
            ),
            AppButton(
              text: 'Call',
              variant: AppButtonVariant.primary,
              onPressed: () => launchUrl(Uri.parse('tel:$number')),
              size: AppButtonSize.small,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHospitalCard(Hospital h) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                      child: Text(h.type.toUpperCase(), style: const TextStyle(color: AppColors.secondary, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.location_on, color: Colors.grey, size: 12),
                    const SizedBox(width: 2),
                    Text('${h.distanceInKm?.toStringAsFixed(1) ?? "?"} km', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.navigation_outlined, color: AppColors.primary),
            onPressed: () => _launchNavigation(h.latitude, h.longitude),
          ),
        ],
      ),
    );
  }
}
