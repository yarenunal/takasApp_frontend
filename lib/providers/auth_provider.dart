import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:convert' show base64Url;
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/logger.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  
  // OTP state yönetimi
  bool _otpSent = false;
  String? _pendingPhone;
  String? _backendOtp; // Backend'den gelen OTP kodunu sakla

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;
  bool get otpSent => _otpSent;
  String? get pendingPhone => _pendingPhone;
  String? get backendOtp => _backendOtp;

  // Constructor - Mevcut kullanıcıyı yükle
  AuthProvider() {
    _loadCurrentUser();
    _checkAndClearTempTokens();
  }

  /// Mevcut kullanıcıyı yükle
  Future<void> _loadCurrentUser() async {
    try {
      _currentUser = await AuthService.getCurrentUser();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// OTP gönder
  Future<bool> sendOtp(String phone) async {
    AppLogger.info('AuthProvider.sendOtp çağrıldı: $phone');
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      AppLogger.info('AuthService.sendOtp çağrılıyor...');
      final response = await AuthService.sendOtp(phone);
      AppLogger.info('AuthService.sendOtp tamamlandı: $response');
      
      // Backend OTP kodunu sakla
      if (response['otp'] != null) {
        _backendOtp = response['otp'];
        print('🔢 Backend OTP saklandı: $_backendOtp');
      }
      
      // OTP state'ini güncelle
      _otpSent = true;
      _pendingPhone = phone;
      
      _isLoading = false;
      notifyListeners();
      AppLogger.info('OTP gönderme başarılı, true döndürülüyor');
      return true;
    } catch (e) {
      AppLogger.error('OTP gönderme hatası', e);
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// OTP doğrula
  Future<bool> verifyOtp(String phone, String otp) async {
    print('🔐 AUTH PROVIDER: OTP doğrulama başlatıldı');
    print('📱 Telefon: $phone');
    print('🔢 OTP: $otp');
    
    AppLogger.info('AuthProvider.verifyOtp çağrıldı - Telefon: $phone, OTP: $otp');
    
    try {
      print('⏳ Loading state aktif ediliyor...');
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔄 AuthService.verifyOtp çağrılıyor...');
      AppLogger.info('AuthService.verifyOtp çağrılıyor...');
      final response = await AuthService.verifyOtp(phone, otp);
      print('✅ AuthService.verifyOtp tamamlandı');
      print('📋 Response: $response');
      AppLogger.info('AuthService.verifyOtp tamamlandı: $response');
      
      // Token kontrolü
      if (response['access_token'] != null) {
        print('🔑 Access token alındı: ${response['access_token'].toString().substring(0, 20)}...');
        AppLogger.info('Access token alındı');
      } else {
        print('⚠️ Response\'da access_token bulunamadı');
        AppLogger.warning('Response\'da access_token bulunamadı');
      }
      
      if (response['user'] != null) {
        print('👤 Kullanıcı bilgileri alındı, kaydediliyor...');
        AppLogger.info('Kullanıcı bilgileri alındı, kaydediliyor...');
        _currentUser = User.fromJson(response['user']);
        await AuthService.saveUser(_currentUser!);
        print('💾 Kullanıcı kaydedildi');
        AppLogger.info('Kullanıcı kaydedildi');
      } else {
        print('⚠️ Response\'da user bilgisi bulunamadı');
        AppLogger.warning('Response\'da user bilgisi bulunamadı');
      }
      
      print('⏳ Loading state kapatılıyor...');
      _isLoading = false;
      _error = null;
      notifyListeners();
      print('✅ OTP doğrulama başarılı, true döndürülüyor');
      AppLogger.info('OTP doğrulama başarılı, true döndürülüyor');
      return true;
    } catch (e) {
      print('💥 OTP doğrulama hatası: $e');
      AppLogger.error('OTP doğrulama hatası', e);
      _isLoading = false;
      _error = e.toString();
      print('⚠️ Hata mesajı: $_error');
      notifyListeners();
      print('❌ OTP doğrulama başarısız, false döndürülüyor');
      AppLogger.info('OTP doğrulama başarısız, false döndürülüyor');
      return false;
    }
  }

  /// Telefon ile giriş yap
  Future<bool> login(String phone) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await AuthService.login(phone);
      
      if (response['user'] != null) {
        _currentUser = User.fromJson(response['user']);
        await AuthService.saveUser(_currentUser!);
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Profil oluştur
  Future<bool> createProfile({
    required String firstName,
    required String lastName,
    required String location,
    String? avatarUrl,
  }) async {
    print('👤 AUTH PROVIDER: Profil oluşturma başlatıldı');
    print('📝 Ad: $firstName');
    print('📝 Soyad: $lastName');
    print('📍 Konum: $location');
    print('🖼️ Avatar: $avatarUrl');
    
    try {
      print('⏳ Loading state aktif ediliyor...');
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔄 AuthService.createProfile çağrılıyor...');
      final response = await AuthService.createProfile(
        firstName: firstName,
        lastName: lastName,
        location: location,
        avatarUrl: avatarUrl,
      );
      
      print('✅ AuthService.createProfile tamamlandı');
      print('📋 Response: $response');
      
      if (response['user'] != null) {
        print('👤 Kullanıcı bilgileri alındı, kaydediliyor...');
        _currentUser = User.fromJson(response['user']);
        await AuthService.saveUser(_currentUser!);
        print('💾 Kullanıcı kaydedildi');
      } else {
        print('⚠️ Response\'da user bilgisi bulunamadı');
      }
      
      // Backend'den gelen redirect bilgisini kontrol et
      print('📋 Backend response: $response');
      if (response['redirect'] != null) {
        print('🔄 Backend redirect: ${response['redirect']}');
      }
      if (response['status'] != null) {
        print('📊 Backend status: ${response['status']}');
      }
      
      // OTP state'ini temizle
      _otpSent = false;
      _pendingPhone = null;
      _backendOtp = null;
      print('🧹 OTP state temizlendi');
      
      print('⏳ Loading state kapatılıyor...');
      _isLoading = false;
      _error = null;
      notifyListeners();
      print('✅ Profil oluşturma başarılı, true döndürülüyor');
      return true;
    } catch (e) {
      print('💥 Profil oluşturma hatası: $e');
      _isLoading = false;
      _error = e.toString();
      print('⚠️ Hata mesajı: $_error');
      notifyListeners();
      print('❌ Profil oluşturma başarısız, false döndürülüyor');
      return false;
    }
  }

  /// Çıkış yap
  Future<void> logout() async {
    try {
      await AuthService.logout();
      _currentUser = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Hata mesajını temizle
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Token'ı yenile
  Future<bool> refreshToken() async {
    try {
      print('🔄 Token yenileniyor...');
      
      final refreshToken = await AuthService.getRefreshToken();
      if (refreshToken == null) {
        print('❌ Refresh token bulunamadı');
        return false;
      }
      
      final success = await AuthService.refreshAccessToken(refreshToken);
      if (success) {
        print('✅ Token başarıyla yenilendi');
        // Kullanıcı bilgilerini yeniden yükle
        await _loadCurrentUser();
        return true;
      } else {
        print('❌ Token yenilenemedi');
        return false;
      }
    } catch (e) {
      print('❌ Token yenileme hatası: $e');
      return false;
    }
  }

  /// Token'ın süresi dolmuş mu kontrol et
  Future<bool> isTokenExpired() async {
    try {
      final token = await AuthService.getAccessToken();
      if (token == null) return true;
      
      // JWT token'ı decode et ve expiration time'ı kontrol et
      final parts = token.split('.');
      if (parts.length != 3) return true;
      
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final resp = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(resp);
      
      final exp = payloadMap['exp'] as int?;
      if (exp == null) return true;
      
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();
      
      return now.isAfter(expiry);
    } catch (e) {
      print('❌ Token expiration kontrol hatası: $e');
      return true;
    }
  }
  
  /// Geçici token'ları kontrol et ve temizle
  Future<void> _checkAndClearTempTokens() async {
    try {
      await AuthService.clearTempTokens();
    } catch (e) {
      print('❌ Geçici token temizleme hatası: $e');
    }
  }
}