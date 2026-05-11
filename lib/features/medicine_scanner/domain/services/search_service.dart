import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SearchService {
  final SupabaseClient _client;

  SearchService(this._client);

  Future<List<Map<String, dynamic>>> intelligentSearch(
    String query, {
    String? category,
  }) async {
    if (query.trim().isEmpty) return [];

    final resultsMap = <String, Map<String, dynamic>>{};

    PostgrestFilterBuilder<List<Map<String, dynamic>>> applyCategory(
        PostgrestFilterBuilder<List<Map<String, dynamic>>> builder) {
      if (category != null && category != 'All Categories') {
        return builder.eq('category', category);
      }
      return builder;
    }

    // 1. Exact match on brand_name / name
    try {
      final r1 = await applyCategory(_client.from('medicines').select())
          .ilike('brand_name', query)
          .limit(10);
      for (var r in r1) resultsMap[r['id'].toString()] = r;

      final r2 = await applyCategory(_client.from('medicines').select())
          .ilike('name', query)
          .limit(10);
      for (var r in r2) resultsMap.putIfAbsent(r['id'].toString(), () => r);
    } catch (e) {
      debugPrint('SearchService exact error: $e');
    }

    // 2. Fuzzy match on brand_name
    try {
      final r = await applyCategory(_client.from('medicines').select())
          .ilike('brand_name', '%$query%')
          .limit(20);
      for (var item in r) {
        resultsMap.putIfAbsent(item['id'].toString(), () => item);
      }
    } catch (e) {
      debugPrint('SearchService brand fuzzy error: $e');
    }

    // 3. Fuzzy match on name column
    try {
      final r = await applyCategory(_client.from('medicines').select())
          .ilike('name', '%$query%')
          .limit(20);
      for (var item in r) {
        resultsMap.putIfAbsent(item['id'].toString(), () => item);
      }
    } catch (e) {
      debugPrint('SearchService name fuzzy error: $e');
    }

    // 4. Generic name match
    try {
      final r = await applyCategory(_client.from('medicines').select())
          .ilike('generic_name', '%$query%')
          .limit(20);
      for (var item in r) {
        resultsMap.putIfAbsent(item['id'].toString(), () => item);
      }
    } catch (e) {
      debugPrint('SearchService generic error: $e');
    }

    // 5. Composition match
    try {
      final r = await applyCategory(_client.from('medicines').select())
          .ilike('composition', '%$query%')
          .limit(10);
      for (var item in r) {
        resultsMap.putIfAbsent(item['id'].toString(), () => item);
      }
    } catch (e) {
      debugPrint('SearchService composition error: $e');
    }

    return resultsMap.values.toList();
  }
}
