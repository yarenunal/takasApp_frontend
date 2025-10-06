import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class FavoriteProvider extends ChangeNotifier {
  List<Product> _favoriteProducts = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Product> get favoriteProducts => _favoriteProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get favoriteCount => _favoriteProducts.length;

  /// Favori ürünleri yükle
  Future<void> loadFavoriteProducts() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final products = await ApiService.getFavoriteProducts();
      _favoriteProducts = products;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Ürünü favorilere ekle
  Future<bool> addToFavorites(int productId) async {
    try {
      final success = await ApiService.addToFavorites(productId);
      if (success) {
        // Ürünü favori listesine ekle
        final product = await ApiService.getProduct(productId);
        if (product != null) {
          // isFavorite field'ını true yap
          final favoriteProduct = Product(
            id: product.id,
            title: product.title,
            description: product.description,
            price: product.price,
            priceRange: product.priceRange,
            condition: product.condition,
            saleType: product.saleType,
            location: product.location,
            status: product.status,
            categoryId: product.categoryId,
            userId: product.userId,
            imageUrl: product.imageUrl,
            createdAt: product.createdAt,
            updatedAt: product.updatedAt,
            category: product.category,
            owner: product.owner,
            isFavorite: true,
          );
          
          if (!_favoriteProducts.any((p) => p.id == productId)) {
            _favoriteProducts.add(favoriteProduct);
            notifyListeners();
          }
        }
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Ürünü favorilerden çıkar
  Future<bool> removeFromFavorites(int productId) async {
    try {
      final success = await ApiService.removeFromFavorites(productId);
      if (success) {
        // Ürünü favori listesinden çıkar
        _favoriteProducts.removeWhere((p) => p.id == productId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Ürün favori mi kontrol et
  bool isFavorite(int productId) {
    return _favoriteProducts.any((p) => p.id == productId);
  }

  /// Favori durumunu toggle et
  Future<void> toggleFavorite(int productId) async {
    print('🔄 Favori toggle başladı: $productId');
    print('   📍 Mevcut favori durumu: ${isFavorite(productId)}');
    
    // Optimistic update - UI'ı hemen güncelle
    final wasFavorite = isFavorite(productId);
    if (wasFavorite) {
      // Favorilerden çıkar
      _favoriteProducts.removeWhere((p) => p.id == productId);
      notifyListeners();
      print('   🎨 Optimistic UI update: Favori çıkarıldı');
    } else {
      // Favorilere ekle (geçici olarak)
      final product = _getProductById(productId);
      if (product != null) {
        final favoriteProduct = Product(
          id: product.id,
          title: product.title,
          description: product.description,
          price: product.price,
          priceRange: product.priceRange,
          condition: product.condition,
          saleType: product.saleType,
          location: product.location,
          status: product.status,
          categoryId: product.categoryId,
          userId: product.userId,
          imageUrl: product.imageUrl,
          createdAt: product.createdAt,
          updatedAt: product.updatedAt,
          category: product.category,
          owner: product.owner,
          isFavorite: true,
        );
        _favoriteProducts.add(favoriteProduct);
        notifyListeners();
        print('   🎨 Optimistic UI update: Favori eklendi');
      }
    }
    
    try {
      if (wasFavorite) {
        print('   ❌ Favorilerden çıkarılıyor...');
        final success = await removeFromFavorites(productId);
        if (!success) {
          print('   ❌ Favori çıkarma başarısız');
          throw Exception('Favori çıkarma başarısız');
        }
      } else {
        print('   ❤️ Favorilere ekleniyor...');
        final success = await addToFavorites(productId);
        if (!success) {
          print('   ❌ Favori ekleme başarısız');
          throw Exception('Favori ekleme başarısız');
        }
      }
      
      print('   ✅ Favori toggle başarılı: $productId');
      print('   📍 Final favori durumu: ${isFavorite(productId)}');
    } catch (e) {
      print('   ❌ Favori toggle hatası: $e');
      
      // Hata durumunda optimistic update'i geri al
      if (wasFavorite) {
        // Favori eklenmeye çalışıldı ama başarısız, geri al
        final product = _getProductById(productId);
        if (product != null) {
          final favoriteProduct = Product(
            id: product.id,
            title: product.title,
            description: product.description,
            price: product.price,
            priceRange: product.priceRange,
            condition: product.condition,
            saleType: product.saleType,
            location: product.location,
            status: product.status,
            categoryId: product.categoryId,
            userId: product.userId,
            imageUrl: product.imageUrl,
            createdAt: product.createdAt,
            updatedAt: product.updatedAt,
            category: product.category,
            owner: product.owner,
            isFavorite: true,
          );
          _favoriteProducts.add(favoriteProduct);
        }
      } else {
        // Favori çıkarılmaya çalışıldı ama başarısız, geri al
        final product = _getProductById(productId);
        if (product != null) {
          final favoriteProduct = Product(
            id: product.id,
            title: product.title,
            description: product.description,
            price: product.price,
            priceRange: product.priceRange,
            condition: product.condition,
            saleType: product.saleType,
            location: product.location,
            status: product.status,
            categoryId: product.categoryId,
            userId: product.userId,
            imageUrl: product.imageUrl,
            createdAt: product.createdAt,
            updatedAt: product.updatedAt,
            category: product.category,
            owner: product.owner,
            isFavorite: true,
          );
          _favoriteProducts.removeWhere((p) => p.id == productId);
          _favoriteProducts.add(favoriteProduct);
        }
      }
      notifyListeners();
      print('   🔄 Optimistic update geri alındı');
      print('   📍 Final favori durumu: ${isFavorite(productId)}');
    }
  }

  /// ID'ye göre ürün bul (geçici placeholder)
  Product? _getProductById(int productId) {
    try {
      // Geçici olarak basit bir Product objesi oluştur
      // TODO: ProductProvider'dan gerçek ürün bilgilerini al
      final product = Product(
        id: productId,
        title: 'Ürün $productId',
        description: 'Açıklama',
        price: 0.0,
        priceRange: '0-100',
        condition: 'Yeni',
        saleType: 'sale',
        location: 'İstanbul',
        status: 'active',
        categoryId: 1,
        userId: 1,
        imageUrl: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        category: null,
        owner: null,
        isFavorite: false,
      );
      print('✅ Geçici ürün oluşturuldu: $productId');
      return product;
    } catch (e) {
      print('❌ Ürün oluşturulamadı: $productId - $e');
      return null;
    }
  }

  /// Hata mesajını temizle
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Favori listesini temizle
  void clearFavorites() {
    _favoriteProducts.clear();
    notifyListeners();
  }

  /// Favori durumlarını güncelle (sayfa yenilendiğinde)
  Future<void> updateFavoriteStatuses() async {
    try {
      print('🔄 Favori durumları güncelleniyor...');
      
      // Önce kaldırılacak ürünlerin ID'lerini topla
      final List<int> toRemove = [];
      
      // Mevcut favori ürünlerin durumunu kontrol et
      for (final product in _favoriteProducts) {
        try {
          // Her ürün için favori durumunu kontrol et
          final isStillFavorite = await _checkFavoriteStatus(product.id);
          if (!isStillFavorite) {
            // Artık favori değilse kaldırılacaklar listesine ekle
            toRemove.add(product.id);
            print('❌ Ürün favorilerden çıkarılacak: ${product.id}');
          }
        } catch (e) {
          print('⚠️ Ürün favori durumu kontrol edilemedi: ${product.id} - $e');
        }
      }
      
      // Şimdi güvenli bir şekilde ürünleri kaldır
      for (final productId in toRemove) {
        _favoriteProducts.removeWhere((p) => p.id == productId);
        print('❌ Ürün favorilerden çıkarıldı: $productId');
      }
      
      notifyListeners();
      print('✅ Favori durumları güncellendi. Toplam: ${_favoriteProducts.length}');
    } catch (e) {
      print('❌ Favori durumu güncelleme hatası: $e');
    }
  }

  /// Backend'den ürünün favori durumunu kontrol et
  Future<bool> _checkFavoriteStatus(int productId) async {
    try {
      // Token al
      final token = await AuthService.getAccessToken();
      if (token == null) {
        print('❌ Token bulunamadı');
        return false;
      }
      
      // Backend'den favori durumunu kontrol et
      // Bu endpoint backend'de mevcut olmalı
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/products/$productId/favorite/status'),
        headers: ApiService.getAuthHeaders(token),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['is_favorite'] ?? false;
      }
      
      return false;
    } catch (e) {
      print('⚠️ Favori durumu kontrol edilemedi: $e');
      return false;
    }
  }
}
