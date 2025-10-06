import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/product_provider.dart';
import '../models/category.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  
  String _selectedCondition = 'Az Kullanılmış';
  String _selectedSaleType = 'Satış';
  Category? _selectedCategory;
  List<Category> _categories = [];
  
  // Fotoğraf ekleme
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isImageLoading = false;

  @override
  void initState() {
    super.initState();
    // Build sırasında değil, sonrasında kategorileri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategories();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      print('🔄 Kategoriler yükleniyor...');
      
      // CategoryProvider'dan kategorileri yükle
      final categoryProvider = context.read<CategoryProvider>();
      await categoryProvider.loadCategories();
      
      // Tüm kategorileri al
      final allCategories = categoryProvider.categories;
      print('📊 Toplam kategori: ${allCategories.length}');
      
      // Alt kategorileri filtrele (type == 'sub' olanlar)
      final subcategories = allCategories
          .where((cat) => cat.type == 'sub')
          .toList();
      
      print('📱 Alt kategoriler: ${subcategories.length}');
      for (var cat in subcategories) {
        print('   - ${cat.name} (ID: ${cat.id}, Type: ${cat.type})');
      }
      
      setState(() {
        _categories = subcategories;
        if (subcategories.isNotEmpty) {
          _selectedCategory = subcategories.first;
          print('✅ İlk kategori seçildi: ${_selectedCategory!.name}');
        } else {
          print('⚠️ Alt kategori bulunamadı!');
        }
      });
    } catch (e) {
      print('❌ Kategori yükleme hatası: $e');
      setState(() {
        _categories = [];
        _selectedCategory = null;
      });
    }
  }

  // Fotoğraf seçme (Galeriden)
  Future<void> _pickImage() async {
    try {
      setState(() {
        _isImageLoading = true;
      });

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _isImageLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Fotoğraf galeriden seçildi!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isImageLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isImageLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Fotoğraf seçilemedi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Fotoğraf çekme (Kameradan)
  Future<void> _takePhoto() async {
    try {
      setState(() {
        _isImageLoading = true;
      });

      // Kamera kontrolü yapılmıyor, doğrudan deneme yapılıyor

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _isImageLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📸 Fotoğraf kameradan çekildi!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isImageLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isImageLoading = false;
      });
      
      print('📸 Kamera hatası: $e');
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Kamera hatası: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  // Fotoğrafı kaldır
  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🗑️ Fotoğraf kaldırıldı'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün Ekle'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ürün Resmi Ekleme
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _selectedImage != null
                    ? Stack(
                        children: [
                          // Seçilen fotoğraf
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _selectedImage!,
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                          // Kaldır butonu
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.8),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                onPressed: _removeImage,
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ürün Fotoğrafı Ekle',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _isImageLoading ? null : _pickImage,
                                icon: _isImageLoading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.photo_library),
                                label: Text(_isImageLoading ? 'Yükleniyor...' : 'Galeriden Seç'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _isImageLoading ? null : _takePhoto,
                                icon: _isImageLoading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.camera_alt),
                                label: Text(_isImageLoading ? 'Yükleniyor...' : 'Kameradan Çek'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 24),

              // Ürün Başlığı
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Ürün Başlığı *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ürün başlığı gerekli';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Açıklama
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 16),

              // Kategori
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories.isEmpty
                    ? [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Kategoriler yükleniyor...'),
                        ),
                      ]
                    : _categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text('${category.icon} ${category.name}'),
                        );
                      }).toList(),
                onChanged: _categories.isEmpty ? null : (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                  print('✅ Kategori seçildi: ${value?.name} (ID: ${value?.id})');
                },
                validator: (value) {
                  if (value == null) {
                    return 'Kategori seçimi gerekli';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Durum
              DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  labelText: 'Durum *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Az Kullanılmış',
                  'İyi',
                  'Orta',
                  'Kötü',
                ].map((condition) {
                  return DropdownMenuItem(
                    value: condition,
                    child: Text(condition),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCondition = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Satış Tipi
              DropdownButtonFormField<String>(
                value: _selectedSaleType,
                decoration: const InputDecoration(
                  labelText: 'Satış Tipi *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Satış',
                  'Takas',
                  'Her İkisi',
                ].map((saleType) {
                  return DropdownMenuItem(
                    value: saleType,
                    child: Text(saleType),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedSaleType = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Fiyat
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Fiyat *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Fiyat gerekli';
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
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),

              const SizedBox(height: 32),

              // Ürün Ekle Butonu
              Consumer<AuthProvider>(
                builder: (context, auth, child) {
                  return ElevatedButton(
                    onPressed: auth.isLoading ? null : _addProduct,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
                            'Ürün Ekle',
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
    );
  }

  Future<void> _addProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen bir kategori seçin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final productProvider = context.read<ProductProvider>();
      
      // Fotoğraf yükleme (eğer seçildiyse)
      String? imageUrl;
      if (_selectedImage != null) {
        // TODO: Backend'e fotoğraf yükle ve URL al
        // Şimdilik test için local path kullan
        imageUrl = _selectedImage!.path;
        print('📸 Fotoğraf yüklenecek: ${_selectedImage!.path}');
        print('🖼️ Image URL: $imageUrl');
      }
      
      // sale_type'ı backend formatına çevir
      String backendSaleType;
      switch (_selectedSaleType) {
        case 'Satış':
          backendSaleType = 'sale';
          break;
        case 'Takas':
          backendSaleType = 'exchange';
          break;
        case 'Her İkisi':
          backendSaleType = 'both';
          break;
        default:
          backendSaleType = 'sale';
      }
      
      print('🔄 Sale Type Mapping:');
      print('   Frontend: $_selectedSaleType');
      print('   Backend: $backendSaleType');
      
      // Debug: Description kontrolü
      final description = _descriptionController.text.trim();
      print('📝 Description kontrolü:');
      print('   Orijinal: "${_descriptionController.text}"');
      print('   Trimmed: "$description"');
      print('   Boş mu: ${description.isEmpty}');
      
      final success = await productProvider.addProduct(
        title: _titleController.text.trim(),
        description: description.isEmpty ? 'Açıklama girilmedi' : description,
        price: _priceController.text.trim(),
        location: _locationController.text.trim(),
        condition: _selectedCondition,
        saleType: backendSaleType,
        categoryId: _selectedCategory!.id,
        imageUrl: imageUrl,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Ürün başarıyla eklendi!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Ana sayfaya dön
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Ürün eklenemedi: ${productProvider.error ?? 'Bilinmeyen hata'}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('💥 Hata: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}