import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında favori ürünleri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });
  }

  /// Favori ürünleri yükle ve favori durumunu güncelle
  Future<void> _loadFavorites() async {
    try {
      final favoriteProvider = context.read<FavoriteProvider>();
      await favoriteProvider.loadFavoriteProducts();
      
      // Favori durumunu güncelle
      await favoriteProvider.updateFavoriteStatuses();
      
      print('✅ Favori ürünler yüklendi ve durumlar güncellendi');
    } catch (e) {
      print('❌ Favori yükleme hatası: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '❤️ Favorilerim',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              // Favori listesini yenile ve durumları güncelle
              await _loadFavorites();
            },
            icon: const Icon(Icons.refresh, color: Colors.blue),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFavorites,
        color: Colors.red,
        child: Consumer<FavoriteProvider>(
          builder: (context, favoriteProvider, child) {
            if (favoriteProvider.isLoading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Favoriler yükleniyor...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (favoriteProvider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Hata: ${favoriteProvider.error}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.red,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        favoriteProvider.clearError();
                        favoriteProvider.loadFavoriteProducts();
                      },
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              );
            }

            if (favoriteProvider.favoriteProducts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                                         const Icon(
                       Icons.favorite_border,
                       size: 64,
                       color: Colors.grey,
                     ),
                                         const SizedBox(height: 16),
                     const Text(
                       'Henüz favori ürününüz yok',
                       style: TextStyle(
                         fontSize: 20,
                         fontWeight: FontWeight.w600,
                         color: Colors.grey,
                       ),
                       textAlign: TextAlign.center,
                     ),
                     const SizedBox(height: 8),
                                         const Text(
                       'Beğendiğiniz ürünleri favorilere ekleyin',
                       style: TextStyle(
                         fontSize: 16,
                         color: Colors.grey,
                       ),
                                              textAlign: TextAlign.center,
                     ),
                     const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Ana sayfaya git
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                      icon: const Icon(Icons.home),
                      label: const Text('Ürünleri Keşfet'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Favori sayısı
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Colors.red.shade50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${favoriteProvider.favoriteCount} favori ürün',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Favori ürünler listesi
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: favoriteProvider.favoriteProducts.length,
                    itemBuilder: (context, index) {
                      final product = favoriteProvider.favoriteProducts[index];
                      return ProductCard(
                        product: product,
                        onTap: () {
                          // Ürün detay sayfasına git
                          Navigator.pushNamed(
                            context,
                            '/product-detail',
                            arguments: product,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
