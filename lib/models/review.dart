class Review {
  final String id;
  final String orderId;
  final String userId;
  final String userName;
  final String userInitials;
  final String specialistId;
  final String specialistName;

  final int rating;
  final int professionalismRating;
  final int punctualityRating;
  final int communicationRating;
  final int hygieneRating;
  final double averageRating;

  final String? comment;
  final bool recommend;
  final String? specialistResponse;
  final DateTime? responseDate;

  final DateTime createdAt;

  // Информация о заказе
  final DateTime visitDate;
  final String serviceType;
  final String patientDiagnosis;

  Review({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.userInitials,
    required this.specialistId,
    required this.specialistName,
    required this.rating,
    required this.professionalismRating,
    required this.punctualityRating,
    required this.communicationRating,
    required this.hygieneRating,
    required this.averageRating,
    this.comment,
    required this.recommend,
    this.specialistResponse,
    this.responseDate,
    required this.createdAt,
    required this.visitDate,
    required this.serviceType,
    required this.patientDiagnosis,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      orderId: json['orderId'],
      userId: json['userId'],
      userName: json['userName'],
      userInitials: json['userInitials'],
      specialistId: json['specialistId'],
      specialistName: json['specialistName'],
      rating: json['rating'],
      professionalismRating: json['professionalismRating'],
      punctualityRating: json['punctualityRating'],
      communicationRating: json['communicationRating'],
      hygieneRating: json['hygieneRating'],
      averageRating: json['averageRating'].toDouble(),
      comment: json['comment'],
      recommend: json['recommend'],
      specialistResponse: json['specialistResponse'],
      responseDate: json['responseDate'] != null
          ? DateTime.parse(json['responseDate'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      visitDate: DateTime.parse(json['visitDate']),
      serviceType: json['serviceType'],
      patientDiagnosis: json['patientDiagnosis'],
    );
  }
}

class SpecialistReviewStats {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution;
  final double averageProfessionalism;
  final double averagePunctuality;
  final double averageCommunication;
  final double averageHygiene;
  final int recommendCount;
  final int responseCount;

  SpecialistReviewStats({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
    required this.averageProfessionalism,
    required this.averagePunctuality,
    required this.averageCommunication,
    required this.averageHygiene,
    required this.recommendCount,
    required this.responseCount,
  });

  factory SpecialistReviewStats.fromJson(Map<String, dynamic> json) {
    return SpecialistReviewStats(
      averageRating: json['averageRating'].toDouble(),
      totalReviews: json['totalReviews'],
      ratingDistribution: Map<int, int>.from(json['ratingDistribution']),
      averageProfessionalism: json['averageProfessionalism'].toDouble(),
      averagePunctuality: json['averagePunctuality'].toDouble(),
      averageCommunication: json['averageCommunication'].toDouble(),
      averageHygiene: json['averageHygiene'].toDouble(),
      recommendCount: json['recommendCount'],
      responseCount: json['responseCount'],
    );
  }
}

class ReviewListResponse {
  final List<Review> reviews;
  final int totalCount;
  final int page;
  final int pageSize;
  final SpecialistReviewStats? stats;

  ReviewListResponse({
    required this.reviews,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    this.stats,
  });

  factory ReviewListResponse.fromJson(Map<String, dynamic> json) {
    return ReviewListResponse(
      reviews: (json['reviews'] as List)
          .map((r) => Review.fromJson(r))
          .toList(),
      totalCount: json['totalCount'],
      page: json['page'],
      pageSize: json['pageSize'],
      stats: json['stats'] != null
          ? SpecialistReviewStats.fromJson(json['stats'])
          : null,
    );
  }
}

class CreateReviewRequest {
  final int rating;
  final int professionalismRating;
  final int punctualityRating;
  final int communicationRating;
  final int hygieneRating;
  final String? comment;
  final bool recommend;

  CreateReviewRequest({
    required this.rating,
    required this.professionalismRating,
    required this.punctualityRating,
    required this.communicationRating,
    required this.hygieneRating,
    this.comment,
    required this.recommend,
  });

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'professionalismRating': professionalismRating,
      'punctualityRating': punctualityRating,
      'communicationRating': communicationRating,
      'hygieneRating': hygieneRating,
      'comment': comment,
      'recommend': recommend,
    };
  }
}

class SpecialistResponseRequest {
  final String response;

  SpecialistResponseRequest({required this.response});

  Map<String, dynamic> toJson() {
    return {
      'response': response,
    };
  }
}