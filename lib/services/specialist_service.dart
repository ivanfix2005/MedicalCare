import 'package:medical_care_app/models/specialist.dart';
import 'package:medical_care_app/services/api_service.dart';

class SpecialistService {
  static final SpecialistService _instance = SpecialistService._internal();
  factory SpecialistService() => _instance;
  SpecialistService._internal();

  final ApiService _apiService = ApiService();

  // Поиск специалистов с фильтрами
  Future<SearchSpecialistsResponse> searchSpecialists(SearchSpecialistsRequest request) async {
    try {
      final response = await _apiService.post('/specialists/search', data: request.toJson());
      return SearchSpecialistsResponse.fromJson(response.data);
    } catch (e) {
      print('Error searching specialists: $e');
      rethrow;
    }
  }

  // Получить рекомендованных специалистов
  Future<List<Specialist>> getRecommendedSpecialists({int count = 10}) async {
    try {
      final response = await _apiService.get('/specialists/recommended?count=$count');
      final List<dynamic> data = response.data;
      return data.map((json) => Specialist.fromJson(json)).toList();
    } catch (e) {
      print('Error getting recommended specialists: $e');
      rethrow;
    }
  }

  // Получить топ специалистов по рейтингу
  Future<List<Specialist>> getTopRatedSpecialists({int count = 10}) async {
    try {
      final response = await _apiService.get('/specialists/top-rated?count=$count');
      final List<dynamic> data = response.data;
      return data.map((json) => Specialist.fromJson(json)).toList();
    } catch (e) {
      print('Error getting top rated specialists: $e');
      rethrow;
    }
  }

  // Получить специалистов по специализации
  Future<List<Specialist>> getSpecialistsBySpecialization(String specialization, {int count = 20}) async {
    try {
      final response = await _apiService.get('/specialists/by-specialization/$specialization?count=$count');
      final List<dynamic> data = response.data;
      return data.map((json) => Specialist.fromJson(json)).toList();
    } catch (e) {
      print('Error getting specialists by specialization: $e');
      rethrow;
    }
  }

  // Получить детальную информацию о специалисте
  Future<SpecialistDetails> getSpecialistById(String id) async {
    try {
      final response = await _apiService.get('/specialists/$id');
      return SpecialistDetails.fromJson(response.data);
    } catch (e) {
      print('Error getting specialist details: $e');
      rethrow;
    }
  }


}