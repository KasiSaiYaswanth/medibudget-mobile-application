import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';

class GeminiService {
  final String _apiKey;
  final Dio _dio = Dio();

  GeminiService(this._apiKey);

  Future<Map<String, dynamic>?> identifyMedicine(String ocrText, {XFile? image, String? mode}) async {
    try {
      String prompt = """
      Act as the world's most advanced medical visual recognition engine, similar to Google Lens. Your mission is to identify the medicine in this image with 99.9% accuracy.
      
      CRITICAL INSTRUCTIONS:
      1. IDENTIFY BY BRANDING: If the text is unclear, identify the product by its characteristic packaging colors (e.g., Dolo's orange/white, Saridon's yellow), brand logos, and blister pack shapes.
      2. DECODE ALL CODES: If a Barcode or QR code is visible, you MUST decode it and use that information for identification.
      3. BE DETERMINISTIC: Do not say 'I cannot see'. Use all available visual cues to provide the most likely Brand Name.
      4. MODE CONTEXT: Currently in ${mode?.toUpperCase() ?? 'GENERAL'} mode.
      
      EXTRACT THESE DETAILS:
      - Brand Name (The main name on the pack)
      - Generic Name (Chemical composition)
      - Strength (e.g., 500mg, 10mg)
      - Category (e.g., Painkiller, Antibiotic)
      - Usage (What it treats)
      - Dosage (Standard adult dose)
      - Estimated Price per strip in India (in INR)
      - Tablets per strip
      
      Return ONLY a valid JSON object:
      {
        "medicine_name": "string",
        "generic_name": "string",
        "composition": "string",
        "category": "string",
        "usage": "string",
        "dosage": "string",
        "side_effects": ["string"],
        "warnings": ["string"],
        "tablets_per_strip": number,
        "price_per_strip": number
      }
      """;

      List<Map<String, dynamic>> parts = [
        {'text': prompt}
      ];

      if (image != null) {
        final bytes = await image.readAsBytes();
        parts.add({
          'inline_data': {
            'mime_type': 'image/jpeg',
            'data': base64Encode(bytes)
          }
        });
      }
      
      final response = await _dio.post(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey',
        data: {
          'contents': [{ 'parts': parts }],
          'generationConfig': {
            'response_mime_type': 'application/json',
          }
        }
      );

      final result = response.data;
      if (result['candidates'] != null && result['candidates'].isNotEmpty) {
        final text = result['candidates'][0]['content']['parts'][0]['text'];
        final jsonStr = _extractJson(text);
        return json.decode(jsonStr);
      }
      return null;
    } catch (e) {
      debugPrint('Gemini Advanced Error: $e');
      return null;
    }
  }

  String _extractJson(String text) {
    if (text.contains('```json')) {
      return text.split('```json')[1].split('```')[0].trim();
    } else if (text.contains('{')) {
      int start = text.indexOf('{');
      int end = text.lastIndexOf('}');
      if (start != -1 && end != -1 && end > start) {
        return text.substring(start, end + 1);
      }
    }
    return text.trim();
  }
}
