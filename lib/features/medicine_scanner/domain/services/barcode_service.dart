import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:camera/camera.dart';

class BarcodeService {
  final BarcodeScanner _barcodeScanner = BarcodeScanner();

  Future<String?> scanBarcode(XFile image) async {
    final inputImage = InputImage.fromFilePath(image.path);
    final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);
    
    if (barcodes.isNotEmpty) {
      return barcodes.first.displayValue;
    }
    return null;
  }

  void dispose() {
    _barcodeScanner.close();
  }
}
