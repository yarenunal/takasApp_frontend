import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> _userProducts = [];
  bool _isLoading = false;
  String? _error;
  
  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalProducts = 0;
  bool _hasMore = true;

  // Filters
  int? _selectedCategoryId;
  String? _searchQuery;
  String? _selectedSaleType;

  // Getters
  List<Product> get products => _products;
  List<Product> get userProducts => _userProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalProducts => _totalProducts;
  bool get hasMore => _hasMore;
  int? get selectedCategoryId => _selectedCategoryId;
  String? get searchQuery => _searchQuery;
  String? get selectedSaleType => _selectedSaleType;

  // Constructor
  ProductProvider() {
    loadProducts();
  }

  /// Ürünleri yükle
  Future<void> loadProducts({bool refresh = false}) async {
    try {
      if (refresh) {
        _currentPage = 1;
        _products.clear();
      }

      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔍 ProductProvider - Filtreleme parametreleri:');
      print('   📱 Kategori ID: $_selectedCategoryId');
      print('   💰 Satış Tipi: $_selectedSaleType');
      print('   🔍 Arama: $_searchQuery');
      print('   📄 Sayfa: $_currentPage');
      
      final result = await ApiService.getProducts(
        page: _currentPage,
        categoryId: _selectedCategoryId,
        search: _searchQuery,
        saleType: _selectedSaleType,
      );

      final newProducts = result['products'] as List<Product>;
      final pagination = result['pagination'] as Map<String, dynamic>;

      if (refresh) {
        _products = newProducts;
      } else {
        _products.addAll(newProducts);
      }

      _totalPages = pagination['pages'] ?? 1;
      _totalProducts = pagination['total'] ?? 0;
      _hasMore = pagination['has_next'] ?? false;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Sonraki sayfayı yükle
  Future<void> loadNextPage() async {
    if (_hasMore && !_isLoading) {
      _currentPage++;
      await loadProducts();
    }
  }

  /// Kategori filtrele
  Future<void> filterByCategory(int? categoryId) async {
    _selectedCategoryId = categoryId;
    _currentPage = 1;
    await loadProducts(refresh: true);
  }

  /// Satış tipine göre filtrele
  Future<void> filterBySaleType(String? saleType) async {
    _selectedSaleType = saleType;
    _currentPage = 1;
    await loadProducts(refresh: true);
  }

  /// Tek seferde kategori ve satış tipine göre filtrele
  Future<void> filterProducts({
    int? categoryId,
    String? saleType,
  }) async {
    print('🔍 ProductProvider.filterProducts çağrıldı:');
    print('   📱 Kategori ID: $categoryId');
    print('   💰 Satış Tipi: $saleType');
    
    _selectedCategoryId = categoryId;
    _selectedSaleType = saleType;
    _currentPage = 1;
    
    print('🔍 Filtreleme parametreleri güncellendi:');
    print('   📱 _selectedCategoryId: $_selectedCategoryId');
    print('   💰 _selectedSaleType: $_selectedSaleType');
    
    await loadProducts(refresh: true);
  }

  /// Arama yap
  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    _currentPage = 1;
    await loadProducts(refresh: true);
  }

  /// Aramayı temizle
  Future<void> clearSearch() async {
    _searchQuery = null;
    _currentPage = 1;
    await loadProducts(refresh: true);
  }

  /// Arama yap
  Future<void> search(String query) async {
    _searchQuery = query.isEmpty ? null : query;
    _currentPage = 1;
    await loadProducts(refresh: true);
  }

  /// Kullanıcının ürünlerini yükle
  Future<void> loadUserProducts(String token) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _userProducts = await ApiService.getUserProducts(token);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Ürün detayını getir
  Future<Product?> getProduct(int productId) async {
    try {
      return await ApiService.getProduct(productId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Filtreleri temizle
  void clearFilters() {
    _selectedCategoryId = null;
    _searchQuery = null;
    _selectedSaleType = null;
    _currentPage = 1;
    loadProducts(refresh: true);
  }

  /// Hata mesajını temizle
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Ürünleri yenile
  Future<void> refresh() async {
    await loadProducts(refresh: true);
  }

  /// Yeni ürün ekle
  Future<bool> addProduct({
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
      _isLoading = true;
      _error = null;
      notifyListeners();

      final newProduct = await ApiService.addProduct(
        title: title,
        description: description,
        price: price,
        location: location,
        condition: condition,
        saleType: saleType,
        categoryId: categoryId,
        imageUrl: imageUrl,
      );

      if (newProduct != null) {
        // Yeni ürünü listelerin başına ekle
        _products.insert(0, newProduct);
        _userProducts.insert(0, newProduct);
        
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Kullanıcının ürünlerini yenile
  Future<void> refreshUserProducts() async {
    try {
      // Gerçek token'ı al
      final storage = FlutterSecureStorage();
      final token = await storage.read(key: 'access_token');
      
      if (token != null) {
        await loadUserProducts(token);
      } else {
        print('❌ Token bulunamadı, kullanıcı ürünleri yenilenemiyor');
      }
    } catch (e) {
      print('❌ Kullanıcı ürünleri yenilenirken hata: $e');
    }
  }
}