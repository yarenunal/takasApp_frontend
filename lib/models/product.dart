import 'category.dart';
import 'user.dart';

class Product {
  final int id;
  final String title;
  final String? description;
  final double? price;
  final String? priceRange;
  final String condition;
  final String saleType;
  final String? location;
  final String status;
  final int categoryId;
  final int userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Category category;
  final User owner;
  final List<ProductImage> images;

  Product({
    required this.id,
    required this.title,
    this.description,
    this.price,
    this.priceRange,
    required this.condition,
    required this.saleType,
    this.location,
    required this.status,
    required this.categoryId,
    required this.userId,
    this.createdAt,
    this.updatedAt,
    required this.category,
    required this.owner,
    this.images = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: json['price']?.toDouble(),
      priceRange: json['price_range'],
      condition: json['condition'],
      saleType: json['sale_type'],
      location: json['location'],
      status: json['status'],
      categoryId: json['category_id'],
      userId: json['user_id'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
      category: Category.fromJson(json['category']),
      owner: User.fromJson(json['owner']),
      images: (json['images'] as List<dynamic>?)
          ?.map((e) => ProductImage.fromJson(e))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'price_range': priceRange,
      'condition': condition,
      'sale_type': saleType,
      'location': location,
      'status': status,
      'category_id': categoryId,
      'user_id': userId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'category': category.toJson(),
      'owner': owner.toJson(),
      'images': images.map((e) => e.toJson()).toList(),
    };
  }

  String get displayPrice {
    if (price != null) {
      return '₺${price!.toStringAsFixed(0)}';
    }
    return priceRange ?? 'Fiyat belirtilmemiş';
  }

  String get primaryImageUrl {
    if (images.isEmpty) {
      return 'https://via.placeholder.com/300x300?text=Resim+Yok';
    }
    
    final primaryImage = images.firstWhere(
      (img) => img.isPrimary,
      orElse: () => images.first,
    );
    return primaryImage.imageUrl;
  }
}

class ProductImage {
  final int id;
  final int itemId;
  final String imageUrl;
  final bool isPrimary;
  final DateTime? createdAt;

  ProductImage({
    required this.id,
    required this.itemId,
    required this.imageUrl,
    this.isPrimary = false,
    this.createdAt,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'],
      itemId: json['item_id'],
      imageUrl: json['image_url'],
      isPrimary: json['is_primary'] ?? false,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'image_url': imageUrl,
      'is_primary': isPrimary,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory ProductImage.empty() {
    return ProductImage(
      id: 0,
      itemId: 0,
      imageUrl: 'https://via.placeholder.com/300x300?text=Resim+Yok',
      isPrimary: false,
    );
  }
}