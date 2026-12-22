import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/order_model.dart';
import 'order_status_badge.dart';

class RecentOrderTile extends StatelessWidget {
  const RecentOrderTile({super.key, required this.order, this.onTap});

  final OrderModel order;
  final VoidCallback? onTap;

  static const double _radius = 16;
  static const int _shortIdLength = 8;

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.softWhite,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: const BorderSide(color: AppColors.borderSand),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 4, color: AppColors.turmericGold),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.heritageBrown,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          color: AppColors.turmericGold,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NOMOR PESANAN',
                              style: TextStyle(
                                color: AppColors.mutedBrown,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '#${_shortId(order.id)}',
                              style: const TextStyle(
                                color: AppColors.charcoal,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(child: OrderStatusBadge(status: order.status)),
                    ],
                  ),
                  const SizedBox(height: 17),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.ivoryCream,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 17,
                          color: AppColors.heritageBrown,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            _itemSummary(order.items),
                            style: const TextStyle(
                              color: AppColors.charcoal,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: AppColors.mutedBrown,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _formatDate(order.createdAt),
                          style: const TextStyle(
                            color: AppColors.mutedBrown,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  const Divider(height: 1, color: AppColors.borderSand),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: Text(
                          'TOTAL PESANAN',
                          style: TextStyle(
                            color: AppColors.mutedBrown,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          _formatRupiah(order.total),
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: AppColors.heritageBrown,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _shortId(String id) {
    if (id.length <= _shortIdLength) return id;
    return id.substring(0, _shortIdLength);
  }

  static String _itemSummary(List<OrderItemModel> items) {
    if (items.isEmpty) return 'Tidak ada item';

    final first = items.first;
    final base = '${first.productName} ×${first.quantity}';

    if (items.length == 1) return base;

    return '$base +${items.length - 1} produk lain';
  }

  static String _formatDate(DateTime? value) {
    if (value == null) return 'Tanggal tidak tersedia';

    final local = value.toLocal();
    final day = local.day.toString();
    final month = _months[local.month - 1];
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day $month ${local.year}, $hour:$minute';
  }

  static String _formatRupiah(num amount) {
    final rounded = amount.round();
    final digits = rounded.abs().toString();

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }

    final sign = rounded < 0 ? '-' : '';
    return '${sign}Rp $buffer';
  }
}
