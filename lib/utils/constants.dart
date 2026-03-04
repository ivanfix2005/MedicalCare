import 'package:flutter/material.dart';

class AppColors {
  // Используем const с правильным синтаксисом
  static const Color primary = Color(0xFF2E7D32); // Темно-зеленый (медицинская тема)
  static const Color primaryLight = Color(0xFF60AD5E);
  static const Color primaryDark = Color(0xFF005005);

  static const Color secondary = Color(0xFF1976D2); // Синий

  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF); // White

  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF57C00);

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
}

class AppTextStyles {
  // Убираем const, так как стили не могут быть константами из-за зависимостей от темы
  static TextStyle heading1 = const TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static TextStyle heading2 = const TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle body = const TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );

  static TextStyle caption = const TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  // Добавим вспомогательные стили
  static TextStyle button = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle link = const TextStyle(
    fontSize: 14,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
  );
}

class AppStrings {
  static const String appName = 'MedCare';

  // Auth
  static const String login = 'Вход';
  static const String register = 'Регистрация';
  static const String phoneNumber = 'Номер телефона';
  static const String password = 'Пароль';
  static const String confirmPassword = 'Подтвердите пароль';
  static const String forgotPassword = 'Забыли пароль?';
  static const String noAccount = 'Нет аккаунта?';
  static const String hasAccount = 'Уже есть аккаунт?';

  // Validation
  static const String requiredField = 'Обязательное поле';
  static const String invalidPhone = 'Неверный формат телефона';
  static const String invalidEmail = 'Неверный формат email';
  static const String passwordTooShort = 'Пароль должен быть не менее 8 символов';
  static const String passwordsDoNotMatch = 'Пароли не совпадают';

  // Additional
  static const String continue_text = 'Продолжить';
  static const String cancel = 'Отмена';
  static const String save = 'Сохранить';
  static const String delete = 'Удалить';
  static const String edit = 'Редактировать';
}

class AppDimens {
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;

  static const double buttonHeight = 50.0;
  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
}