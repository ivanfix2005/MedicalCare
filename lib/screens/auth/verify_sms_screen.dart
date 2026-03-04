import 'dart:async';
import 'package:flutter/material.dart';
import 'package:medical_care_app/screens/home/home_screen.dart';
import 'package:medical_care_app/utils/constants.dart';
import 'package:medical_care_app/widgets/custom_button.dart';
import 'package:medical_care_app/services/auth_service.dart';

class VerifySmsScreen extends StatefulWidget {
  final String phoneNumber;

  const VerifySmsScreen({
    super.key,
    required this.phoneNumber,
  });

  @override
  State<VerifySmsScreen> createState() => _VerifySmsScreenState();
}

class _VerifySmsScreenState extends State<VerifySmsScreen> {
  final List<TextEditingController> _codeControllers = List.generate(
    6,
        (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  bool _isLoading = false;
  int _secondsRemaining = 60;
  bool _canResend = false;
  Timer? _timer; // Добавляем переменную для таймера

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    // Отменяем таймер при уничтожении виджета
    _timer?.cancel();

    // Очищаем контроллеры
    for (var controller in _codeControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _canResend = false;
      _secondsRemaining = 60;
    });

    // Отменяем предыдущий таймер если был
    _timer?.cancel();

    // Создаем новый таймер
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Проверяем, активен ли еще виджет
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  void _handleVerify() async {
    String code = _codeControllers.map((c) => c.text).join();
    if (code.length == 6) {
      setState(() => _isLoading = true);

      final result = await AuthService().verifySms(
        phoneNumber: widget.phoneNumber,
        code: code,
      );

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        // Успешное подтверждение
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _onCodeChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    // Проверяем, заполнен ли весь код
    String code = _codeControllers.map((c) => c.text).join();
    if (code.length == 6) {
      _handleVerify();
    }
  }

  void _resendCode() async {
    if (_canResend) {
      setState(() {
        _canResend = false;
        _secondsRemaining = 60;
      });

      final result = await AuthService().sendSmsCode(widget.phoneNumber);

      _startTimer();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['success'] == true
              ? AppColors.success
              : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Подтверждение'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Заголовок
              Text(
                'Введите код из SMS',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 8),
              Text(
                'Мы отправили код на номер\n${widget.phoneNumber}',
                style: AppTextStyles.caption,
              ),

              const SizedBox(height: 40),

              // Поля для ввода кода
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    height: 55,
                    child: TextField(
                      controller: _codeControllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      onChanged: (value) => _onCodeChanged(index, value),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 40),

              // Таймер и повторная отправка
              Center(
                child: Column(
                  children: [
                    if (!_canResend)
                      Text(
                        'Отправить код повторно через $_secondsRemaining сек',
                        style: AppTextStyles.caption,
                      ),
                    if (_canResend)
                      TextButton(
                        onPressed: _resendCode,
                        child: const Text(
                          'Отправить код повторно',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const Spacer(),

              // Кнопка подтверждения
              CustomButton(
                text: 'Подтвердить',
                onPressed: _handleVerify,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}