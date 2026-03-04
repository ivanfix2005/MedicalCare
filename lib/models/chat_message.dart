import 'package:flutter/material.dart';

enum MessageType {
  text,
  image,
  system,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  error,
}

extension MessageStatusExtension on MessageStatus {
  IconData get icon {
    switch (this) {
      case MessageStatus.sending:
        return Icons.access_time;
      case MessageStatus.sent:
        return Icons.done;
      case MessageStatus.delivered:
        return Icons.done_all;
      case MessageStatus.read:
        return Icons.done_all;
      case MessageStatus.error:
        return Icons.error;
    }
  }

  Color get color {
    switch (this) {
      case MessageStatus.sending:
        return Colors.grey;
      case MessageStatus.sent:
        return Colors.grey;
      case MessageStatus.delivered:
        return Colors.grey;
      case MessageStatus.read:
        return Colors.blue;
      case MessageStatus.error:
        return Colors.red;
    }
  }
}

class ChatMessage {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final bool isMe;
  final MessageType type;
  final String content;
  final String? imageUrl;
  final DateTime timestamp;
  final MessageStatus status;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.isMe,
    required this.type,
    required this.content,
    this.imageUrl,
    required this.timestamp,
    required this.status,
    required this.isRead,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      chatId: json['chatId'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      isMe: json['isMe'],
      type: MessageType.values.firstWhere(
            (e) => e.toString() == 'MessageType.${json['type']}',
        orElse: () => MessageType.text,
      ),
      content: json['content'],
      imageUrl: json['imageUrl'],
      timestamp: DateTime.parse(json['timestamp']),
      status: MessageStatus.values.firstWhere(
            (e) => e.toString() == 'MessageStatus.${json['status']}',
        orElse: () => MessageStatus.sent,
      ),
      isRead: json['isRead'],
    );
  }

  // Для тестовых данных
  factory ChatMessage.mockText({
    required String id,
    required String text,
    required bool isMe,
    required DateTime timestamp,
    MessageStatus status = MessageStatus.delivered,
  }) {
    return ChatMessage(
      id: id,
      chatId: 'chat-1',
      senderId: isMe ? 'user-1' : 'specialist-1',
      senderName: isMe ? 'Вы' : 'Елена Петрова',
      isMe: isMe,
      type: MessageType.text,
      content: text,
      timestamp: timestamp,
      status: status,
      isRead: status == MessageStatus.read,
    );
  }

  factory ChatMessage.mockImage({
    required String id,
    required String imageUrl,
    required bool isMe,
    required DateTime timestamp,
    MessageStatus status = MessageStatus.delivered,
  }) {
    return ChatMessage(
      id: id,
      chatId: 'chat-1',
      senderId: isMe ? 'user-1' : 'specialist-1',
      senderName: isMe ? 'Вы' : 'Елена Петрова',
      isMe: isMe,
      type: MessageType.image,
      content: '📷 Изображение',
      imageUrl: imageUrl,
      timestamp: timestamp,
      status: status,
      isRead: status == MessageStatus.read,
    );
  }

  factory ChatMessage.mockSystem(String text) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: 'chat-1',
      senderId: 'system',
      senderName: 'Система',
      isMe: false,
      type: MessageType.system,
      content: text,
      timestamp: DateTime.now(),
      status: MessageStatus.delivered,
      isRead: true,
    );
  }
}

class ChatListItem {
  final String id;
  final String specialistId;
  final String specialistName;
  final String? specialistPhoto;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final String orderId;
  final String orderNumber;

  ChatListItem({
    required this.id,
    required this.specialistId,
    required this.specialistName,
    this.specialistPhoto,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.orderId,
    required this.orderNumber,
  });

  factory ChatListItem.fromJson(Map<String, dynamic> json) {
    return ChatListItem(
      id: json['id'],
      specialistId: json['specialistId'],
      specialistName: json['specialistName'],
      specialistPhoto: json['specialistPhoto'],
      lastMessage: json['lastMessage'],
      lastMessageTime: DateTime.parse(json['lastMessageTime']),
      unreadCount: json['unreadCount'],
      orderId: json['orderId'],
      orderNumber: json['orderNumber'],
    );
  }
}