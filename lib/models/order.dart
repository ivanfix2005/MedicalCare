import 'package:flutter/material.dart';
import 'package:medical_care_app/models/specialist.dart';

enum OrderStatus {
  pending,      // Ожидает подтверждения
  confirmed,    // Подтвержден специалистом
  inProgress,   // В процессе выполнения
  completed,    // Завершен
  cancelled,    // Отменен пользователем
  rejected,     // Отклонен специалистом
}

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Ожидает подтверждения';
      case OrderStatus.confirmed:
        return 'Подтвержден';
      case OrderStatus.inProgress:
        return 'В процессе';
      case OrderStatus.completed:
        return 'Завершен';
      case OrderStatus.cancelled:
        return 'Отменен';
      case OrderStatus.rejected:
        return 'Отклонен';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.green;
      case OrderStatus.inProgress:
        return Colors.blue;
      case OrderStatus.completed:
        return Colors.grey;
      case OrderStatus.cancelled:
        return Colors.red;
      case OrderStatus.rejected:
        return Colors.red;
    }
  }
}

class Order {
  final String id;
  final String orderNumber;
  final DateTime visitDate;
  final TimeOfDay visitTime; // Изменено с visitStartTime/visitEndTime
  final int durationHours;   // Добавлено
  final OrderStatus status;
  final double totalPrice;

  // Информация о специалисте
  final String specialistId;
  final String specialistName;
  final String? specialistPhoto;

  // Информация о пациенте
  final String patientId;
  final String patientName;

  final DateTime createdAt;
  final bool hasReview;

  Order({
    required this.id,
    required this.orderNumber,
    required this.visitDate,
    required this.visitTime,
    required this.durationHours,
    required this.status,
    required this.totalPrice,
    required this.specialistId,
    required this.specialistName,
    this.specialistPhoto,
    required this.patientId,
    required this.patientName,
    required this.createdAt,
    required this.hasReview,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderNumber: json['orderNumber'],
      visitDate: DateTime.parse(json['visitDate']),
      visitTime: TimeOfDay(
        hour: int.parse(json['visitStartTime'].split(':')[0]),
        minute: int.parse(json['visitStartTime'].split(':')[1]),
      ),
      durationHours: json['durationHours'] ?? 4,
      status: _parseStatus(json['status']),
      totalPrice: json['totalPrice'].toDouble(),
      specialistId: json['specialistId'],
      specialistName: json['specialistName'],
      specialistPhoto: json['specialistPhoto'],
      patientId: json['patientId'],
      patientName: json['patientName'],
      createdAt: DateTime.parse(json['createdAt']),
      hasReview: json['hasReview'] ?? false,
    );
  }

  static OrderStatus _parseStatus(String status) {
    switch (status) {
      case 'Pending':
        return OrderStatus.pending;
      case 'Confirmed':
        return OrderStatus.confirmed;
      case 'InProgress':
        return OrderStatus.inProgress;
      case 'Completed':
        return OrderStatus.completed;
      case 'Cancelled':
        return OrderStatus.cancelled;
      case 'Rejected':
        return OrderStatus.rejected;
      default:
        return OrderStatus.pending;
    }
  }
}

class OrderDetails extends Order {
  final String address;
  final double? latitude;
  final double? longitude;
  final double basePrice;
  final double additionalServicesPrice;
  final List<String> additionalServices;
  final String? specialRequirements;
  final String? cancellationReason;
  final DateTime? confirmedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  OrderDetails({
    required super.id,
    required super.orderNumber,
    required super.visitDate,
    required super.visitTime,
    required super.durationHours,
    required super.status,
    required super.totalPrice,
    required super.specialistId,
    required super.specialistName,
    super.specialistPhoto,
    required super.patientId,
    required super.patientName,
    required super.createdAt,
    required super.hasReview,
    required this.address,
    this.latitude,
    this.longitude,
    required this.basePrice,
    required this.additionalServicesPrice,
    required this.additionalServices,
    this.specialRequirements,
    this.cancellationReason,
    this.confirmedAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
  });

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    return OrderDetails(
      id: json['id'],
      orderNumber: json['orderNumber'],
      visitDate: DateTime.parse(json['visitDate']),
      visitTime: TimeOfDay(
        hour: int.parse(json['visitStartTime'].split(':')[0]),
        minute: int.parse(json['visitStartTime'].split(':')[1]),
      ),
      durationHours: json['durationHours'] ?? 4,
      status: Order._parseStatus(json['status']),
      totalPrice: json['totalPrice'].toDouble(),
      specialistId: json['specialistId'],
      specialistName: json['specialistName'],
      specialistPhoto: json['specialistPhoto'],
      patientId: json['patientId'],
      patientName: json['patientName'],
      createdAt: DateTime.parse(json['createdAt']),
      hasReview: json['hasReview'] ?? false,
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      basePrice: json['basePrice'].toDouble(),
      additionalServicesPrice: json['additionalServicesPrice'].toDouble(),
      additionalServices: List<String>.from(json['additionalServices'] ?? []),
      specialRequirements: json['specialRequirements'],
      cancellationReason: json['cancellationReason'],
      confirmedAt: json['confirmedAt'] != null
          ? DateTime.parse(json['confirmedAt'])
          : null,
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'])
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      cancelledAt: json['cancelledAt'] != null
          ? DateTime.parse(json['cancelledAt'])
          : null,
    );
  }
}

class SpecialistListItem {
  final String id;
  final String fullName;
  final String? photoUrl;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final List<String> specializations;
  final double basePricePerHour;
  final double basePricePerDay;
  final bool isVerified;

  SpecialistListItem({
    required this.id,
    required this.fullName,
    this.photoUrl,
    required this.experienceYears,
    required this.rating,
    required this.reviewCount,
    required this.specializations,
    required this.basePricePerHour,
    required this.basePricePerDay,
    required this.isVerified,
  });

  factory SpecialistListItem.fromJson(Map<String, dynamic> json) {
    return SpecialistListItem(
      id: json['id'],
      fullName: json['fullName'],
      photoUrl: json['photoUrl'],
      experienceYears: json['experienceYears'],
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'],
      specializations: List<String>.from(json['specializations']),
      basePricePerHour: json['basePricePerHour'].toDouble(),
      basePricePerDay: json['basePricePerDay'].toDouble(),
      isVerified: json['isVerified'],
    );
  }
}

class OrderListResponse {
  final List<Order> orders;
  final int totalCount;
  final int page;
  final int pageSize;
  final Map<String, int> countByStatus;

  OrderListResponse({
    required this.orders,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.countByStatus,
  });

  factory OrderListResponse.fromJson(Map<String, dynamic> json) {
    return OrderListResponse(
      orders: (json['orders'] as List)
          .map((o) => Order.fromJson(o))
          .toList(),
      totalCount: json['totalCount'],
      page: json['page'],
      pageSize: json['pageSize'],
      countByStatus: Map<String, int>.from(json['countByStatus']),
    );
  }
}

class CreateOrderRequest {
  final String specialistId;
  final String patientId;
  final DateTime visitDate;
  final String visitStartTime;
  final int durationHours;
  final String address;
  final double? latitude;
  final double? longitude;
  final List<String>? additionalServices;
  final String? specialRequirements;

  CreateOrderRequest({
    required this.specialistId,
    required this.patientId,
    required this.visitDate,
    required this.visitStartTime,
    required this.durationHours,
    required this.address,
    this.latitude,
    this.longitude,
    this.additionalServices,
    this.specialRequirements,
  });

  Map<String, dynamic> toJson() {
    return {
      'specialistId': specialistId,
      'patientId': patientId,
      'visitDate': visitDate.toIso8601String(),
      'visitStartTime': visitStartTime.toString(),
      'durationHours': durationHours,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'additionalServices': additionalServices,
      'specialRequirements': specialRequirements,
    };
  }
}

class CancelOrderRequest {
  final String? cancellationReason;

  CancelOrderRequest({this.cancellationReason});

  Map<String, dynamic> toJson() {
    return {
      'cancellationReason': cancellationReason,
    };
  }
}

class OrderStatistics {
  final int totalOrders;
  final int activeOrders;
  final int completedOrders;
  final int cancelledOrders;
  final double totalSpent;
  final double averageOrderValue;
  final Map<String, int> ordersByMonth;
  final List<SpecialistStat> topSpecialists;

  OrderStatistics({
    required this.totalOrders,
    required this.activeOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.totalSpent,
    required this.averageOrderValue,
    required this.ordersByMonth,
    required this.topSpecialists,
  });

  factory OrderStatistics.fromJson(Map<String, dynamic> json) {
    return OrderStatistics(
      totalOrders: json['totalOrders'],
      activeOrders: json['activeOrders'],
      completedOrders: json['completedOrders'],
      cancelledOrders: json['cancelledOrders'],
      totalSpent: json['totalSpent'].toDouble(),
      averageOrderValue: json['averageOrderValue'].toDouble(),
      ordersByMonth: Map<String, int>.from(json['ordersByMonth']),
      topSpecialists: (json['topSpecialists'] as List)
          .map((s) => SpecialistStat.fromJson(s))
          .toList(),
    );
  }
}

class SpecialistStat {
  final String specialistId;
  final String specialistName;
  final int orderCount;
  final double totalSpent;

  SpecialistStat({
    required this.specialistId,
    required this.specialistName,
    required this.orderCount,
    required this.totalSpent,
  });

  factory SpecialistStat.fromJson(Map<String, dynamic> json) {
    return SpecialistStat(
      specialistId: json['specialistId'],
      specialistName: json['specialistName'],
      orderCount: json['orderCount'],
      totalSpent: json['totalSpent'].toDouble(),
    );
  }
}