import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

class ImagePreprocessingService {
  
  /// Preprocess image for better OCR results using pure Dart 'image' package
  Future<File> preprocessForOCR(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      
      if (image == null) return imageFile;

      // 1. Grayscale
      image = img.grayscale(image);

      // 2. Contrast Enhancement
      image = img.adjustColor(image, contrast: 1.2);

      // 3. Simple Denoising (Gaussian Blur with small sigma)
      image = img.gaussianBlur(image, radius: 1);

      // 4. Binarization (Luminance Threshold)
      // This helps OCR engines distinguish text from background
      image = _applyThreshold(image, 128);

      final tempPath = await _saveTempImageAsync(image, 'preprocessed');
      return File(tempPath);
    } catch (e) {
      print('Preprocessing Error: $e');
      return imageFile;
    }
  }

  img.Image _applyThreshold(img.Image image, int threshold) {
    for (final pixel in image) {
      final luminance = img.getLuminance(pixel);
      if (luminance > threshold) {
        pixel.r = 255;
        pixel.g = 255;
        pixel.b = 255;
      } else {
        pixel.r = 0;
        pixel.g = 0;
        pixel.b = 0;
      }
    }
    return image;
  }

  Future<String> _saveTempImageAsync(img.Image image, String suffix) async {
    final tempDir = await getTemporaryDirectory();
    final path = '${tempDir.path}/temp_$suffix.jpg';
    await File(path).writeAsBytes(img.encodeJpg(image));
    return path;
  }
}
