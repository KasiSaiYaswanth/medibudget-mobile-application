import 'package:equatable/equatable.dart';
import 'medicine_models.dart';

class ScanHistoryEntry extends Equatable {
  final String id;
  final String userId;
  final String medicineName;
  final String? genericName;
  final String? confidence;
  final String? scanMode;
  final bool isSaved;
  final DateTime scannedAt;
  final Medicine? medicineData; // Full medicine object for offline viewing

  const ScanHistoryEntry({
    required this.id,
    required this.userId,
    required this.medicineName,
    this.genericName,
    this.confidence,
    this.scanMode,
    this.isSaved = false,
    required this.scannedAt,
    this.medicineData,
  });

  factory ScanHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ScanHistoryEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      medicineName: json['medicine_name'] as String,
      genericName: json['generic_name'] as String?,
      confidence: json['confidence'] as String?,
      scanMode: json['scan_mode'] as String?,
      isSaved: json['is_saved'] as bool? ?? false,
      scannedAt: DateTime.parse(json['scanned_at'] as String),
      medicineData: json['medicine_data'] != null
          ? Medicine.fromJson(json['medicine_data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'medicine_name': medicineName,
      'generic_name': genericName,
      'confidence': confidence,
      'scan_mode': scanMode,
      'is_saved': isSaved,
      'scanned_at': scannedAt.toIso8601String(),
      'medicine_data': medicineData != null ? _medicineToJson(medicineData!) : null,
    };
  }

  // Quick helper to serialize medicine object
  Map<String, dynamic> _medicineToJson(Medicine med) {
    return {
      'id': med.id,
      'brand_name': med.brandName,
      'generic_name': med.genericName,
      'composition': med.composition,
      'category': med.category,
      'dosage': med.dosage,
      'dosage_form': med.dosageForm,
      'usage': med.usage,
      'uses': med.uses,
      'side_effects': med.sideEffects,
      'warnings': med.warnings,
      'prescription_required': med.prescriptionRequired,
      'manufacturer': med.manufacturer,
      'price': med.price,
      'price_per_strip': med.pricePerStrip,
      'mrp': med.mrp,
      'tablets_per_strip': med.tabletsPerStrip,
      'barcode': med.barcode,
      'barcode_number': med.barcodeNumber,
      'batch_number': med.batchNumber,
      'expiry_date': med.expiryDate,
      'image_url': med.imageUrl,
      // Map CheaperAlternative back to json for storage
      'cheaper_alternatives': med.cheaperAlternatives.map((e) => {
        'name': e.name,
        'generic_name': e.genericName,
        'estimated_price': e.estimatedPrice,
      }).toList(),
      'confidence': med.confidence,
      'raw_text': med.rawText,
    };
  }

  @override
  List<Object?> get props => [id, userId, isSaved];
}
