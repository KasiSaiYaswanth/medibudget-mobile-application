import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/app_text_field.dart';
import '../../../../core/config/router.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/symptom_provider.dart';
import '../providers/medicine_provider.dart';
import '../../domain/models/symptom_models.dart';

/// MediBudget — Medicine Scanner Home
/// Main entry point for searching, scanning, and symptom guide
class MedicineScannerLandingScreen extends ConsumerStatefulWidget {
  const MedicineScannerLandingScreen({super.key});

  @override
  ConsumerState<MedicineScannerLandingScreen> createState() => _MedicineScannerLandingScreenState();
}

class _MedicineScannerLandingScreenState extends ConsumerState<MedicineScannerLandingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All Categories';

  final List<String> _categories = [
    'All Categories',
    'Addiction Medicine',
    'Anesthesia',
    'Ayurveda & Herbal',
    'Cardiology',
    'Dental',
    'Dermatology',
    'ENT',
    'Emergency Medicine',
    'Endocrinology',
    'Gastroenterology',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final symptomState = ref.watch(symptomNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Scanner'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.medicineScanHistory),
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Scan History',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Scan medicine packaging or search from 1500+ medicines.',
              style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Search & Scan Card ──
            AppCard(
              variant: AppCardVariant.elevated,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Search or Scan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Scan a medicine or search by name',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: 'Scan Medicine',
                    icon: Icons.qr_code_scanner_rounded,
                    onPressed: () => context.push(AppRoutes.medicineScannerCamera),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('OR SEARCH', style: TextStyle(fontSize: 10, color: Colors.grey.withOpacity(0.6), fontWeight: FontWeight.w800)),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _searchController,
                          hint: 'e.g. Paracetamol, Amo',
                          prefixIcon: Icons.search_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      AppButton(
                        text: 'Search',
                        isFullWidth: false,
                        onPressed: () async {
                          if (_searchController.text.isNotEmpty) {
                            await ref.read(medicineNotifierProvider.notifier).searchMedicine(
                              _searchController.text,
                              category: _selectedCategory,
                            );
                            
                            if (!mounted) return;
                            
                            final state = ref.read(medicineNotifierProvider);
                            if (state.searchResults.length == 1) {
                              context.push(AppRoutes.medicineDetails);
                            } else {
                              context.push(AppRoutes.medicineSearchResults);
                            }
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat, style: const TextStyle(fontSize: 14)))).toList(),
                        onChanged: (val) => setState(() => _selectedCategory = val!),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── Medicine Guide Entry ──
            AppCard(
              variant: AppCardVariant.elevated,
              padding: const EdgeInsets.all(AppSpacing.xl),
              onTap: () => context.push(AppRoutes.medicineGuide),
              child: Row(
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 10, offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Symptom-Based Guide',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Find medicines, soaps, and ointments for common conditions.',
                          style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 16),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            Center(
              child: Opacity(
                opacity: 0.1,
                child: Column(
                  children: [
                    Image.network(
                      'https://cdn-icons-png.flaticon.com/512/3028/3028524.png',
                      width: 80, height: 80,
                    ),
                    const SizedBox(height: 8),
                    const Text('TRUSTED HEALTHCARE DATA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
