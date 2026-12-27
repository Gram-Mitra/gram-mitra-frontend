import '../core/constants/api_endpoints.dart';
import '../models/plant_model.dart';
import 'api_service.dart';

class PlantService {
  static Future<List<PlantSearchResult>> searchPlants(String query) async {
    final encoded = Uri.encodeQueryComponent(query.trim());
    final response = await ApiService.get('${ApiEndpoints.plantsSearch}?q=$encoded');
    if (response.success && response.data != null) {
      final results = response.data['results'] as List? ?? [];
      return results
          .map((item) => PlantSearchResult.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    throw Exception(response.message ?? 'Failed to search plants');
  }

  static Future<FarmerPlant> registerPlant({
    required String cropName,
    required String scientificName,
    required String botanicalSource,
    required String botanicalExternalId,
    String? variety,
    String? sowingDate,
    required String growingMethod,
    required String locationType,
    String? sunlightExposure,
    String? wateringFrequency,
    String? notes,
  }) async {
    final body = {
      'crop_name': cropName,
      'scientific_name': scientificName,
      'botanical_source': botanicalSource,
      'botanical_external_id': botanicalExternalId,
      if (variety != null && variety.trim().isNotEmpty) 'variety': variety.trim(),
      if (sowingDate != null && sowingDate.trim().isNotEmpty) 'sowing_date': sowingDate.trim(),
      'growing_method': growingMethod,
      'location_type': locationType,
      if (sunlightExposure != null && sunlightExposure.trim().isNotEmpty)
        'sunlight_exposure': sunlightExposure.trim(),
      if (wateringFrequency != null && wateringFrequency.trim().isNotEmpty)
        'watering_frequency': wateringFrequency.trim(),
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    };

    final response = await ApiService.post(ApiEndpoints.plants, body);
    if (response.success && response.data != null) {
      return FarmerPlant.fromJson(Map<String, dynamic>.from(response.data));
    }
    throw Exception(response.message ?? 'Failed to register plant');
  }

  static Future<List<FarmerPlant>> getMyPlants() async {
    final response = await ApiService.get(ApiEndpoints.plants);
    if (response.success && response.data != null) {
      final list = response.data as List;
      return list
          .map((item) => FarmerPlant.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    throw Exception(response.message ?? 'Failed to fetch registered plants');
  }

  static Future<PlantCalendarData> getPlantCalendar(String plantId) async {
    final response = await ApiService.get(ApiEndpoints.plantCalendar(plantId));
    if (response.success && response.data != null) {
      return PlantCalendarData.fromJson(Map<String, dynamic>.from(response.data));
    }
    throw Exception(response.message ?? 'Failed to load plant calendar');
  }
}
