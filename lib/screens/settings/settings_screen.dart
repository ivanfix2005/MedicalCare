import 'package:flutter/material.dart';
import 'package:medical_care_app/screens/auth/login_screen.dart';
import 'package:medical_care_app/screens/settings/edit_profile_screen.dart';
import 'package:medical_care_app/services/auth_service.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();

  bool _pushEnabled = true;
  bool _emailEnabled = true;
  bool _smsEnabled = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'Русский';

  final List<String> _languages = ['Русский', 'English'];

  String _getInitials() {
    final user = _authService.currentUser;
    if (user == null) return '?';

    final parts = user.fullName.split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выход'),
        content: const Text('Вы уверены, что хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _authService.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Профиль
           Text(
            'Профиль',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: AppColors.primary,
                child: user?.photoUrl != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Image.network(
                    user!.photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Text(
                        _getInitials(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                )
                    : Text(
                  _getInitials(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(user?.fullName ?? 'Пользователь'),
              subtitle: Text(user?.phoneNumber ?? ''),
              trailing: const Icon(Icons.edit),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfileScreen(),
                  ),
                ).then((refresh) {
                  if (refresh == true) {
                    setState(() {}); // Обновляем UI
                  }
                });
              },
            ),
          ),

          const SizedBox(height: 20),

          // Уведомления
           Text(
            'Уведомления',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push-уведомления'),
                  value: _pushEnabled,
                  onChanged: (value) {
                    setState(() => _pushEnabled = value);
                  },
                  activeColor: AppColors.primary,
                ),
                SwitchListTile(
                  title: const Text('Email-уведомления'),
                  value: _emailEnabled,
                  onChanged: (value) {
                    setState(() => _emailEnabled = value);
                  },
                  activeColor: AppColors.primary,
                ),
                SwitchListTile(
                  title: const Text('SMS-уведомления'),
                  value: _smsEnabled,
                  onChanged: (value) {
                    setState(() => _smsEnabled = value);
                  },
                  activeColor: AppColors.primary,
                ),
                SwitchListTile(
                  title: const Text('Звук'),
                  value: _soundEnabled,
                  onChanged: (value) {
                    setState(() => _soundEnabled = value);
                  },
                  activeColor: AppColors.primary,
                ),
                SwitchListTile(
                  title: const Text('Вибрация'),
                  value: _vibrationEnabled,
                  onChanged: (value) {
                    setState(() => _vibrationEnabled = value);
                  },
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Напоминания
           Text(
            'Напоминания',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                CheckboxListTile(
                  title: const Text('За 24 часа'),
                  value: true,
                  onChanged: (value) {},
                  activeColor: AppColors.primary,
                ),
                CheckboxListTile(
                  title: const Text('За 12 часов'),
                  value: true,
                  onChanged: (value) {},
                  activeColor: AppColors.primary,
                ),
                CheckboxListTile(
                  title: const Text('За 6 часов'),
                  value: false,
                  onChanged: (value) {},
                  activeColor: AppColors.primary,
                ),
                CheckboxListTile(
                  title: const Text('За 2 часа'),
                  value: true,
                  onChanged: (value) {},
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Внешний вид
           Text(
            'Внешний вид',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Темная тема'),
                  value: _darkModeEnabled,
                  onChanged: (value) {
                    setState(() => _darkModeEnabled = value);
                  },
                  activeColor: AppColors.primary,
                ),
                ListTile(
                  title: const Text('Язык'),
                  trailing: DropdownButton<String>(
                    value: _selectedLanguage,
                    items: _languages.map((language) {
                      return DropdownMenuItem(
                        value: language,
                        child: Text(language),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedLanguage = value!;
                      });
                    },
                    underline: Container(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Безопасность
           Text(
            'Безопасность',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock),
                  title: const Text('Изменить пароль'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Смена пароля скоро появится'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Двухфакторная аутентификация'),
                  value: false,
                  onChanged: (value) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('2FA скоро появится'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Платежи
           Text(
            'Платежи',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.credit_card),
                  title: const Text('Способы оплаты'),
                  subtitle: const Text('Visa *1234'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Управление картами'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.receipt),
                  title: const Text('История платежей'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('История платежей'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // О приложении
           Text(
            'О приложении',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('Версия'),
                  subtitle: const Text('1.0.0'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text('Пользовательское соглашение'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Пользовательское соглашение'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.privacy_tip),
                  title: const Text('Политика конфиденциальности'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Политика конфиденциальности'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.star),
                  title: const Text('Оценить приложение'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Оценить в магазине'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Помощь
           Text(
            'Помощь',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help),
                  title: const Text('Часто задаваемые вопросы'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('FAQ'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.support_agent),
                  title: const Text('Связаться с поддержкой'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Чат с поддержкой'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.report),
                  title: const Text('Сообщить о проблеме'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Форма обратной связи'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Кнопка выхода
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CustomButton(
              text: 'Выйти из аккаунта',
              onPressed: _handleLogout,
              color: Colors.red,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}