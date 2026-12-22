import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../orders/controllers/orders_controller.dart';

class CatalogBottomNav extends StatelessWidget {
  const CatalogBottomNav({super.key, this.selectedIndex = 0});

  final int selectedIndex;

  static const _routes = [
    null,
    AppRoutes.stores,
    AppRoutes.cart,
    AppRoutes.orders,
  ];

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    final orders = Get.find<OrdersController>();

    return Obx(() {
      final count = cart.lines.fold<int>(
        0,
        (sum, l) => sum + l.item.quantity,
      ); // jumlah jenis produk
      final activeOrders = orders.orders
          .where((o) => o.status != 'completed' && o.status != 'cancelled')
          .length;

      return NavigationBar(
        height: 68,
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) {
          if (i == selectedIndex) return;
          if (i == 0) {
            Get.offAllNamed(AppRoutes.home);
          } else {
            Get.offNamed(_routes[i]!);
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Katalog',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Toko',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: count,
              isLabelVisible: count > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge.count(
              count: count,
              isLabelVisible: count > 0,
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: activeOrders,
              isLabelVisible: activeOrders > 0,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge.count(
              count: activeOrders,
              isLabelVisible: activeOrders > 0,
              child: const Icon(Icons.receipt_long),
            ),
            label: 'Pesanan',
          ),
        ],
      );
    });
  }
}
