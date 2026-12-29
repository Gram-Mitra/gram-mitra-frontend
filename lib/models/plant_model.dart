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

class PlantObservation {
  final String id;
  final String plantId;
  final String observationDate;
  final String capturedAt;
  final String imagePath;
  final String? imageUrl;
  final String? notes;

  PlantObservation({
    required this.id,
    required this.plantId,
    required this.observationDate,
    required this.capturedAt,
    required this.imagePath,
    this.imageUrl,
    this.notes,
  });

  factory PlantObservation.fromJson(Map<String, dynamic> json) {
    return PlantObservation(
      id: json['id']?.toString() ?? '',
      plantId: json['plant_id']?.toString() ?? '',
      observationDate: json['observation_date']?.toString() ?? '',
      capturedAt: json['captured_at']?.toString() ?? '',
      imagePath: json['image_path']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      notes: json['notes']?.toString(),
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
  final bool photographed;
  final List<PlantObservation> observations;

  CalendarDayEntry({
    required this.cropDay,
    required this.date,
    required this.status,
    required this.growthStage,
    required this.expectedDevelopment,
    required this.monitoringInstructions,
    required this.activities,
    required this.sourceReference,
    this.photographed = false,
    this.observations = const [],
  });

  factory CalendarDayEntry.fromJson(Map<String, dynamic> json) {
    final rawActivities = json['activities'] as List? ?? [];
    final rawObs = json['observations'] as List? ?? [];
    return CalendarDayEntry(
      cropDay: (json['cropDay'] as num?)?.toInt() ?? 1,
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'upcoming',
      growthStage: json['growthStage']?.toString() ?? '',
      expectedDevelopment: json['expectedDevelopment']?.toString() ?? '',
      monitoringInstructions: json['monitoringInstructions']?.toString() ?? '',
      activities: rawActivities.map((e) => e.toString()).toList(),
      sourceReference: json['sourceReference']?.toString() ?? '',
      photographed: json['photographed'] == true || rawObs.isNotEmpty,
      observations: rawObs
          .map((o) => PlantObservation.fromJson(Map<String, dynamic>.from(o)))
          .toList(),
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


class PlantRecommendation {
  final String action;
  final String reason;
  final String priority;
  final String whenToPerform;
  final String whatToObserveNext;

  PlantRecommendation({
    required this.action,
    required this.reason,
    required this.priority,
    required this.whenToPerform,
    required this.whatToObserveNext,
  });

  factory PlantRecommendation.fromJson(Map<String, dynamic> json) {
    return PlantRecommendation(
      action: json['action']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'medium',
      whenToPerform: json['when_to_perform']?.toString() ?? 'Today',
      whatToObserveNext: json['what_to_observe_next']?.toString() ?? '',
    );
  }
}

class PlantHealthReport {
  final String id;
  final String plantId;
  final String? observationId;
  final String? imageUrl;
  final String? cropName;
  final List<String> observedSymptoms;
  final Map<String, dynamic> visibleFeatures;
  final List<String> possibleHealthConcerns;
  final String imageQuality;
  final String confidence;
  final String limitations;
  final bool additionalPhotoRequired;
  final String? expectedGrowthStage;
  final String? observedGrowthStage;
  final String lifecycleComparison;
  final String? comparisonReason;
  final List<PlantRecommendation> recommendations;
  final String? nextMonitoringActivity;

  PlantHealthReport({
    required this.id,
    required this.plantId,
    this.observationId,
    this.imageUrl,
    this.cropName,
    required this.observedSymptoms,
    required this.visibleFeatures,
    required this.possibleHealthConcerns,
    required this.imageQuality,
    required this.confidence,
    required this.limitations,
    required this.additionalPhotoRequired,
    this.expectedGrowthStage,
    this.observedGrowthStage,
    this.lifecycleComparison = 'UNCERTAIN',
    this.comparisonReason,
    this.recommendations = const [],
    this.nextMonitoringActivity,
  });

  factory PlantHealthReport.fromJson(Map<String, dynamic> json) {
    return PlantHealthReport(
      id: json['id']?.toString() ?? '',
      plantId: json['plant_id']?.toString() ?? '',
      observationId: json['observation_id']?.toString(),
      imageUrl: json['image_url']?.toString(),
      cropName: json['crop_name']?.toString(),
      observedSymptoms: (json['observed_symptoms'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      visibleFeatures: json['visible_features'] is Map
          ? Map<String, dynamic>.from(json['visible_features'] as Map)
          : {},
      possibleHealthConcerns: (json['possible_health_concerns'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      imageQuality: json['image_quality']?.toString() ?? 'fair',
      confidence: json['confidence']?.toString() ?? 'low',
      limitations: json['limitations']?.toString() ?? '',
      additionalPhotoRequired: json['additional_photo_required'] == true,
      expectedGrowthStage: json['expected_growth_stage']?.toString(),
      observedGrowthStage: json['observed_growth_stage']?.toString(),
      lifecycleComparison: json['lifecycle_comparison']?.toString() ?? 'UNCERTAIN',
      comparisonReason: json['comparison_reason']?.toString(),
      recommendations: (json['recommendations'] as List? ?? [])
          .whereType<Map>()
          .map((r) => PlantRecommendation.fromJson(Map<String, dynamic>.from(r)))
          .toList(),
      nextMonitoringActivity: json['next_monitoring_activity']?.toString(),
    );
  }
}


class PlantHistoryEntry {
  final String observationId;
  final String observationDate;
  final String capturedAt;
  final int cropAgeDays;
  final String? imageUrl;
  final String? notes;
  final PlantHealthReport? aiReport;

  PlantHistoryEntry({
    required this.observationId,
    required this.observationDate,
    required this.capturedAt,
    required this.cropAgeDays,
    this.imageUrl,
    this.notes,
    this.aiReport,
  });

  factory PlantHistoryEntry.fromJson(Map<String, dynamic> json) {
    return PlantHistoryEntry(
      observationId: json['observation_id']?.toString() ?? '',
      observationDate: json['observation_date']?.toString() ?? '',
      capturedAt: json['captured_at']?.toString() ?? '',
      cropAgeDays: (json['crop_age_days'] as num?)?.toInt() ?? 1,
      imageUrl: json['image_url']?.toString(),
      notes: json['notes']?.toString(),
      aiReport: json['ai_report'] is Map
          ? PlantHealthReport.fromJson(Map<String, dynamic>.from(json['ai_report'] as Map))
          : null,
    );
  }
}

class PlantHistoryData {
  final String plantId;
  final String cropName;
  final String? scientificName;
  final String? sowingDate;
  final List<PlantHistoryEntry> timeline;

  PlantHistoryData({
    required this.plantId,
    required this.cropName,
    this.scientificName,
    this.sowingDate,
    required this.timeline,
  });

  factory PlantHistoryData.fromJson(Map<String, dynamic> json) {
    final list = (json['timeline'] as List? ?? [])
        .whereType<Map>()
        .map((e) => PlantHistoryEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return PlantHistoryData(
      plantId: json['plant_id']?.toString() ?? '',
      cropName: json['crop_name']?.toString() ?? '',
      scientificName: json['scientific_name']?.toString(),
      sowingDate: json['sowing_date']?.toString(),
      timeline: list,
    );
  }
}
