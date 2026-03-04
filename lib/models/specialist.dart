class Specialist {
  final String id;
  final String fullName;
  final String? photoUrl;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final String? bio;
  final List<String> specializations;
  final bool isVerified;
  final double basePricePerHour;
  final double basePricePerDay;
  final double? distance;
  final String? address;
  final double? latitude;
  final double? longitude;

  Specialist({
    required this.id,
    required this.fullName,
    this.photoUrl,
    required this.experienceYears,
    required this.rating,
    required this.reviewCount,
    this.bio,
    required this.specializations,
    required this.isVerified,
    required this.basePricePerHour,
    required this.basePricePerDay,
    this.distance,
    this.address,
    this.latitude,
    this.longitude,
  });

  factory Specialist.fromJson(Map<String, dynamic> json) {
    return Specialist(
      id: json['id'],
      fullName: json['fullName'],
      photoUrl: json['photoUrl'],
      experienceYears: json['experienceYears'],
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'],
      bio: json['bio'],
      specializations: List<String>.from(json['specializations']),
      isVerified: json['isVerified'],
      basePricePerHour: json['basePricePerHour'].toDouble(),
      basePricePerDay: json['basePricePerDay'].toDouble(),
      distance: json['distance']?.toDouble(),
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }
}

class SpecialistDocument {
  final String id;
  final String title;
  final String documentUrl;
  final String? documentType;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final bool isVerified;

  SpecialistDocument({
    required this.id,
    required this.title,
    required this.documentUrl,
    this.documentType,
    this.issueDate,
    this.expiryDate,
    required this.isVerified,
  });

  factory SpecialistDocument.fromJson(Map<String, dynamic> json) {
    return SpecialistDocument(
      id: json['id'],
      title: json['title'],
      documentUrl: json['documentUrl'],
      documentType: json['documentType'],
      issueDate: json['issueDate'] != null
          ? DateTime.parse(json['issueDate'])
          : null,
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'])
          : null,
      isVerified: json['isVerified'],
    );
  }
}

class SpecialistSchedule {
  final String id;
  final int dayOfWeek;
  final TimeSpan startTime;
  final TimeSpan endTime;
  final bool isAvailable;

  SpecialistSchedule({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  factory SpecialistSchedule.fromJson(Map<String, dynamic> json) {
    return SpecialistSchedule(
      id: json['id'],
      dayOfWeek: json['dayOfWeek'],
      startTime: TimeSpan.fromString(json['startTime']),
      endTime: TimeSpan.fromString(json['endTime']),
      isAvailable: json['isAvailable'],
    );
  }
}

class TimeSpan {
  final int hours;
  final int minutes;

  TimeSpan({required this.hours, required this.minutes});

  factory TimeSpan.fromString(String value) {
    final parts = value.split(':');
    return TimeSpan(
      hours: int.parse(parts[0]),
      minutes: int.parse(parts[1]),
    );
  }

  @override
  String toString() => '$hours:${minutes.toString().padLeft(2, '0')}';
}

class SpecialistDetails extends Specialist {
  final List<SpecialistDocument> documents;
  final List<SpecialistSchedule> schedule;
  final DateTime createdAt;

  SpecialistDetails({
    required super.id,
    required super.fullName,
    super.photoUrl,
    required super.experienceYears,
    required super.rating,
    required super.reviewCount,
    super.bio,
    required super.specializations,
    required super.isVerified,
    required super.basePricePerHour,
    required super.basePricePerDay,
    super.distance,
    super.address,
    super.latitude,
    super.longitude,
    required this.documents,
    required this.schedule,
    required this.createdAt,
  });

  factory SpecialistDetails.fromJson(Map<String, dynamic> json) {
    return SpecialistDetails(
      id: json['id'],
      fullName: json['fullName'],
      photoUrl: json['photoUrl'],
      experienceYears: json['experienceYears'],
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'],
      bio: json['bio'],
      specializations: List<String>.from(json['specializations']),
      isVerified: json['isVerified'],
      basePricePerHour: json['basePricePerHour'].toDouble(),
      basePricePerDay: json['basePricePerDay'].toDouble(),
      distance: json['distance']?.toDouble(),
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      documents: (json['documents'] as List)
          .map((d) => SpecialistDocument.fromJson(d))
          .toList(),
      schedule: (json['schedule'] as List)
          .map((s) => SpecialistSchedule.fromJson(s))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class SearchSpecialistsRequest {
  final double? latitude;
  final double? longitude;
  final double? maxDistance;
  final List<String>? requiredSpecializations;
  final int? minExperience;
  final double? minRating;
  final double? maxPricePerHour;
  final bool? onlyVerified;
  final DateTime? requiredDate;
  final TimeSpan? requiredTime;
  final int page;
  final int pageSize;

  SearchSpecialistsRequest({
    this.latitude,
    this.longitude,
    this.maxDistance,
    this.requiredSpecializations,
    this.minExperience,
    this.minRating,
    this.maxPricePerHour,
    this.onlyVerified,
    this.requiredDate,
    this.requiredTime,
    this.page = 1,
    this.pageSize = 10,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'maxDistance': maxDistance,
      'requiredSpecializations': requiredSpecializations,
      'minExperience': minExperience,
      'minRating': minRating,
      'maxPricePerHour': maxPricePerHour,
      'onlyVerified': onlyVerified,
      'requiredDate': requiredDate?.toIso8601String(),
      'requiredTime': requiredTime?.toString(),
      'page': page,
      'pageSize': pageSize,
    };
  }
}

class SearchSpecialistsResponse {
  final List<Specialist> specialists;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasMore;

  SearchSpecialistsResponse({
    required this.specialists,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  factory SearchSpecialistsResponse.fromJson(Map<String, dynamic> json) {
    return SearchSpecialistsResponse(
      specialists: (json['specialists'] as List)
          .map((s) => Specialist.fromJson(s))
          .toList(),
      totalCount: json['totalCount'],
      page: json['page'],
      pageSize: json['pageSize'],
      hasMore: json['hasMore'],
    );
  }
}