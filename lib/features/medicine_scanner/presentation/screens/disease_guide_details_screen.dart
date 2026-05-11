import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/medicine_guide_provider.dart';

/// MediBudget — Disease Specific Medicine Guide
/// Shows tablets, soaps, ointments and creams for a specific condition
class DiseaseGuideDetailsScreen extends StatelessWidget {
  final DiseaseGuide guide;
  const DiseaseGuideDetailsScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.grey50,
      appBar: AppBar(
        title: Text(guide.diseaseName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recommended Treatments',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              guide.description,
              style: TextStyle(fontSize: 13, color: isDark ? Colors.white38 : Colors.grey),
            ),
            const SizedBox(height: 24),
            ...guide.items.map((item) => _buildItemCard(context, item, isDark)),
            const SizedBox(height: 32),
            _buildSafetyWarning(isDark),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, GuideItem item, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        variant: AppCardVariant.elevated,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: _getTypeColor(item.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_getTypeIcon(item.type), color: _getTypeColor(item.type), size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              Formatters.currency(item.price),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${item.brand} • ${item.genericName}',
                          style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoTag(Icons.info_outline_rounded, item.usage, isDark),
                        const SizedBox(height: 6),
                        _buildInfoTag(Icons.schedule_rounded, item.dosage, isDark),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.02) : AppColors.grey50,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Text(
                item.type.name.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: _getTypeColor(item.type),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTag(IconData icon, String text, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primary.withOpacity(0.6)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyWarning(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Medical Safety Warning',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.error),
                ),
                const SizedBox(height: 4),
                Text(
                  'The information provided is for educational purposes only. Never use prescription medication without a valid doctor\'s prescription.',
                  style: TextStyle(fontSize: 11, height: 1.4, color: isDark ? Colors.white70 : Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(GuideItemType type) {
    switch (type) {
      case GuideItemType.medicine: return Icons.medication_rounded;
      case GuideItemType.soap: return Icons.clean_hands_rounded;
      case GuideItemType.ointment: return Icons.healing_rounded;
      case GuideItemType.cream: return Icons.opacity_rounded;
    }
  }

  Color _getTypeColor(GuideItemType type) {
    switch (type) {
      case GuideItemType.medicine: return AppColors.primary;
      case GuideItemType.soap: return AppColors.success;
      case GuideItemType.ointment: return Colors.orange;
      case GuideItemType.cream: return Colors.purple;
    }
  }
}
