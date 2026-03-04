import 'package:flutter/material.dart';
import 'package:medical_care_app/services/patient_service.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';

class CreatePatientScreen extends StatefulWidget {
  const CreatePatientScreen({super.key});

  @override
  State<CreatePatientScreen> createState() => _CreatePatientScreenState();
}

class _CreatePatientScreenState extends State<CreatePatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _addressController = TextEditingController();
  final _requirementsController = TextEditingController();

  String _selectedGender = 'Мужской';
  String _selectedMobility = 'Самостоятельный';
  List<String> _selectedDiagnoses = [];

  bool _isLoading = false;

  final PatientService _patientService = PatientService();

  final List<String> _genders = ['Мужской', 'Женский'];
  final List<String> _mobilityLevels = [
    'Самостоятельный',
    'Частично мобильный',
    'Лежачий'
  ];
  final List<String> _diagnoses = [
    'Постинсультное состояние',
    'Деменция',
    'Болезнь Альцгеймера',
    'Паллиативный уход',
    'Реабилитация после операции',
    'Диабет',
    'Лежачий больной',
    'Гипертония',
    'Артрит',
    'Паркинсон',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _handleCreatePatient() async {
    if (_formKey.currentState!.validate() && _selectedDiagnoses.isNotEmpty) {
      setState(() => _isLoading = true);

      try {
        final patientData = {
          'fullName': _nameController.text,
          'age': int.parse(_ageController.text),
          'gender': _selectedGender,
          'diagnoses': _selectedDiagnoses,
          'address': _addressController.text,
          'mobilityLevel': _selectedMobility,
          'specialRequirements': _requirementsController.text.isEmpty
              ? null
              : _requirementsController.text,
        };

        await _patientService.createPatient(patientData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Профиль пациента создан'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true);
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
          setState(() => _isLoading = false);
        }
      }
    } else if (_selectedDiagnoses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите хотя бы один диагноз'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новый пациент'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Данные пациента',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 8),
              Text(
                'Заполните информацию о человеке, за которым нужен уход',
                style: AppTextStyles.caption,
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'ФИО пациента',
                  hintText: 'Иванов Петр Сидорович',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите ФИО пациента';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Возраст',
                        prefixIcon: const Icon(Icons.cake),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Введите возраст';
                        }
                        final age = int.tryParse(value);
                        if (age == null || age < 0 || age > 120) {
                          return 'От 0 до 120 лет';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),

                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: InputDecoration(
                        labelText: 'Пол',
                        prefixIcon: const Icon(Icons.people),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _genders.map((gender) {
                        return DropdownMenuItem(
                          value: gender,
                          child: Text(gender),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: null,
                hint: const Text('Выберите диагноз'),
                decoration: InputDecoration(
                  labelText: 'Диагноз / Состояние',
                  prefixIcon: const Icon(Icons.medical_services),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _diagnoses.map((diagnosis) {
                  return DropdownMenuItem(
                    value: diagnosis,
                    child: Text(diagnosis),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null && !_selectedDiagnoses.contains(value)) {
                    setState(() {
                      _selectedDiagnoses.add(value);
                    });
                  }
                },
              ),

              if (_selectedDiagnoses.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedDiagnoses.map((diagnosis) {
                    return Chip(
                      label: Text(diagnosis),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() {
                          _selectedDiagnoses.remove(diagnosis);
                        });
                      },
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      labelStyle: const TextStyle(color: AppColors.primary),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 16),

              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Адрес',
                  hintText: 'г. Москва, ул. Ленина, д. 1, кв. 1',
                  prefixIcon: const Icon(Icons.location_on),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map),
                    onPressed: () {
                      // TODO: Открыть карту для выбора адреса
                    },
                  ),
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

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedMobility,
                decoration: InputDecoration(
                  labelText: 'Мобильность',
                  prefixIcon: const Icon(Icons.directions_walk),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _mobilityLevels.map((level) {
                  return DropdownMenuItem(
                    value: level,
                    child: Text(level),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedMobility = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _requirementsController,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: 'Особые требования (необязательно)',
                  hintText: 'Опишите особенности ухода, аллергии и т.д.',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              CustomButton(
                text: 'Создать профиль',
                onPressed: _handleCreatePatient,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}