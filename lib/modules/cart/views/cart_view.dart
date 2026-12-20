
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../controllers/cart_controller.dart';
import '../../catalog/widgets/catalog_bottom_nav.dart';

class CartView extends StatefulWidget {
  const CartView({super.key});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  late final CartController controller;

  @override
  void initState() {
    super.initState();

    controller = Get.find<CartController>();

    // Jika controller sudah selesai melakukan load sebelumnya,
    // ambil data terbaru setiap halaman keranjang dibuka.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !controller.isLoading.value) {
        controller.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Obx(() {
          final count = controller.lines.fold<int>(
            0,
            (sum, line) => sum + line.item.quantity,
          );

          return Text(
            count > 0 ? 'Keranjang ($count)' : 'Keranjang',
          );
        }),
      ),
      bottomNavigationBar: const CatalogBottomNav(
        selectedIndex: 2,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.error.value),
                TextButton(
                  onPressed: () => controller.load(),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        if (controller.lines.isEmpty) {
          return const Center(
            child: Text('Keranjang masih kosong.'),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: controller.lines.length,
                itemBuilder: (_, index) {
                  final line = controller.lines[index];
                  final product = line.product;
                  final quantity = line.item.quantity;

                  return ListTile(
                    leading: AppNetworkImage(
                      url: (product == null ||
                              product.imageUrls.isEmpty)
                          ? null
                          : product.imageUrls.first,
                      width: 56,
                      height: 56,
                    ),
                    title: Text(
                      product?.name ?? 'Produk tidak tersedia',
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product != null)
                          Text(rupiah(product.price)),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.remove_circle_outline,
                              ),
                              onPressed: () =>
                                  controller.ubahJumlah(
                                line,
                                quantity - 1,
                              ),
                            ),
                            Text('$quantity'),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                              ),
                              onPressed: () =>
                                  controller.ubahJumlah(
                                line,
                                quantity + 1,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                              ),
                              onPressed: () =>
                                  controller.hapus(line),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Total: ${rupiah(controller.total)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      await Get.toNamed(AppRoutes.checkout);
                      controller.load(silent: true);
                    },
                    child: const Text('Checkout'),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
