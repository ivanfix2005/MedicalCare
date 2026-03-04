class Favorite {
  final String id;
  final String specialistId;
  final String specialistName;
  final String? specialistPhoto;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final List<String> specializations;
  final double basePricePerHour;
  final bool isVerified;
  final DateTime createdAt;

  Favorite({
    required this.id,
    required this.specialistId,
    required this.specialistName,
    this.specialistPhoto,
    required this.experienceYears,
    required this.rating,
    required this.reviewCount,
    required this.specializations,
    required this.basePricePerHour,
    required this.isVerified,
    required this.createdAt,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'],
      specialistId: json['specialistId'],
      specialistName: json['specialistName'],
      specialistPhoto: json['specialistPhoto'],
      experienceYears: json['experienceYears'],
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'],
      specializations: List<String>.from(json['specializations']),
      basePricePerHour: json['basePricePerHour'].toDouble(),
      isVerified: json['isVerified'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class FavoriteListResponse {
  final List<Favorite> favorites;
  final int totalCount;

  FavoriteListResponse({
    required this.favorites,
    required this.totalCount,
  });

  factory FavoriteListResponse.fromJson(Map<String, dynamic> json) {
    return FavoriteListResponse(
      favorites: (json['favorites'] as List)
          .map((f) => Favorite.fromJson(f))
          .toList(),
      totalCount: json['totalCount'],
    );
  }
}

class AddFavoriteRequest {
  final String specialistId;

  AddFavoriteRequest({required this.specialistId});

  Map<String, dynamic> toJson() {
    return {
      'specialistId': specialistId,
    };
  }
}