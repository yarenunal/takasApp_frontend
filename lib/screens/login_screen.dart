import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/phone_input.dart';
import '../widgets/otp_input.dart';
import '../utils/logger.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo ve Başlık
              const Icon(
                Icons.swap_horiz,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Takas Uygulaması',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'İkinci el ürünlerinizi satın veya takas edin',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Telefon Numarası Girişi
              PhoneInput(
                controller: _phoneController,
                onSendOtp: _sendOtp,
              ),

              const SizedBox(height: 24),

              // Hata Mesajı
              Consumer<AuthProvider>(
                builder: (context, auth, child) {
                  if (auth.error != null) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        auth.error!,
                        style: TextStyle(color: Colors.red.shade700),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              const SizedBox(height: 24),

              // OTP State Listener
              Consumer<AuthProvider>(
                builder: (context, auth, child) {
                  if (auth.otpSent && auth.pendingPhone != null) {
                    // OTP gönderildi, navigasyon yap
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        AppLogger.info('OTP state değişikliği algılandı, navigasyon yapılıyor');
                        // Global navigator kullan
                        try {
                          Navigator.of(context).pushNamed(
                            '/otp-verification',
                            arguments: auth.pendingPhone,
                          );
                        } catch (e) {
                          AppLogger.error('Global navigator hatası, alternatif yöntem deneniyor', e);
                          // Alternatif: doğrudan context kullan
                          if (mounted) {
                            Navigator.pushNamed(
                              context,
                              '/otp-verification',
                              arguments: auth.pendingPhone,
                            );
                          }
                        }
                      }
                    });
                  }
                  return const SizedBox.shrink();
                },
              ),

            ],
          ),
        ),
      ),
    );
  }

    Future<void> _sendOtp() async {
    AppLogger.info('OTP gönderme işlemi başlatıldı');
    final phone = _phoneController.text.trim();
    AppLogger.info('Telefon numarası: $phone');

    // Context'i başlangıçta sakla
    final currentContext = context;
    final currentScaffoldMessenger = ScaffoldMessenger.of(context);

    if (phone.isEmpty) {
      AppLogger.warning('Telefon numarası boş');
      if (mounted) {
        currentScaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Lütfen telefon numarası girin')),
        );
      }
      return;
    }

    final authProvider = context.read<AuthProvider>();
    AppLogger.info('AuthProvider alındı');

    try {
      final success = await authProvider.sendOtp(phone);
      AppLogger.info('OTP gönderme sonucu: $success');

      // Her async işlem sonrası mounted kontrolü yap
      if (!mounted) {
        AppLogger.warning('Widget unmounted, işlem iptal ediliyor');
        return;
      }

      if (success) {
        AppLogger.navigation('LoginScreen', 'OtpVerificationScreen', arguments: {'phone': phone});
        
        // SnackBar göster
        currentScaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('OTP kodunuz gönderildi')),
        );
        
        AppLogger.info('OTP gönderme başarılı, state listener navigasyonu bekliyor');
      }
    } catch (e) {
      AppLogger.error('OTP gönderme hatası', e);
      if (mounted) {
        currentScaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }


}