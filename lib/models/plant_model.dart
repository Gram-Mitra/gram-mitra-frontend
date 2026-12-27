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


class LifecycleMilestone {
  final String growthStage;
  final int startDay;
  final int endDay;
  final String expectedDevelopment;

  LifecycleMilestone({
    required this.growthStage,
    required this.startDay,
    required this.endDay,
    required this.expectedDevelopment,
  });

  factory LifecycleMilestone.fromJson(Map<String, dynamic> json) {
    return LifecycleMilestone(
      growthStage: json['growthStage']?.toString() ?? '',
      startDay: (json['startDay'] as num?)?.toInt() ?? 1,
      endDay: (json['endDay'] as num?)?.toInt() ?? 1,
      expectedDevelopment: json['expectedDevelopment']?.toString() ?? '',
    );
  }
}

class CalendarDayEntry {
  final int cropDay;
  final String date;
  final String status; // 'completed', 'today', 'upcoming'
  final String growthStage;
  final String expectedDevelopment;
  final String monitoringInstructions;
  final List<String> activities;
  final String sourceReference;

  CalendarDayEntry({
    required this.cropDay,
    required this.date,
    required this.status,
    required this.growthStage,
    required this.expectedDevelopment,
    required this.monitoringInstructions,
    required this.activities,
    required this.sourceReference,
  });

  factory CalendarDayEntry.fromJson(Map<String, dynamic> json) {
    final rawActivities = json['activities'] as List? ?? [];
    return CalendarDayEntry(
      cropDay: (json['cropDay'] as num?)?.toInt() ?? 1,
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'upcoming',
      growthStage: json['growthStage']?.toString() ?? '',
      expectedDevelopment: json['expectedDevelopment']?.toString() ?? '',
      monitoringInstructions: json['monitoringInstructions']?.toString() ?? '',
      activities: rawActivities.map((e) => e.toString()).toList(),
      sourceReference: json['sourceReference']?.toString() ?? '',
    );
  }
}

class PlantCalendarData {
  final bool supported;
  final String plantId;
  final String cropName;
  final String? scientificName;
  final String? sowingDate;
  final int cropAgeDays;
  final int totalCycleDays;
  final String? currentStageName;
  final String? currentStageDescription;
  final String? sourceReference;
  final String? message;
  final List<LifecycleMilestone> upcomingMilestones;
  final List<CalendarDayEntry> entries;

  PlantCalendarData({
    required this.supported,
    required this.plantId,
    required this.cropName,
    this.scientificName,
    this.sowingDate,
    this.cropAgeDays = 1,
    this.totalCycleDays = 45,
    this.currentStageName,
    this.currentStageDescription,
    this.sourceReference,
    this.message,
    this.upcomingMilestones = const [],
    this.entries = const [],
  });

  factory PlantCalendarData.fromJson(Map<String, dynamic> json) {
    final currentStage = json['currentStage'] is Map
        ? Map<String, dynamic>.from(json['currentStage'] as Map)
        : <String, dynamic>{};
    final milestones = (json['upcomingMilestones'] as List? ?? [])
        .map((m) => LifecycleMilestone.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    final entries = (json['entries'] as List? ?? [])
        .map((e) => CalendarDayEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return PlantCalendarData(
      supported: json['supported'] == true,
      plantId: json['plantId']?.toString() ?? '',
      cropName: json['cropName']?.toString() ?? '',
      scientificName: json['scientificName']?.toString(),
      sowingDate: json['sowingDate']?.toString(),
      cropAgeDays: (json['cropAgeDays'] as num?)?.toInt() ?? 1,
      totalCycleDays: (json['totalCycleDays'] as num?)?.toInt() ?? 45,
      currentStageName: currentStage['growth_stage']?.toString(),
      currentStageDescription: currentStage['expected_development']?.toString(),
      sourceReference: json['sourceReference']?.toString(),
      message: json['message']?.toString(),
      upcomingMilestones: milestones,
      entries: entries,
    );
  }
}
