import 'category.dart';
import 'user.dart';

class Product {
  final int id;
  final String title;
  final String? description;
  final double? price;
  final String? priceRange;
  final String? condition;
  final String? saleType;
  final String? location;
  final String? status;
  final int categoryId;
  final int userId;
   String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Category? category;
  final User? owner;
  final bool isFavorite;
  final int viewCount;

  Product({
    required this.id,
    required this.title,
    this.description,
    this.price,
    this.priceRange,
    this.condition,
    this.saleType,
    this.location,
    this.status,
    required this.categoryId,
    required this.userId,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.owner,
    this.isFavorite = false,
    this.viewCount = 0,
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
      imageUrl: json['image_url'],
      category: json['category'] != null 
          ? Category.fromJson(json['category'])
          : null,
      owner: json['owner'] != null 
          ? User.fromJson(json['owner'])
          : null,
      isFavorite: json['is_favorite'] ?? false,
      viewCount: json['view_count'] ?? 0,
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
      'image_url': imageUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'category': category?.toJson(),
      'owner': owner?.toJson(),
      'is_favorite': isFavorite,
      'view_count': viewCount,
    };
  }

  String get displayPrice {
    if (price != null) {
      return '₺${price!.toStringAsFixed(0)}';
    }
    if (priceRange != null) {
      return priceRange!;
    }
    return 'Fiyat belirtilmemiş';
  }

  String? get primaryImageUrl {
    return imageUrl;
  }
}

// ProductImage sınıfı kaldırıldı - image_url sütunu kullanılıyor