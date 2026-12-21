class CheckoutModel {
  final String id;
  final String buyerId;
  final List<String> orderIds;
  final num subtotal;
  final num shippingCost;
  final num total;
  final String shippingAddress;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? receiverName;
  final String? receiverPhone;

  const CheckoutModel({
    required this.id,
    required this.buyerId,
    required this.orderIds,
    required this.subtotal,
    this.shippingCost = 0,
    required this.total,
    required this.shippingAddress,
    required this.paymentMethod,
    this.paymentStatus = 'pending',
    this.createdAt,
    this.updatedAt,
    this.receiverName,
    this.receiverPhone,
  });

  factory CheckoutModel.fromJson(Map<String, dynamic> json) {
    return CheckoutModel(
      id: json['id'] as String,
      buyerId: json['buyerId'] as String,
      orderIds: List<String>.from(json['orderIds'] ?? []),
      subtotal: json['subtotal'] as num,
      shippingCost: json['shippingCost'] as num? ?? 0,
      total: json['total'] as num,
      shippingAddress: json['shippingAddress'] as String,
      paymentMethod: json['paymentMethod'] as String,
      paymentStatus: json['paymentStatus'] as String? ?? 'pending',
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      receiverName: json['receiverName'] as String?,
      receiverPhone: json['receiverPhone'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'buyerId': buyerId,
      'orderIds': orderIds,
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'total': total,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'receiverName': receiverName,
      'receiverPhone': receiverPhone,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
