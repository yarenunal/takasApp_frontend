import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/product_provider.dart';
import '../models/category.dart';
import '../widgets/product_card.dart';
import '../widgets/search_bar.dart' as app_search;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Kategorileri ve ürünleri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadMainCategories();
      context.read<ProductProvider>().loadProducts();
      // Kullanıcının ürünlerini de yükle
      _loadUserProducts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Kullanıcının ürünlerini yükle
  Future<void> _loadUserProducts() async {
    try {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser != null) {
        await context.read<ProductProvider>().loadUserProducts('');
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
                  _buildCategoryCard(
                    context,
                    icon: Icons.phone_android,
                    title: 'Elektronik',
                    subtitle: 'Telefon, bilgisayar, tablet',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.pop(context);
                      _showCategoryOptions(context, 'Elektronik');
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
                      _showCategoryOptions(context, 'Mobilya');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.checkroom,
                    title: 'Giyim',
                    subtitle: 'Kıyafet ve aksesuar',
                    color: Colors.purple,
                    onTap: () {
                      Navigator.pop(context);
                      _showCategoryOptions(context, 'Giyim');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.sports_soccer,
                    title: 'Spor',
                    subtitle: 'Spor ekipmanları',
                    color: Colors.green,
                    onTap: () {
                      Navigator.pop(context);
                      _showCategoryOptions(context, 'Spor');
                    },
                  ),
                  _buildCategoryCard(
                    context,
                    icon: Icons.book,
                    title: 'Kitap',
                    subtitle: 'Kitap ve dergi',
                    color: Colors.orange,
                    onTap: () {
                      Navigator.pop(context);
                      _showCategoryOptions(context, 'Kitap');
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

  // Kategori seçeneklerini göster (Satış, Takas, Tümü)
  void _showCategoryOptions(BuildContext context, String categoryName) {
    showModalBottomSheet(
      context: context,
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
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Icon(
                    Icons.category,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    categoryName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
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
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: color),
        onTap: onTap,
      ),
    );
  }

  // Kategoriye göre ürünleri filtrele
  void _filterProductsByCategory(String categoryName, String filterType) {
    final productProvider = context.read<ProductProvider>();
    
    // Filtreleme türünü logla
    print('🔍 Kategori filtresi uygulanıyor:');
    print('   Kategori: $categoryName');
    print('   Filtre türü: $filterType');
    
    // Kategori filtresini uygula (şimdilik sadece log)
    print('📱 Kategori filtresi: $categoryName');
    
    // Filtre türüne göre ek filtreleme yap
    if (filterType == 'Satış') {
      // Satış ilanlarını filtrele
      print('💰 Satış ilanları filtreleniyor...');
    } else if (filterType == 'Takas') {
      // Takas ilanlarını filtrele
      print('🔄 Takas ilanları filtreleniyor...');
    } else {
      // Tüm ilanları göster
      print('📱 Tüm ilanlar gösteriliyor...');
    }
    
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Tüm Ürünler'),
            Tab(text: 'İlanlarım'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tüm Ürünler Tab'ı
          RefreshIndicator(
            onRefresh: () async {
              await context.read<CategoryProvider>().refresh();
              await context.read<ProductProvider>().refresh();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Arama Çubuğu
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: app_search.SearchBar(),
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

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              'Tüm Ürünler',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Ürün Listesi - Grid Layout (2 sütun)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2, // Her satırda 2 ürün
                                crossAxisSpacing: 16.0, // Yatay boşluk
                                mainAxisSpacing: 16.0, // Dikey boşluk
                                childAspectRatio: 0.75, // Kart oranı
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
          
          // İlanlarım Tab'ı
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