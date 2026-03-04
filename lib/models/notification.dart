import 'package:flutter/material.dart';

enum NotificationType {
  orderCreated,
  orderConfirmed,
  orderRejected,
  orderInProgress,
  orderCompleted,
  orderCancelled,
  reminder,
  chatMessage,
  reviewResponse,
  promo,
}

extension NotificationTypeExtension on NotificationType {
  String get displayName {
    switch (this) {
      case NotificationType.orderCreated:
        return 'Заказ создан';
      case NotificationType.orderConfirmed:
        return 'Заказ подтвержден';
      case NotificationType.orderRejected:
        return 'Заказ отклонен';
      case NotificationType.orderInProgress:
        return 'Визит начался';
      case NotificationType.orderCompleted:
        return 'Заказ завершен';
      case NotificationType.orderCancelled:
        return 'Заказ отменен';
      case NotificationType.reminder:
        return 'Напоминание';
      case NotificationType.chatMessage:
        return 'Новое сообщение';
      case NotificationType.reviewResponse:
        return 'Ответ на отзыв';
      case NotificationType.promo:
        return 'Акция';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.orderCreated:
        return Icons.receipt;
      case NotificationType.orderConfirmed:
        return Icons.check_circle;
      case NotificationType.orderRejected:
        return Icons.cancel;
      case NotificationType.orderInProgress:
        return Icons.access_time;
      case NotificationType.orderCompleted:
        return Icons.done_all;
      case NotificationType.orderCancelled:
        return Icons.event_busy;
      case NotificationType.reminder:
        return Icons.alarm;
      case NotificationType.chatMessage:
        return Icons.chat;
      case NotificationType.reviewResponse:
        return Icons.rate_review;
      case NotificationType.promo:
        return Icons.local_offer;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.orderCreated:
        return Colors.blue;
      case NotificationType.orderConfirmed:
        return Colors.green;
      case NotificationType.orderRejected:
        return Colors.red;
      case NotificationType.orderInProgress:
        return Colors.orange;
      case NotificationType.orderCompleted:
        return Colors.green;
      case NotificationType.orderCancelled:
        return Colors.grey;
      case NotificationType.reminder:
        return Colors.purple;
      case NotificationType.chatMessage:
        return Colors.teal;
      case NotificationType.reviewResponse:
        return Colors.indigo;
      case NotificationType.promo:
        return Colors.amber;
    }
  }
}

class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  final String? relativeTime;

  // Добавляем вычисляемые поля для удобства
  String? get orderId => data?['orderId'] as String?;
  String? get specialistId => data?['specialistId'] as String?;
  String? get chatId => data?['chatId'] as String?;
  String? get reviewId => data?['reviewId'] as String?;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    required this.isRead,
    required this.createdAt,
    this.relativeTime,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      type: _parseNotificationType(json['type']),
      title: json['title'],
      body: json['body'],
      data: json['data'] != null ? Map<String, dynamic>.from(json['data']) : null,
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      relativeTime: json['relativeTime'],
    );
  }

  static NotificationType _parseNotificationType(String type) {
    switch (type) {
      case 'OrderCreated':
        return NotificationType.orderCreated;
      case 'OrderConfirmed':
        return NotificationType.orderConfirmed;
      case 'OrderRejected':
        return NotificationType.orderRejected;
      case 'OrderInProgress':
        return NotificationType.orderInProgress;
      case 'OrderCompleted':
        return NotificationType.orderCompleted;
      case 'OrderCancelled':
        return NotificationType.orderCancelled;
      case 'Reminder':
        return NotificationType.reminder;
      case 'ChatMessage':
        return NotificationType.chatMessage;
      case 'ReviewResponse':
        return NotificationType.reviewResponse;
      case 'Promo':
        return NotificationType.promo;
      default:
        return NotificationType.promo;
    }
  }

  // Фабричные методы для тестовых данных
  factory AppNotification.mockOrderCreated() {
    return AppNotification(
      id: '1',
      type: NotificationType.orderCreated,
      title: 'Заказ создан',
      body: 'Ваш заказ #ORD-12345 успешно создан и ожидает подтверждения',
      data: {'orderId': 'order-1', 'orderNumber': 'ORD-12345'},
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      relativeTime: '5 мин назад',
    );
  }

  factory AppNotification.mockOrderConfirmed() {
    return AppNotification(
      id: '2',
      type: NotificationType.orderConfirmed,
      title: 'Заказ подтвержден',
      body: 'Елена Петрова подтвердила ваш заказ на завтра в 10:00',
      data: {'orderId': 'order-1', 'specialistId': 'spec-1'},
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      relativeTime: '2 ч назад',
    );
  }

  factory AppNotification.mockReminder() {
    return AppNotification(
      id: '3',
      type: NotificationType.reminder,
      title: 'Напоминание о визите',
      body: 'Завтра в 10:00 состоится визит специалиста Елены Петровой',
      data: {'orderId': 'order-1'},
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 20)),
      relativeTime: '20 ч назад',
    );
  }

  factory AppNotification.mockChatMessage() {
    return AppNotification(
      id: '4',
      type: NotificationType.chatMessage,
      title: 'Новое сообщение',
      body: 'Елена Петрова: Добрый день! Буду у вас через 15 минут',
      data: {'chatId': 'chat-1', 'specialistId': 'spec-1'},
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      relativeTime: '30 мин назад',
    );
  }

  factory AppNotification.mockReviewResponse() {
    return AppNotification(
      id: '5',
      type: NotificationType.reviewResponse,
      title: 'Ответ на отзыв',
      body: 'Елена Петрова ответила на ваш отзыв',
      data: {'reviewId': 'review-1', 'specialistId': 'spec-1'},
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      relativeTime: '1 дн назад',
    );
  }

  factory AppNotification.mockPromo() {
    return AppNotification(
      id: '6',
      type: NotificationType.promo,
      title: 'Специальное предложение',
      body: 'Скидка 20% на первый заказ!',
      data: null,
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      relativeTime: '2 дн назад',
    );
  }
}

class NotificationListResponse {
  final List<AppNotification> notifications;
  final int totalCount;
  final int unreadCount;
  final int page;
  final int pageSize;
  final bool hasMore;

  NotificationListResponse({
    required this.notifications,
    required this.totalCount,
    required this.unreadCount,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  factory NotificationListResponse.fromJson(Map<String, dynamic> json) {
    return NotificationListResponse(
      notifications: (json['notifications'] as List)
          .map((n) => AppNotification.fromJson(n))
          .toList(),
      totalCount: json['totalCount'],
      unreadCount: json['unreadCount'],
      page: json['page'],
      pageSize: json['pageSize'],
      hasMore: json['hasMore'] ?? false,
    );
  }
}