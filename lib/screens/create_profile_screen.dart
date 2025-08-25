import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../utils/logger.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _locationController = TextEditingController();
  String? _selectedAvatarUrl;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Oluştur'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo ve Başlık
                const Icon(
                  Icons.person_add,
                  size: 80,
                  color: Colors.blue,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Profil Bilgilerinizi Girin',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Takas uygulamasını kullanmaya başlamak için profil bilgilerinizi girin',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Ad
                TextFormField(
                  controller: _firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'Ad',
                    hintText: 'Adınızı girin',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ad gerekli';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Soyad
                TextFormField(
                  controller: _lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Soyad',
                    hintText: 'Soyadınızı girin',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Soyad gerekli';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Konum
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Konum',
                    hintText: 'Şehir/İl girin',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Konum gerekli';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Avatar Seçimi
                const Text(
                  'Profil Fotoğrafı (Opsiyonel)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _buildAvatarOption('https://via.placeholder.com/100/FF6B6B/FFFFFF?text=A', 'A'),
                    _buildAvatarOption('https://via.placeholder.com/100/4ECDC4/FFFFFF?text=B', 'B'),
                    _buildAvatarOption('https://via.placeholder.com/100/45B7D1/FFFFFF?text=C', 'C'),
                    _buildAvatarOption('https://via.placeholder.com/100/96CEB4/FFFFFF?text=D', 'D'),
                    _buildAvatarOption('https://via.placeholder.com/100/FFEAA7/000000?text=E', 'E'),
                    _buildAvatarOption('https://via.placeholder.com/100/DDA0DD/FFFFFF?text=F', 'F'),
                  ],
                ),
                const SizedBox(height: 32),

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

                // Profil Oluştur Butonu
                Consumer<AuthProvider>(
                  builder: (context, auth, child) {
                    return ElevatedButton(
                      onPressed: auth.isLoading ? null : _createProfile,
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
                              'Profil Oluştur',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarOption(String url, String text) {
    final isSelected = _selectedAvatarUrl == url;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAvatarUrl = url;
        });
        AppLogger.info('Avatar seçildi: $url');
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: ClipOval(
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey.shade200,
                child: Center(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _createProfile() async {
    if (!_formKey.currentState!.validate()) {
      AppLogger.warning('Form validation başarısız');
      return;
    }

    AppLogger.info('Profil oluşturma başlatıldı');
    AppLogger.info('Ad: ${_firstNameController.text}');
    AppLogger.info('Soyad: ${_lastNameController.text}');
    AppLogger.info('Konum: ${_locationController.text}');
    AppLogger.info('Avatar: $_selectedAvatarUrl');

    // Token kontrolü
    final token = await AuthService.getAccessToken();
    if (token == null) {
      print('❌ Token bulunamadı, geçici token oluşturuluyor...');
      await AuthService.createTempToken('unknown');
      print('🔑 Geçici token oluşturuldu');
    } else {
      print('🔑 Mevcut token: ${token.substring(0, 20)}...');
    }

    final authProvider = context.read<AuthProvider>();

    try {
      final success = await authProvider.createProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        location: _locationController.text.trim(),
        avatarUrl: _selectedAvatarUrl,
      );

      AppLogger.info('Profil oluşturma sonucu: $success');

      if (success) {
        print('🎉 Profil oluşturma başarılı!');
        print('🏠 Ana sayfaya yönlendiriliyor...');
        AppLogger.info('Profil oluşturma başarılı, ana sayfaya yönlendiriliyor');
        
        // Backend'den gelen response'u kontrol et
        final authProvider = context.read<AuthProvider>();
        print('📋 AuthProvider response kontrol ediliyor...');
        
        if (mounted) {
          // Ana sayfaya yönlendir
          print('🔄 Navigator.pushReplacementNamed çağrılıyor...');
          Navigator.pushReplacementNamed(context, '/home');
          print('✅ Ana sayfaya yönlendirme tamamlandı');
        }
      } else {
        AppLogger.warning('Profil oluşturma başarısız');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Profil oluşturulamadı: ${authProvider.error ?? 'Bilinmeyen hata'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.error('Profil oluşturma hatası', e);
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
}
