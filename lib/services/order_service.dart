import 'package:medical_care_app/models/order.dart';
import 'package:medical_care_app/services/api_service.dart';
import 'package:flutter/material.dart';

class OrderService {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  final ApiService _apiService = ApiService();

  // Создание заказа
  Future<OrderDetails> createOrder(CreateOrderRequest request) async {
    try {
      final response = await _apiService.post('/orders', data: request.toJson());
      return OrderDetails.fromJson(response.data);
    } catch (e) {
      print('Error creating order: $e');
      rethrow;
    }
  }

  // Получение списка заказов пользователя
  Future<OrderListResponse> getUserOrders({
    String? status,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      String url = '/orders';
      final queryParams = <String, dynamic>{};

      if (status != null) queryParams['status'] = status;
      queryParams['page'] = page;
      queryParams['pageSize'] = pageSize;

      final response = await _apiService.get(url, queryParams: queryParams);
      return OrderListResponse.fromJson(response.data);
    } catch (e) {
      print('Error getting user orders: $e');
      rethrow;
    }
  }

  // Получение детальной информации о заказе
  Future<OrderDetails> getOrderById(String id) async {
    try {
      final response = await _apiService.get('/orders/$id');
      return OrderDetails.fromJson(response.data);
    } catch (e) {
      print('Error getting order details: $e');
      rethrow;
    }
  }

  // Отмена заказа
  Future<OrderDetails> cancelOrder(String id, {String? reason}) async {
    try {
      final request = CancelOrderRequest(cancellationReason: reason);
      final response = await _apiService.post('/orders/$id/cancel', data: request.toJson());
      return OrderDetails.fromJson(response.data);
    } catch (e) {
      print('Error cancelling order: $e');
      rethrow;
    }
  }

  // Получение статистики пользователя
  Future<OrderStatistics> getUserStatistics() async {
    try {
      final response = await _apiService.get('/orders/statistics');
      return OrderStatistics.fromJson(response.data);
    } catch (e) {
      print('Error getting user statistics: $e');
      rethrow;
    }
  }

  // Проверка доступности специалиста
  Future<bool> checkAvailability({
    required String specialistId,
    required DateTime date,
    required TimeOfDay startTime,
    required int durationHours,
  }) async {
    try {
      // Конвертируем TimeOfDay в 24-часовой формат строки
      final hour = startTime.hour; // TimeOfDay уже в 24-часовом формате!
      final minute = startTime.minute;

      final timeString = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:00';

      print('🔍 Проверка доступности:');
      print('   - specialistId: $specialistId');
      print('   - date: ${date.toIso8601String()} (${_getDayOfWeek(date)})');
      print('   - startTime (24h): $timeString');
      print('   - durationHours: $durationHours');

      final response = await _apiService.get(
        '/orders/check-availability',
        queryParams: {
          'specialistId': specialistId,
          'date': date.toIso8601String(),
          'startTime': timeString,
          'durationHours': durationHours,
        },
      );

      print('📥 Ответ: ${response.data}');

      if (response.data is Map && response.data.containsKey('available')) {
        return response.data['available'] ?? false;
      }
      return false;
    } catch (e) {
      print('❌ Ошибка проверки доступности: $e');
      return false;
    }
  }

  String _getDayOfWeek(DateTime date) {
    const days = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return days[date.weekday - 1];
  }
}