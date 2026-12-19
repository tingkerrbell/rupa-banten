import 'package:flutter/material.dart';

import '../utils/seller_order_status.dart';

/// Badge status pesanan untuk UI seller.
///
/// Label status selalu ditampilkan sebagai teks; warna dan titik hanya
/// pelengkap (Design System §8 dan §13: tidak boleh color-only).
///
/// Dua cara pemakaian:
/// ```dart
/// OrderStatusBadge(status: order.status)            // kode mentah Firestore
/// OrderStatusBadge.fromStatus(SellerOrderStatus.pending) // enum
/// ```
class OrderStatusBadge extends StatelessWidget {
  /// Dari kode mentah di Firestore (mis. `OrderModel.status`).
  /// Kode yang tidak dikenal ditampilkan sebagai "Status Tidak Dikenal".
  const OrderStatusBadge({super.key, required String? status})
    : _code = status,
      _value = null;

  /// Dari enum yang sudah dipetakan.
  const OrderStatusBadge.fromStatus(SellerOrderStatus status, {super.key})
    : _code = null,
      _value = status;

  final String? _code;
  final SellerOrderStatus? _value;

  // Nilai dari Design System: badge radius 8, spasi kelipatan 4.
  static const double _radius = 8;
  static const double _dotSize = 8;
  static const double _gap = 6;
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 4,
  );

  @override
  Widget build(BuildContext context) {
    final status = _value ?? SellerOrderStatus.fromCode(_code);

    final textStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      // Label: 12, Medium (Design System §4).
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: status.foregroundColor,
    );

    return Semantics(
      label: 'Status pesanan: ${status.label}',
      container: true,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: status.backgroundColor,
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Padding(
          padding: _padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _dotSize,
                height: _dotSize,
                decoration: BoxDecoration(
                  color: status.accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: _gap),
              Flexible(
                child: Text(
                  status.label,
                  style: textStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
