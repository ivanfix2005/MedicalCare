import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_care_app/models/order.dart';
import 'package:medical_care_app/screens/orders/order_detail_screen.dart';
import 'package:medical_care_app/services/order_service.dart';
import 'package:medical_care_app/utils/constants.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final OrderService _orderService = OrderService();

  List<Order> _activeOrders = [];
  List<Order> _completedOrders = [];
  List<Order> _cancelledOrders = [];

  bool _isLoading = true;
  String? _errorMessage;

  // Для пагинации
  int _activePage = 1;
  int _completedPage = 1;
  int _cancelledPage = 1;
  bool _hasMoreActive = false;
  bool _hasMoreCompleted = false;
  bool _hasMoreCancelled = false;

  final ScrollController _activeScrollController = ScrollController();
  final ScrollController _completedScrollController = ScrollController();
  final ScrollController _cancelledScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadOrders();

    _activeScrollController.addListener(() => _onScroll('active'));
    _completedScrollController.addListener(() => _onScroll('completed'));
    _cancelledScrollController.addListener(() => _onScroll('cancelled'));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _activeScrollController.dispose();
    _completedScrollController.dispose();
    _cancelledScrollController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onScroll(String type) {
    ScrollController controller;
    bool hasMore;
    int page;
    Function loadMore;

    switch (type) {
      case 'active':
        controller = _activeScrollController;
        hasMore = _hasMoreActive;
        page = _activePage;
        loadMore = _loadMoreActive;
        break;
      case 'completed':
        controller = _completedScrollController;
        hasMore = _hasMoreCompleted;
        page = _completedPage;
        loadMore = _loadMoreCompleted;
        break;
      case 'cancelled':
        controller = _cancelledScrollController;
        hasMore = _hasMoreCancelled;
        page = _cancelledPage;
        loadMore = _loadMoreCancelled;
        break;
      default:
        return;
    }

    if (controller.position.pixels >=
        controller.position.maxScrollExtent - 200) {
      if (hasMore && !_isLoading) {
        loadMore();
      }
    }
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await Future.wait([
        _loadActiveOrders(reset: true),
        _loadCompletedOrders(reset: true),
        _loadCancelledOrders(reset: true),
      ]);
    } catch (e) {
      setState(() {
        _errorMessage = 'Ошибка загрузки заказов: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadActiveOrders({bool reset = false, int page = 1}) async {
    try {
      print('📦 Загрузка активных заказов, страница $page');

      final response = await _orderService.getUserOrders(
        status: 'Pending,Confirmed,InProgress',
        page: page,
        pageSize: 10,
      );

      print('✅ Загружено активных заказов: ${response.orders.length}');
      for (var order in response.orders) {
        print('   - ${order.orderNumber}: ${order.status}');
      }

      setState(() {
        if (reset || page == 1) {
          _activeOrders = response.orders;
        } else {
          _activeOrders.addAll(response.orders);
        }
        _hasMoreActive = response.page * response.pageSize < response.totalCount;
        _activePage = response.page;
      });
    } catch (e) {
      print('❌ Ошибка загрузки активных заказов: $e');
      rethrow;
    }
  }

  Future<void> _loadCompletedOrders({bool reset = false, int page = 1}) async {
    try {
      print('📦 Загрузка завершенных заказов, страница $page');

      final response = await _orderService.getUserOrders(
        status: 'Completed',
        page: page,
        pageSize: 10,
      );

      print('✅ Загружено завершенных заказов: ${response.orders.length}');

      setState(() {
        if (reset || page == 1) {
          _completedOrders = response.orders;
        } else {
          _completedOrders.addAll(response.orders);
        }
        _hasMoreCompleted = response.page * response.pageSize < response.totalCount;
        _completedPage = response.page;
      });
    } catch (e) {
      print('❌ Ошибка загрузки завершенных заказов: $e');
      rethrow;
    }
  }

  Future<void> _loadCancelledOrders({bool reset = false, int page = 1}) async {
    try {
      print('📦 Загрузка отмененных заказов, страница $page');

      final response = await _orderService.getUserOrders(
        status: 'Cancelled,Rejected',
        page: page,
        pageSize: 10,
      );

      print('✅ Загружено отмененных заказов: ${response.orders.length}');

      setState(() {
        if (reset || page == 1) {
          _cancelledOrders = response.orders;
        } else {
          _cancelledOrders.addAll(response.orders);
        }
        _hasMoreCancelled = response.page * response.pageSize < response.totalCount;
        _cancelledPage = response.page;
      });
    } catch (e) {
      print('❌ Ошибка загрузки отмененных заказов: $e');
      rethrow;
    }
  }

  Future<void> _loadMoreActive() async {
    await _loadActiveOrders(page: _activePage + 1);
  }

  Future<void> _loadMoreCompleted() async {
    await _loadCompletedOrders(page: _completedPage + 1);
  }

  Future<void> _loadMoreCancelled() async {
    await _loadCancelledOrders(page: _cancelledPage + 1);
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заказы'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Активные'),
            Tab(text: 'Завершенные'),
            Tab(text: 'Отмененные'),
          ],
        ),
      ),
      body: _errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Ошибка',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadOrders,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Повторить'),
            ),
          ],
        ),
      )
          : TabBarView(
        controller: _tabController,
        children: [
          _buildOrderList(_activeOrders, _activeScrollController, _hasMoreActive),
          _buildOrderList(_completedOrders, _completedScrollController, _hasMoreCompleted),
          _buildOrderList(_cancelledOrders, _cancelledScrollController, _hasMoreCancelled),
        ],
      ),
    );
  }

  Widget _buildOrderList(List<Order> orders, ScrollController controller, bool hasMore) {
    if (_isLoading && orders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Нет заказов',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Text(
              'Здесь будут отображаться ваши заказы',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.all(16),
      itemCount: orders.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == orders.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        final order = orders[index];
        return _buildOrderCard(order);
      },
    );
  }

  Widget _buildOrderCard(Order order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailScreen(
                orderId: order.id,
              ),
            ),
          ).then((_) => _loadOrders());
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Заказ #${order.orderNumber}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: order.status.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      order.status.displayName,
                      style: TextStyle(
                        color: order.status.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: order.specialistPhoto != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        order.specialistPhoto!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            size: 25,
                            color: AppColors.primary,
                          );
                        },
                      ),
                    )
                        : const Icon(
                      Icons.person,
                      size: 25,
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
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Пациент: ${order.patientName}',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${DateFormat('dd.MM.yyyy').format(order.visitDate)} в ${_formatTime(order.visitTime)}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${order.totalPrice.toInt()} ₽',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}