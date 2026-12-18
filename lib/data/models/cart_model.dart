class CartItemModel {
  final String productId;
  final String storeId;
  final int quantity;
  final bool selected;

  const CartItemModel({
    required this.productId,
    required this.storeId,
    required this.quantity,
    this.selected = true,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['productId'] as String,
      storeId: json['storeId'] as String,
      quantity: json['quantity'] as int,
      selected: json['selected'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'storeId': storeId,
      'quantity': quantity,
      'selected': selected,
    };
  }
}

class CartModel {
  final String id;
  final String buyerId;
  final List<CartItemModel> items;
  final DateTime? updatedAt;

  const CartModel({
    required this.id,
    required this.buyerId,
    required this.items,
    this.updatedAt,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'] as String,
      buyerId: json['buyerId'] as String,
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                CartItemModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'buyerId': buyerId,
      'items': items.map((item) => item.toJson()).toList(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
