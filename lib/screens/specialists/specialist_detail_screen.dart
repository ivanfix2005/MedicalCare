import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_care_app/models/specialist.dart';
import 'package:medical_care_app/services/specialist_service.dart';
import 'package:medical_care_app/services/favorite_service.dart';
import 'package:medical_care_app/screens/reviews/reviews_list_screen.dart';
import 'package:medical_care_app/screens/booking/booking_screen.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';

class SpecialistDetailScreen extends StatefulWidget {
  final String specialistId;

  const SpecialistDetailScreen({
    super.key,
    required this.specialistId,
  });

  @override
  State<SpecialistDetailScreen> createState() => _SpecialistDetailScreenState();
}

class _SpecialistDetailScreenState extends State<SpecialistDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final SpecialistService _specialistService = SpecialistService();
  final FavoriteService _favoriteService = FavoriteService();

  SpecialistDetails? _specialist;
  bool _isLoading = true;
  bool _isFavorite = false;
  bool _isFavoriteLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadSpecialist();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSpecialist() async {
    setState(() => _isLoading = true);
    try {
      final specialist = await _specialistService.getSpecialistById(widget.specialistId);
      setState(() {
        _specialist = specialist;
        _isLoading = false;
      });
      _checkFavoriteStatus();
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

  Future<void> _checkFavoriteStatus() async {
    try {
      final isFav = await _favoriteService.isFavorite(widget.specialistId);
      if (mounted) {
        setState(() {
          _isFavorite = isFav;
        });
      }
    } catch (e) {
      print('Error checking favorite status: $e');
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isFavoriteLoading) return;

    setState(() => _isFavoriteLoading = true);

    try {
      if (_isFavorite) {
        await _favoriteService.removeFavorite(widget.specialistId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Удалено из избранного'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } else {
        await _favoriteService.addFavorite(widget.specialistId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Добавлено в избранное'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      }
      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
        });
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
        setState(() => _isFavoriteLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_specialist == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ошибка'),
        ),
        body: const Center(
          child: Text('Специалист не найден'),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            floating: false,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withValues(alpha: 0.7),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const SizedBox(height: kToolbarHeight + 20),
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: _specialist!.photoUrl != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Image.network(
                          _specialist!.photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              size: 60,
                              color: AppColors.primary,
                            );
                          },
                        ),
                      )
                          : const Icon(
                        Icons.person,
                        size: 60,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _specialist!.fullName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_specialist!.isVerified) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.verified,
                            color: Colors.white,
                            size: 24,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _specialist!.specializations.join(' • '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            actions: [
              // Кнопка избранного
              IconButton(
                icon: _isFavoriteLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.white,
                ),
                onPressed: _toggleFavorite,
              ),
              // Кнопка поделиться
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {
                  // TODO: Поделиться
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Функция поделиться скоро появится'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppColors.primary,
                tabs: const [
                  Tab(text: 'О себе'),
                  Tab(text: 'Квалификация'),
                  Tab(text: 'Отзывы'),
                  Tab(text: 'График'),
                ],
              ),
            ),
          ),
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAboutTab(),
                _buildQualificationsTab(),
                _buildReviewsTab(),
                _buildScheduleTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Цена за час',
                      style: AppTextStyles.caption,
                    ),
                    Text(
                      '${_specialist!.basePricePerHour.toInt()} ₽',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CustomButton(
                  text: 'Забронировать',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingScreen(
                          specialistId: _specialist!.id,
                          specialistName: _specialist!.fullName,
                          specialistPrice: _specialist!.basePricePerHour,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildRatingItem('Рейтинг', _specialist!.rating.toStringAsFixed(1), Icons.star, Colors.amber),
                  _buildRatingItem('Отзывы', _specialist!.reviewCount.toString(), Icons.chat, Colors.blue),
                  _buildRatingItem('Опыт', '${_specialist!.experienceYears} лет', Icons.work, Colors.green),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'О себе',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _specialist!.bio ?? 'Нет информации',
                style: AppTextStyles.body,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Специализация',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _specialist!.specializations.map((spec) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      spec,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          if (_specialist!.address != null) ...[
            const SizedBox(height: 16),

            Text(
              'Местоположение',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _specialist!.address!,
                        style: AppTextStyles.body,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Карта скоро появится'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: const Text('На карте'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildQualificationsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_specialist!.documents.isNotEmpty) ...[
          Text(
            'Документы',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          ..._specialist!.documents.map((doc) => Card(
            child: ListTile(
              leading: Icon(
                doc.documentType == 'diploma' ? Icons.school : Icons.assignment,
                color: AppColors.primary,
              ),
              title: Text(doc.title),
              subtitle: doc.issueDate != null
                  ? Text('Выдан: ${DateFormat('yyyy').format(doc.issueDate!)}')
                  : null,
              trailing: IconButton(
                icon: const Icon(Icons.visibility),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Просмотр документа'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
          )).toList(),
          const SizedBox(height: 16),
        ],

        Card(
          color: _specialist!.isVerified
              ? AppColors.success.withValues(alpha: 0.1)
              : Colors.grey[100],
          child: ListTile(
            leading: Icon(
              _specialist!.isVerified ? Icons.verified : Icons.pending,
              color: _specialist!.isVerified ? AppColors.success : Colors.grey,
            ),
            title: Text(
              _specialist!.isVerified
                  ? 'Верифицированный специалист'
                  : 'Ожидает верификации',
            ),
            subtitle: _specialist!.isVerified
                ? const Text('Документы проверены')
                : const Text('Документы на проверке'),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _specialist!.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Общий рейтинг',
                      style: AppTextStyles.caption,
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < _specialist!.rating.floor()
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_specialist!.reviewCount} отзывов',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReviewsListScreen(
                        specialistId: _specialist!.id,
                        specialistName: _specialist!.fullName,
                        rating: _specialist!.rating,
                        reviewCount: _specialist!.reviewCount,
                      ),
                    ),
                  );
                },
                child: const Text('Все отзывы'),
              ),
            ],
          ),
        ),

        Expanded(
          child: Center(
            child: Text(
              'Нажмите "Все отзывы" для просмотра',
              style: AppTextStyles.caption,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Доступность на ближайшие дни',
          style: AppTextStyles.heading2,
        ),
        const SizedBox(height: 16),

        ...List.generate(7, (index) {
          final date = DateTime.now().add(Duration(days: index));
          final dayOfWeek = date.weekday - 1;

          SpecialistSchedule schedule;
          try {
            schedule = _specialist!.schedule.firstWhere(
                  (s) => s.dayOfWeek == dayOfWeek && s.isAvailable,
            );
          } catch (e) {
            schedule = SpecialistSchedule(
              id: '',
              dayOfWeek: dayOfWeek,
              startTime:  TimeSpan(hours: 0, minutes: 0),
              endTime:  TimeSpan(hours: 0, minutes: 0),
              isAvailable: false,
            );
          }

          final isAvailable = schedule.isAvailable;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                _formatDayOfWeek(date),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${date.day} ${_getMonthName(date.month)}',
              ),
              trailing: isAvailable
                  ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${schedule.startTime} - ${schedule.endTime}',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
                  : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Занята',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  String _formatDayOfWeek(DateTime date) {
    const weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return weekdays[date.weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
      'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}