/// Government Scheme representation from Hugging Face dataset via scheme.service.js
class Scheme {
  final String id;
  final String title;
  final String description;
  final String? benefits;
  final String? eligibility;
  final String? category;
  final String? state;
  final String? beneficiaryType;
  final String? gender;
  final bool isBpl;
  final bool isDisability;
  final String? howToApply;
  final String? officialUrl;

  Scheme({
    required this.id,
    required this.title,
    required this.description,
    this.benefits,
    this.eligibility,
    this.category,
    this.state,
    this.beneficiaryType,
    this.gender,
    this.isBpl = false,
    this.isDisability = false,
    this.howToApply,
    this.officialUrl,
  });

  factory Scheme.fromJson(Map<String, dynamic> json) {
    final criteria = json['eligibilityCriteria'] is Map
        ? Map<String, dynamic>.from(json['eligibilityCriteria'] as Map)
        : <String, dynamic>{};

    return Scheme(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      benefits: json['benefits']?.toString(),
      eligibility: json['eligibility']?.toString(),
      category: json['category']?.toString(),
      state: json['state']?.toString(),
      beneficiaryType: json['beneficiaryType']?.toString(),
      gender: criteria['gender']?.toString(),
      isBpl: criteria['bpl'] == true,
      isDisability: criteria['disability'] == true,
      howToApply: json['howToApply']?.toString() ??
          json['how_to_apply']?.toString() ??
          json['applicationProcess']?.toString(),
      officialUrl: json['officialUrl']?.toString() ??
          json['officialPortal']?.toString() ??
          json['applyUrl']?.toString() ??
          json['url']?.toString(),
    );
  }
}
