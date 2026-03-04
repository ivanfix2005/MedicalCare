import 'package:medical_care_app/models/notification.dart';
import 'package:medical_care_app/services/api_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final ApiService _apiService = ApiService();

  Future<NotificationListResponse> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool? unreadOnly,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
      };
      if (unreadOnly != null) {
        queryParams['unreadOnly'] = unreadOnly;
      }

      final response = await _apiService.get('/notifications', queryParams: queryParams);
      return NotificationListResponse.fromJson(response.data);
    } catch (e) {
      print('Error getting notifications: $e');
      rethrow;
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _apiService.get('/notifications/unread-count');
      return response.data['count'];
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _apiService.post('/notifications/$id/read');
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiService.post('/notifications/read-all');
    } catch (e) {
      print('Error marking all as read: $e');
      rethrow;
    }
  }

  Future<void> markMultipleAsRead(List<String> ids) async {
    try {
      await _apiService.post('/notifications/mark-read', data: {
        'notificationIds': ids,
        'markAll': false,
      });
    } catch (e) {
      print('Error marking multiple as read: $e');
      rethrow;
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _apiService.delete('/notifications/$id');
    } catch (e) {
      print('Error deleting notification: $e');
      rethrow;
    }
  }

  Future<void> deleteAllNotifications() async {
    try {
      await _apiService.delete('/notifications/all');
    } catch (e) {
      print('Error deleting all notifications: $e');
      rethrow;
    }
  }
}