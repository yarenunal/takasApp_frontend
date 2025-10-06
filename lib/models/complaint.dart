class Complaint {
  final int id;
  final int productId;
  final int complainantId;
  final int sellerId;
  final String reason;
  final String description;
  final String status; // 'pending', 'resolved', 'rejected'
  final DateTime createdAt;

  Complaint({
    required this.id,
    required this.productId,
    required this.complainantId,
    required this.sellerId,
    required this.reason,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      complainantId: json['complainant_id'] ?? 0,
      sellerId: json['seller_id'] ?? 0,
      reason: json['reason'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'complainant_id': complainantId,
      'seller_id': sellerId,
      'reason': reason,
      'description': description,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
