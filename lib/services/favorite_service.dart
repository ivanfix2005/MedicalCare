import 'package:medical_care_app/models/favorite.dart';
import 'package:medical_care_app/services/api_service.dart';

class FavoriteService {
  static final FavoriteService _instance = FavoriteService._internal();
  factory FavoriteService() => _instance;
  FavoriteService._internal();

  final ApiService _apiService = ApiService();

  // Получение списка избранного
  Future<FavoriteListResponse> getFavorites({int page = 1, int pageSize = 20}) async {
    try {
      final response = await _apiService.get('/favorites', queryParams: {
        'page': page,
        'pageSize': pageSize,
      });
      return FavoriteListResponse.fromJson(response.data);
    } catch (e) {
      print('Error getting favorites: $e');
      rethrow;
    }
  }

  // Проверка, находится ли специалист в избранном
  Future<bool> isFavorite(String specialistId) async {
    try {
      final response = await _apiService.get('/favorites/check/$specialistId');
      return response.data['isFavorite'] ?? false;
    } catch (e) {
      print('Error checking favorite: $e');
      return false;
    }
  }

  // Получение количества избранных
  Future<int> getFavoritesCount() async {
    try {
      final response = await _apiService.get('/favorites/count');
      return response.data['count'];
    } catch (e) {
      print('Error getting favorites count: $e');
      return 0;
    }
  }

  // Добавление в избранное
  Future<Favorite> addFavorite(String specialistId) async {
    try {
      final response = await _apiService.post('/favorites', data: {
        'specialistId': specialistId,
      });
      return Favorite.fromJson(response.data);
    } catch (e) {
      print('Error adding favorite: $e');
      rethrow;
    }
  }

  // Удаление из избранного по ID специалиста
  Future<void> removeFavorite(String specialistId) async {
    try {
      await _apiService.delete('/favorites/specialist/$specialistId');
    } catch (e) {
      print('Error removing favorite: $e');
      rethrow;
    }
  }

  // Удаление из избранного по ID записи
  Future<void> removeFavoriteById(String favoriteId) async {
    try {
      await _apiService.delete('/favorites/$favoriteId');
    } catch (e) {
      print('Error removing favorite: $e');
      rethrow;
    }
  }

  // Очистка всего избранного
  Future<void> clearAllFavorites() async {
    try {
      await _apiService.delete('/favorites/clear-all');
    } catch (e) {
      print('Error clearing favorites: $e');
      rethrow;
    }
  }
}