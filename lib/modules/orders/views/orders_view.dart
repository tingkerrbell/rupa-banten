import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../catalog/widgets/state_message.dart';
import '../controllers/orders_controller.dart';
import '../../catalog/widgets/catalog_bottom_nav.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      bottomNavigationBar: const CatalogBottomNav(selectedIndex: 3),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.value.isNotEmpty) {
          return Center(
            child: StateMessage(
              icon: Icons.wifi_off_rounded,
              title: 'Oops, ada kendala',
              message: controller.error.value,
              actionLabel: 'Coba lagi',
              onAction: controller.load,
            ),
          );
        }
        if (controller.orders.isEmpty) {
          return Center(
            child: StateMessage(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              message: 'Pesananmu akan muncul di sini setelah kamu berbelanja.',
              actionLabel: 'Mulai belanja',
              onAction: Get.back,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView.builder(
            itemCount: controller.orders.length,
            itemBuilder: (_, i) {
              final o = controller.orders[i];
              final sisa = o.items.length - 1;
              return ListTile(
                title: Text(
                  o.items.isEmpty
                      ? 'Pesanan'
                      : '${o.items.first.productName}${sisa > 0 ? ' +$sisa lainnya' : ''}',
                ),
                subtitle: Text('${tanggal(o.createdAt)} • ${rupiah(o.total)}'),
                trailing: Chip(label: Text(statusLabel(o.status))),
                onTap: () => Get.toNamed(AppRoutes.orderDetail, arguments: o),
              );
            },
          ),
        );
      }),
    );
  }
}