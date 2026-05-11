import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import '../../../../core/shared/providers/supabase_provider.dart';
import '../../data/repositories/medicine_repository_impl.dart';
import '../../domain/models/medicine_models.dart';
import '../../domain/models/scan_history_model.dart';
import '../../domain/repositories/medicine_repository.dart';
import '../../domain/services/ocr_service.dart';
import '../../domain/services/barcode_service.dart';
import '../../domain/services/medicine_scan_service.dart';
import '../../domain/services/gemini_direct_service.dart';
import '../../domain/services/search_service.dart';
import '../../domain/services/scan_history_service.dart';
import '../../domain/services/image_preprocessing_service.dart';
import '../../domain/services/fuzzy_match_service.dart';
import '../../domain/services/confidence_service.dart';
import '../../data/local/medicine_db.dart';

enum ScannerMode { front, back, barcode }

// ── Service Providers ─────────────────────────────────────────────────────────

final ocrServiceProvider = Provider((ref) => OCRService());
final barcodeServiceProvider = Provider((ref) => BarcodeService());
final imagePreprocessingServiceProvider = Provider((ref) => ImagePreprocessingService());
final medicineDatabaseServiceProvider = Provider((ref) => MedicineDatabaseService());
final fuzzyMatchServiceProvider = Provider((ref) => FuzzyMatchService(ref.watch(medicineDatabaseServiceProvider)));
final confidenceServiceProvider = Provider((ref) => ConfidenceService());

final geminiDirectServiceProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  return GeminiDirectService(client);
});

final scanHistoryServiceProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ScanHistoryService(client);
});

final medicineScanServiceProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  final ocr = ref.watch(ocrServiceProvider);
  final fuzzy = ref.watch(fuzzyMatchServiceProvider);
  final gemini = ref.watch(geminiDirectServiceProvider);
  final confidence = ref.watch(confidenceServiceProvider);
  return MedicineScanService(client, ocr, fuzzy, gemini, confidence);
});

final searchServiceProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SearchService(client);
});

// ── Repository Provider ───────────────────────────────────────────────────────

final medicineRepositoryProvider = Provider<MedicineRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final searchService = ref.watch(searchServiceProvider);
  final geminiDirect = ref.watch(geminiDirectServiceProvider);
  final medicineScanService = ref.watch(medicineScanServiceProvider);
  return MedicineRepositoryImpl(
      client, searchService, geminiDirect, medicineScanService);
});

final scanHistoryListProvider = FutureProvider<List<ScanHistoryEntry>>((ref) {
  final service = ref.watch(scanHistoryServiceProvider);
  return service.getHistory();
});

// ── State ─────────────────────────────────────────────────────────────────────

class MedicineState {
  final bool isLoading;
  final Medicine? currentMedicine;
  final List<Medicine> searchResults;
  final String? error;
  final String? statusMessage;

  MedicineState({
    this.isLoading = false,
    this.currentMedicine,
    this.searchResults = const [],
    this.error,
    this.statusMessage,
  });

  MedicineState copyWith({
    bool? isLoading,
    Medicine? currentMedicine,
    List<Medicine>? searchResults,
    String? error,
    String? statusMessage,
    bool clearMedicine = false,
    bool clearError = false,
  }) {
    return MedicineState(
      isLoading: isLoading ?? this.isLoading,
      currentMedicine:
          clearMedicine ? null : currentMedicine ?? this.currentMedicine,
      searchResults: searchResults ?? this.searchResults,
      error: clearError ? null : error ?? this.error,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class MedicineNotifier extends StateNotifier<MedicineState> {
  final MedicineRepository _repository;
  final BarcodeService _barcodeService;
  final GeminiDirectService _geminiDirect;
  final ScanHistoryService _historyService;
  final MedicineScanService _scanService;

  MedicineNotifier(
      this._repository,
      this._barcodeService,
      this._geminiDirect,
      this._historyService,
      this._scanService)
      : super(MedicineState());

  // ── Full Scan Pipeline ─────────────────────────────────────────────────────

  Future<void> processScan(XFile image,
      {ScannerMode mode = ScannerMode.front}) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      clearError: true,
      statusMessage: mode == ScannerMode.barcode
          ? '🔍 Detecting QR / Barcode…'
          : '📷 Capturing image…',
      searchResults: [],
      clearMedicine: true,
    );

    try {
      // ── Step 1: ML Kit Barcode (instant, offline) ───────────────────────
      if (mode == ScannerMode.barcode) {
        final detectedCode = await _barcodeService.scanBarcode(image);
        if (detectedCode != null) {
          state = state.copyWith(statusMessage: '🗄️ Matching barcode…');
          final medicine = await _repository.identifyFromBarcode(detectedCode);
          if (medicine != null) {
            state = state.copyWith(isLoading: false, currentMedicine: medicine);
            _saveToHistory(medicine, ScannerMode.barcode);
            return;
          }
        }
      }

      // ── Step 2: Advanced Identification Pipeline ───────────────────────
      state = state.copyWith(statusMessage: '🤖 AI Visual Recognition…');
      final scanResult = await _scanService.identifyMedicine(image);

      if (scanResult != null) {
        final med = Medicine.fromScanResult(scanResult);
        state = state.copyWith(isLoading: false, currentMedicine: med);
        _saveToHistory(med, mode);
        
        // Auto-cache results
        if (med.isAiResult) {
          _repository.storeMedicine(med).catchError((e) => debugPrint('Cache failed: $e'));
        }
        return;
      }

      // All steps exhausted
      state = state.copyWith(
        isLoading: false,
        error: 'Medicine not recognized. Please ensure the label is clear and well-lit.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Scan error: ${e.toString()}',
      );
    }
  }

  void _saveToHistory(Medicine medicine, ScannerMode mode) {
    _historyService
        .saveScan(medicine, scanMode: mode.name)
        .catchError((e) => debugPrint('History save failed: $e'));
  }

  Future<void> saveToRecords(String historyId) async {
    await _historyService.markSaved(historyId);
  }

  Future<void> searchMedicine(String name, {String? category}) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      clearError: true,
      statusMessage: 'Searching…',
      searchResults: [],
      clearMedicine: true,
    );
    try {
      var results = await _repository.searchByName(name, category: category);

      if (results.isEmpty) {
        state = state.copyWith(statusMessage: '🌐 Searching medical knowledge base…');
        final knowledgeResult = await _geminiDirect.searchMedicineByName(name);
        if (knowledgeResult != null && knowledgeResult['is_medicine'] == true) {
          final med = Medicine.fromScanResult(knowledgeResult as Map<String, dynamic>);
          state = state.copyWith(isLoading: false, searchResults: [med], currentMedicine: med);
          _repository.storeMedicine(med).catchError((e) => debugPrint('Cache failed: $e'));
          return;
        }
      }

      state = state.copyWith(isLoading: false, searchResults: results, currentMedicine: results.length == 1 ? results.first : null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void selectMedicine(Medicine medicine) => state = state.copyWith(currentMedicine: medicine);
  void clear() => state = MedicineState();
}

// ── Provider ──────────────────────────────────────────────────────────────────

final medicineNotifierProvider =
    StateNotifierProvider<MedicineNotifier, MedicineState>((ref) {
  final repository = ref.watch(medicineRepositoryProvider);
  final barcodeService = ref.watch(barcodeServiceProvider);
  final geminiDirect = ref.watch(geminiDirectServiceProvider);
  final historyService = ref.watch(scanHistoryServiceProvider);
  final scanService = ref.watch(medicineScanServiceProvider);
  return MedicineNotifier(repository, barcodeService, geminiDirect, historyService, scanService);
});
