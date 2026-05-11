import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/config/router.dart';
import '../providers/medicine_guide_provider.dart';

/// MediBudget — Symptom-Based Medicine Guide
/// Displays a list of common diseases/symptoms for navigation
class MedicineGuideScreen extends ConsumerWidget {
  const MedicineGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guidesAsync = ref.watch(medicineGuideProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Guide'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: guidesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, __) => Center(child: Text('Error loading guide: $e')),
        data: (guides) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Symptom-Based Guide',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Select a condition to find recommended medicines, soaps, and ointments from our live medical database.',
                style: TextStyle(fontSize: 14, color: isDark ? Colors.white70 : Colors.grey),
              ),
              const SizedBox(height: 32),
              if (guides.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text('No categories found in the database yet.', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: guides.length,
                  itemBuilder: (context, index) {
                    final guide = guides[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: AppCard(
                        variant: AppCardVariant.elevated,
                        onTap: () => context.push(AppRoutes.diseaseGuideDetails, extra: guide),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Row(
                          children: [
                            Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(_getIcon(guide.iconName), color: AppColors.primary),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    guide.diseaseName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    guide.description,
                                    style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.grey),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
              _buildDisclaimer(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisclaimer(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orangeAccent.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: Colors.orangeAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Prices mentioned are based on current market rates in India and may vary by location. Always consult a doctor before use.',
              style: TextStyle(fontSize: 11, height: 1.4, color: isDark ? Colors.white70 : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String name) {
    switch (name) {
      case 'thermostat_rounded': return Icons.thermostat_rounded;
      case 'face_rounded': return Icons.face_rounded;
      case 'dry_cleaning_rounded': return Icons.dry_cleaning_rounded;
      case 'water_drop_rounded': return Icons.water_drop_rounded;
      case 'air_rounded': return Icons.air_rounded;
      default: return Icons.medication_rounded;
    }
  }
}
