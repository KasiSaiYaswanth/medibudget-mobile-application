import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/config/router.dart';
import '../../domain/models/cost_models.dart';
import '../../domain/models/hospital_model.dart';
import '../providers/hospital_provider.dart';

class RecommendedHospitalsScreen extends ConsumerWidget {
  final EstimationResult estimate;
  const RecommendedHospitalsScreen({super.key, required this.estimate});

  String _mapConditionToSpecialty(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('eye') || c.contains('cataract') || c.contains('glaucoma')) return 'Ophthalmology';
    if (c.contains('heart') || c.contains('cardiac') || c.contains('valve')) return 'Cardiology';
    if (c.contains('knee') || c.contains('hip') || c.contains('bone') || c.contains('joint')) return 'Orthopedics';
    if (c.contains('cancer') || c.contains('tumor')) return 'Oncology';
    if (c.contains('kidney') || c.contains('dialysis')) return 'Nephrology';
    if (c.contains('brain') || c.contains('nerve')) return 'Neurology';
    if (c.contains('maternity') || c.contains('delivery') || c.contains('pregnancy')) return 'Gynecology';
    return 'General Medicine';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final specialty = _mapConditionToSpecialty(estimate.condition);
    final hospitalsAsync = ref.watch(nearbyHospitalsProvider(specialty));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommended Facilities'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_rounded),
            onPressed: () => context.push(AppRoutes.hospitalFinder),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Summary Card ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              border: Border(bottom: BorderSide(color: AppColors.primary.withOpacity(0.1))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Best Facilities for ${estimate.condition}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Specialty: $specialty • Search Radius: 10km',
                  style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),

          // ── Hospital List ──
          Expanded(
            child: hospitalsAsync.when(
              data: (hospitals) {
                if (hospitals.isEmpty) {
                  return _buildEmptyState(context, specialty);
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  itemCount: hospitals.length,
                  itemBuilder: (context, index) => _HospitalActionCard(hospital: hospitals[index]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, __) => Center(child: Text('Error: $e')),
            ),
          ),

          // ── Actions Footer ──
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Add Insurance',
                    icon: Icons.shield_rounded,
                    variant: AppButtonVariant.outline,
                    onPressed: () => context.push(AppRoutes.insuranceCalculator),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Finish Process',
                    icon: Icons.check_circle_rounded,
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String specialty) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'No specialized $specialty hospitals found in your immediate area.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try expanding your search on the global map.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Explore Full Map',
              icon: Icons.explore_rounded,
              onPressed: () => context.push(AppRoutes.hospitalFinder),
            ),
          ],
        ),
      ),
    );
  }
}

class _HospitalActionCard extends StatelessWidget {
  final Hospital hospital;
  const _HospitalActionCard({required this.hospital});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.local_hospital_rounded, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hospital.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hospital.address,
                        style: TextStyle(fontSize: 12, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                        const SizedBox(width: 2),
                        Text(hospital.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${hospital.distanceInKm?.toStringAsFixed(1) ?? "?"} km', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Navigate',
                    icon: Icons.navigation_outlined,
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.small,
                    onPressed: () async {
                      final url = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${hospital.latitude},${hospital.longitude}&travelmode=driving');
                      if (await canLaunchUrl(url)) await launchUrl(url);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Call Now',
                    icon: Icons.phone_rounded,
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.small,
                    onPressed: () {
                      if (hospital.phoneNumber != null) {
                        launchUrl(Uri.parse('tel:${hospital.phoneNumber}'));
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
