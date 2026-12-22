import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../data/models/product_model.dart';
import '../../controller/seller_product_list_controller.dart';
import 'utils/product_form_validator.dart';

/// Halaman daftar produk seller (Product Management).
class SellerProductListView extends GetView<SellerProductListController> {
  const SellerProductListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivoryCream,
      appBar: AppBar(title: const Text('Produk Saya')),
      floatingActionButton: Obx(() {
        if (controller.status.value != SellerProductListStatus.ready) {
          return const SizedBox.shrink();
        }

        return FloatingActionButton.extended(
          onPressed: () => _openForm(controller),
          backgroundColor: AppColors.heritageBrown,
          foregroundColor: AppColors.softWhite,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Produk'),
        );
      }),
      body: SafeArea(
        child: Obx(() {
          switch (controller.status.value) {
            case SellerProductListStatus.loading:
              return const _LoadingState();
            case SellerProductListStatus.error:
              return _MessageState(
                icon: Icons.error_outline,
                title: 'Produk gagal dimuat',
                message: controller.errorMessage.value,
                actionLabel: 'Coba Lagi',
                onAction: controller.retry,
              );
            case SellerProductListStatus.noStore:
              return _MessageState(
                icon: Icons.storefront_outlined,
                title: 'Anda belum memiliki toko',
                message: 'Buat toko lebih dulu sebelum menambahkan produk.',
                actionLabel: 'Buat Toko',
                onAction: () => _openStoreForm(controller),
              );
            case SellerProductListStatus.ready:
              return _ReadyState(controller: controller);
          }
        }),
      ),
    );
  }
}

// Navigasi dan aksi

/// Membuka form produk (tambah bila [productId] null, edit bila diisi).
/// Daftar dimuat ulang bila produk berhasil disimpan.
Future<void> _openForm(
  SellerProductListController controller, {
  String? productId,
}) async {
  final saved = await Get.toNamed<bool>(
    AppRoutes.sellerProductForm,
    arguments: productId,
  );

  if (saved == true) {
    await controller.refreshProducts();
  }
}

Future<void> _openStoreForm(SellerProductListController controller) async {
  final saved = await Get.toNamed<bool>(AppRoutes.sellerStoreForm);

  if (saved == true) {
    await controller.refreshProducts();
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _confirmDelete(
  BuildContext context,
  SellerProductListController controller,
  ProductModel product,
) async {
  // Diambil sebelum aksi: kartu produk akan hilang dari daftar setelah
  // dihapus, sehingga context-nya tidak lagi mounted.
  final messenger = ScaffoldMessenger.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus produk ini?'),
      content: Text(
        '"${product.name}" akan dihapus. Tindakan ini tidak dapat '
        'dibatalkan.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  final result = await controller.deleteProduct(product);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          result.isSuccess
              ? 'Produk berhasil dihapus.'
              : (result.message ?? 'Gagal menghapus produk.'),
        ),
      ),
    );
}

Future<void> _editStock(
  BuildContext context,
  SellerProductListController controller,
  ProductModel product,
) async {
  final text = await showDialog<String>(
    context: context,
    builder: (_) => _StockDialog(product: product),
  );

  if (text == null || !context.mounted) return;

  final result = await controller.updateStock(product, text);
  if (!context.mounted) return;

  _showMessage(
    context,
    result.isSuccess
        ? 'Stok berhasil diperbarui.'
        : (result.message ?? 'Gagal memperbarui stok.'),
  );
}

Future<void> _toggleActive(
  BuildContext context,
  SellerProductListController controller,
  ProductModel product,
) async {
  final target = !product.isActive;
  final result = await controller.setActive(product, target);
  if (!context.mounted) return;

  if (!result.isSuccess) {
    _showMessage(context, result.message ?? 'Gagal memperbarui produk.');
    return;
  }

  _showMessage(
    context,
    target
        ? 'Produk ditampilkan di katalog pembeli.'
        : 'Produk disembunyikan dari katalog pembeli.',
  );
}

// State: loading dan pesan

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.heritageBrown),
          const SizedBox(height: 16),
          Text(
            'Memuat produk…',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.mutedBrown),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

// State: ready

class _ReadyState extends StatelessWidget {
  const _ReadyState({required this.controller});

  final SellerProductListController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      color: AppColors.heritageBrown,
      onRefresh: controller.refreshProducts,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          // Batas lebar agar daftar tetap nyaman di layar lebar (Web).
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Ruang bawah agar tombol Tambah Produk tidak menutupi item.
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Obx(() {
                final message = controller.refreshError.value;
                if (message == null) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _InlineNotice(
                    message: message,
                    onAction: controller.refreshProducts,
                  ),
                );
              }),
              Obx(() {
                final items = controller.products.toList();

                if (items.isEmpty) {
                  return _EmptyProducts(onAdd: () => _openForm(controller));
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${items.length} produk',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final product in items)
                      Padding(
                        key: ValueKey(product.id),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ProductTile(
                          product: product,
                          controller: controller,
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 56,
            color: AppColors.mutedBrown,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada produk',
            style: textTheme.titleMedium?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan produk pertama toko Anda agar pembeli dapat melihatnya.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: AppColors.mutedBrown,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(minimumSize: const Size(180, 48)),
            child: const Text('Tambah Produk'),
          ),
        ],
      ),
    );
  }
}

// Kartu produk
enum _ProductAction { edit, stock, toggleActive, delete }

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.controller});

  final ProductModel product;
  final SellerProductListController controller;

  static const double _imageSize = 64;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final imageUrl = product.imageUrls.isEmpty ? null : product.imageUrls.first;

    return Obx(() {
      final busyId = controller.busyProductId.value;
      final isBusy = busyId == product.id;
      final anyBusy = busyId != null;

      return Material(
        color: AppColors.softWhite,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borderSand),
        ),
        child: InkWell(
          onTap: anyBusy
              ? null
              : () => _openForm(controller, productId: product.id),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: _imageSize,
                    height: _imageSize,
                    color: AppColors.warmSand,
                    child: AppNetworkImage(
                      url: imageUrl,
                      width: _imageSize,
                      height: _imageSize,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rupiah(product.price),
                        style: textTheme.bodyLarge?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.heritageBrown,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${product.categoryId} • Stok ${product.stock}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: AppColors.mutedBrown,
                        ),
                      ),
                      if (product.stock == 0 || !product.isActive) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            if (product.stock == 0)
                              const _InfoLabel(
                                icon: Icons.remove_shopping_cart_outlined,
                                text: 'Stok habis',
                                color: AppColors.error,
                              ),
                            if (!product.isActive)
                              const _InfoLabel(
                                icon: Icons.visibility_off_outlined,
                                text: 'Disembunyikan',
                                color: AppColors.mutedBrown,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                if (isBusy)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.heritageBrown,
                      ),
                    ),
                  )
                else
                  PopupMenuButton<_ProductAction>(
                    tooltip: 'Opsi produk',
                    enabled: !anyBusy,
                    onSelected: (action) => _onAction(context, action),
                    itemBuilder: (_) => [
                      _menuItem(
                        _ProductAction.edit,
                        Icons.edit_outlined,
                        'Edit',
                      ),
                      _menuItem(
                        _ProductAction.stock,
                        Icons.inventory_outlined,
                        'Ubah Stok',
                      ),
                      _menuItem(
                        _ProductAction.toggleActive,
                        product.isActive
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        product.isActive ? 'Sembunyikan' : 'Tampilkan',
                      ),
                      _menuItem(
                        _ProductAction.delete,
                        Icons.delete_outline,
                        'Hapus',
                        color: AppColors.error,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _onAction(BuildContext context, _ProductAction action) {
    switch (action) {
      case _ProductAction.edit:
        _openForm(controller, productId: product.id);
      case _ProductAction.stock:
        _editStock(context, controller, product);
      case _ProductAction.toggleActive:
        _toggleActive(context, controller, product);
      case _ProductAction.delete:
        _confirmDelete(context, controller, product);
    }
  }

  PopupMenuItem<_ProductAction> _menuItem(
    _ProductAction value,
    IconData icon,
    String label, {
    Color color = AppColors.charcoal,
  }) {
    return PopupMenuItem<_ProductAction>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}

class _InfoLabel extends StatelessWidget {
  const _InfoLabel({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Pesan error kecil di dalam halaman (ikon + teks, tidak hanya warna).
class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.message, required this.onAction});

  final String message;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.charcoal,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.heritageBrown,
              minimumSize: const Size(48, 48),
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

// Dialog ubah stok
/// Dialog ubah stok. Controller teks dimiliki dan dibuang oleh State dialog.
/// Mengembalikan teks stok yang sudah lolos validasi, atau null bila batal.
class _StockDialog extends StatefulWidget {
  const _StockDialog({required this.product});

  final ProductModel product;

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.product.stock.toString(),
  );
  String? _error;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    final error = ProductFormValidator.validateStock(_textController.text);

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.of(context).pop(_textController.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Stok'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Jumlah stok',
              errorText: _error,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
