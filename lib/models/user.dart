class User {
  final int id;
  final String? firstName;
  final String? lastName;
  final String? name;
  final String? phone;
  final String? email;
  final String? location;
  final String? avatarUrl;
  final double rating;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    this.firstName,
    this.lastName,
    this.name,
    this.phone,
    this.email,
    this.location,
    this.avatarUrl,
    this.rating = 0.0,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      location: json['location'],
      avatarUrl: json['avatar_url'],
      rating: (json['rating'] ?? 0.0).toDouble(),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'name': name,
      'phone': phone,
      'email': email,
      'location': location,
      'avatar_url': avatarUrl,
      'rating': rating,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return name ?? 'Kullanıcı';
  }
}