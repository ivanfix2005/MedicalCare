import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_care_app/models/order.dart';
import 'package:medical_care_app/models/patient.dart';
import 'package:medical_care_app/services/order_service.dart';
import 'package:medical_care_app/services/patient_service.dart';
import 'package:medical_care_app/services/specialist_service.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';

class BookingScreen extends StatefulWidget {
  final String specialistId;
  final String specialistName;
  final double specialistPrice;

  const BookingScreen({
    super.key,
    required this.specialistId,
    required this.specialistName,
    required this.specialistPrice,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final OrderService _orderService = OrderService();
  final PatientService _patientService = PatientService();

  List<Patient> _patients = [];
  bool _isLoadingPatients = true;

  String? _selectedPatientId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  int _selectedDuration = 4;
  final TextEditingController _addressController = TextEditingController();
  final List<String> _selectedAdditionalServices = [];
  bool _agreeToTerms = false;
  bool _isLoading = false;
  bool _isAvailable = true;

  final List<int> _durations = [2, 4, 6, 8, 12, 24];

  final List<Map<String, dynamic>> _additionalServices = const [
    {'name': 'Инъекции', 'price': 500},
    {'name': 'Измерение давления', 'price': 200},
    {'name': 'Массаж', 'price': 800},
    {'name': 'Постановка капельницы', 'price': 1000},
    {'name': 'Перевязка', 'price': 400},
  ];

  int get _basePrice => (widget.specialistPrice * _selectedDuration).round();

  int get _additionalServicesPrice {
    int total = 0;
    for (var service in _selectedAdditionalServices) {
      final found = _additionalServices.firstWhere(
            (s) => s['name'] == service,
        orElse: () => const {'price': 0},
      );
      total += found['price'] as int;
    }
    return total;
  }

  int get _totalPrice => _basePrice + _additionalServicesPrice;

  @override
  void initState() {
    super.initState();
    _loadPatients();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAvailability();
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    setState(() => _isLoadingPatients = true);
    try {
      _patients = await _patientService.getPatients();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки пациентов: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingPatients = false);
      }
    }
  }

  Future<void> _checkAvailability() async {
    if (_selectedPatientId == null) return;

    try {
      print('🔍 Проверка доступности:');
      print('   - specialistId: ${widget.specialistId}');
      print('   - date: $_selectedDate');
      print('   - startTime: $_selectedTime');
      print('   - durationHours: $_selectedDuration');

      final available = await _orderService.checkAvailability(
        specialistId: widget.specialistId,
        date: _selectedDate,
        startTime: _selectedTime,
        durationHours: _selectedDuration,
      );

      if (mounted) {
        setState(() {
          _isAvailable = available;
        });

        if (!available) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Специалист недоступен в выбранное время. Попробуйте другое время.',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Ошибка проверки доступности: $e');
    }
  }

  // ============ МЕТОДЫ ДЛЯ ОТОБРАЖЕНИЯ ДОСТУПНОГО ВРЕМЕНИ ============
  void _showAvailableSlots() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Доступное время:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            _buildSlotTile(
              '08:00 - 12:00',
              '4 часа',
              Icons.wb_sunny,
              const TimeOfDay(hour: 8, minute: 0),
            ),

            const Divider(),

            _buildSlotTile(
              '13:00 - 17:00',
              '4 часа',
              Icons.wb_twilight,
              const TimeOfDay(hour: 13, minute: 0),
            ),

            const Divider(),

            _buildSlotTile(
              '18:00 - 23:00',
              '5 часов',
              Icons.nightlight,
              const TimeOfDay(hour: 18, minute: 0),
            ),

            const SizedBox(height: 20),

            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Закрыть'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotTile(String time, String duration, IconData icon, TimeOfDay timeOfDay) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(
        time,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text('Длительность: $duration'),
      trailing: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          setState(() {
            _selectedTime = timeOfDay;
          });
          _checkAvailability();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Выбрано время: ${timeOfDay.format(context)}'),
              duration: const Duration(seconds: 1),
              backgroundColor: AppColors.success,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text('Выбрать'),
      ),
    );
  }
  // ============ КОНЕЦ МЕТОДОВ ============

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _checkAvailability();
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
      _checkAvailability();
    }
  }

  Future<void> _handleBooking() async {
    if (_formKey.currentState!.validate() && _agreeToTerms) {
      if (_selectedPatientId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Выберите пациента'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      if (!_isAvailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Специалист недоступен в выбранное время'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final timeString = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}:00';

        print('📝 Создание заказа:');
        print('   - specialistId: ${widget.specialistId}');
        print('   - patientId: $_selectedPatientId');
        print('   - visitDate: ${_selectedDate.toIso8601String()}');
        print('   - visitStartTime: $timeString');
        print('   - durationHours: $_selectedDuration');
        print('   - address: ${_addressController.text}');
        print('   - additionalServices: $_selectedAdditionalServices');

        final request = CreateOrderRequest(
          specialistId: widget.specialistId,
          patientId: _selectedPatientId!,
          visitDate: _selectedDate,
          visitStartTime: timeString,
          durationHours: _selectedDuration,
          address: _addressController.text,
          additionalServices: _selectedAdditionalServices.isEmpty
              ? null
              : _selectedAdditionalServices,
          specialRequirements: null,
        );

        final order = await _orderService.createOrder(request);

        if (mounted) {
          setState(() => _isLoading = false);

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Успешно!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  const Text('Заказ успешно создан'),
                  const SizedBox(height: 8),
                  Text(
                    'Номер заказа: ${order.orderNumber}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ожидайте подтверждения специалиста',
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
        print('❌ Ошибка создания заказа: $e');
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
    } else if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Необходимо согласие с условиями'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  void _handleBookingSync() {
    _handleBooking(); // Запускаем асинхронно
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бронирование'),
      ),
      body: _isLoadingPatients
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
                          color: AppColors.primary.withValues(alpha: 0.1),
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
                            Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                const SizedBox(width: 2),
                                Text(
                                  '${widget.specialistPrice} ₽/час',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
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
                'Детали бронирования',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedPatientId,
                decoration: InputDecoration(
                  labelText: 'Пациент',
                  hintText: 'Выберите пациента',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Выберите пациента'),
                  ),
                  ..._patients.map((patient) {
                    return DropdownMenuItem(
                      value: patient.id,
                      child: Text('${patient.fullName} (${patient.age} лет)'),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedPatientId = value;
                  });
                  if (value != null) {
                    final patient = _patients.firstWhere((p) => p.id == value);
                    _addressController.text = patient.address;
                  }
                  _checkAvailability();
                },
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Дата',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          DateFormat('dd.MM.yyyy').format(_selectedDate),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Время',
                          prefixIcon: const Icon(Icons.access_time),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(_selectedTime.format(context)),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<int>(
                value: _selectedDuration,
                decoration: InputDecoration(
                  labelText: 'Продолжительность',
                  prefixIcon: const Icon(Icons.timer),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _durations.map((duration) {
                  return DropdownMenuItem(
                    value: duration,
                    child: Text('$duration часов'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDuration = value!;
                  });
                  _checkAvailability();
                },
              ),

              const SizedBox(height: 16),

              // КНОПКА ДЛЯ ПОКАЗА ДОСТУПНОГО ВРЕМЕНИ
              TextButton.icon(
                onPressed: _showAvailableSlots,
                icon: const Icon(Icons.access_time),
                label: const Text('Показать доступное время'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Адрес',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите адрес';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              Text(
                'Дополнительные услуги',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: _additionalServices.map((service) {
                      return CheckboxListTile(
                        title: Row(
                          children: [
                            Text(service['name']),
                            const Spacer(),
                            Text(
                              '+${service['price']} ₽',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        value: _selectedAdditionalServices.contains(service['name']),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedAdditionalServices.add(service['name']);
                            } else {
                              _selectedAdditionalServices.remove(service['name']);
                            }
                          });
                        },
                        activeColor: AppColors.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Card(
                color: Colors.grey[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Базовая стоимость', style: AppTextStyles.body),
                          Text('$_basePrice ₽', style: AppTextStyles.body),
                        ],
                      ),
                      if (_additionalServicesPrice > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Дополнительные услуги', style: AppTextStyles.body),
                            Text('+$_additionalServicesPrice ₽', style: AppTextStyles.body),
                          ],
                        ),
                      ],
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Итого',
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            '$_totalPrice ₽',
                            style: const TextStyle(
                              fontSize: 20,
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

              const SizedBox(height: 16),

              if (!_isAvailable)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Специалист недоступен в выбранное время',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),

              Row(
                children: [
                  Checkbox(
                    value: _agreeToTerms,
                    onChanged: (value) {
                      setState(() {
                        _agreeToTerms = value ?? false;
                      });
                    },
                    activeColor: AppColors.primary,
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _agreeToTerms = !_agreeToTerms;
                        });
                      },
                      child: RichText(
                        text: TextSpan(
                          style: AppTextStyles.caption,
                          children: [
                            const TextSpan(
                              text: 'Я согласен с ',
                            ),
                            TextSpan(
                              text: 'условиями договора',
                              style: const TextStyle(
                                color: AppColors.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Замените на:
              CustomButton(
                text: 'Забронировать',
                onPressed: _isAvailable ? () { _handleBooking(); } : () {}, // Пустая функция вместо null
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}