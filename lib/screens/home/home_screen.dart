import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_care_app/screens/patients/patient_list_screen.dart';
import 'package:medical_care_app/screens/patients/create_patient_screen.dart';
import 'package:medical_care_app/screens/search/search_screen.dart';
import 'package:medical_care_app/screens/orders/order_list_screen.dart';
import 'package:medical_care_app/screens/notifications/notifications_screen.dart';
import 'package:medical_care_app/screens/settings/settings_screen.dart';
import 'package:medical_care_app/screens/chat/chat_list_screen.dart';
import 'package:medical_care_app/screens/specialists/specialist_detail_screen.dart';
import 'package:medical_care_app/services/auth_service.dart';
import 'package:medical_care_app/services/order_service.dart';
import 'package:medical_care_app/services/specialist_service.dart';
import 'package:medical_care_app/models/order.dart';
import 'package:medical_care_app/models/specialist.dart';
import 'package:medical_care_app/utils/constants.dart';
import '../favorites/favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const PatientListScreen(),
    const SearchScreen(),
    const ChatListScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Пациенты',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Поиск',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Чаты',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MedCare'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: Future.wait([
          AuthService().getCurrentUser(),
          OrderService().getUserOrders(status: 'Pending,Confirmed,InProgress', page: 1, pageSize: 5),
          SpecialistService().getRecommendedSpecialists(count: 5),
        ]),
        builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
          String userName = 'Иван';
          List<Order> activeOrders = [];
          List<Specialist> recommendedSpecialists = [];

          if (snapshot.hasData) {
            final userData = snapshot.data![0];
            final ordersResponse = snapshot.data![1] as OrderListResponse;

            if (userData['success'] == true) {
              userName = userData['data']['fullName']?.split(' ')[0] ?? 'Иван';
            } else if (AuthService().currentUser != null) {
              userName = AuthService().currentUser!.fullName.split(' ')[0];
            }

            activeOrders = ordersResponse.orders;

            if (snapshot.data!.length > 2) {
              recommendedSpecialists = snapshot.data![2] as List<Specialist>;
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Приветствие
                Text(
                  'Добрый день,',
                  style: AppTextStyles.caption,
                ),
                Text(
                  '$userName 👋',
                  style: AppTextStyles.heading2,
                ),

                const SizedBox(height: 24),

                // Блок активных заказов
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Активные заказы',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (activeOrders.isEmpty)
                        const Text(
                          'У вас нет активных заказов',
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        )
                      else
                        Column(
                          children: activeOrders.map((order) =>
                              _buildActiveOrderItem(context, order)
                          ).toList(),
                        ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final homeScreenState = context.findAncestorStateOfType<_HomeScreenState>();
                            homeScreenState?.setState(() {
                              homeScreenState._selectedIndex = 2;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                          child: const Text('Найти специалиста'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Быстрые действия
                Text(
                  'Быстрые действия',
                  style: AppTextStyles.heading2,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.person_add,
                        label: 'Добавить\nпациента',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CreatePatientScreen(),
                            ),
                          ).then((_) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Профиль пациента создан'),
                                backgroundColor: AppColors.success,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.search,
                        label: 'Поиск\nспециалиста',
                        onTap: () {
                          final homeScreenState = context.findAncestorStateOfType<_HomeScreenState>();
                          homeScreenState?.setState(() {
                            homeScreenState._selectedIndex = 2;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.favorite,
                        label: 'Избранные',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FavoritesScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.history,
                        label: 'История',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OrderListScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Рекомендуемые специалисты
                Text(
                  'Рекомендуемые специалисты',
                  style: AppTextStyles.heading2,
                ),
                const SizedBox(height: 16),

                SizedBox(
                  height: 200,
                  child: recommendedSpecialists.isEmpty
                      ? _buildMockRecommendedList(context)
                      : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: recommendedSpecialists.length,
                    itemBuilder: (context, index) {
                      final specialist = recommendedSpecialists[index];
                      return _buildRecommendedCard(
                        name: specialist.fullName,
                        specialization: specialist.specializations.isNotEmpty
                            ? specialist.specializations.first
                            : 'Специалист',
                        rating: specialist.rating,
                        price: specialist.basePricePerHour.toInt(),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SpecialistDetailScreen(
                                specialistId: specialist.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveOrderItem(BuildContext context, Order order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.person,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.specialistName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormat('dd.MM').format(order.visitDate)} в ${order.visitTime.hour.toString().padLeft(2, '0')}:${order.visitTime.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: order.status.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              order.status.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedCard({
    required String name,
    required String specialization,
    required double rating,
    required int price,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 30,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  specialization,
                  style: AppTextStyles.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      size: 14,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      rating.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 12),
                    ),
                    const Spacer(),
                    Text(
                      '$price ₽',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMockRecommendedList(BuildContext context) {
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        _buildRecommendedCard(
          name: 'Елена Петрова',
          specialization: 'Постинсультный уход',
          rating: 4.9,
          price: 1200,
          onTap: () {
            // Для тестовых данных используем заглушку
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Переход к профилю специалиста (тестовые данные)'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
        _buildRecommendedCard(
          name: 'Мария Иванова',
          specialization: 'Уход за деменцией',
          rating: 4.8,
          price: 1500,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Переход к профилю специалиста (тестовые данные)'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
        _buildRecommendedCard(
          name: 'Анна Сидорова',
          specialization: 'Общий уход',
          rating: 4.7,
          price: 1000,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Переход к профилю специалиста (тестовые данные)'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
      ],
    );
  }
}