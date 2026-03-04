import 'package:flutter/material.dart';
import 'package:medical_care_app/models/review.dart';
import 'package:medical_care_app/services/review_service.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';

class ReviewFormScreen extends StatefulWidget {
  final String orderId;
  final String specialistId;
  final String specialistName;

  const ReviewFormScreen({
    super.key,
    required this.orderId,
    required this.specialistId,
    required this.specialistName,
  });

  @override
  State<ReviewFormScreen> createState() => _ReviewFormScreenState();
}

class _ReviewFormScreenState extends State<ReviewFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ReviewService _reviewService = ReviewService();

  int _overallRating = 5;
  int _professionalismRating = 5;
  int _punctualityRating = 5;
  int _communicationRating = 5;
  int _hygieneRating = 5;

  final TextEditingController _reviewController = TextEditingController();
  bool _recommend = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmitReview() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final request = CreateReviewRequest(
          rating: _overallRating,
          professionalismRating: _professionalismRating,
          punctualityRating: _punctualityRating,
          communicationRating: _communicationRating,
          hygieneRating: _hygieneRating,
          comment: _reviewController.text.isEmpty ? null : _reviewController.text,
          recommend: _recommend,
        );

        final review = await _reviewService.createReview(widget.orderId, request);

        if (mounted) {
          setState(() => _isLoading = false);

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Спасибо за отзыв!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ваш отзыв поможет другим пользователям',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Вернуться'),
                ),
              ],
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Оставить отзыв'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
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
                        child: const Icon(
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
                              widget.specialistName,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Заказ #${widget.orderId.substring(0, 8)}',
                              style: AppTextStyles.caption,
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
                'Общая оценка',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 8),
              _buildRatingRow(
                'Общее впечатление',
                _overallRating,
                    (rating) => setState(() => _overallRating = rating),
              ),

              const SizedBox(height: 16),

              Text(
                'Детальная оценка',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 8),

              _buildRatingRow(
                'Профессионализм',
                _professionalismRating,
                    (rating) => setState(() => _professionalismRating = rating),
              ),

              const SizedBox(height: 12),

              _buildRatingRow(
                'Пунктуальность',
                _punctualityRating,
                    (rating) => setState(() => _punctualityRating = rating),
              ),

              const SizedBox(height: 12),

              _buildRatingRow(
                'Коммуникация',
                _communicationRating,
                    (rating) => setState(() => _communicationRating = rating),
              ),

              const SizedBox(height: 12),

              _buildRatingRow(
                'Чистота и гигиена',
                _hygieneRating,
                    (rating) => setState(() => _hygieneRating = rating),
              ),

              const SizedBox(height: 20),

              Text(
                'Текстовый отзыв',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reviewController,
                maxLines: 5,
                maxLength: 1000,
                decoration: InputDecoration(
                  hintText: 'Расскажите о вашем опыте...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Напишите хотя бы несколько слов';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.thumb_up,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                       Expanded(
                        child: Text(
                          'Порекомендуете этого специалиста?',
                          style: AppTextStyles.body,
                        ),
                      ),
                      Row(
                        children: [
                          const Text('Нет'),
                          Switch(
                            value: _recommend,
                            onChanged: (value) {
                              setState(() => _recommend = value);
                            },
                            activeColor: AppColors.primary,
                          ),
                          const Text('Да'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: 'Отправить отзыв',
                onPressed: _handleSubmitReview,
              ),

              const SizedBox(height: 12),

              OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Отзыв сохранен как черновик'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Отправить позже'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingRow(String label, int rating, Function(int) onRatingChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body,
          ),
        ),
        Row(
          children: List.generate(5, (index) {
            return IconButton(
              onPressed: () => onRatingChanged(index + 1),
              icon: Icon(
                index < rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 30,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            );
          }),
        ),
      ],
    );
  }
}