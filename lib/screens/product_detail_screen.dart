import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';
import '../models/user.dart';
import '../widgets/complaint_button.dart';
import '../services/api_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product? product;

  const ProductDetailScreen({
    super.key,
    this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _localViewCount = 0;
  
  @override
  void initState() {
    super.initState();
    // Local view count'u başlat
    _localViewCount = widget.product?.viewCount ?? 0;
    // Ürün görüntülendiğinde sayacı artır
    _incrementViewCount();
  }

    // Kullanıcının bu ürünü daha önce görüntüleyip görüntülemediğini kontrol et
  Future<bool> _hasUserViewedProduct(int productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final viewedProducts = prefs.getStringList('viewed_products_$productId') ?? [];
      final currentUserId = await _getCurrentUserId();
      
      if (currentUserId != null) {
        return viewedProducts.contains(currentUserId.toString());
      }
      return false;
    } catch (e) {
      print('❌ Görüntülenme kontrol hatası: $e');
      return false;
    }
  }

  // Kullanıcının bu ürünü görüntülediğini kaydet
  Future<void> _markProductAsViewed(int productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final viewedProducts = prefs.getStringList('viewed_products_$productId') ?? [];
      final currentUserId = await _getCurrentUserId();
      
      if (currentUserId != null && !viewedProducts.contains(currentUserId.toString())) {
        viewedProducts.add(currentUserId.toString());
        await prefs.setStringList('viewed_products_$productId', viewedProducts);
        print('✅ Ürün görüntüleme kaydedildi: Kullanıcı $currentUserId, Ürün $productId');
      }
    } catch (e) {
      print('❌ Görüntülenme kaydetme hatası: $e');
    }
  }

  // Mevcut kullanıcı ID'sini al
  Future<int?> _getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('user_data');
      if (userData != null) {
        final userMap = jsonDecode(userData);
        return userMap['id'];
      }
      return null;
    } catch (e) {
      print('❌ Kullanıcı ID alma hatası: $e');
      return null;
    }
  }

  // Görüntülenme sayısını artır
  Future<void> _incrementViewCount() async {
    if (widget.product != null) {
      try {
        print('👁️ Ürün görüntülendi: ${widget.product!.title}');
        print('📊 Görüntülenme kontrolü yapılıyor...');

        // Kullanıcı bu ürünü daha önce görüntüledi mi?
        final hasViewed = await _hasUserViewedProduct(widget.product!.id);
        
        if (hasViewed) {
          print('👤 Kullanıcı bu ürünü daha önce görüntülemiş, sayı artırılmıyor');
          return;
        }

        print('🆕 İlk kez görüntüleniyor, sayı artırılıyor...');

        // Backend'e görüntülenme sayısını artır
        final success = await ApiService.incrementProductViewCount(widget.product!.id);
        
        if (success) {
          print('✅ Görüntülenme sayısı başarıyla artırıldı!');
          // Kullanıcının görüntülediğini kaydet
          await _markProductAsViewed(widget.product!.id);
          // Local counter'ı artır
          setState(() {
            _localViewCount++;
          });
        } else {
          print('❌ Görüntülenme sayısı artırılamadı! (Backend hatası)');
          // Yine de kullanıcının görüntülediğini kaydet
          await _markProductAsViewed(widget.product!.id);
          // Local counter'ı artır (UI için)
          setState(() {
            _localViewCount++;
          });
          // Kullanıcıya bilgi ver (opsiyonel)
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('⚠️ Görüntülenme sayısı güncellenemedi'),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 2),
              ),
            );
          }
        }

      } catch (e) {
        print('❌ Görüntülenme sayısı artırma hatası: $e');
        // Hata durumunda da kullanıcıya bilgi ver
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Hata: $e'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Debug bilgileri
    print('🔍 Product Detail Screen - Debug Bilgileri:');
    print('   📱 Product: ${widget.product?.title ?? 'NULL'}');
    print('   🖼️ Image URL: ${widget.product?.imageUrl ?? 'NULL'}');
    print('   🏷️ Category: ${widget.product?.category?.name ?? 'NULL'}');
    print('   👤 Owner: ${widget.product?.owner?.fullName ?? 'NULL'}');
    
    if (widget.product == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ürün Detayı'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              SizedBox(height: 16),
              Text(
                'Ürün bulunamadı',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.product!.title.length > 25
              ? '${widget.product!.title.substring(0, 25)}...'
              : widget.product!.title,
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Favorilere eklendi ❤️'),
                  backgroundColor: Colors.pink,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Paylaşıldı 📤'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ürün Resmi
            _buildProductImage(),
            const SizedBox(height: 20),

            // Başlık ve Fiyat
            _buildTitleAndPriceCard(),
            const SizedBox(height: 20),

            // Ürün Bilgileri
            _buildProductInfoCard(),
            const SizedBox(height: 20),

            // Açıklama Kartı
            if (widget.product!.description != null && widget.product!.description!.isNotEmpty) ...[
              _buildDescriptionCard(),
              const SizedBox(height: 20),
            ],

            // Satıcı Bilgileri Kartı
            if (widget.product!.owner != null) ...[
              _buildSellerInfoCard(),
              const SizedBox(height: 20),
            ],

            // Alt boşluk
            const SizedBox(height: 100),

            // Alt Butonlar
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Satın alma talebi gönderildi 🛒'),
                            backgroundColor: Colors.blue,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Satın Al',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Takas talebi gönderildi 🔄'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Takas Talep Et',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Şikayet Butonu - En alta eklendi
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              child: ComplaintButton(product: widget.product!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    print('🖼️ Görsel yükleniyor: ${widget.product!.imageUrl}');
    
    if (widget.product!.imageUrl != null && widget.product!.imageUrl!.isNotEmpty) {
      return Container(
        width: double.infinity,
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: widget.product!.imageUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey.shade200,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.blue),
                    SizedBox(height: 16),
                    Text(
                      'Resim yükleniyor...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey.shade200,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_not_supported,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Resim bulunamadı',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        height: 300,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image,
                size: 64,
                color: Colors.grey,
              ),
              SizedBox(height: 16),
              Text(
                'Resim bulunamadı',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildTitleAndPriceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.product!.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blue.shade200,
                    width: 1,
                  ),
                ),
                child: Text(
                  widget.product!.displayPrice,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(widget.product!.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getStatusColor(widget.product!.status),
                    width: 1,
                  ),
                ),
                child: Text(
                  widget.product!.status ?? 'Aktif',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(widget.product!.status),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.blue.shade600,
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Ürün Bilgileri',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoRow('🔄 Durum', widget.product!.condition ?? 'Belirtilmemiş'),
          _buildInfoRow('💰 Satış Tipi', _getSaleTypeDisplayText(widget.product!.saleType)),
          _buildInfoRow('📍 Konum', widget.product!.location ?? 'Belirtilmemiş'),
          _buildInfoRow('👁️ Görüntülenme', '$_localViewCount kez'),
          if (widget.product!.category != null)
            _buildInfoRow('🏷️ Kategori', widget.product!.category!.name),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description,
                color: Colors.blue.shade600,
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Açıklama',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            widget.product!.description!,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_outline,
                color: Colors.blue.shade600,
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Satıcı Bilgileri',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: (widget.product!.owner?.avatarUrl != null && 
                                 widget.product!.owner!.avatarUrl!.isNotEmpty &&
                                 widget.product!.owner!.avatarUrl != 'https://example.com/avatar.jpg')
                    ? NetworkImage(widget.product!.owner!.avatarUrl!)
                    : null,
                backgroundColor: Colors.blue.shade100,
                child: (widget.product!.owner?.avatarUrl == null || 
                       widget.product!.owner!.avatarUrl!.isEmpty ||
                       widget.product!.owner!.avatarUrl == 'https://example.com/avatar.jpg')
                    ? Icon(
                        Icons.person,
                        size: 30,
                        color: Colors.blue.shade600,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product!.owner!.fullName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.product!.owner!.rating.toStringAsFixed(1)} Puan',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Telefon bilgisi eklendi
          if (widget.product!.owner?.phone != null && widget.product!.owner!.phone!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.phone,
                    color: Colors.green.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Telefon',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          widget.product!.owner!.phone!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      try {
                        // Telefon numarasını clipboard'a kopyala
                        await Clipboard.setData(ClipboardData(text: widget.product!.owner!.phone!));
                        
                        // Haptic feedback
                        HapticFeedback.lightImpact();
                        
                        // Başarı mesajı göster
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('📱 Telefon numarası kopyalandı: ${widget.product!.owner!.phone}'),
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      } catch (e) {
                        print('❌ Telefon kopyalama hatası: $e');
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('❌ Telefon numarası kopyalanamadı'),
                              backgroundColor: Colors.red,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    },
                    icon: Icon(
                      Icons.copy,
                      color: Colors.green.shade600,
                      size: 20,
                    ),
                    tooltip: 'Telefon numarasını kopyala',
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }



  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'aktif':
        return Colors.green;
      case 'pasif':
        return Colors.red;
      case 'satıldı':
        return Colors.orange;
      case 'rezerve':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  // Satış tipi display metnini al
  String _getSaleTypeDisplayText(String? saleType) {
    if (saleType == null || saleType.isEmpty) {
      return 'Belirtilmemiş';
    }
    
    switch (saleType.toLowerCase()) {
      case 'sale':
        return 'Sadece Satış';
      case 'exchange':
        return 'Sadece Takas';
      case 'both':
        return 'Hem Satış Hem Takas';
      default:
        return saleType;
    }
  }
}