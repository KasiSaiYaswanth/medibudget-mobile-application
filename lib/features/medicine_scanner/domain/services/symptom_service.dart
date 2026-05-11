import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/symptom_models.dart';

class SymptomService {
  final SupabaseClient _client;

  SymptomService(this._client);

  Future<List<Symptom>> getSymptoms() async {
    final response = await _client
        .from('symptoms')
        .select()
        .order('name');
    
    final List<dynamic> data = response as List? ?? [];
    return data.map((json) => Symptom.fromJson(json)).toList();
  }

  Future<List<SymptomMedicine>> getMedicinesBySymptom(String symptomId) async {
    final response = await _client
        .from('symptom_medicines')
        .select('*, medicines(*)')
        .eq('symptom_id', symptomId);
    
    final List<dynamic> data = response as List? ?? [];
    return data.map((json) => SymptomMedicine.fromJson(json)).toList();
  }
}
