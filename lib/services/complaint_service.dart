import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/complaint.dart';
import 'auth_service.dart';

class ComplaintService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  /// Şikayet gönder
  static Future<bool> submitComplaint({
    required int productId,
    required int sellerId,
    required String reason,
    required String description,
  }) async {
    try {
      var token = await AuthService.getAccessToken();
      if (token == null) {
        throw Exception('Token bulunamadı');
      }

      // Token süresini kontrol et ve gerekirse yenile
      if (await _isTokenExpired(token)) {
        print('🔄 Token süresi dolmuş, yenileniyor...');
        final refreshToken = await AuthService.getRefreshToken();
        if (refreshToken != null) {
          final success = await AuthService.refreshAccessToken(refreshToken);
          if (success) {
            token = await AuthService.getAccessToken();
            print('✅ Token yenilendi');
          } else {
            throw Exception('Token yenilenemedi');
          }
        } else {
          throw Exception('Refresh token bulunamadı');
        }
      }

      final response = await http.post(
        Uri.parse('$baseUrl/complaints/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'product_id': productId,
          'seller_id': sellerId,
          'reason': reason,
          'description': description,
        }),
      );

      print('📝 Şikayet gönderme response: ${response.statusCode}');
      print('📄 Şikayet response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Şikayet başarıyla gönderildi');
        return true;
      } else {
        print('❌ Şikayet gönderilemedi: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('💥 Şikayet gönderme hatası: $e');
      return false;
    }
  }

  /// Token süresini kontrol et
  static Future<bool> _isTokenExpired(String token) async {
    try {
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
      print('❌ Token süre kontrolü hatası: $e');
      return true;
    }
  }

  /// Kullanıcının şikayetlerini getir
  static Future<List<Complaint>> getUserComplaints() async {
    try {
      var token = await AuthService.getAccessToken();
      if (token == null) {
        throw Exception('Token bulunamadı');
      }

      // Token süresini kontrol et ve gerekirse yenile
      if (await _isTokenExpired(token)) {
        print('🔄 Token süresi dolmuş, yenileniyor...');
        final refreshToken = await AuthService.getRefreshToken();
        if (refreshToken != null) {
          final success = await AuthService.refreshAccessToken(refreshToken);
          if (success) {
            token = await AuthService.getAccessToken();
            print('✅ Token yenilendi');
          } else {
            throw Exception('Token yenilenemedi');
          }
        } else {
          throw Exception('Refresh token bulunamadı');
        }
      }

      final response = await http.get(
        Uri.parse('$baseUrl/complaints/my-complaints'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> complaints = responseData['complaints'] ?? [];
        print('📊 Şikayet response: $responseData');
        print('📋 Şikayetler: $complaints');
        return complaints.map((json) => Complaint.fromJson(json)).toList();
      } else {
        print('❌ Şikayetler getirilemedi: ${response.statusCode}');
        print('📄 Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('💥 Şikayet getirme hatası: $e');
      return [];
    }
  }

  /// Şikayet durumunu güncelle
  static Future<bool> updateComplaintStatus({
    required int complaintId,
    required String status,
  }) async {
    try {
      final token = await AuthService.getAccessToken();
      if (token == null) {
        throw Exception('Token bulunamadı');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/complaints/$complaintId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'status': status,
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Şikayet durumu güncellendi');
        return true;
      } else {
        print('❌ Şikayet durumu güncellenemedi: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('💥 Şikayet durumu güncelleme hatası: $e');
      return false;
    }
  }
}
