import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];
  List<Category> _mainCategories = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Category> get categories => _categories;
  List<Category> get mainCategories => _mainCategories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Constructor - Kategorileri yükle
  CategoryProvider() {
    loadCategories();
  }

  /// Tüm kategorileri yükle
  Future<void> loadCategories() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _categories = await ApiService.getCategories();
      
      // Alt kategorileri (subcategories) düz listeye çıkar
      List<Category> allSubcategories = [];
      for (var category in _categories) {
        if (category.subcategories.isNotEmpty) {
          allSubcategories.addAll(category.subcategories);
        }
      }
      
      // Alt kategorileri ana listeye ekle
      _categories.addAll(allSubcategories);
      
      _mainCategories = _categories.where((cat) => cat.type == 'main').toList();
      
      print('📊 Kategoriler yüklendi:');
      print('   📱 Ana kategoriler: ${_mainCategories.length}');
      print('   📱 Alt kategoriler: ${allSubcategories.length}');
      print('   📱 Toplam: ${_categories.length}');
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Ana kategorileri yükle
  Future<void> loadMainCategories() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _mainCategories = await ApiService.getMainCategories();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Alt kategorileri getir
  Future<List<Category>> getSubcategories(int parentId) async {
    try {
      return await ApiService.getSubcategories(parentId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Kategori ID'sine göre kategori bul
  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Hata mesajını temizle
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Kategorileri yenile
  Future<void> refresh() async {
    await loadCategories();
  }
}