import 'package:camera/camera.dart';
import '../../domain/models/medicine_models.dart';

abstract class MedicineRepository {
  Future<List<Medicine>> searchByName(String query, {String? category});
  Future<Medicine?> identifyFromText(String scanText);
  Future<Medicine?> identifyFromBarcode(String barcode);
  Future<Medicine?> identifyUsingAI(String ocrText, {XFile? image, String? mode});
  Future<List<MedicineSubstitute>> getCheapAlternatives(String salt);
  Future<void> storeMedicine(Medicine medicine);
  Future<Map<String, List<Medicine>>> getCategorizedMedicines();
}
