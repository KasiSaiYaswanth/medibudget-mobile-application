import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/medicine_models.dart';
import '../../domain/repositories/medicine_repository.dart';
import '../../domain/services/gemini_direct_service.dart';
import '../../domain/services/medicine_scan_service.dart';
import '../../domain/services/search_service.dart';

/// MediBudget — Medicine Repository (v3 — Google Lens-Grade)
///
/// Scanning pipeline (in order):
///   1. ML Kit barcode scan (instant, offline)
///   2. Direct Gemini vision API (primary AI, reliable)
///   3. DB search by AI-identified medicine name (enrich with pricing)
///   4. Gemini knowledge lookup (web search equivalent if not in DB)
///   5. OCR token DB search (last resort)
class MedicineRepositoryImpl implements MedicineRepository {
  final SupabaseClient _client;
  final SearchService _searchService;
  final GeminiDirectService _geminiDirectService;
  final MedicineScanService _medicineScanService; // edge function (secondary)

  MedicineRepositoryImpl(
    this._client,
    this._searchService,
    this._geminiDirectService,
    this._medicineScanService,
  );

  // ── Text Search ────────────────────────────────────────────────────────────

  @override
  Future<List<Medicine>> searchByName(String query, {String? category}) async {
    final data = await _searchService.intelligentSearch(
      query,
      category: category,
    );
    return data.map((item) => Medicine.fromJson(item)).toList();
  }

  // ── Text-based fallback ────────────────────────────────────────────────────

  @override
  Future<Medicine?> identifyFromText(String scanText) async {
    final cleanText = scanText.replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), ' ');
    final tokens = cleanText
        .split(RegExp(r'\s+'))
        .where((t) => t.length >= 3)
        .toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final token in tokens.take(10)) {
      final results = await searchByName(token);
      if (results.isNotEmpty) {
        for (final med in results) {
          if (med.brandName.toLowerCase().contains(token.toLowerCase())) {
            return med;
          }
        }
      }
    }
    return null;
  }

  // ── Barcode DB lookup ──────────────────────────────────────────────────────

  @override
  Future<Medicine?> identifyFromBarcode(String barcode) async {
    try {
      final response = await _client
          .from('medicines')
          .select()
          .or('barcode.eq.$barcode,barcode_number.eq.$barcode')
          .maybeSingle();
      if (response == null) return null;
      return Medicine.fromJson(response);
    } catch (e) {
      debugPrint('Barcode DB lookup error: $e');
      return null;
    }
  }

  // ── PRIMARY: Direct Gemini Vision Scan ────────────────────────────────────

  @override
  Future<Medicine?> identifyUsingAI(
    String ocrText, {
    XFile? image,
    String? mode,
  }) async {
    if (image == null) return null;

    final imageBytes = await image.readAsBytes();

    // ── Step A: Direct Gemini Vision (primary — fastest, most reliable) ──
    debugPrint('MedicineRepository: Trying Direct Gemini Vision...');
    Map<String, dynamic>? scanResult = await _geminiDirectService
        .scanMedicineImage(imageBytes, scanMode: mode ?? 'front');

    // ── Step B: Edge function fallback if direct fails ────────────────────
    if (scanResult == null) {
      debugPrint('MedicineRepository: Falling back to Edge Function...');
      scanResult = await _medicineScanService.identifyMedicine(
        image,
      );
    }

    if (scanResult == null) return null;

    final isMedicine = scanResult['is_medicine'];
    if (isMedicine == false) return null;

    final medicineName = scanResult['medicine_name']?.toString() ?? '';
    debugPrint('MedicineRepository: AI identified: "$medicineName"');

    // ── Step C: DB search by AI-identified name (gets real pricing data) ─
    if (medicineName.isNotEmpty && medicineName != 'Unknown Medicine') {
      try {
        final dbMatches = await _searchService.intelligentSearch(medicineName);
        if (dbMatches.isNotEmpty) {
          debugPrint('MedicineRepository: Found in DB — enriching...');
          return _enrichWithScanResult(
              Medicine.fromJson(dbMatches.first), scanResult);
        }

        // Also search by generic name
        final genericName = scanResult['generic_name']?.toString() ?? '';
        if (genericName.isNotEmpty) {
          final genericMatches =
              await _searchService.intelligentSearch(genericName);
          if (genericMatches.isNotEmpty) {
            return _enrichWithScanResult(
                Medicine.fromJson(genericMatches.first), scanResult);
          }
        }
      } catch (e) {
        debugPrint('MedicineRepository: DB search error: $e');
      }
    }

    // ── Step D: Not in DB → Gemini knowledge lookup (web search equivalent)
    // Use AI scan result as-is — it already contains Gemini's knowledge about
    // uses, side_effects, warnings, cheaper_alternatives
    debugPrint(
        'MedicineRepository: Medicine not in DB — using Gemini knowledge result');
    return Medicine.fromScanResult(scanResult);
  }

  // ── Cheap alternatives (DB) ────────────────────────────────────────────────

  @override
  Future<List<MedicineSubstitute>> getCheapAlternatives(
    String genericName,
  ) async {
    try {
      final response = await _client
          .from('medicines')
          .select()
          .ilike('generic_name', '%$genericName%')
          .order('price', ascending: true)
          .limit(5);

      final List<dynamic> data = response as List? ?? [];
      return data
          .map((item) => MedicineSubstitute(
                name: item['brand_name'] ?? item['name'] ?? '',
                brand: item['manufacturer'] ?? '',
                mrp: (item['price'] as num?)?.toDouble() ?? 0.0,
                savingsPercentage: 0.0,
              ))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> storeMedicine(Medicine medicine) async {
    try {
      await _client.from('medicines').upsert({
        'name': medicine.brandName,
        'generic_name': medicine.genericName,
        'composition': medicine.composition,
        'category': medicine.category,
        'strength': medicine.dosage,
        'dosage_form': medicine.dosageForm,
        'description': medicine.usage,
        'uses': medicine.uses,
        'side_effects': medicine.sideEffects,
        'warnings': medicine.warnings,
        'requires_prescription': medicine.prescriptionRequired,
        'manufacturer': medicine.manufacturer,
        'price': medicine.pricePerStrip ?? medicine.price,
        'price_per_strip': medicine.pricePerStrip,
        'mrp': medicine.mrp,
        'tablets_per_strip': medicine.tabletsPerStrip,
        'barcode': medicine.barcode,
        'barcode_number': medicine.barcodeNumber,
        'image_url': medicine.imageUrl,
      }, onConflict: 'name');
    } catch (e) {
      debugPrint('MedicineRepository: Error storing new medicine: $e');
    }
  }

  @override
  Future<Map<String, List<Medicine>>> getCategorizedMedicines() async {
    try {
      final response = await _client.from('medicines').select().order('category');
      final data = response as List<dynamic>;

      final Map<String, List<Medicine>> grouped = {};
      for (var json in data) {
        final medicine = Medicine.fromJson(json);
        final category = medicine.category.isNotEmpty ? medicine.category : 'General';
        grouped.putIfAbsent(category, () => []).add(medicine);
      }
      return grouped;
    } catch (e) {
      debugPrint('MedicineRepository: Error fetching categorized medicines: $e');
      return {};
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    if (value is String && value.isNotEmpty) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  static List<CheaperAlternative> _parseCheaperAlternatives(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) {
        if (e is Map<String, dynamic>) return CheaperAlternative.fromJson(e);
        return null;
      }).whereType<CheaperAlternative>().toList();
    }
    return [];
  }

  Medicine _enrichWithScanResult(
    Medicine dbMed,
    Map<String, dynamic> scan,
  ) {
    return Medicine(
      id: dbMed.id,
      brandName: dbMed.brandName,
      genericName: dbMed.genericName.isNotEmpty
          ? dbMed.genericName
          : scan['generic_name']?.toString() ?? '',
      composition: dbMed.composition.isNotEmpty
          ? dbMed.composition
          : scan['composition']?.toString() ?? '',
      category: dbMed.category.isNotEmpty
          ? dbMed.category
          : scan['category']?.toString() ?? '',
      dosage: dbMed.dosage.isNotEmpty
          ? dbMed.dosage
          : scan['dosage']?.toString() ?? '',
      dosageForm: dbMed.dosageForm,
      usage: dbMed.usage,
      uses: dbMed.uses.isNotEmpty
          ? dbMed.uses
          : _parseStringList(scan['uses']),
      sideEffects: dbMed.sideEffects.isNotEmpty
          ? dbMed.sideEffects
          : _parseStringList(scan['side_effects']),
      warnings: dbMed.warnings.isNotEmpty
          ? dbMed.warnings
          : _parseStringList(scan['warnings']),
      prescriptionRequired:
          scan['prescription_required'] ?? dbMed.prescriptionRequired,
      manufacturer: dbMed.manufacturer.isNotEmpty
          ? dbMed.manufacturer
          : scan['manufacturer']?.toString() ?? '',
      price: dbMed.price,
      pricePerStrip: dbMed.pricePerStrip,
      mrp: scan['mrp']?.toString(),
      tabletsPerStrip: dbMed.tabletsPerStrip,
      barcode: dbMed.barcode,
      barcodeNumber: scan['barcode_number']?.toString(),
      batchNumber: scan['batch_number']?.toString(),
      expiryDate: scan['expiry_date']?.toString(),
      imageUrl: dbMed.imageUrl,
      cheaperAlternatives:
          _parseCheaperAlternatives(scan['cheaper_alternatives']),
      confidence: scan['confidence']?.toString(),
      rawText: scan['raw_text']?.toString(),
      isAiResult: false,
    );
  }
}
