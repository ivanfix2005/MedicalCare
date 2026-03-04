import 'package:flutter/material.dart';
import 'package:medical_care_app/models/patient.dart';
import 'package:medical_care_app/screens/search/search_results_screen.dart';
import 'package:medical_care_app/services/patient_service.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';
import 'package:intl/intl.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _formKey = GlobalKey<FormState>();
  final PatientService _patientService = PatientService();

  List<Patient> _patients = [];
  bool _isLoadingPatients = true;

  String? _selectedPatientId;
  final List<String> _selectedServiceTypes = [];
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedDuration;
  String? _selectedTimeOfDay;
  final _requirementsController = TextEditingController();

  final List<String> _serviceTypes = [
    'Базовый уход',
    'Медицинские процедуры',
    'Инъекции',
    'Измерение показателей',
    'Помощь в передвижении',
    'Кормление',
    'Гигиенические процедуры',
    'Сопровождение на прогулках',
    'Ночной уход',
  ];

  final List<Map<String, String>> _durations = [
    {'value': '2-4 часа', 'display': '2-4 часа (разовый визит)'},
    {'value': '5-8 часов', 'display': '5-8 часов (полдня)'},
    {'value': '12 часов', 'display': '12 часов (полный день)'},
    {'value': '24 часа', 'display': '24 часа (сутки)'},
    {'value': 'regular', 'display': 'Регулярный график'},
  ];

  final List<Map<String, String>> _timesOfDay = [
    {'value': 'morning', 'display': 'Утро (8:00 - 12:00)'},
    {'value': 'afternoon', 'display': 'День (12:00 - 17:00)'},
    {'value': 'evening', 'display': 'Вечер (17:00 - 22:00)'},
    {'value': 'night', 'display': 'Ночь (22:00 - 8:00)'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedDuration = _durations.first['value'];
    _loadPatients();
  }

  @override
  void dispose() {
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    setState(() => _isLoadingPatients = true);
    try {
      _patients = await _patientService.getPatients();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка загрузки пациентов: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() => _isLoadingPatients = false);
    }
  }

  void _handleSearch() {
    if (_formKey.currentState!.validate() && _selectedServiceTypes.isNotEmpty) {
      if (_selectedPatientId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Выберите пациента'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      if (_selectedDuration == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Выберите продолжительность'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SearchResultsScreen(
            patientId: _selectedPatientId!,
            serviceTypes: _selectedServiceTypes,
            startDate: _selectedDate,
            duration: _selectedDuration!,
            timeOfDay: _selectedTimeOfDay,
            requirements: _requirementsController.text,
          ),
        ),
      );
    } else if (_selectedServiceTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите хотя бы один тип услуги'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Поиск специалиста'),
      ),
      body: _isLoadingPatients
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Параметры поиска',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 8),
              Text(
                'Укажите требования к специалисту',
                style: AppTextStyles.caption,
              ),

              const SizedBox(height: 24),

              // Выбор пациента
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
                },
              ),

              const SizedBox(height: 20),

              // Типы услуг
              Text(
                'Типы услуг:',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: _serviceTypes.map((service) {
                    return CheckboxListTile(
                      title: Text(service),
                      value: _selectedServiceTypes.contains(service),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedServiceTypes.add(service);
                          } else {
                            _selectedServiceTypes.remove(service);
                          }
                        });
                      },
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Дата начала
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Дата начала',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd MMMM yyyy').format(_selectedDate),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Продолжительность
              DropdownButtonFormField<String>(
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
                    value: duration['value'],
                    child: Text(duration['display']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDuration = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Выберите продолжительность';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Время суток
              DropdownButtonFormField<String>(
                value: _selectedTimeOfDay,
                decoration: InputDecoration(
                  labelText: 'Предпочтительное время',
                  hintText: 'Любое',
                  prefixIcon: const Icon(Icons.access_time),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Любое'),
                  ),
                  ..._timesOfDay.map((time) {
                    return DropdownMenuItem(
                      value: time['value'],
                      child: Text(time['display']!),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedTimeOfDay = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Особые требования
              TextFormField(
                controller: _requirementsController,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: 'Особые требования (необязательно)',
                  hintText: 'Опишите особенности ухода, которые важны',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              CustomButton(
                text: 'Найти специалистов',
                onPressed: _handleSearch,
              ),
            ],
          ),
        ),
      ),
    );
  }
}