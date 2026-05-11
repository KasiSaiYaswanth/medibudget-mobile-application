import 'dart:convert';
import 'package:fuzzywuzzy/fuzzywuzzy.dart';
import 'package:string_similarity/string_similarity.dart';
import '../../data/local/medicine_db.dart';

class FuzzyMatchService {
  final MedicineDatabaseService _dbService;

  FuzzyMatchService(this._dbService);

  Future<List<Map<String, dynamic>>> findBestMatch(String ocrText) async {
    if (ocrText.trim().isEmpty) return [];

    final medicines = await _dbService.getAllMedicines();
    final List<Map<String, dynamic>> results = [];

    // Pre-process OCR text to find potential medicine names (words)
    final words = ocrText.split(RegExp(r'\s+'));
    
    for (var med in medicines) {
      final name = med['name'] as String;
      final genericName = med['generic_name'] as String? ?? '';
      final aliasesStr = med['aliases'] as String? ?? '[]';
      final List<String> aliases = List<String>.from(jsonDecode(aliasesStr));

      double maxScore = 0;

      // Check name similarity
      double nameScore = _calculateSimilarity(ocrText, name);
      maxScore = nameScore > maxScore ? nameScore : maxScore;

      // Check generic name similarity
      double genericScore = _calculateSimilarity(ocrText, genericName);
      maxScore = genericScore > maxScore ? genericScore : maxScore;

      // Check aliases similarity
      for (var alias in aliases) {
        double aliasScore = _calculateSimilarity(ocrText, alias);
        maxScore = aliasScore > maxScore ? aliasScore : maxScore;
      }

      // Check partial matches for each word in OCR
      for (var word in words) {
        if (word.length < 3) continue;
        double wordScore = ratio(word.toLowerCase(), name.toLowerCase()).toDouble();
        if (wordScore > 80) { // High confidence word match
           maxScore = (wordScore / 100) > maxScore ? (wordScore / 100) : maxScore;
        }
      }

      if (maxScore > 0.4) { // Minimum threshold for fuzzy matching
        results.add({
          ...med,
          'confidence': maxScore,
        });
      }
    }

    // Sort by confidence
    results.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
    
    return results;
  }

  double _calculateSimilarity(String ocr, String target) {
    if (target.isEmpty) return 0.0;
    
    // Combine Dice's Coefficient and FuzzyWuzzy Ratio
    double diceScore = ocr.toLowerCase().similarityTo(target.toLowerCase());
    double fuzzyScore = ratio(ocr.toLowerCase(), target.toLowerCase()).toDouble() / 100;
    
    // Also check if target is contained within OCR
    double partialScore = partialRatio(ocr.toLowerCase(), target.toLowerCase()).toDouble() / 100;

    return (diceScore * 0.3 + fuzzyScore * 0.4 + partialScore * 0.3);
  }
}
