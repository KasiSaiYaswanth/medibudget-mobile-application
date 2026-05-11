import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/medicine_provider.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../reports/presentation/providers/reports_provider.dart';
import '../../../reports/domain/models/report_models.dart';
import 'package:open_file/open_file.dart';
import '../../domain/models/medicine_models.dart';
import 'package:flutter/services.dart';

/// MediBudget — Medicine Details & AI Analysis Screen (v2)
/// Mirrors the reference repo's MedicineScanner.tsx result panel exactly:
///  • Confidence badge (High / Medium / Low)
///  • Batch number + Expiry date row
///  • MRP display
///  • Uses list (distinct from general usage text)
///  • Cheaper Alternatives card
///  • Collapsible raw OCR text (debug)
class MedicineDetailsScreen extends ConsumerStatefulWidget {
  const MedicineDetailsScreen({super.key});

  @override
  ConsumerState<MedicineDetailsScreen> createState() =>
      _MedicineDetailsScreenState();
}

class _MedicineDetailsScreenState
    extends ConsumerState<MedicineDetailsScreen> {
  bool _showRawText = false;
  bool _isSaving = false;
  bool _isDownloading = false;

  Future<void> _downloadPdf(Medicine medicine) async {
    setState(() => _isDownloading = true);
    try {
      // 1. Generate PDF
      final file = await PdfService.generateMedicineReport(medicine);
      
      // 2. Save record to DB
      await ref.read(reportsRepositoryProvider).saveReport(
        'Medicine Report: ${medicine.brandName}', 
        ReportType.unknown, 
        'PDF'
      );
      
      // 3. Open file
      await OpenFile.open(file.path);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report downloaded and saved to your history.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to download PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(medicineNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (state.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final medicine = state.currentMedicine;
    if (medicine == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Identification Result')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Medicine not recognized',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Try scanning again or enter name manually',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Try Again',
                onPressed: () => context.pop(),
                isFullWidth: false,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Analysis'),
        actions: [
          IconButton(
            icon: _isDownloading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.picture_as_pdf_rounded),
            onPressed: _isDownloading ? null : () => _downloadPdf(medicine),
            tooltip: 'Download PDF',
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              final text = '''
*MediBudget Analysis: ${medicine.brandName}*
Generic Name: ${medicine.genericName}
Category: ${medicine.category}
Dosage: ${medicine.dosage}
Price: ${medicine.mrp ?? Formatters.currency(medicine.pricePerStrip ?? medicine.price)}

*Key Uses:*
${medicine.uses.map((u) => '• $u').join('\n')}

*Cheaper Alternatives:*
${medicine.cheaperAlternatives.map((a) => '• ${a.name} (${a.estimatedPrice})').join('\n')}
''';
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard!')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Expiry Warning Banner ──────────────────────────────────────
            if (medicine.expiryDate != null && _isNearExpiry(medicine.expiryDate!))
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Warning: This medicine expires soon (${medicine.expiryDate})',
                        style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Primary Info Card ──────────────────────────────────────────
            _PrimaryInfoCard(medicine: medicine, isDark: isDark),

            const SizedBox(height: AppSpacing.xxl),

            // ── Uses Section ───────────────────────────────────────────────
            if (medicine.uses.isNotEmpty) ...[
              const _SectionHeader(
                icon: Icons.medical_services_rounded,
                title: 'Uses',
              ),
              const SizedBox(height: 12),
              ...medicine.uses
                  .map((use) => _BulletPoint(text: use, color: AppColors.primary)),
              const SizedBox(height: AppSpacing.xxl),
            ] else if (medicine.usage.isNotEmpty) ...[
              const _SectionHeader(
                icon: Icons.info_outline_rounded,
                title: 'Medical Usage',
              ),
              const SizedBox(height: 8),
              Text(
                medicine.usage,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // ── Dosage ─────────────────────────────────────────────────────
            if (medicine.dosage.isNotEmpty) ...[
              const _SectionHeader(
                icon: Icons.medication_liquid_rounded,
                title: 'Dosage',
              ),
              const SizedBox(height: 8),
              Text(
                medicine.dosage,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // ── Side Effects ───────────────────────────────────────────────
            if (medicine.sideEffects.isNotEmpty) ...[
              const _SectionHeader(
                icon: Icons.warning_amber_rounded,
                title: 'Side Effects',
                color: Colors.orangeAccent,
              ),
              const SizedBox(height: 12),
              ...medicine.sideEffects.map(
                (e) => _BulletPoint(text: e, color: AppColors.warning),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // ── Warnings ───────────────────────────────────────────────────
            if (medicine.warnings.isNotEmpty) ...[
              const _SectionHeader(
                icon: Icons.gpp_maybe_rounded,
                title: 'Safety Warnings',
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              ...medicine.warnings.map(
                (w) => _BulletPoint(text: w, color: Colors.redAccent),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // ── Cheaper Alternatives Card ──────────────────────────────────
            if (medicine.cheaperAlternatives.isNotEmpty) ...[
              _CheaperAlternativesCard(
                alternatives: medicine.cheaperAlternatives,
                isDark: isDark,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // ── Raw OCR Text (collapsible) ─────────────────────────────────
            if (medicine.rawText != null &&
                medicine.rawText!.isNotEmpty &&
                medicine.isAiResult) ...[
              GestureDetector(
                onTap: () => setState(() => _showRawText = !_showRawText),
                child: Row(
                  children: [
                    Icon(
                      _showRawText
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 18,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _showRawText ? 'Hide Raw OCR Text' : 'Show Raw OCR Text',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (_showRawText) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    medicine.rawText!,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: isDark ? Colors.white70 : Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
            ],

            // ── Disclaimer ─────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.health_and_safety_rounded,
                      color: Colors.redAccent, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'IMPORTANT MEDICAL DISCLAIMER',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.redAccent),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'This information is for reference only and is NOT medical advice. '
                          'Always consult a qualified healthcare professional before taking any '
                          'medication or switching to generic alternatives.',
                          style: TextStyle(fontSize: 12, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            AppButton(
              text: _isSaving ? 'Saving...' : 'Add to My Records',
              icon: Icons.add_task_rounded,
              onPressed: _isSaving ? null : () async {
                setState(() => _isSaving = true);
                try {
                  final service = ref.read(scanHistoryServiceProvider);
                  await service.saveScan(medicine, scanMode: 'manual_save');
                  
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Saved to your records!'), backgroundColor: AppColors.success),
                  );
                } catch (e) {
                   ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to save to records'), backgroundColor: Colors.redAccent),
                  );
                } finally {
                  if (mounted) setState(() => _isSaving = false);
                }
              },
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Find Nearby Pharmacies',
              variant: AppButtonVariant.outline,
              icon: Icons.local_pharmacy_rounded,
              onPressed: () {},
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  bool _isNearExpiry(String expiryStr) {
    if (expiryStr == 'Not clearly visible') return false;
    try {
      final parts = expiryStr.split(RegExp(r'[\/\-]'));
      if (parts.length >= 2) {
        final month = int.tryParse(parts[0]) ?? 12;
        final year = int.tryParse(parts.last) ?? 9999;
        final expiry = DateTime(year, month);
        final monthsUntilExpiry = expiry.difference(DateTime.now()).inDays / 30;
        return monthsUntilExpiry <= 6 && monthsUntilExpiry > -12; // Expiring in next 6 months, or already expired
      }
    } catch (_) {}
    return false;
  }
}

// ── Primary Info Card ─────────────────────────────────────────────────────────

class _PrimaryInfoCard extends StatelessWidget {
  final Medicine medicine;
  final bool isDark;

  const _PrimaryInfoCard({required this.medicine, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.elevated,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + Confidence badge row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.medication_rounded,
                    size: 32, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.brandName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (medicine.genericName.isNotEmpty)
                      Text(
                        medicine.genericName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (medicine.prescriptionRequired)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.redAccent.withOpacity(0.3)),
                      ),
                      child: const Text(
                        'Rx Only',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (medicine.confidence != null) ...[
                    const SizedBox(height: 6),
                    _ConfidenceBadge(confidence: medicine.confidence!),
                  ],
                ],
              ),
            ],
          ),

          const Divider(height: 32),

          // Manufacturer
          if (medicine.manufacturer.isNotEmpty)
            _DetailRow(
              icon: Icons.business_rounded,
              label: 'Manufacturer',
              value: medicine.manufacturer,
            ),

          // Category
          if (medicine.category.isNotEmpty) ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.category_rounded,
              label: 'Category',
              value: medicine.category,
            ),
          ],

          // Dosage
          if (medicine.dosage.isNotEmpty) ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.straighten_rounded,
              label: 'Dosage',
              value: medicine.dosageForm.isNotEmpty
                  ? '${medicine.dosage} (${medicine.dosageForm})'
                  : medicine.dosage,
            ),
          ],

          // Pack size
          if (medicine.tabletsPerStrip != null) ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.layers_outlined,
              label: 'Pack Size',
              value: '${medicine.tabletsPerStrip} Tablets per Strip',
            ),
          ],

          // Price per strip (DB data)
          if (medicine.pricePerStrip != null && medicine.pricePerStrip! > 0) ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.payments_rounded,
              label: 'Price per Strip',
              value: Formatters.currency(medicine.pricePerStrip!),
              isHighlight: true,
            ),
          ],

          // MRP from label (AI data)
          if (medicine.mrp != null && medicine.mrp!.isNotEmpty &&
              medicine.mrp != 'Not clearly visible') ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.price_check_rounded,
              label: 'MRP (Label)',
              value: medicine.mrp!,
              isHighlight: true,
            ),
          ],

          // Batch number
          if (medicine.batchNumber != null &&
              medicine.batchNumber!.isNotEmpty &&
              medicine.batchNumber != 'Not clearly visible') ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.qr_code_rounded,
              label: 'Batch No.',
              value: medicine.batchNumber!,
            ),
          ],

          // Expiry date
          if (medicine.expiryDate != null &&
              medicine.expiryDate!.isNotEmpty &&
              medicine.expiryDate != 'Not clearly visible') ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.event_rounded,
              label: 'Expiry Date',
              value: medicine.expiryDate!,
              isHighlight: _isNearExpiry(medicine.expiryDate!),
              highlightColor: Colors.orangeAccent,
            ),
          ],

          if (medicine.barcodeNumber != null &&
              medicine.barcodeNumber!.isNotEmpty &&
              medicine.barcodeNumber != 'Not clearly visible') ...[
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.view_headline_rounded,
              label: 'Barcode',
              value: medicine.barcodeNumber!,
            ),
          ],

          if (medicine.composition.isNotEmpty) ...[
            const Divider(height: 24),
            const Text(
              'Composition',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              medicine.composition,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  bool _isNearExpiry(String expiryStr) {
    if (expiryStr == 'Not clearly visible') return false;
    try {
      final parts = expiryStr.split(RegExp(r'[\/\-]'));
      if (parts.length >= 2) {
        final month = int.tryParse(parts[0]) ?? 12;
        final year = int.tryParse(parts.last) ?? 9999;
        final expiry = DateTime(year, month);
        final monthsUntilExpiry = expiry.difference(DateTime.now()).inDays / 30;
        return monthsUntilExpiry <= 6 && monthsUntilExpiry > -12;
      }
    } catch (_) {}
    return false;
  }
}

// ── Confidence Badge ──────────────────────────────────────────────────────────

class _ConfidenceBadge extends StatelessWidget {
  final String confidence;
  const _ConfidenceBadge({required this.confidence});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (confidence) {
      'high' => ('High Confidence', AppColors.success, Icons.verified_rounded),
      'medium' => ('Medium', Colors.orangeAccent, Icons.info_rounded),
      _ => ('Low Confidence', Colors.grey, Icons.help_outline_rounded),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Cheaper Alternatives Card ─────────────────────────────────────────────────

class _CheaperAlternativesCard extends StatelessWidget {
  final List<CheaperAlternative> alternatives;
  final bool isDark;

  const _CheaperAlternativesCard({
    required this.alternatives,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.outlined,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings_rounded, color: AppColors.success, size: 22),
              const SizedBox(width: 8),
              const Text(
                'Cheaper Alternatives',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Generic or cheaper alternatives available in India',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),
          ...alternatives.asMap().entries.map((entry) {
            final alt = entry.value;
            final isLast = entry.key == alternatives.length - 1;
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alt.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            alt.genericName,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        alt.estimatedPrice,
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isLast) ...[
                  const SizedBox(height: 8),
                  Divider(
                    color: isDark ? Colors.white12 : Colors.grey.shade200,
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            );
          }),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: AppColors.success),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Always consult your pharmacist before switching to a generic alternative.',
                    style: TextStyle(fontSize: 11, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared Sub-Widgets ────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeader({
    required this.icon,
    required this.title,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  final Color color;

  const _BulletPoint({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: color.withOpacity(0.6)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isHighlight;
  final Color highlightColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isHighlight = false,
    this.highlightColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: const TextStyle(
              fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isHighlight ? highlightColor : null,
            ),
          ),
        ),
      ],
    );
  }
}
