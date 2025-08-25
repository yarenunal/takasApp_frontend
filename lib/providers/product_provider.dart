import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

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

      final result = await ApiService.getProducts(
        page: _currentPage,
        categoryId: _selectedCategoryId,
        search: _searchQuery,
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
}