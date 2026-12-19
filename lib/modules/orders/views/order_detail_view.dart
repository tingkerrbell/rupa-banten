import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../data/models/order_model.dart';

class OrderDetailView extends StatelessWidget {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final order = Get.arguments as OrderModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Status: ${statusLabel(order.status)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('Tanggal: ${tanggal(order.createdAt)}'),
          Text('Alamat: ${order.shippingAddress}'),
          const Divider(height: 32),
          for (final item in order.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AppNetworkImage(url: item.imageUrl, width: 56, height: 56),
              title: Text(item.productName),
              subtitle: Text('${item.quantity} x ${rupiah(item.price)}'),
              trailing: Text(rupiah(item.price * item.quantity)),
            ),
          const Divider(height: 32),
          Text('Total: ${rupiah(order.total)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}