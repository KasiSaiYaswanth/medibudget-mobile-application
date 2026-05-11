import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:camera/camera.dart';
import 'image_preprocessing_service.dart';

class OCRService {
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final ImagePreprocessingService _preprocessingService = ImagePreprocessingService();

  Future<String> extractText(XFile image, {bool usePreprocessing = true}) async {
    File fileToProcess = File(image.path);
    
    if (usePreprocessing) {
      fileToProcess = await _preprocessingService.preprocessForOCR(fileToProcess);
    }

    final inputImage = InputImage.fromFilePath(fileToProcess.path);
    return await processInputImage(inputImage);
  }

  Future<String> processInputImage(InputImage inputImage) async {
    final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
    return _normalizeText(recognizedText.text);
  }

  String _normalizeText(String text) {
    // Keep more characters that are common in medical packaging (like /, %, +, etc.)
    return text
        .replaceAll(RegExp(r'[^\w\s\.\-\/\%\+]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  void dispose() {
    _textRecognizer.close();
  }
}
