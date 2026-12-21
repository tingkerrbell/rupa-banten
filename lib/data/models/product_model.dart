class ProductModel {
  final String id;
  final String sellerId;
  final String storeId;
  final String name;
  final String description;
  final num price;
  final int stock;
  final List<String> imageUrls;
  final String categoryId;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductModel({
    required this.id,
    required this.sellerId,
    required this.storeId,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageUrls,
    required this.categoryId,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      sellerId: json['sellerId'] as String,
      storeId: json['storeId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: json['price'] as num,
      stock: (json['stock'] as num).toInt(),
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      categoryId: json['categoryId'] as String,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sellerId': sellerId,
      'storeId': storeId,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'imageUrls': imageUrls,
      'categoryId': categoryId,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    if (value is DateTime) return value;

    if (value is String) {
      return DateTime.tryParse(value);
    }

    // Mendukung Firestore Timestamp tanpa mengikat model
    // langsung ke implementasi Firebase.
    try {
      final result = value.toDate();
      if (result is DateTime) return result;
    } catch (_) {
      return null;
    }

    return null;
  }
}
