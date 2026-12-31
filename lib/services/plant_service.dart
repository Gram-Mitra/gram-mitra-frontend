import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_endpoints.dart';
import '../core/storage/storage_service.dart';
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

  static Future<PlantObservation> uploadObservation({
    required String plantId,
    required String filePath,
    String? observationDate,
    String? notes,
  }) async {
    final uri = Uri.parse(ApiEndpoints.plantObservations(plantId));
    final request = http.MultipartRequest('POST', uri);

    final token = StorageService.getString('auth_token');
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    if (observationDate != null && observationDate.isNotEmpty) {
      request.fields['observation_date'] = observationDate;
    }
    if (notes != null && notes.trim().isNotEmpty) {
      request.fields['notes'] = notes.trim();
    }

    request.files.add(await http.MultipartFile.fromPath('photo', filePath));

    final streamed = await request.send().timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamed);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return PlantObservation.fromJson(Map<String, dynamic>.from(decoded['data']));
    }
    throw Exception(decoded['message']?.toString() ?? 'Failed to upload photograph');
  }

  static Future<PlantHealthReport> analyzePlant(String plantId, {String? observationId}) async {
    final response = await ApiService.post(
      ApiEndpoints.plantAnalyze(plantId),
      {
        if (observationId != null) 'observation_id': observationId,
      },
    );
    if (response.success && response.data != null) {
      return PlantHealthReport.fromJson(Map<String, dynamic>.from(response.data));
    }
    throw Exception(response.message ?? 'Failed to analyze plant photograph');
  }

  static Future<PlantHistoryData> getPlantHistory(String plantId) async {
    final response = await ApiService.get(ApiEndpoints.plantHistory(plantId));
    if (response.success && response.data != null) {
      return PlantHistoryData.fromJson(Map<String, dynamic>.from(response.data));
    }
    throw Exception(response.message ?? 'Failed to load plant history');
  }

  static Future<void> deletePlant(String plantId) async {
    final uri = Uri.parse('${ApiEndpoints.plants}/$plantId');
    final token = StorageService.getString('auth_token');
    final response = await http.delete(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['success'] == true) {
      return;
    }
    throw Exception(decoded['message']?.toString() ?? 'Failed to remove plant');
  }
}
