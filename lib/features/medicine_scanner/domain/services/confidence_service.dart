class ConfidenceService {
  
  /// Calculate combined confidence score
  double calculateFinalConfidence({
    required double ocrConfidence,
    required double fuzzyConfidence,
    bool isGeminiMatch = false,
    double? geminiConfidence,
  }) {
    if (isGeminiMatch) {
      return geminiConfidence ?? 0.8;
    }

    // Weighting: 40% OCR reliability, 60% database match quality
    return (ocrConfidence * 0.4) + (fuzzyConfidence * 0.6);
  }

  String getConfidenceLabel(double confidence) {
    if (confidence >= 0.9) return 'High Confidence';
    if (confidence >= 0.7) return 'Reliable';
    if (confidence >= 0.5) return 'Likely Match';
    return 'Low Confidence';
  }
}
