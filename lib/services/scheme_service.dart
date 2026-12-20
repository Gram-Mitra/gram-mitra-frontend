import '../core/constants/api_endpoints.dart';
import '../models/scheme.dart';
import 'api_service.dart';

class SchemeService {
  static Future<List<Scheme>> getSchemes() async {
    final response = await ApiService.get(ApiEndpoints.schemesCatalog);
    if (response.success && response.data != null) {
      final list = response.data is List
          ? response.data as List
          : (response.data['schemes'] as List? ?? []);
      return list
          .map((item) => Scheme.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    throw Exception(response.message ?? 'Failed to fetch government schemes');
  }
}
