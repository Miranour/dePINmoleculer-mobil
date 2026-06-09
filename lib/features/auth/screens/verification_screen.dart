import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../repositories/auth_repository.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _isVerifying = false;
  bool _isVerified = false;
  String? _errorMessage;

  void _startVerification() async {
    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final authRepo = context.read<AuthRepository>();
      await authRepo.verifyAccount();

      if (mounted) {
        setState(() {
          _isVerifying = false;
          _isVerified = true;
        });

        // 1.5 saniye sonra yönlendirme yap
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          final box = Hive.box('app_settings');
          final role = box.get('selected_role', defaultValue: 'researcher');
          
          if (role == 'provider') {
            context.go('/provider');
          } else {
            context.go('/researcher');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifying = false;
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                _isVerified ? Icons.check_circle : Icons.security,
                size: 80,
                color: _isVerified ? Colors.green : Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 24),
              Text(
                'Hesap Doğrulaması',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'DePIN ağına katılmak için hesabınızın doğrulanması ve cüzdan bağlantınızın yapılması gerekmektedir.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),
              if (_isVerifying)
                const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Güvenlik kontrolleri yapılıyor...'),
                  ],
                )
              else if (_isVerified)
                const Center(
                  child: Text(
                    'Doğrulama Başarılı!',
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                )
              else ...[
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ElevatedButton(
                  onPressed: _startVerification,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Hesabımı Doğrula ve Bağla', style: TextStyle(fontSize: 16)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
