class PlantSearchResult {
  final int id;
  final String? commonName;
  final String scientificName;
  final String? slug;
  final String? family;
  final String? genus;
  final String? imageUrl;
  final String source;

  PlantSearchResult({
    required this.id,
    this.commonName,
    required this.scientificName,
    this.slug,
    this.family,
    this.genus,
    this.imageUrl,
    this.source = 'trefle',
  });

  String get displayName =>
      (commonName != null && commonName!.trim().isNotEmpty)
          ? commonName!.trim()
          : scientificName;

  factory PlantSearchResult.fromJson(Map<String, dynamic> json) {
    return PlantSearchResult(
      id: (json['id'] as num?)?.toInt() ?? 0,
      commonName: json['commonName']?.toString(),
      scientificName: json['scientificName']?.toString() ?? '',
      slug: json['slug']?.toString(),
      family: json['family']?.toString(),
      genus: json['genus']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      source: json['source']?.toString() ?? 'trefle',
    );
  }
}

class FarmerPlant {
  final String id;
  final String cropName;
  final String scientificName;
  final String botanicalSource;
  final String? botanicalExternalId;
  final String? variety;
  final String? sowingDate;
  final String? growingMethod;
  final String? locationType;
  final String? sunlightExposure;
  final String? wateringFrequency;
  final String? notes;
  final bool lifecycleSupported;
  final String? lifecycleNotice;

  FarmerPlant({
    required this.id,
    required this.cropName,
    required this.scientificName,
    required this.botanicalSource,
    this.botanicalExternalId,
    this.variety,
    this.sowingDate,
    this.growingMethod,
    this.locationType,
    this.sunlightExposure,
    this.wateringFrequency,
    this.notes,
    this.lifecycleSupported = false,
    this.lifecycleNotice,
  });

  factory FarmerPlant.fromJson(Map<String, dynamic> json) {
    return FarmerPlant(
      id: json['id']?.toString() ?? '',
      cropName: json['crop_name']?.toString() ?? '',
      scientificName: json['scientific_name']?.toString() ?? '',
      botanicalSource: json['botanical_source']?.toString() ?? 'trefle',
      botanicalExternalId: json['botanical_external_id']?.toString(),
      variety: json['variety']?.toString(),
      sowingDate: json['sowing_date']?.toString(),
      growingMethod: json['growing_method']?.toString(),
      locationType: json['location_type']?.toString(),
      sunlightExposure: json['sunlight_exposure']?.toString(),
      wateringFrequency: json['watering_frequency']?.toString(),
      notes: json['notes']?.toString(),
      lifecycleSupported: json['lifecycle_supported'] == true,
      lifecycleNotice: json['lifecycle_notice']?.toString(),
    );
  }
}
