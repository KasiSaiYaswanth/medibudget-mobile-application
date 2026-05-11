import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:camera/camera.dart';
import 'ocr_service.dart';
import 'fuzzy_match_service.dart';
import 'gemini_direct_service.dart';
import 'confidence_service.dart';

/// MediScan — Production-Grade Medicine Scanning Engine
class MedicineScanService {
  final SupabaseClient _client;
  final OCRService _ocrService;
  final FuzzyMatchService _fuzzyMatchService;
  final GeminiDirectService _geminiService;
  final ConfidenceService _confidenceService;

  MedicineScanService(
    this._client,
    this._ocrService,
    this._fuzzyMatchService,
    this._geminiService,
    this._confidenceService,
  );

  /// Comprehensive medicine identification pipeline
  Future<Map<String, dynamic>?> identifyMedicine(XFile imageFile) async {
    try {
      // 1. OCR Extraction with Preprocessing
      final ocrText = await _ocrService.extractText(imageFile);
      debugPrint('MediScan: Extracted OCR: $ocrText');

      if (ocrText.trim().isEmpty) {
        // If OCR fails, try direct Gemini Vision identification
        return await _fallbackToGeminiVision(imageFile);
      }

      // 2. Local Database Search with Fuzzy Matching
      final localMatches = await _fuzzyMatchService.findBestMatch(ocrText);
      
      if (localMatches.isNotEmpty) {
        final bestMatch = localMatches.first;
        final confidence = bestMatch['confidence'] as double;

        if (confidence >= 0.75) {
          debugPrint('MediScan: High confidence local match found (${(confidence * 100).toInt()}%).');
          return {
            ...bestMatch,
            'confidence_score': confidence,
            'source': 'local_db',
            'identification_method': 'OCR + Fuzzy Match',
          };
        }
      }

      // 3. AI Fallback (Gemini Vision)
      // Triggered if no local match OR confidence is too low
      debugPrint('MediScan: Local match confidence low. Falling back to Gemini Vision.');
      return await _fallbackToGeminiVision(imageFile);

    } catch (e) {
      debugPrint('MedicineScanService Error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> _fallbackToGeminiVision(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final result = await _geminiService.scanMedicineImage(bytes);
    
    if (result != null) {
      return {
        ...result,
        'confidence_score': 0.85, // Gemini Vision is generally high confidence
        'source': 'gemini_ai',
        'identification_method': 'AI Vision Recognition',
      };
    }
    return null;
  }
}

class MedicineScanException implements Exception {
  final String message;
  MedicineScanException(this.message);
  @override
  String toString() => message;
}
