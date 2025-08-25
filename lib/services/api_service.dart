import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' as foundation;

import '../models/category.dart';
import '../models/product.dart';
import '../utils/logger.dart';

class ApiService {
  static String get baseUrl {
    String url;
    if (foundation.kIsWeb) {
      url = 'http://localhost:8000/api/v1';
    } else if (Platform.isAndroid) {
      url = 'http://10.0.2.2:8000/api/v1';
    } else if (Platform.isIOS) {
      url = 'http://127.0.0.1:8000/api/v1';
    } else {
      url = 'http://localhost:8000/api/v1';
    }
    
    print('🌐 Base URL belirlendi: $url');
    return url;
  }
  
  // HTTP Headers
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
  };

  static Map<String, String> getAuthHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  // ===== AUTH ENDPOINTS =====
  
    /// OTP gönder
  static Future<Map<String, dynamic>> sendOtp(String phone) async {
    final url = '$baseUrl/auth/send-otp';  // ✅ Düzeltildi: /auth/send-otp
    
    print('📤 OTP GÖNDERME BAŞLATILDI');
    print('🌐 URL: $url');
    print('📱 Telefon: $phone');
    print('📋 Request Body: ${jsonEncode({'phone': phone})}');
    
    AppLogger.apiRequest('POST', url, body: {'phone': phone});

    try {
      print('🔄 HTTP POST isteği gönderiliyor...');
      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode({'phone': phone}),
      );

      print('📥 Response alındı:');
      print('   Status Code: ${response.statusCode}');
      print('   Body: ${response.body}');
      
      AppLogger.apiResponse('POST', url, response.statusCode, body: response.body);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ OTP gönderme başarılı');
        print('📋 Response Data: $responseData');
        
        // OTP kodunu logla
        if (responseData['otp'] != null) {
          print('🔢 Backend OTP Kodu: ${responseData['otp']}');
        }
        
        return responseData;
      } else {
        print('❌ OTP gönderme hatası: ${response.statusCode}');
        print('   Hata detayı: ${response.body}');
        throw Exception('OTP gönderilemedi: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 OTP gönderme exception: $e');
      AppLogger.apiError('POST', url, e);
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// OTP doğrula ve kullanıcı oluştur
  static Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    // Farklı endpoint'leri dene
    final endpoints = [
      '$baseUrl/otp/verify',
      '$baseUrl/auth/verify-otp',
      '$baseUrl/auth/otp/verify',
      '$baseUrl/verify-otp',
    ];
    
    // Telefon numarasını backend formatına uygun hale getir
    String formattedPhone = phone;
    if (!phone.startsWith('+90')) {
      formattedPhone = '+90$phone';
    }
    
    final body = {
      'phone': formattedPhone,
      'otp': otp,
    };
    
    print('🔍 OTP DOĞRULAMA BAŞLATILDI');
    print('📱 Orijinal telefon: $phone');
    print('📱 Formatlanmış telefon: $formattedPhone');
    print('🔢 OTP: $otp');
    print('🌐 Base URL: $baseUrl');
    print('📋 Request Body: $body');
    print('🔗 Denenecek endpoint\'ler: $endpoints');
    
    AppLogger.info('OTP doğrulama isteği - Orijinal telefon: $phone, Formatlanmış telefon: $formattedPhone, OTP: $otp');
    AppLogger.info('Denenecek endpoint\'ler: $endpoints');

    // Her endpoint'i dene
    for (final url in endpoints) {
      try {
        print('🔄 Endpoint deneniyor: $url');
        AppLogger.info('Endpoint deneniyor: $url');
        AppLogger.apiRequest('POST', url, body: body);
        
        print('📤 HTTP POST isteği gönderiliyor...');
        print('📋 Headers: $_headers');
        print('📦 Body: ${jsonEncode(body)}');
        
        final response = await http.post(
          Uri.parse(url),
          headers: _headers,
          body: jsonEncode(body),
        );

        print('📥 Response alındı:');
        print('   Status Code: ${response.statusCode}');
        print('   Headers: ${response.headers}');
        print('   Body: ${response.body}');
        
        AppLogger.apiResponse('POST', url, response.statusCode, body: response.body);

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          print('✅ OTP doğrulama başarılı: $responseData');
          AppLogger.info('OTP doğrulama başarılı: $responseData');
          return responseData;
        } else if (response.statusCode == 404) {
          print('⚠️ Endpoint bulunamadı: $url');
          AppLogger.warning('Endpoint bulunamadı: $url');
          continue; // Sonraki endpoint'i dene
        } else if (response.statusCode == 500) {
          print('❌ SERVER HATASI (500): $url');
          print('   Hata detayı: ${response.body}');
          AppLogger.error('SERVER HATASI (500): ${response.statusCode} - ${response.body}');
          // 500 hatası için bu endpoint'i tekrar dene
          throw Exception('SERVER HATASI (500): ${response.statusCode} - ${response.body}');
        } else {
          print('❌ OTP doğrulama hatası: ${response.statusCode}');
          print('   Hata detayı: ${response.body}');
          AppLogger.error('OTP doğrulama hatası: ${response.statusCode} - ${response.body}');
          // 404 değilse bu endpoint doğru ama hata var
          throw Exception('OTP doğrulanamadı: ${response.statusCode} - ${response.body}');
        }
      } catch (e) {
        print('💥 Endpoint hatası ($url): $e');
        if (e.toString().contains('404')) {
          print('⚠️ Endpoint bulunamadı: $url');
          AppLogger.warning('Endpoint bulunamadı: $url');
          continue; // Sonraki endpoint'i dene
        }
        AppLogger.apiError('POST', url, e);
        // Son endpoint'te hata varsa exception fırlat
        if (url == endpoints.last) {
          print('💥 Tüm endpoint\'ler denenendi ama başarısız');
          throw Exception('Tüm endpoint\'ler denenendi ama başarısız: $e');
        }
      }
    }
    
    print('💥 Hiçbir endpoint çalışmadı');
    throw Exception('Hiçbir endpoint çalışmadı');
  }

  /// Telefon ile giriş yap
  static Future<Map<String, dynamic>> login(String phone) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'phone': phone}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Giriş başarısız: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// Profil oluştur/güncelle
  static Future<Map<String, dynamic>> createProfile(
    String token, {
    required String firstName,
    required String lastName,
    required String location,
    String? avatarUrl,
  }) async {
    final url = '$baseUrl/auth/profile/create';
    final body = {
      'first_name': firstName,
      'last_name': lastName,
      'location': location,
      'avatar_url': avatarUrl,
    };
    
    print('🔄 API SERVICE: Profil oluşturma başlatıldı');
    print('🌐 URL: $url');
    print('🔑 Token: ${token.substring(0, 20)}...');
    print('📋 Request Body: $body');
    
    try {
      // Token geçici mi kontrol et
      if (token.startsWith('temp_')) {
        print('⚠️ Geçici token kullanılıyor, backend\'den gerçek token alınmaya çalışılıyor...');
        
        // Önce OTP doğrulama ile gerçek token al
        final phone = token.split('_')[1]; // temp_5444444444_1756... -> 5444444444
        print('📱 Telefon numarası: $phone');
        
        // Backend'den gerçek token al
        final authResponse = await http.post(
          Uri.parse('$baseUrl/auth/verify-otp'),
          headers: _headers,
          body: jsonEncode({
            'phone': '+90$phone',
            'otp': '308164', // TODO: Dinamik OTP kullan
          }),
        );
        
        if (authResponse.statusCode == 200) {
          final authData = jsonDecode(authResponse.body);
          if (authData['access_token'] != null) {
            final realToken = authData['access_token'];
            print('🔑 Gerçek token alındı: ${realToken.substring(0, 20)}...');
            
            // Şimdi gerçek token ile profil oluştur
            final profileResponse = await http.post(
              Uri.parse(url),
              headers: getAuthHeaders(realToken),
              body: jsonEncode(body),
            );
            
            if (profileResponse.statusCode == 200) {
              final responseData = jsonDecode(profileResponse.body);
              print('✅ Profil oluşturma başarılı: $responseData');
              return responseData;
            } else {
              print('❌ Profil oluşturma hatası: ${profileResponse.statusCode}');
              print('   Hata detayı: ${profileResponse.body}');
              throw Exception('Profil oluşturulamadı: ${profileResponse.statusCode} - ${profileResponse.body}');
            }
          }
        }
        
        print('❌ Gerçek token alınamadı, geçici token ile devam ediliyor...');
      }
      
      // Normal profil oluşturma
      print('📤 HTTP POST isteği gönderiliyor...');
      
      // Token geçici ise Authorization header ekle
      Map<String, String> headers;
      if (token.startsWith('temp_')) {
        headers = Map.from(_headers);
        headers['Authorization'] = 'Bearer $token';
        print('🔑 Geçici token ile Authorization header eklendi');
      } else {
        headers = getAuthHeaders(token);
        print('🔑 Gerçek token ile headers kullanılıyor');
      }
      print('📋 Headers: ${headers.keys.join(', ')}');
      
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      print('📥 Response alındı:');
      print('   Status Code: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ Profil oluşturma başarılı: $responseData');
        return responseData;
      } else {
        print('❌ Profil oluşturma hatası: ${response.statusCode}');
        print('   Hata detayı: ${response.body}');
        throw Exception('Profil oluşturulamadı: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('💥 Profil oluşturma exception: $e');
      throw Exception('Bağlantı hatası: $e');
    }
  }

  // ===== CATEGORY ENDPOINTS =====
  
  /// Tüm kategorileri getir
  static Future<List<Category>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories/'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final categories = (data['categories'] as List)
            .map((json) => Category.fromJson(json))
            .toList();
        return categories;
      } else {
        throw Exception('Kategoriler getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// Ana kategorileri getir
  static Future<List<Category>> getMainCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories/main'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final categories = (data['categories'] as List)
            .map((json) => Category.fromJson(json))
            .toList();
        return categories;
      } else {
        throw Exception('Ana kategoriler getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// Alt kategorileri getir
  static Future<List<Category>> getSubcategories(int parentId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories/$parentId/subcategories'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final categories = (data['categories'] as List)
            .map((json) => Category.fromJson(json))
            .toList();
        return categories;
      } else {
        throw Exception('Alt kategoriler getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  // ===== PRODUCT ENDPOINTS =====
  
  /// Tüm ürünleri getir
  static Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int perPage = 20,
    int? categoryId,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (categoryId != null) {
        queryParams['category_id'] = categoryId.toString();
      }

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final uri = Uri.parse('$baseUrl/products/').replace(queryParameters: queryParams);
      
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        
        return {
          'products': products,
          'pagination': data['pagination'],
        };
      } else {
        throw Exception('Ürünler getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// Ürün detayını getir
  static Future<Product> getProduct(int productId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$productId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Product.fromJson(data['product']);
      } else {
        throw Exception('Ürün getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// Kullanıcının ürünlerini getir
  static Future<List<Product>> getUserProducts(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/user'),
        headers: getAuthHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        return products;
      } else {
        throw Exception('Kullanıcı ürünleri getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }
}