import 'package:equatable/equatable.dart';

/// MediBudget — Medicine Model (v2)
/// Extended to match the medicine-scan edge function response exactly.
class Medicine extends Equatable {
  final String id;
  final String brandName;
  final String genericName;
  final String composition;
  final String category;
  final String dosage;
  final String dosageForm;
  final String usage;
  final List<String> uses;             // ← NEW: distinct uses list from AI
  final List<String> sideEffects;
  final List<String> warnings;
  final bool prescriptionRequired;
  final String manufacturer;
  final double price;
  final double? pricePerStrip;
  final String? mrp;                   // ← NEW: raw MRP string from label
  final int? tabletsPerStrip;
  final String? barcode;
  final String? barcodeNumber;         // ← NEW: decoded barcode / QR number
  final String? batchNumber;           // ← NEW: batch/lot number
  final String? expiryDate;            // ← NEW: expiry date from label
  final String? imageUrl;
  final List<CheaperAlternative> cheaperAlternatives; // ← NEW: from AI
  final String? confidence;            // ← NEW: 'high' | 'medium' | 'low'
  final String? rawText;               // ← NEW: raw OCR text from AI
  final bool isAiResult;               // ← track if result is AI-generated

  const Medicine({
    required this.id,
    required this.brandName,
    required this.genericName,
    this.composition = '',
    this.category = '',
    this.dosage = '',
    this.dosageForm = '',
    this.usage = '',
    this.uses = const [],
    this.sideEffects = const [],
    this.warnings = const [],
    this.prescriptionRequired = false,
    this.manufacturer = '',
    this.price = 0.0,
    this.pricePerStrip,
    this.mrp,
    this.tabletsPerStrip,
    this.barcode,
    this.barcodeNumber,
    this.batchNumber,
    this.expiryDate,
    this.imageUrl,
    this.cheaperAlternatives = const [],
    this.confidence,
    this.rawText,
    this.isAiResult = false,
  });

  @override
  List<Object?> get props => [id, brandName, genericName];

  // ── Factory: from Supabase DB row ──────────────────────────────────────────
  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id']?.toString() ?? '',
      brandName: json['name'] ?? json['brand_name'] ?? json['brand'] ?? 'Unknown',
      genericName: json['generic_name'] ?? '',
      composition: json['composition'] ?? '',
      category: json['category'] ?? '',
      dosage: json['strength'] ?? json['dosage'] ?? '',
      dosageForm: json['dosage_form'] ?? '',
      usage: json['description'] ?? json['usage'] ?? '',
      uses: _parseStringList(json['uses']),
      sideEffects: _parseStringList(json['side_effects']),
      warnings: _parseStringList(json['warnings'] ?? json['contraindications']),
      prescriptionRequired: json['requires_prescription'] ??
          json['prescription_required'] ??
          false,
      manufacturer: json['manufacturer'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      pricePerStrip: (json['price_per_strip'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble(),
      mrp: json['mrp']?.toString(),
      tabletsPerStrip: (json['tablets_per_strip'] as num?)?.toInt() ??
          (json['pack_size'] as num?)?.toInt(),
      barcode: json['barcode']?.toString(),
      barcodeNumber: json['barcode_number']?.toString(),
      batchNumber: json['batch_number']?.toString(),
      expiryDate: json['expiry_date']?.toString(),
      imageUrl: json['image_url']?.toString(),
      cheaperAlternatives: _parseCheaperAlternatives(json['cheaper_alternatives']),
      confidence: json['confidence']?.toString(),
      rawText: json['raw_text']?.toString(),
      isAiResult: false,
    );
  }

  // ── Factory: from Edge Function AI scan result ─────────────────────────────
  factory Medicine.fromScanResult(Map<String, dynamic> json) {
    return Medicine(
      id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
      brandName: json['medicine_name'] ?? 'Unknown Medicine',
      genericName: json['generic_name'] ?? '',
      composition: json['composition'] ?? '',
      category: json['category'] ?? 'General',
      dosage: json['dosage'] ?? 'Consult a physician',
      dosageForm: '',
      usage: '', // legacy field — uses the uses[] list instead
      uses: _parseStringList(json['uses']),
      sideEffects: _parseStringList(json['side_effects']),
      warnings: _parseStringList(json['warnings']),
      prescriptionRequired: json['prescription_required'] ?? false,
      manufacturer: json['manufacturer'] ?? '',
      price: 0.0,
      pricePerStrip: null,
      mrp: json['mrp']?.toString(),
      tabletsPerStrip: null,
      barcode: null,
      barcodeNumber: json['barcode_number']?.toString(),
      batchNumber: json['batch_number']?.toString(),
      expiryDate: json['expiry_date']?.toString(),
      imageUrl: null,
      cheaperAlternatives: _parseCheaperAlternatives(json['cheaper_alternatives']),
      confidence: json['confidence']?.toString() ?? 'low',
      rawText: json['raw_text']?.toString(),
      isAiResult: true,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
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

  /// Whether this medicine has meaningful price info
  bool get hasPriceInfo => (pricePerStrip != null && pricePerStrip! > 0) || mrp != null;

  /// Display-friendly confidence label
  String get confidenceLabel {
    switch (confidence) {
      case 'high': return '✓ High Confidence';
      case 'medium': return '~ Medium Confidence';
      case 'low': return '! Low Confidence';
      default: return '';
    }
  }
}

// ── Cheaper Alternative Model ─────────────────────────────────────────────────
class CheaperAlternative extends Equatable {
  final String name;
  final String genericName;
  final String estimatedPrice;

  const CheaperAlternative({
    required this.name,
    required this.genericName,
    required this.estimatedPrice,
  });

  factory CheaperAlternative.fromJson(Map<String, dynamic> json) {
    return CheaperAlternative(
      name: json['name']?.toString() ?? '',
      genericName: json['generic_name']?.toString() ?? '',
      estimatedPrice: json['estimated_price']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [name, genericName];
}

// ── Medicine Substitute (legacy, kept for compatibility) ──────────────────────
class MedicineSubstitute extends Equatable {
  final String name;
  final String brand;
  final double mrp;
  final double savingsPercentage;

  const MedicineSubstitute({
    required this.name,
    required this.brand,
    required this.mrp,
    required this.savingsPercentage,
  });

  @override
  List<Object?> get props => [name, mrp];
}
