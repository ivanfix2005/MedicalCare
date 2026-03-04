import 'package:medical_care_app/models/review.dart';
import 'package:medical_care_app/services/api_service.dart';

class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  final ApiService _apiService = ApiService();

  // Создание отзыва
  Future<Review> createReview(String orderId, CreateReviewRequest request) async {
    try {
      final response = await _apiService.post('/reviews/order/$orderId', data: request.toJson());
      return Review.fromJson(response.data);
    } catch (e) {
      print('Error creating review: $e');
      rethrow;
    }
  }

  // Получение отзыва по ID
  Future<Review> getReviewById(String id) async {
    try {
      final response = await _apiService.get('/reviews/$id');
      return Review.fromJson(response.data);
    } catch (e) {
      print('Error getting review: $e');
      rethrow;
    }
  }

  // Получение отзывов специалиста
  Future<ReviewListResponse> getSpecialistReviews({
    required String specialistId,
    int page = 1,
    int pageSize = 10,
    int? rating,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
      };
      if (rating != null) queryParams['rating'] = rating;

      final response = await _apiService.get(
        '/reviews/specialist/$specialistId',
        queryParams: queryParams,
      );
      return ReviewListResponse.fromJson(response.data);
    } catch (e) {
      print('Error getting specialist reviews: $e');
      rethrow;
    }
  }

  // Получение статистики специалиста
  Future<SpecialistReviewStats> getSpecialistStats(String specialistId) async {
    try {
      final response = await _apiService.get('/reviews/specialist/$specialistId/stats');
      return SpecialistReviewStats.fromJson(response.data);
    } catch (e) {
      print('Error getting specialist stats: $e');
      rethrow;
    }
  }

  // Получение отзывов текущего пользователя
  Future<List<Review>> getMyReviews() async {
    try {
      final response = await _apiService.get('/reviews/my-reviews');
      final List<dynamic> data = response.data;
      return data.map((json) => Review.fromJson(json)).toList();
    } catch (e) {
      print('Error getting my reviews: $e');
      rethrow;
    }
  }

  // Ответ специалиста на отзыв
  Future<Review> respondToReview(String reviewId, String response) async {
    try {
      final request = SpecialistResponseRequest(response: response);
      final apiResponse = await _apiService.post('/reviews/$reviewId/respond', data: request.toJson());
      return Review.fromJson(apiResponse.data);
    } catch (e) {
      print('Error responding to review: $e');
      rethrow;
    }
  }

  // Проверка, оставлял ли пользователь отзыв
  Future<bool> hasUserReviewed(String orderId) async {
    try {
      final response = await _apiService.get('/reviews/check/$orderId');
      return response.data['hasReviewed'] ?? false;
    } catch (e) {
      print('Error checking review: $e');
      rethrow;
    }
  }
}