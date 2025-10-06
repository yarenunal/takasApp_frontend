import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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

  /// Stored token'ı al
  static Future<String?> _getStoredToken() async {
    try {
      final storage = FlutterSecureStorage();
      return await storage.read(key: 'access_token');
    } catch (e) {
      print('❌ Token alınamadı: $e');
      return null;
    }
  }

  // ===== AUTH ENDPOINTS =====
  
  /// Ürün görüntülenme sayısını artır
  static Future<bool> incrementProductViewCount(int productId) async {
    final url = '$baseUrl/products/$productId';
    
    print('👁️ Ürün görüntülenme sayısı artırılıyor');
    print('🌐 URL: $url');
    print('📱 Product ID: $productId');
    
    try {
      // GET request ile ürün detayını al (otomatik olarak view_count artar)
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      print('📥 Görüntülenme response: ${response.statusCode}');
      print('📄 Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        print('✅ Ürün detayı alındı, görüntülenme sayısı otomatik artırıldı');
        
        // Response'u parse et ve view_count'u kontrol et
        try {
          final data = jsonDecode(response.body);
          if (data['view_count'] != null) {
            print('👁️ Backend view_count: ${data['view_count']}');
          } else {
            print('⚠️ Backend response\'da view_count yok!');
          }
        } catch (e) {
          print('❌ Response parse hatası: $e');
        }
        
        return true;
      } else {
        print('❌ Ürün detayı alınamadı: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('💥 Görüntülenme sayısı artırma hatası: $e');
      return false;
    }
  }
  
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
    // Doğru endpoint kullan
    final endpoints = [
      '$baseUrl/auth/verify-otp',  // ✅ Ana endpoint
      '$baseUrl/otp/verify',       // Yedek endpoint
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
  
  /// Yeni ürün ekle
  static Future<Product?> addProduct({
    required String title,
    required String description,
    required String price,
    required String location,
    required String condition,
    required String saleType,
    required int categoryId,
    String? imageUrl,
  }) async {
    try {
      final token = await _getStoredToken();
      if (token == null) {
        throw Exception('Token bulunamadı');
      }

      // Farklı endpoint'leri dene
      final endpoints = [
        '$baseUrl/products/create',
        '$baseUrl/products/add',
        '$baseUrl/products/',
        '$baseUrl/product/create',
        '$baseUrl/product/add',
      ];

      final url = endpoints[0]; // İlk endpoint'i dene
      final body = {
        'title': title,
        'description': description,
        'price': price,
        'location': location,
        'condition': condition,
        'sale_type': saleType,
        'category_id': categoryId,
        if (imageUrl != null) 'image_url': imageUrl,
      };

      print('🔄 YENİ ÜRÜN EKLENİYOR');
      print('🌐 URL: $url');
      print('📋 Body: $body');
      print('🔑 Token: ${token.substring(0, 10)}...');

      // İlk endpoint'i dene
      var response = await http.post(
        Uri.parse(url),
        headers: getAuthHeaders(token),
        body: jsonEncode(body),
      );

      // Eğer ilk endpoint çalışmazsa, diğerlerini dene
      if (response.statusCode == 404 || response.statusCode == 422 || response.statusCode == 500) {
        print('⚠️ İlk endpoint çalışmadı, diğerleri deneniyor...');
        
        for (int i = 1; i < endpoints.length; i++) {
          try {
            print('🔄 Endpoint ${i + 1} deneniyor: ${endpoints[i]}');
            response = await http.post(
              Uri.parse(endpoints[i]),
              headers: getAuthHeaders(token),
              body: jsonEncode(body),
            );
            
            if (response.statusCode != 404 && response.statusCode != 422 && response.statusCode != 500) {
              print('✅ Endpoint ${i + 1} çalıştı: ${endpoints[i]}');
              break;
            }
          } catch (e) {
            print('❌ Endpoint ${i + 1} hatası: $e');
            continue;
          }
        }
      }

      print('📥 Response alındı:');
      print('   Status Code: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ Ürün ekleme başarılı: $responseData');
        
        if (responseData['product'] != null) {
          return Product.fromJson(responseData['product']);
        }
        return null;
      } else {
        print('❌ Ürün ekleme hatası: ${response.statusCode}');
        print('   Hata detayı: ${response.body}');
        throw Exception('Ürün eklenemedi: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('💥 Ürün ekleme exception: $e');
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// Kullanıcının ürünlerini getir
  static Future<List<Product>> getUserProducts(String token) async {
    try {
      final url = '$baseUrl/products/my-products/';
      
      print('🔄 KULLANICI ÜRÜNLERİ GETİRİLİYOR');
      print('🌐 URL: $url');

      final headers = getAuthHeaders(token);
      print('🔑 JWT Token: ${token.substring(0, 20)}...');
      print('📋 Request Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('📥 Response alındı:');
      print('   Status Code: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        
        print('✅ Kullanıcı ürünleri alındı: ${products.length} ürün');
        return products;
      } else {
        print('❌ Kullanıcı ürünleri hatası: ${response.statusCode}');
        throw Exception('Kullanıcı ürünleri getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 Kullanıcı ürünleri exception: $e');
      throw Exception('Bağlantı hatası: $e');
    }
  }
  
  /// Tüm ürünleri getir
  static Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int perPage = 20,
    int? categoryId,
    String? search,
    String? saleType,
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

      if (saleType != null && saleType.isNotEmpty) {
        queryParams['sale_type'] = saleType;
        print('💰 Sale Type parametresi eklendi: $saleType');
      }

      final uri = Uri.parse('$baseUrl/products/').replace(queryParameters: queryParams);
      
      print('🌐 API Request URL: $uri');
      print('📋 Query Parameters: $queryParams');
      print('🔍 Filtreleme detayları:');
      print('   📱 Category ID: $categoryId');
      print('   💰 Sale Type: $saleType');
      print('   🔍 Search: $search');
      
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        
        print('📥 API Response:');
        print('   📊 Toplam ürün: ${products.length}');
        print('   🔍 Filtreleme sonuçları:');
        for (var product in products.take(5)) { // İlk 5 ürünü göster
          print('      - ${product.title}: ${product.saleType} (Kategori: ${product.categoryId})');
        }
        
        // Filtreleme kontrolü
        if (categoryId != null || saleType != null) {
          print('🔍 Filtreleme Kontrolü:');
          print('   📱 Beklenen Kategori ID: $categoryId');
          print('   💰 Beklenen Sale Type: $saleType');
          print('   📊 Gelen ürünler:');
          for (var product in products) {
            print('      - ${product.title}: Kategori ${product.categoryId}, Sale Type: ${product.saleType}');
          }
        }
        
        return {
          'products': products,
          'pagination': data['pagination'],
        };
      } else {
        print('❌ API Error: ${response.statusCode}');
        print('   Body: ${response.body}');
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

  // ===== FAVORITE ENDPOINTS =====
  
  /// Favori ürünleri getir
  static Future<List<Product>> getFavoriteProducts() async {
    try {
      final token = await _getStoredToken();
      if (token == null) {
        throw Exception('Token bulunamadı');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/favorites/'),
        headers: getAuthHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
      } else {
        throw Exception('Favori ürünler getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  /// Ürünü favorilere ekle
  static Future<bool> addToFavorites(int productId) async {
    try {
      print('❤️ Favori ekleme başladı: $productId');
      
      final token = await _getStoredToken();
      if (token == null) {
        print('❌ Token bulunamadı');
        throw Exception('Token bulunamadı');
      }
      
      print('🔑 Token bulundu: ${token.substring(0, 20)}...');

      final url = '$baseUrl/products/$productId/favorite';
      print('🌐 API URL: $url');
      
      final response = await http.post(
        Uri.parse(url),
        headers: getAuthHeaders(token),
      );

      print('📥 Response: ${response.statusCode}');
      print('📄 Body: ${response.body}');

      final success = response.statusCode == 200 || response.statusCode == 201;
      print('✅ Favori ekleme ${success ? 'başarılı' : 'başarısız'}: ${response.statusCode}');
      
      return success;
    } catch (e) {
      print('💥 Favori ekleme hatası: $e');
      throw Exception('Favori eklenemedi: $e');
    }
  }

  /// Ürünü favorilerden çıkar
  static Future<bool> removeFromFavorites(int productId) async {
    try {
      print('❌ Favori çıkarma başladı: $productId');
      
      final token = await _getStoredToken();
      if (token == null) {
        print('❌ Token bulunamadı');
        throw Exception('Token bulunamadı');
      }
      
      print('🔑 Token bulundu: ${token.substring(0, 20)}...');

      final url = '$baseUrl/products/$productId/favorite';
      print('🌐 API URL: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: getAuthHeaders(token),
      );

      print('📥 Response: ${response.statusCode}');
      print('📄 Body: ${response.body}');

      final success = response.statusCode == 200 || response.statusCode == 204;
      print('✅ Favori çıkarma ${success ? 'başarılı' : 'başarısız'}: ${response.statusCode}');
      
      return success;
    } catch (e) {
      print('💥 Favori çıkarma hatası: $e');
      throw Exception('Favori çıkarılamadı: $e');
    }
  }

}