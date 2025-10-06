import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  // ===== TOKEN MANAGEMENT =====
  
  /// Access token'ı kaydet
  static Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  /// Access token'ı getir
  static Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  /// Refresh token'ı kaydet
  static Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: _refreshTokenKey, value: token);
  }

  /// Refresh token'ı getir
  static Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  /// Tüm token'ları sil
  static Future<void> clearTokens() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    print('🗑️ Tüm token\'lar temizlendi');
  }
  
  /// Geçici token'ları temizle
  static Future<void> clearTempTokens() async {
    final token = await getAccessToken();
    if (token != null && token.startsWith('temp_')) {
      print('🗑️ Geçici token tespit edildi, temizleniyor...');
      await clearTokens();
      print('✅ Geçici token temizlendi');
    }
  }

  // ===== USER DATA MANAGEMENT =====
  
  /// Kullanıcı verisini kaydet
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  /// Kullanıcı verisini getir
  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return User.fromJson(jsonDecode(userData));
    }
    return null;
  }

  /// Kullanıcı verisini sil
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // ===== AUTH OPERATIONS =====
  
  /// OTP gönder
  static Future<Map<String, dynamic>> sendOtp(String phone) async {
    return await ApiService.sendOtp(phone);
  }

  /// OTP doğrula
  static Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    print('🔄 AUTH SERVICE: OTP doğrulama başlatıldı');
    print('📱 Telefon: $phone');
    print('🔢 OTP: $otp');
    
    try {
      // Backend'den OTP doğrulama yap
      final response = await ApiService.verifyOtp(phone, otp);
      print('✅ ApiService.verifyOtp tamamlandı');
      print('📋 Response: $response');
      
      // Token varsa kaydet
      if (response['access_token'] != null) {
        print('🔑 Access token alındı, kaydediliyor...');
        await saveAccessToken(response['access_token']);
        await saveRefreshToken(response['refresh_token'] ?? '');
        print('💾 Gerçek token kaydedildi');
        return response;
      } else {
        print('❌ Response\'da access_token bulunamadı');
        print('🚨 Gerçek JWT token gerekli!');
        throw Exception('JWT token alınamadı. Lütfen tekrar deneyin.');
      }
    } catch (e) {
      print('💥 OTP doğrulama hatası: $e');
      print('❌ Geçici token oluşturulmayacak, gerçek JWT token gerekli');
      
      // Hata durumunda exception fırlat
      throw Exception('OTP doğrulama başarısız: $e');
    }
  }

  /// Telefon ile giriş yap
  static Future<Map<String, dynamic>> login(String phone) async {
    final response = await ApiService.login(phone);
    
    if (response['access_token'] != null) {
      await saveAccessToken(response['access_token']);
      await saveRefreshToken(response['refresh_token']);
      
      if (response['user'] != null) {
        final user = User.fromJson(response['user']);
        await saveUser(user);
      }
    }
    
    return response;
  }

  /// Profil oluştur
  static Future<Map<String, dynamic>> createProfile({
    required String firstName,
    required String lastName,
    required String location,
    String? avatarUrl,
  }) async {
    print('🔄 AUTH SERVICE: Profil oluşturma başlatıldı');
    print('📝 Ad: $firstName');
    print('📝 Soyad: $lastName');
    print('📍 Konum: $location');
    print('🖼️ Avatar: $avatarUrl');
    
    final token = await getAccessToken();
    if (token == null) {
      print('❌ Token bulunamadı');
      throw Exception('Token bulunamadı');
    }
    
    print('🔑 Token alındı: ${token.substring(0, 10)}...');

    print('🔄 ApiService.createProfile çağrılıyor...');
    final response = await ApiService.createProfile(
      token,
      firstName: firstName,
      lastName: lastName,
      location: location,
      avatarUrl: avatarUrl,
    );

    print('✅ ApiService.createProfile tamamlandı');
    print('📋 Response: $response');

    if (response['user'] != null) {
      print('👤 Kullanıcı bilgileri alındı, kaydediliyor...');
      final user = User.fromJson(response['user']);
      await saveUser(user);
      print('💾 Kullanıcı kaydedildi');
    } else {
      print('⚠️ Response\'da user bilgisi bulunamadı');
    }

    return response;
  }

  /// Çıkış yap
  static Future<void> logout() async {
    await clearTokens();
    await clearUser();
  }

  /// Kullanıcı giriş yapmış mı kontrol et
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }

  /// Mevcut kullanıcıyı getir
  static Future<User?> getCurrentUser() async {
    return await getUser();
  }
  
  /// JWT token kontrol et
  static Future<bool> hasValidToken() async {
    final token = await getAccessToken();
    if (token == null) return false;
    
    // Geçici token kontrolü
    if (token.startsWith('temp_')) {
      print('⚠️ Geçici token tespit edildi, gerçek JWT token gerekli');
      return false;
    }
    
    return true;
  }

  /// Access token'ı refresh token ile yenile
  static Future<bool> refreshAccessToken(String refreshToken) async {
    try {
      print('🔄 Access token yenileniyor...');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refresh_token': refreshToken,
        }),
      );

      print('📥 Response: ${response.statusCode}');
      print('📄 Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccessToken = data['access_token'];
        
        if (newAccessToken != null) {
          await saveAccessToken(newAccessToken);
          print('✅ Access token yenilendi');
          return true;
        }
      }
      
      print('❌ Access token yenilenemedi: ${response.statusCode}');
      return false;
    } catch (e) {
      print('❌ Token yenileme hatası: $e');
      return false;
    }
  }
}