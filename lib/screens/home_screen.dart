import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/product_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/category.dart';
import '../widgets/product_card.dart';
import '../widgets/search_bar.dart' as app_search;
import '../screens/favorites_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  
  @override
  void initState() {
    super.initState();
    
    // Kategorileri ve ürünleri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadMainCategories();
      context.read<ProductProvider>().loadProducts();
      // Favori ürünleri yükle
      context.read<FavoriteProvider>().loadFavoriteProducts();
      // Kullanıcının ürünlerini de yükle
      _loadUserProducts();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Kullanıcının ürünlerini yükle
  Future<void> _loadUserProducts() async {
    try {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser != null) {
        // Gerçek token'ı al
        final storage = FlutterSecureStorage();
        final token = await storage.read(key: 'access_token');
        
        if (token != null) {
          print('🔑 Token bulundu, kullanıcı ürünleri yükleniyor...');
          print('🔑 Token: ${token.substring(0, 20)}...');
          await context.read<ProductProvider>().loadUserProducts(token);
        } else {
          print('❌ Token bulunamadı, kullanıcı ürünleri yüklenemiyor');
        }
      }
    } catch (e) {
      print('❌ Kullanıcı ürünleri yüklenemedi: $e');
    }
  }

  // Kategoriler menüsünü göster
  void _showCategoriesMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık ve kapatma butonu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📱 Kategoriler',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Sabit kategoriler
            Container(
              constraints: const BoxConstraints(maxHeight: 400),
              child: Column(
                children: [
                  // Tümü kategorisi
                  _buildCategoryCard(
                    context,
                    icon: Icons.all_inclusive,
                    title: 'Tümü',
                    subtitle: 'Tüm kategorilerdeki ürünler',
                    color: Colors.grey,
                    onTap: () {
                      Navigator.pop(context);
                      _showSaleTypeSelection('Tümü');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.phone_android,
                    title: 'Elektronik',
                    subtitle: 'Telefon, bilgisayar, tablet ve diğer elektronik ürünler',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.pop(context);
                      _showSaleTypeSelection('Elektronik');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.chair,
                    title: 'Mobilya',
                    subtitle: 'Ev ve ofis mobilyaları',
                    color: Colors.brown,
                    onTap: () {
                      Navigator.pop(context);
                      _showSaleTypeSelection('Mobilya');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.checkroom,
                    title: 'Giyim',
                    subtitle: 'Kadın, erkek ve çocuk giyim ürünleri',
                    color: Colors.purple,
                    onTap: () {
                      Navigator.pop(context);
                      _showSaleTypeSelection('Giyim');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.sports_soccer,
                    title: 'Spor',
                    subtitle: 'Spor ekipmanları ve malzemeleri',
                    color: Colors.green,
                    onTap: () {
                      Navigator.pop(context);
                      _showSaleTypeSelection('Spor');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.book,
                    title: 'Kitap',
                    subtitle: 'Roman, ders kitabı ve diğer kitaplar',
                    color: Colors.orange,
                    onTap: () {
                      Navigator.pop(context);
                      _showSaleTypeSelection('Kitap');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  // Satış tipi seçim modal'ını göster
  void _showSaleTypeSelection(String categoryName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık ve kapatma butonu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '📱 $categoryName',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Satış tipi seçenekleri
            _buildSaleTypeCard(
              context,
              icon: Icons.sell,
              title: 'Sadece Satış',
              subtitle: 'Sadece satılık ürünler',
              color: Colors.green,
              onTap: () {
                Navigator.pop(context);
                _filterProductsByCategory(categoryName, 'satış');
              },
            ),
            const SizedBox(height: 12),
            
            _buildSaleTypeCard(
              context,
              icon: Icons.swap_horiz,
              title: 'Sadece Takas',
              subtitle: 'Sadece takas edilebilir ürünler',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                _filterProductsByCategory(categoryName, 'takas');
              },
            ),
            const SizedBox(height: 12),
            
            _buildSaleTypeCard(
              context,
              icon: Icons.all_inclusive,
              title: 'Her İkisi',
              subtitle: 'Hem satış hem takas ürünleri',
              color: Colors.purple,
              onTap: () {
                Navigator.pop(context);
                _filterProductsByCategory(categoryName, 'her ikisi');
              },
            ),
          ],
        ),
      ),
    );
  }

  // Satış tipi kartı
  Widget _buildSaleTypeCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: color.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // Kategori filtreleme
  void _filterProductsByCategory(String categoryName, [String? filterType]) {
    print('🔍 Kategori filtreleniyor: $categoryName - $filterType');

    int? categoryId;
    if (categoryName != 'Tümü') {
      switch (categoryName.toLowerCase()) {
        case 'elektronik':
          categoryId = 1;
          break;
        case 'mobilya':
          categoryId = 2;
          break;
        case 'giyim':
          categoryId = 3;
          break;
        case 'spor':
          categoryId = 4;
          break;
        case 'kitap':
          categoryId = 5;
          break;
        default:
          categoryId = null;
          print('⚠️ Bilinmeyen kategori: $categoryName');
      }
    }

    String? saleType;
    if (filterType != null) {
      switch (filterType.toLowerCase()) {
        case 'satış':
        case 'sadece satış':
          saleType = 'sale';
          break;
        case 'takas':
        case 'sadece takas':
          saleType = 'exchange';
          break;
        case 'her ikisi':
        case 'hem satış hem takas':
          saleType = 'both';
          break;
        default:
          print('⚠️ Bilinmeyen satış tipi: $filterType');
          saleType = null;
      }
    }

    print('🔍 Filtreleme parametreleri:');
    print('   📱 Kategori: $categoryName (ID: $categoryId)');
    print('   💰 Satış Tipi: $filterType → $saleType');

    // Tek seferde filtreleme yap
    context.read<ProductProvider>().filterProducts(
      categoryId: categoryId,
      saleType: saleType,
    );
    
    print('✅ Filtreleme tamamlandı: $categoryName - $filterType');
    print('   📱 Kategori ID: $categoryId');
    print('   💰 Satış Tipi: $saleType');
  }

  // Kategori seçenekleri menüsü
  void _showCategoryOptions(BuildContext context, String categoryName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık
            Text(
              '📱 $categoryName',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 20),
            
            // Seçenekler
            _buildCategoryOption(
              context,
              icon: Icons.sell,
              title: 'Satış',
              subtitle: 'Bu kategorideki satış ilanları',
              color: Colors.green,
              onTap: () {
                Navigator.pop(context);
                _filterProductsByCategory(categoryName, 'Satış');
              },
            ),
            
            _buildCategoryOption(
              context,
              icon: Icons.swap_horiz,
              title: 'Takas',
              subtitle: 'Bu kategorideki takas ilanları',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                _filterProductsByCategory(categoryName, 'Takas');
              },
            ),
            
            _buildCategoryOption(
              context,
              icon: Icons.all_inclusive,
              title: 'Tümü',
              subtitle: 'Bu kategorideki tüm ilanlar',
              color: Colors.blue,
              onTap: () {
                Navigator.pop(context);
                _filterProductsByCategory(categoryName, 'Tümü');
              },
            ),
          ],
        ),
      ),
    );
  }

  // Kategori kartı
  Widget _buildCategoryCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: color,
        ),
        onTap: onTap,
      ),
    );
  }

  // Kategori seçenek kartı
  Widget _buildCategoryOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: color,
        ),
        onTap: onTap,
      ),
    );
  }

  // Filtrelenmiş ürünleri göster
  void _showFilteredProducts(String categoryName, String filterType) {
    // Filtrelenmiş ürünleri göster
    print('🔍 Filtrelenmiş ürünler: $categoryName - $filterType');
    
    // Ana sayfaya dön ve filtrelenmiş ürünleri göster
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Takas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu), // 3 çizgi ikonu
          onPressed: () {
            // Kategoriler menüsünü aç
            _showCategoriesMenu(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favoriler',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'İlanlarım',
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          // Ana Sayfa - Tüm Ürünler
          RefreshIndicator(
        onRefresh: () async {
          await context.read<CategoryProvider>().refresh();
          await context.read<ProductProvider>().refresh();
        },
            child: Container(
              color: Colors.grey.shade50,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Arama Çubuğu
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Consumer<ProductProvider>(
                  builder: (context, productProvider, child) {
                    return app_search.SearchBar(
                      onSearch: (query) {
                        print('🔍 Arama yapılıyor: "$query"');
                        if (query.isEmpty) {
                          // Arama temizlendi, tüm ürünleri göster
                          productProvider.clearSearch();
                        } else {
                          // Arama yap
                          productProvider.searchProducts(query);
                        }
                      },
                      isLoading: productProvider.isLoading,
                            );
                          },
                        ),
              ),

                    // Kategoriler kaldırıldı - Sadece 3 çizgi menüsünde görünecek

                    // Ürün Listesi - Grid Layout (2 sütun)
              Consumer<ProductProvider>(
                builder: (context, productProvider, child) {
                  if (productProvider.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (productProvider.error != null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Text(
                              'Hata: ${productProvider.error}',
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                productProvider.refresh();
                              },
                              child: const Text('Tekrar Dene'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Arama sonucu bulunamadı
                  if (productProvider.searchQuery != null && 
                      productProvider.searchQuery!.isNotEmpty && 
                      productProvider.products.isEmpty && 
                      !productProvider.isLoading) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '🔍 Arama sonucu bulunamadı',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '"${productProvider.searchQuery}" için sonuç bulunamadı',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                productProvider.clearSearch();
                              },
                              icon: const Icon(Icons.clear),
                              label: const Text('Aramayı Temizle'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Başlık ve Arama Sonuçları
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              productProvider.searchQuery != null && productProvider.searchQuery!.isNotEmpty
                                  ? '🔍 Arama Sonuçları: "${productProvider.searchQuery}"'
                                  : 'Tüm Ürünler',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (productProvider.searchQuery != null && productProvider.searchQuery!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${productProvider.products.length} ürün bulundu',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                            // Ürün Listesi - Grid Layout (2 sütun)
                            Container(
                              color: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2, // Her satırda 2 ürün
                                  crossAxisSpacing: 16.0, // Yatay boşluk
                                  mainAxisSpacing: 12.0, // Dikey boşluk - azaltıldı
                                  childAspectRatio: 0.78, // Kart oranı - biraz daha geniş
                                ),
                                itemCount: productProvider.products.length,
                                itemBuilder: (context, index) {
                                  final product = productProvider.products[index];
                                  return ProductCard(
                                    product: product,
                                    onTap: () {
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
                  ],
                ),
              ),
            ),
          ),
          
          // Favoriler Sayfası
          FavoritesScreen(),
          
          // İlanlarım Sayfası
          Consumer<ProductProvider>(
            builder: (context, productProvider, child) {
              if (productProvider.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              
              return RefreshIndicator(
                onRefresh: () async {
                  await productProvider.refreshUserProducts();
                },
                child: productProvider.userProducts.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Henüz ilan eklemediniz',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'İlk ilanınızı eklemek için + butonuna tıklayın',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: productProvider.userProducts.length,
                          itemBuilder: (context, index) {
                          final product = productProvider.userProducts[index];
                            return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                              child: ProductCard(
                                product: product,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/product-detail',
                                    arguments: product,
                                  );
                                },
                              ),
                            );
                          },
                        ),
                  );
                },
              ),
            ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add-product');
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Ürün Ekle',
      ),
    );
  }
}