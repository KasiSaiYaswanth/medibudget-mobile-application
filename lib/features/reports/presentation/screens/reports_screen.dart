import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../providers/reports_provider.dart';

/// MediBudget — Reports Screen
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reportsAsync = ref.watch(medicalReportsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Reports')),
      body: Column(
        children: [
          // ── Search & Filter ──
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search reports...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => ref.invalidate(medicalReportsProvider),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),

          // ── Reports List ──
          Expanded(
            child: reportsAsync.when(
              data: (reports) {
                if (reports.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.description_outlined, size: 64, color: isDark ? AppColors.grey700 : AppColors.grey300),
                        const SizedBox(height: 16),
                        Text('No reports generated yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                        const SizedBox(height: 8),
                        const Text('Your downloaded medical summaries will appear here.', style: TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final report = reports[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        variant: AppCardVariant.outlined,
                        onTap: () {
                           // Future: Open the PDF if fileUrl exists
                        },
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            _ReportIcon(type: report.fileType),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(report.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  Text(
                                    '${report.date.day} ${_getMonth(report.date.month)}, ${report.date.year}', 
                                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight)
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.download_done_rounded, color: AppColors.success, size: 20),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, __) => Center(child: Text('Error: $e')),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  String _getMonth(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}

class _ReportIcon extends StatelessWidget {
  final String type;
  const _ReportIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    switch (type) {
      case 'PDF': color = Colors.red; icon = Icons.picture_as_pdf_outlined; break;
      case 'XLS': color = Colors.green; icon = Icons.table_chart_outlined; break;
      case 'IMG': color = Colors.blue; icon = Icons.image_outlined; break;
      default: color = Colors.grey; icon = Icons.insert_drive_file_outlined;
    }

    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: color, size: 24),
    );
  }
}
