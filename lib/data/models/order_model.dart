import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItemModel {
  final String productId;
  final String productName;
  final String? imageUrl;
  final num price;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.price,
    required this.quantity,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      imageUrl: json['imageUrl'] as String?,
      price: json['price'] as num,
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
    };
  }
}

class OrderModel {
  final String checkoutId;
  final String id;
  final String buyerId;
  final String sellerId;
  final String storeId;
  final List<OrderItemModel> items;
  final num subtotal;
  final num total;
  final String shippingAddress;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? receiverName;
  final String? receiverPhone;

  // Cancellation information
  final String cancellationStatus;
  final String? cancellationReason;
  final DateTime? cancellationRequestedAt;
  final DateTime? cancellationRespondedAt;

  const OrderModel({
    required this.checkoutId,
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.storeId,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.shippingAddress,
    this.status = 'pending',
    this.createdAt,
    this.updatedAt,
    this.cancellationStatus = 'none',
    this.cancellationReason,
    this.cancellationRequestedAt,
    this.cancellationRespondedAt,
    this.receiverName,
    this.receiverPhone,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      checkoutId: json['checkoutId'] as String? ?? '',
      id: json['id'] as String? ?? '',
      buyerId: json['buyerId'] as String? ?? '',
      sellerId: json['sellerId'] as String? ?? '',
      storeId: json['storeId'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                OrderItemModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      subtotal: json['subtotal'] as num? ?? 0,
      total: json['total'] as num? ?? 0,
      shippingAddress: json['shippingAddress'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      cancellationStatus: json['cancellationStatus'] as String? ?? 'none',
      cancellationReason: json['cancellationReason'] as String?,
      cancellationRequestedAt: _parseDate(json['cancellationRequestedAt']),
      cancellationRespondedAt: _parseDate(json['cancellationRespondedAt']),
      receiverName: json['receiverName'] as String?,
      receiverPhone: json['receiverPhone'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'checkoutId': checkoutId,
      'id': id,
      'buyerId': buyerId,
      'sellerId': sellerId,
      'storeId': storeId,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'total': total,
      'shippingAddress': shippingAddress,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),

      // Cancellation information
      'cancellationStatus': cancellationStatus,
      'cancellationReason': cancellationReason,
      'cancellationRequestedAt': cancellationRequestedAt?.toIso8601String(),
      'cancellationRespondedAt': cancellationRespondedAt?.toIso8601String(),
      'receiverName': receiverName,
      'receiverPhone': receiverPhone,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
