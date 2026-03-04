import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:medical_care_app/models/user.dart';
import 'package:medical_care_app/services/api_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Используем синглтон ApiService
  final ApiService _apiService = ApiService();
  final _storage = const FlutterSecureStorage();

  User? _currentUser;
  User? get currentUser => _currentUser;

  Future<void> init() async {
    try {
      // Проверяем, есть ли сохраненный пользователь
      final userJson = await _storage.read(key: 'user');
      if (userJson != null) {
        _currentUser = User.fromJson(json.decode(userJson));
        print('User loaded from storage: ${_currentUser?.fullName}');
      }
    } catch (e) {
      print('Error loading user from storage: $e');
    }
  }
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? email,
    String? photoUrl,
  }) async {
    try {
      print('📤 Обновление профиля');
      final response = await _apiService.put('/auth/profile', data: {
        'fullName': fullName,
        'email': email,
        'photoUrl': photoUrl,
      });

      final data = response.data;
      print('📥 Ответ: $data');

      if (data != null) {
        // Обновляем локальные данные
        _currentUser = User.fromJson(data);
        await _storage.write(
          key: 'user',
          value: json.encode(_currentUser!.toJson()),
        );

        return {'success': true, 'message': 'Профиль обновлен'};
      }

      return {'success': false, 'message': 'Ошибка обновления'};
    } catch (e) {
      print('❌ Ошибка обновления профиля: $e');
      return {'success': false, 'message': e.toString()};
    }
  }
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String phoneNumber,
    String? email,
    required String password,
  }) async {
    try {
      print('Registering user: $phoneNumber');

      final response = await _apiService.post('/auth/register', data: {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'email': email,
        'password': password,
      });

      final data = response.data;
      print('Register response: $data');

      if (data['success'] == true) {
        // Сохраняем пользователя (без токена, он будет после подтверждения)
        _currentUser = User.fromJson(data['user']);
        await _storage.write(
          key: 'user',
          value: json.encode(_currentUser!.toJson()),
        );

        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message']};
      }
    } catch (e) {
      print('Register error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> sendSmsCode(String phoneNumber) async {
    try {
      print('Sending SMS code to: $phoneNumber');

      final response = await _apiService.post('/auth/send-code', data: phoneNumber);
      final data = response.data;

      print('Send code response: $data');

      return {
        'success': data['success'] ?? true,
        'message': data['message'] ?? 'Код отправлен',
        'code': data['code'], // Для разработки
      };
    } catch (e) {
      print('Send code error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifySms({
    required String phoneNumber,
    required String code,
  }) async {
    try {
      print('Verifying SMS: $phoneNumber, code: $code');

      final response = await _apiService.post('/auth/verify-sms', data: {
        'phoneNumber': phoneNumber,
        'code': code,
      });

      final data = response.data;
      print('Verify SMS response: $data');

      if (data['success'] == true) {
        // Сохраняем токены
        if (data['token'] != null) {
          await _storage.write(key: 'auth_token', value: data['token']);
        }
        if (data['refreshToken'] != null) {
          await _storage.write(key: 'refresh_token', value: data['refreshToken']);
        }

        // Сохраняем пользователя
        if (data['user'] != null) {
          _currentUser = User.fromJson(data['user']);
          await _storage.write(
            key: 'user',
            value: json.encode(_currentUser!.toJson()),
          );
        }

        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message']};
      }
    } catch (e) {
      print('Verify SMS error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    try {
      print('Logging in: $login');

      final response = await _apiService.post('/auth/login', data: {
        'login': login,
        'password': password,
      });

      final data = response.data;
      print('Login response: $data');

      if (data['success'] == true) {
        // Сохраняем токены
        if (data['token'] != null) {
          await _storage.write(key: 'auth_token', value: data['token']);
        }
        if (data['refreshToken'] != null) {
          await _storage.write(key: 'refresh_token', value: data['refreshToken']);
        }

        // Сохраняем пользователя
        if (data['user'] != null) {
          _currentUser = User.fromJson(data['user']);
          await _storage.write(
            key: 'user',
            value: json.encode(_currentUser!.toJson()),
          );
        }

        return {'success': true, 'message': data['message']};
      } else if (data['message'] == 'Телефон не подтвержден. Введите код подтверждения') {
        // Пользователь существует, но телефон не подтвержден
        if (data['user'] != null) {
          _currentUser = User.fromJson(data['user']);
        }
        return {
          'success': false,
          'message': data['message'],
          'needVerification': true,
        };
      } else {
        return {'success': false, 'message': data['message']};
      }
    } catch (e) {
      print('Login error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) {
        return {'success': false, 'message': 'No refresh token'};
      }

      final response = await _apiService.post('/auth/refresh-token', data: {
        'refreshToken': refreshToken,
      });

      final data = response.data;

      if (data['success'] == true) {
        if (data['token'] != null) {
          await _storage.write(key: 'auth_token', value: data['token']);
        }
        if (data['refreshToken'] != null) {
          await _storage.write(key: 'refresh_token', value: data['refreshToken']);
        }

        return {'success': true};
      } else {
        return {'success': false};
      }
    } catch (e) {
      print('Refresh token error: $e');
      return {'success': false};
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _apiService.get('/auth/me');
      return {'success': true, 'data': response.data};
    } catch (e) {
      print('Get current user error: $e');
      return {'success': false};
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/auth/logout');
    } catch (e) {
      print('Logout error: $e');
    } finally {
      await _storage.delete(key: 'auth_token');
      await _storage.delete(key: 'refresh_token');
      await _storage.delete(key: 'user');
      _currentUser = null;
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'auth_token');
    final user = await _storage.read(key: 'user');
    return token != null && user != null;
  }
}