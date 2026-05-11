import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/medicine_models.dart';
import 'medicine_provider.dart';

/// Medicine Guide Data Structure
class DiseaseGuide {
  final String id;
  final String diseaseName;
  final String description;
  final String iconName;
  final List<GuideItem> items;

  DiseaseGuide({
    required this.id,
    required this.diseaseName,
    required this.description,
    required this.iconName,
    required this.items,
  });
}

enum GuideItemType { medicine, soap, ointment, cream }

class GuideItem {
  final String name;
  final String brand;
  final String genericName;
  final double price;
  final GuideItemType type;
  final String usage;
  final String dosage;

  GuideItem({
    required this.name,
    required this.brand,
    required this.genericName,
    required this.price,
    required this.type,
    required this.usage,
    required this.dosage,
  });
}

/// Dynamic Provider for Medicine Guide
final medicineGuideProvider = FutureProvider<List<DiseaseGuide>>((ref) async {
  final repository = ref.watch(medicineRepositoryProvider);
  final groupedMedicines = await repository.getCategorizedMedicines();

  if (groupedMedicines.isEmpty) return [];

  return groupedMedicines.entries.map((entry) {
    final category = entry.key;
    final medicines = entry.value;

    return DiseaseGuide(
      id: category.toLowerCase().replaceAll(' ', '_'),
      diseaseName: category,
      description: 'Medicines and treatments categorized under $category.',
      iconName: _getIconForCategory(category),
      items: medicines.map((m) {
        return GuideItem(
          name: m.brandName,
          brand: m.manufacturer,
          genericName: m.genericName,
          price: m.pricePerStrip ?? m.price,
          type: _getTypeForMedicine(m),
          usage: m.uses.isNotEmpty ? m.uses.first : m.usage,
          dosage: m.dosage,
        );
      }).toList(),
    );
  }).toList();
});

GuideItemType _getTypeForMedicine(Medicine m) {
  final name = m.brandName.toLowerCase();
  final form = m.dosageForm.toLowerCase();
  
  if (name.contains('soap') || form.contains('soap') || form.contains('cleanser')) {
    return GuideItemType.soap;
  }
  if (name.contains('ointment') || form.contains('ointment') || form.contains('gel')) {
    return GuideItemType.ointment;
  }
  if (name.contains('cream') || form.contains('cream') || form.contains('lotion')) {
    return GuideItemType.cream;
  }
  return GuideItemType.medicine;
}

String _getIconForCategory(String category) {
  final cat = category.toLowerCase();
  if (cat.contains('fever') || cat.contains('pain')) return 'thermostat_rounded';
  if (cat.contains('skin') || cat.contains('acne')) return 'face_rounded';
  if (cat.contains('stomach') || cat.contains('digest') || cat.contains('gast')) return 'water_drop_rounded';
  if (cat.contains('cough') || cat.contains('cold')) return 'air_rounded';
  if (cat.contains('heart')) return 'favorite_rounded';
  return 'medication_rounded';
}
