import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_care_app/models/notification.dart';
import 'package:medical_care_app/screens/orders/order_detail_screen.dart';
import 'package:medical_care_app/screens/specialists/specialist_detail_screen.dart';
import 'package:medical_care_app/services/notification_service.dart';
import 'package:medical_care_app/utils/constants.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  List<AppNotification> _notifications = [];
  bool _isLoading = true;
  String _selectedFilter = 'Все';
  int _unreadCount = 0;

  final List<String> _filters = ['Все', 'Непрочитанные', 'Заказы', 'Сообщения'];

  List<AppNotification> get _filteredNotifications {
    switch (_selectedFilter) {
      case 'Непрочитанные':
        return _notifications.where((n) => !n.isRead).toList();
      case 'Заказы':
        return _notifications.where((n) =>
        n.type == NotificationType.orderCreated ||
            n.type == NotificationType.orderConfirmed ||
            n.type == NotificationType.orderRejected ||
            n.type == NotificationType.orderInProgress ||
            n.type == NotificationType.orderCompleted ||
            n.type == NotificationType.orderCancelled ||
            n.type == NotificationType.reminder
        ).toList();
      case 'Сообщения':
        return _notifications.where((n) =>
        n.type == NotificationType.chatMessage ||
            n.type == NotificationType.reviewResponse
        ).toList();
      default:
        return _notifications;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final response = await _notificationService.getNotifications();
      setState(() {
        _notifications = response.notifications;
        _unreadCount = response.unreadCount;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading notifications: $e');
      setState(() => _isLoading = false);
      _loadMockData();
    }
  }

  void _loadMockData() {
    setState(() {
      _notifications = [
        AppNotification.mockOrderCreated(),
        AppNotification.mockOrderConfirmed(),
        AppNotification.mockReminder(),
        AppNotification.mockChatMessage(),
        AppNotification.mockReviewResponse(),
        AppNotification.mockPromo(),
      ];
      _unreadCount = _notifications.where((n) => !n.isRead).length;
    });
  }

  void _markAllAsRead() async {
    try {
      await _notificationService.markAllAsRead();
      setState(() {
        for (var notification in _notifications) {
          // В реальном приложении здесь нужно обновить статус
        }
        _unreadCount = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Все уведомления отмечены как прочитанные'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('Error marking all as read: $e');
    }
  }

  void _handleNotificationTap(AppNotification notification) {
    // Отмечаем как прочитанное
    if (!notification.isRead) {
      _notificationService.markAsRead(notification.id);
      setState(() {
        _unreadCount--;
      });
    }

    // Переход по типу уведомления
    if (notification.orderId != null) {
      // Для тестовых данных показываем уведомление вместо перехода
      if (notification.orderId == 'order-1' || notification.orderId == 'test-order-123') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Тестовое уведомление: ${notification.title}'),
            duration: const Duration(seconds: 1),
          ),
        );
        return;
      }

      // Переход к заказу с реальным UUID
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderDetailScreen(
            orderId: notification.orderId!,
          ),
        ),
      );
    } else if (notification.specialistId != null) {
      if (notification.specialistId == 'spec-1') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Тестовое уведомление: ${notification.title}'),
            duration: const Duration(seconds: 1),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SpecialistDetailScreen(
            specialistId: notification.specialistId!,
          ),
        ),
      );
    } else {
      // Для других типов уведомлений
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Уведомление: ${notification.title}'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Только что';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} мин назад';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ч назад';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} дн назад';
    } else {
      return DateFormat('dd.MM.yyyy').format(timestamp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Уведомления'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: _markAllAsRead,
            tooltip: 'Отметить все как прочитанные',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[50],
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (selected) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                      backgroundColor: Colors.grey[200],
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredNotifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredNotifications.length,
        itemBuilder: (context, index) {
          final notification = _filteredNotifications[index];
          return _buildNotificationCard(notification);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Нет уведомлений',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Text(
            'Здесь будут появляться уведомления\nо заказах и сообщениях',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(AppNotification notification) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: notification.isRead ? null : AppColors.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: !notification.isRead
            ? BorderSide(color: AppColors.primary.withValues(alpha: 0.3))
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _handleNotificationTap(notification),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Иконка
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: notification.type.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  notification.type.icon,
                  color: notification.type.color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),

              // Контент
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTimestamp(notification.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: notification.isRead ? Colors.grey : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              // Индикатор непрочитанного
              if (!notification.isRead)
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}