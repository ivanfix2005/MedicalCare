import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_care_app/models/order.dart';
import 'package:medical_care_app/screens/chat/chat_screen.dart';
import 'package:medical_care_app/screens/reviews/review_form_screen.dart';
import 'package:medical_care_app/screens/specialists/specialist_detail_screen.dart';
import 'package:medical_care_app/services/order_service.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderService _orderService = OrderService();

  OrderDetails? _order;
  bool _isLoading = true;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);
    try {
      final order = await _orderService.getOrderById(widget.orderId);
      setState(() {
        _order = order;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка загрузки: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleCancelOrder() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Отмена заказа'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Вы уверены, что хотите отменить заказ?'),
            const SizedBox(height: 16),
            TextField(
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Причина отмены (необязательно)',
                hintText: 'Опишите причину отмены',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                // Сохраняем причину
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Нет, оставить'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isCancelling = true);

              try {
                await _orderService.cancelOrder(widget.orderId);
                await _loadOrder();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Заказ отменен'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Ошибка: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() => _isCancelling = false);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Да, отменить'),
          ),
        ],
      ),
    );
  }

  void _handleEmergencyCall() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Экстренная связь'),
        content: const Text('Выберите способ связи'),
        actions: [
          ListTile(
            leading: const Icon(Icons.phone, color: Colors.green),
            title: const Text('Позвонить специалисту'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Звонок специалисту...'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.support_agent, color: AppColors.primary),
            title: const Text('Служба поддержки'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Связь с поддержкой...'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.hourglass_empty;
      case OrderStatus.confirmed:
        return Icons.check_circle;
      case OrderStatus.inProgress:
        return Icons.access_time;
      case OrderStatus.completed:
        return Icons.done_all;
      case OrderStatus.cancelled:
      case OrderStatus.rejected:
        return Icons.cancel;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ошибка'),
        ),
        body: const Center(
          child: Text('Заказ не найден'),
        ),
      );
    }

    final order = _order!; // Это OrderDetails
    final status = order.status;
    final isActive = status == OrderStatus.pending ||
        status == OrderStatus.confirmed ||
        status == OrderStatus.inProgress;

    return Scaffold(
      appBar: AppBar(
        title: Text('Заказ #${order.orderNumber}'),
      ),
      body: _isCancelling
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Статус
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: status.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: status.color.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    _getStatusIcon(status),
                    color: status.color,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.displayName,
                          style: TextStyle(
                            color: status.color,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (status == OrderStatus.pending)
                           Text(
                            'Ожидайте подтверждения специалиста',
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Информация о специалисте
            Text(
              'Специалист',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Card(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SpecialistDetailScreen(
                        specialistId: order.specialistId,
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: order.specialistPhoto != null
                            ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            order.specialistPhoto!,
                            fit: BoxFit.cover,
                          ),
                        )
                            : const Icon(
                          Icons.person,
                          size: 30,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.specialistName,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                const SizedBox(width: 2),
                                const Text('4.9', style: TextStyle(fontSize: 12)),
                                const SizedBox(width: 8),
                                const Icon(Icons.chat, size: 14, color: Colors.grey),
                                const SizedBox(width: 2),
                                const Text('128 отзывов', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Информация о пациенте
            Text(
              'Пациент',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.patientName,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                     Text(
                      'Возраст: 75 лет',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 4),
                     Text(
                      'Диагноз: Постинсультное состояние',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Детали заказа
            Text(
              'Детали заказа',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'Дата и время',
                      '${DateFormat('dd.MM.yyyy').format(order.visitDate)} в ${order.visitTime.hour.toString().padLeft(2, '0')}:${order.visitTime.minute.toString().padLeft(2, '0')}',
                    ),
                    const Divider(height: 16),
                    _buildDetailRow(
                      'Продолжительность',
                      '${order.durationHours} часов',
                    ),
                    const Divider(height: 16),
                    _buildDetailRow(
                      'Адрес',
                      order.address, // order уже OrderDetails, у него есть address
                    ),
                    const Divider(height: 16),
                    _buildDetailRow(
                      'Способ оплаты',
                      'Карта *1234',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Стоимость
            Text(
              'Стоимость',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildPriceRow(
                      'Базовая стоимость',
                      '${order.basePrice.toInt()} ₽', // order уже OrderDetails
                    ),
                    if (order.additionalServices.isNotEmpty) ...[
                      const Divider(height: 16),
                      _buildPriceRow(
                        'Дополнительные услуги',
                        '+${order.additionalServicesPrice.toInt()} ₽', // order уже OrderDetails
                      ),
                      const SizedBox(height: 8),
                      ...order.additionalServices.map((service) => Padding(
                        padding: const EdgeInsets.only(left: 16, top: 4),
                        child: Text(
                          '• $service',
                          style: AppTextStyles.caption,
                        ),
                      )),
                    ],
                    const Divider(height: 20),
                    _buildPriceRow(
                      'Итого',
                      '${order.totalPrice.toInt()} ₽',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Кнопки действий для активных заказов
            if (isActive) ...[
              if (status == OrderStatus.inProgress)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CustomButton(
                    text: 'Экстренная связь',
                    onPressed: _handleEmergencyCall,
                    color: Colors.red,
                  ),
                ),

              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Чат со специалистом',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              orderId: order.id,
                              specialistName: order.specialistName,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (status != OrderStatus.inProgress)
                CustomButton(
                  text: 'Отменить заказ',
                  onPressed: _handleCancelOrder,
                  color: Colors.red,
                ),

              const SizedBox(height: 12),
            ],

            // Кнопка "Оставить отзыв" для завершенных
            if (status == OrderStatus.completed && !order.hasReview)
              CustomButton(
                text: 'Оставить отзыв',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReviewFormScreen(
                        orderId: order.id,
                        specialistId: order.specialistId,
                        specialistName: order.specialistName,
                      ),
                    ),
                  ).then((_) => _loadOrder());
                },
              ),

            // Кнопка "Скачать чек" для всех
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: Скачать чек
              },
              icon: const Icon(Icons.receipt),
              label: const Text('Скачать чек'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(value, style: AppTextStyles.body),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTextStyles.body.copyWith(fontWeight: FontWeight.bold)
              : AppTextStyles.caption,
        ),
        Text(
          value,
          style: isTotal
              ? const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          )
              : AppTextStyles.body,
        ),
      ],
    );
  }
}