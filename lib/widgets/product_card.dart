import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../models/product.dart';
import '../providers/favorite_provider.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {


    return GestureDetector(
      onTap: onTap,
      child: Container(
        
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ürün Resmi - Kart boyutlarına göre optimize edildi
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: _buildProductImage(product),
                  ),
                  // Favori Butonu
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Consumer<FavoriteProvider>(
                      builder: (context, favoriteProvider, child) {
                        final isFavorite = favoriteProvider.isFavorite(product.id);
                        return GestureDetector(
                          onTap: () async {
                            print('🖤 Favori butonu tıklandı: ${product.id}');
                            
                            // Haptic feedback
                            HapticFeedback.lightImpact();
                            
                            // Optimistic UI update
                            final wasFavorite = isFavorite;
                            
                            // Favori durumunu değiştir
                            await favoriteProvider.toggleFavorite(product.id);
                            
                            // Sonucu kontrol et
                            final newIsFavorite = favoriteProvider.isFavorite(product.id);
                            
                            if (wasFavorite != newIsFavorite) {
                              print('✅ Favori durumu başarıyla değişti: $wasFavorite -> $newIsFavorite');
                            } else {
                              print('❌ Favori durumu değişmedi');
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isFavorite 
                                  ? Colors.red.withOpacity(0.9)
                                  : Colors.white.withOpacity(0.95),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: isFavorite 
                                      ? Colors.red.withOpacity(0.3)
                                      : Colors.black.withOpacity(0.15),
                                  spreadRadius: isFavorite ? 2 : 1,
                                  blurRadius: isFavorite ? 6 : 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                key: ValueKey(isFavorite),
                                size: 20,
                                color: isFavorite ? Colors.white : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Ürün Bilgileri
            Padding(
              padding: const EdgeInsets.all(6.0), // 8.0 -> 6.0
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Başlık
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 13, // 14 -> 13
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1), // 2 -> 1

                  // Fiyat
                  Text(
                    product.displayPrice,
                    style: const TextStyle(
                      fontSize: 15, // 16 -> 15
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 1), // 2 -> 1

                  // Satış Tipi Etiketi
                  if (product.saleType != null && product.saleType!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), // 6,2 -> 4,1
                      decoration: BoxDecoration(
                        color: _getSaleTypeColor(product.saleType!),
                        borderRadius: BorderRadius.circular(6), // 8 -> 6
                      ),
                      child: Text(
                        _getSaleTypeText(product.saleType!),
                        style: const TextStyle(
                          fontSize: 9, // 10 -> 9
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2), // 4 -> 2
                  ],

                  // Konum ve Görüntülenme Sayısı
                  if (product.location != null && product.location!.isNotEmpty) ...[
                    const SizedBox(height: 1), // Ek spacing ekle
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 12, // 14 -> 12
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            product.location!,
                            style: TextStyle(
                              fontSize: 10, // 11 -> 10
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  // Görüntülenme Sayısı
                  const SizedBox(height: 1),
                  Row(
                    children: [
                      Icon(
                        Icons.visibility,
                        size: 12,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${product.viewCount} görüntülenme',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Satış tipi rengini al
  Color _getSaleTypeColor(String saleType) {
    switch (saleType.toLowerCase()) {
      case 'sale':
        return Colors.green;
      case 'exchange':
        return Colors.orange;
      case 'both':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  // Satış tipi metnini al
  String _getSaleTypeText(String saleType) {
    switch (saleType.toLowerCase()) {
      case 'sale':
        return 'SATIŞ';
      case 'exchange':
        return 'TAKAS';
      case 'both':
        return 'HER İKİSİ';
      default:
        return saleType.toUpperCase();
    }
  }

  Widget _buildProductImage(Product product) {
    if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
      // Local file path kontrolü
      if (product.imageUrl!.startsWith('/')) {
        // Local file path - File widget kullan
        return Image.file(
          File(product.imageUrl!),
          fit: BoxFit.cover,
          width: 170,
          height: 120,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
        );
      } else {
        // Network URL - CachedNetworkImage kullan
        return CachedNetworkImage(
          imageUrl: product.imageUrl!,
          fit: BoxFit.cover,
          width: 170,
          height: 120,
          placeholder: (context, url) => _buildPlaceholderImage(),
          errorWidget: (context, url, error) => _buildPlaceholderImage(),
        );
      }
    } else {
      return _buildPlaceholderImage();
    }
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: double.infinity,
      color: Colors.grey.shade100,
      child: const Icon(
        Icons.image,
        size: 40,
        color: Colors.grey,
      ),
    );
  }
}