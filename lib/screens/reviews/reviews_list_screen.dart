import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_care_app/models/review.dart';
import 'package:medical_care_app/services/review_service.dart';
import 'package:medical_care_app/utils/constants.dart';

class ReviewsListScreen extends StatefulWidget {
  final String specialistId;
  final String specialistName;
  final double rating;
  final int reviewCount;

  const ReviewsListScreen({
    super.key,
    required this.specialistId,
    required this.specialistName,
    required this.rating,
    required this.reviewCount,
  });

  @override
  State<ReviewsListScreen> createState() => _ReviewsListScreenState();
}

class _ReviewsListScreenState extends State<ReviewsListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ReviewService _reviewService = ReviewService();

  List<Review> _reviews = [];
  SpecialistReviewStats? _stats;
  bool _isLoading = true;
  int _currentPage = 1;
  int _totalCount = 0;
  bool _hasMore = false;

  final ScrollController _scrollController = ScrollController();

  final List<String> _filters = ['Все', '5 звезд', '4+', 'С ответом'];
  String _selectedFilter = 'Все';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      if (_tabController.index == 1 && _stats == null) {
        _loadStats();
      }
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (_hasMore && !_isLoading) {
        _loadMore();
      }
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadReviews(),
      _loadStats(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadReviews({int page = 1}) async {
    try {
      int? rating;
      if (_selectedFilter == '5 звезд') rating = 5;

      final response = await _reviewService.getSpecialistReviews(
        specialistId: widget.specialistId,
        page: page,
        pageSize: 10,
        rating: rating,
      );

      setState(() {
        if (page == 1) {
          _reviews = response.reviews;
        } else {
          _reviews.addAll(response.reviews);
        }
        _totalCount = response.totalCount;
        _hasMore = response.reviews.length == 10;
        _currentPage = response.page;
      });
    } catch (e) {
      print('Error loading reviews: $e');
    }
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _reviewService.getSpecialistStats(widget.specialistId);
      setState(() {
        _stats = stats;
      });
    } catch (e) {
      print('Error loading stats: $e');
    }
  }

  Future<void> _loadMore() async {
    await _loadReviews(page: _currentPage + 1);
  }

  Future<void> _applyFilter(String filter) async {
    setState(() {
      _selectedFilter = filter;
      _reviews = [];
      _currentPage = 1;
    });
    await _loadReviews();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) return 'Сегодня';
    if (difference == 1) return 'Вчера';
    if (difference < 7) return '$difference дней назад';
    if (difference < 30) return '${(difference / 7).floor()} недель назад';

    return DateFormat('dd.MM.yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Отзывы о ${widget.specialistName}'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Все отзывы'),
            Tab(text: 'Статистика'),
          ],
        ),
      ),
      body: _isLoading && _reviews.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [
          _buildReviewsTab(),
          _buildStatisticsTab(),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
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
                      if (selected) {
                        _applyFilter(filter);
                      }
                    },
                    backgroundColor: Colors.grey[200],
                    selectedColor: AppColors.primary.withOpacity(0.2),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        Expanded(
          child: _reviews.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  size: 60,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Нет отзывов',
                  style: AppTextStyles.heading2,
                ),
              ],
            ),
          )
              : ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _reviews.length + (_hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _reviews.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              final review = _reviews[index];
              return _buildReviewCard(review);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(Review review) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    review.userInitials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${review.serviceType} • ${review.patientDiagnosis}',
                        style: AppTextStyles.caption,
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
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 2),
                      Text(
                        review.rating.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Детальные оценки
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSmallRating('Проф', review.professionalismRating),
                  const SizedBox(width: 12),
                  _buildSmallRating('Пункт', review.punctualityRating),
                  const SizedBox(width: 12),
                  _buildSmallRating('Комм', review.communicationRating),
                  const SizedBox(width: 12),
                  _buildSmallRating('Гигиена', review.hygieneRating),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              review.comment ?? '',
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 8),

            Text(
              _formatDate(review.createdAt),
              style: AppTextStyles.caption,
            ),

            if (review.specialistResponse != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ответ специалиста:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      review.specialistResponse!,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(review.responseDate!),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSmallRating(String label, int rating) {
    return Row(
      children: [
        Text(
          '$label:',
          style: AppTextStyles.caption,
        ),
        const SizedBox(width: 4),
        Row(
          children: List.generate(5, (index) {
            return Icon(
              index < rating ? Icons.star : Icons.star_border,
              size: 12,
              color: Colors.amber,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildStatisticsTab() {
    if (_stats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _stats!.averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                           Text(
                            'из 5',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(
                          'Общий рейтинг',
                          style: AppTextStyles.heading2,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < _stats!.averageRating.floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.amber,
                              size: 24,
                            );
                          }),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_stats!.totalReviews} отзывов',
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

           Text(
            'Распределение оценок',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 16),

          for (int i = 5; i >= 1; i--)
            _buildRatingDistribution(
              '$i звезд',
              _stats!.ratingDistribution[i] ?? 0,
              _stats!.totalReviews > 0
                  ? (_stats!.ratingDistribution[i] ?? 0) / _stats!.totalReviews * 100
                  : 0,
            ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildStatRow(
                    'Профессионализм',
                    _stats!.averageProfessionalism.toInt(),
                    icon: Icons.star,
                  ),
                  _buildStatRow(
                    'Пунктуальность',
                    _stats!.averagePunctuality.toInt(),
                    icon: Icons.access_time,
                  ),
                  _buildStatRow(
                    'Коммуникация',
                    _stats!.averageCommunication.toInt(),
                    icon: Icons.chat,
                  ),
                  _buildStatRow(
                    'Гигиена',
                    _stats!.averageHygiene.toInt(),
                    icon: Icons.clean_hands,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildStatRow(
                    'Рекомендуют',
                    _stats!.recommendCount,
                    icon: Icons.thumb_up,
                  ),
                  const Divider(height: 24),
                  _buildStatRow(
                    'С ответом специалиста',
                    _stats!.responseCount,
                    icon: Icons.chat,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingDistribution(String label, int count, double percent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: AppTextStyles.caption),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Container(
                  height: 8,
                  width: MediaQuery.of(context).size.width * 0.4 * (percent / 100),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${percent.toStringAsFixed(1)}%',
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '($count)',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, int value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: Colors.grey),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(label, style: AppTextStyles.body),
          ),
          Text(
            value.toString(),
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }



}