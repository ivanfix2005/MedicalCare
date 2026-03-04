import 'dart:convert';
import 'package:medical_care_app/models/chat_message.dart';
import 'package:medical_care_app/services/api_service.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:intl/intl.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  final ApiService _apiService = ApiService();
  WebSocketChannel? _channel;
  final Map<String, List<ChatMessage>> _messageCache = {};
  final Map<String, DateTime> _lastSyncTime = {};

  // Подключение к чату
  void connectToChat(String chatId, Function(ChatMessage) onMessageReceived) {
    try {
      // В реальном приложении здесь будет WebSocket подключение
      // Для разработки используем заглушку
      print('Connecting to chat: $chatId');

      // Имитация получения сообщений
      Future.delayed(const Duration(seconds: 2), () {
        final mockMessage = ChatMessage.mockText(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: 'Здравствуйте! Чем я могу вам помочь?',
          isMe: false,
          timestamp: DateTime.now(),
        );
        onMessageReceived(mockMessage);
      });
    } catch (e) {
      print('Error connecting to chat: $e');
    }
  }

  // Отключение от чата
  void disconnectFromChat(String chatId) {
    try {
      _channel?.sink.close();
      _channel = null;
      print('Disconnected from chat: $chatId');
    } catch (e) {
      print('Error disconnecting from chat: $e');
    }
  }

  // Отправка сообщения
  Future<ChatMessage> sendMessage({
    required String chatId,
    required String text,
  }) async {
    try {
      // В реальном приложении здесь будет отправка через WebSocket
      // Для разработки имитируем отправку

      final message = ChatMessage.mockText(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isMe: true,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
      );

      // Добавляем в кеш
      if (!_messageCache.containsKey(chatId)) {
        _messageCache[chatId] = [];
      }
      _messageCache[chatId]!.add(message);

      // Имитация доставки
      Future.delayed(const Duration(seconds: 1), () {
        final index = _messageCache[chatId]!.indexWhere((m) => m.id == message.id);
        if (index != -1) {
          _messageCache[chatId]![index] = ChatMessage.mockText(
            id: message.id,
            text: text,
            isMe: true,
            timestamp: message.timestamp,
            status: MessageStatus.delivered,
          );
        }
      });

      Future.delayed(const Duration(seconds: 2), () {
        final index = _messageCache[chatId]!.indexWhere((m) => m.id == message.id);
        if (index != -1) {
          _messageCache[chatId]![index] = ChatMessage.mockText(
            id: message.id,
            text: text,
            isMe: true,
            timestamp: message.timestamp,
            status: MessageStatus.read,
          );
        }
      });

      return message;
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }

  // Отправка изображения
  Future<ChatMessage> sendImage({
    required String chatId,
    required String imageUrl,
  }) async {
    try {
      final message = ChatMessage.mockImage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imageUrl: imageUrl,
        isMe: true,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
      );

      if (!_messageCache.containsKey(chatId)) {
        _messageCache[chatId] = [];
      }
      _messageCache[chatId]!.add(message);

      // Имитация доставки
      Future.delayed(const Duration(seconds: 2), () {
        final index = _messageCache[chatId]!.indexWhere((m) => m.id == message.id);
        if (index != -1) {
          _messageCache[chatId]![index] = ChatMessage.mockImage(
            id: message.id,
            imageUrl: imageUrl,
            isMe: true,
            timestamp: message.timestamp,
            status: MessageStatus.delivered,
          );
        }
      });

      return message;
    } catch (e) {
      print('Error sending image: $e');
      rethrow;
    }
  }

  // Получение истории сообщений
  Future<List<ChatMessage>> getChatHistory(String chatId, {int limit = 50}) async {
    try {
      // Проверяем кеш
      if (_messageCache.containsKey(chatId)) {
        final cachedMessages = _messageCache[chatId]!;

        // Проверяем, нужно ли обновить кеш
        final lastSync = _lastSyncTime[chatId];
        if (lastSync != null && DateTime.now().difference(lastSync).inMinutes < 5) {
          return cachedMessages;
        }
      }

      // В реальном приложении здесь будет запрос к API
      // Для разработки возвращаем тестовые данные

      await Future.delayed(const Duration(milliseconds: 500));

      final mockMessages = [
        ChatMessage.mockSystem('Чат создан ${DateFormat('dd.MM.yyyy').format(DateTime.now())}'),
        ChatMessage.mockText(
          id: '1',
          text: 'Здравствуйте! Подтверждаю визит на завтра',
          isMe: false,
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        ChatMessage.mockText(
          id: '2',
          text: 'Здравствуйте! Да, всё в силе',
          isMe: true,
          timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 50)),
          status: MessageStatus.read,
        ),
        ChatMessage.mockText(
          id: '3',
          text: 'Отлично! Буду у вас в 10:00',
          isMe: false,
          timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
        ),
        ChatMessage.mockImage(
          id: '4',
          imageUrl: 'https://via.placeholder.com/300',
          isMe: false,
          timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
      ];

      _messageCache[chatId] = mockMessages;
      _lastSyncTime[chatId] = DateTime.now();

      return mockMessages;
    } catch (e) {
      print('Error getting chat history: $e');
      rethrow;
    }
  }

  // Получение списка чатов пользователя
  Future<List<ChatListItem>> getUserChats() async {
    try {
      // В реальном приложении здесь будет запрос к API
      // Для разработки возвращаем тестовые данные

      await Future.delayed(const Duration(milliseconds: 500));

      return [
        ChatListItem(
          id: 'chat-1',
          specialistId: '1',
          specialistName: 'Елена Петрова',
          lastMessage: 'Буду у вас в 10:00',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
          unreadCount: 2,
          orderId: 'order-1',
          orderNumber: 'ORD-20250301-0001',
        ),
        ChatListItem(
          id: 'chat-2',
          specialistId: '2',
          specialistName: 'Мария Иванова',
          lastMessage: 'Спасибо за отзыв!',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
          unreadCount: 0,
          orderId: 'order-2',
          orderNumber: 'ORD-20250302-0002',
        ),
        ChatListItem(
          id: 'chat-3',
          specialistId: '3',
          specialistName: 'Анна Сидорова',
          lastMessage: 'Подтверждаю визит на завтра',
          lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
          unreadCount: 0,
          orderId: 'order-3',
          orderNumber: 'ORD-20250303-0003',
        ),
      ];
    } catch (e) {
      print('Error getting user chats: $e');
      rethrow;
    }
  }

  // Отметить сообщения как прочитанные
  Future<void> markMessagesAsRead(String chatId) async {
    try {
      if (_messageCache.containsKey(chatId)) {
        final updatedMessages = _messageCache[chatId]!.map((message) {
          if (!message.isMe && !message.isRead) {
            return ChatMessage(
              id: message.id,
              chatId: message.chatId,
              senderId: message.senderId,
              senderName: message.senderName,
              isMe: message.isMe,
              type: message.type,
              content: message.content,
              imageUrl: message.imageUrl,
              timestamp: message.timestamp,
              status: MessageStatus.read,
              isRead: true,
            );
          }
          return message;
        }).toList();

        _messageCache[chatId] = updatedMessages;
      }

      // В реальном приложении здесь будет запрос к API
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  // Очистка кеша
  void clearCache(String chatId) {
    _messageCache.remove(chatId);
    _lastSyncTime.remove(chatId);
  }
}