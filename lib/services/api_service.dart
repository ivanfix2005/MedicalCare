import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio dio;
  final storage = const FlutterSecureStorage();

  // Для эмулятора Android используйте http://10.0.2.2:5000
  // Для iOS симулятора используйте http://localhost:5000
  // Для реального устройства используйте ваш IP
  static const String baseUrl = 'http://localhost:5016/api'; // Для Android эмулятора
  // static const String baseUrl = 'http://localhost:5000/api'; // Для iOS симулятора

  Future<void> init() async {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Добавляем перехватчик для токена
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
          print('Token added to request: Bearer $token');
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          print('Token expired, need to refresh or login again');
          // Токен истек, нужно выйти
          await storage.delete(key: 'auth_token');
          await storage.delete(key: 'refresh_token');
          await storage.delete(key: 'user');
          // TODO: перенаправить на экран входа
        }
        return handler.next(error);
      },
    ));

    // Логирование в режиме разработки
    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
      ));
    }
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      return await dio.get(path, queryParameters: queryParams);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await dio.post(path, data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await dio.put(path, data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await dio.delete(path);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    print('API Error: ${error.message}');
    print('Response: ${error.response?.data}');

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Превышено время ожидания. Проверьте подключение к интернету.';
      case DioExceptionType.connectionError:
        return 'Нет подключения к интернету.';
      case DioExceptionType.badResponse:
        if (error.response?.statusCode == 400) {
          return error.response?.data['message'] ?? 'Неверные данные';
        } else if (error.response?.statusCode == 401) {
          return 'Не авторизован';
        } else if (error.response?.statusCode == 403) {
          return 'Доступ запрещен';
        } else if (error.response?.statusCode == 404) {
          return 'Ресурс не найден';
        } else if (error.response?.statusCode == 500) {
          return 'Ошибка сервера. Попробуйте позже.';
        }
        return 'Ошибка сервера: ${error.response?.statusCode}';
      default:
        return 'Произошла неизвестная ошибка';
    }
  }
}