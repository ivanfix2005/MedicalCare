import 'package:flutter/material.dart';
import 'package:medical_care_app/app.dart';
import 'package:medical_care_app/services/api_service.dart';
import 'package:medical_care_app/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Инициализируем сервисы
    await ApiService().init();
    await AuthService().init();
    print('Services initialized successfully');
  } catch (e) {
    print('Error initializing services: $e');
  }

  runApp(const MyApp());
}