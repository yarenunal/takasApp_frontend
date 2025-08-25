import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../widgets/otp_input.dart';
import '../utils/logger.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phone;

  const OtpVerificationScreen({
    super.key,
    required this.phone,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OTP Doğrulama'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo ve Başlık
              const Icon(
                Icons.verified_user,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'OTP Kodu Girin',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${widget.phone} numarasına gönderilen 6 haneli kodu girin',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // OTP Girişi
              OTPInput(
                controller: _otpController,
                onVerify: _verifyOtp,
                onResend: _resendOtp,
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

              // Giriş Yap Butonu
              Consumer<AuthProvider>(
                builder: (context, auth, child) {
                  return ElevatedButton(
                    onPressed: auth.isLoading ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Giriş Yap',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Telefon Numarasını Değiştir
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Telefon numarasını değiştir',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    
    if (otp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen OTP kodunu girin')),
      );
      return;
    }

    print('🔐 OTP VERIFICATION SCREEN: OTP doğrulama başlatıldı');
    print('🔢 Girilen OTP: $otp');
    print('📱 Telefon: ${widget.phone}');
    print('📏 OTP uzunluğu: ${otp.length}');

    // Debug: OTP ve telefon bilgilerini logla
    AppLogger.info('OTP doğrulama başlatıldı');
    AppLogger.info('Girilen OTP: $otp');
    AppLogger.info('Telefon: ${widget.phone}');
    AppLogger.info('OTP uzunluğu: ${otp.length}');

    final authProvider = context.read<AuthProvider>();
    
    // Backend OTP ile karşılaştır
    final backendOtp = authProvider.backendOtp;
    print('🔢 Backend OTP: $backendOtp');
    print('🔢 Kullanıcı OTP: $otp');
    print('✅ OTP Eşleşmesi: ${otp == backendOtp}');
    
    if (otp == backendOtp) {
      print('🎉 OTP kodları eşleşiyor! Profil oluşturma sayfasına yönlendiriliyor...');
      
      // OTP eşleştiğinde direkt yönlendir
      if (mounted) {
        print('✅ Widget mounted, profil oluşturma sayfasına yönlendiriliyor...');
        Navigator.pushReplacementNamed(context, '/create-profile');
        print('🎯 Yönlendirme tamamlandı');
      } else {
        print('❌ Widget unmounted, yönlendirme yapılamıyor');
      }
      return;
    } else {
      print('❌ OTP kodları eşleşmiyor! Backend API çağrısı yapılıyor...');
    }
    
    print('🔄 AuthProvider alındı, verifyOtp çağrılıyor...');
    
    try {
      final success = await authProvider.verifyOtp(widget.phone, otp);
      print('📋 OTP doğrulama sonucu: $success');
      AppLogger.info('OTP doğrulama sonucu: $success');
      
      if (success) {
        print('✅ OTP doğrulama başarılı, yönlendirme yapılıyor...');
        AppLogger.info('OTP doğrulama başarılı, profil oluşturma sayfasına yönlendiriliyor');
        
        // Kullanıcı bilgilerini kontrol et
        final user = authProvider.currentUser;
        print('👤 Kullanıcı bilgileri: $user');
        AppLogger.info('Kullanıcı bilgileri: $user');
        
        if (user != null && user.firstName != null && user.lastName != null) {
          // Profil zaten mevcut, ana sayfaya yönlendir
          print('🏠 Profil mevcut, ana sayfaya yönlendiriliyor');
          AppLogger.info('Profil mevcut, ana sayfaya yönlendiriliyor');
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          // Profil oluşturma sayfasına yönlendir
          print('👤 Profil eksik, profil oluşturma sayfasına yönlendiriliyor');
          AppLogger.info('Profil eksik, profil oluşturma sayfasına yönlendiriliyor');
          Navigator.pushReplacementNamed(context, '/create-profile');
        }
      } else {
        print('❌ OTP doğrulama başarısız');
        print('⚠️ Hata mesajı: ${authProvider.error ?? 'Bilinmeyen hata'}');
        AppLogger.warning('OTP doğrulama başarısız');
        // Hata mesajını göster
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('OTP doğrulanamadı: ${authProvider.error ?? 'Bilinmeyen hata'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('💥 OTP doğrulama exception: $e');
      AppLogger.error('OTP doğrulama hatası', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _resendOtp() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.sendOtp(widget.phone);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('OTP kodu tekrar gönderildi')),
    );
  }
}
