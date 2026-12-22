import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controller/seller_product_form_controller.dart';
import '../../../core/widgets/app_network_image.dart';
import 'utils/product_photo_service.dart';
import 'utils/product_form_validator.dart';

/// Halaman form tambah/edit produk seller (tanpa foto).
class SellerProductFormView extends GetView<SellerProductFormController> {
  const SellerProductFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(controller);
      },
      child: Scaffold(
        backgroundColor: AppColors.ivoryCream,
        appBar: AppBar(title: Obx(() => Text(controller.title))),
        body: SafeArea(
          child: Obx(() {
            switch (controller.status.value) {
              case ProductFormStatus.loading:
                return const _LoadingState();
              case ProductFormStatus.error:
                return _ErrorState(
                  message: controller.loadError.value,
                  onRetry: controller.loadForm,
                );
              case ProductFormStatus.ready:
                return _FormBody(controller: controller);
            }
          }),
        ),
      ),
    );
  }
}

// Aksi (kembali dan simpan)

Future<void> _handleBack(SellerProductFormController controller) async {
  // Selama menyimpan, kembali diabaikan agar hasilnya tidak menggantung.
  if (controller.isSaving.value) return;

  // Saat belum siap (loading/error) tidak ada yang perlu dibuang.
  if (controller.status.value != ProductFormStatus.ready ||
      !controller.hasUnsavedChanges) {
    Get.back();
    return;
  }

  final discard = await Get.dialog<bool>(
    AlertDialog(
      title: const Text('Buang perubahan?'),
      content: const Text('Perubahan yang belum disimpan akan hilang.'),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Lanjut Mengedit'),
        ),
        TextButton(
          onPressed: () => Get.back(result: true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Buang'),
        ),
      ],
    ),
  );

  if (discard == true) Get.back();
}

Future<void> _submit(
  BuildContext context,
  SellerProductFormController controller,
) async {
  FocusManager.instance.primaryFocus?.unfocus();

  // Dibaca sebelum submit: setelah berhasil membuat, mode berubah ke edit.
  final wasEditMode = controller.isEditMode.value;
  final hadNewPhoto = controller.pickedPhoto.value != null;
  final result = await controller.submit();
  if (!context.mounted) return;

  switch (result) {
    case ProductSaveResult.success:
      final saved = wasEditMode
          ? 'Perubahan produk disimpan.'
          : 'Produk berhasil ditambahkan.';
      _showMessage(
        context,
        hadNewPhoto ? 'Foto berhasil diunggah. $saved' : saved,
      );
      Get.back(result: true);
    case ProductSaveResult.unchanged:
      _showMessage(context, 'Tidak ada perubahan yang perlu disimpan.');
      Get.back(result: false);
    case ProductSaveResult.invalid:
    case ProductSaveResult.offline:
    case ProductSaveResult.failed:
      // Pesan sudah ada di state controller (error field atau banner).
      break;
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// State: loading dan error pemuatan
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
            'Memuat form produk…',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.mutedBrown,
            ),
            const SizedBox(height: 16),
            Text(
              'Form produk gagal dimuat',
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
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

// State: form siap

class _FormBody extends StatelessWidget {
  const _FormBody({required this.controller});

  final SellerProductFormController controller;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          // Batas lebar agar form tetap nyaman dibaca di layar lebar (Web).
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PhotoField(controller: controller),
                const SizedBox(height: 16),
                _ProductTextField(
                  label: 'Nama Produk',
                  hint: 'Contoh: Kopi Robusta Baduy 250 gr',
                  textController: controller.nameController,
                  error: controller.nameError,
                  isSaving: controller.isSaving,
                  onChanged: controller.onNameChanged,
                  maxLength: ProductFormValidator.nameMaxLength,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                _CategoryField(controller: controller),
                const SizedBox(height: 16),
                _ProductTextField(
                  label: 'Harga',
                  hint: '15000',
                  prefixText: 'Rp ',
                  textController: controller.priceController,
                  error: controller.priceError,
                  isSaving: controller.isSaving,
                  onChanged: controller.onPriceChanged,
                  maxLength: 9,
                  hideCounter: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                _ProductTextField(
                  label: 'Stok',
                  hint: '10',
                  textController: controller.stockController,
                  error: controller.stockError,
                  isSaving: controller.isSaving,
                  onChanged: controller.onStockChanged,
                  maxLength: 6,
                  hideCounter: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                _ProductTextField(
                  label: 'Deskripsi (opsional)',
                  hint: 'Ceritakan bahan, ukuran, atau keunikan produk',
                  textController: controller.descriptionController,
                  error: controller.descriptionError,
                  isSaving: controller.isSaving,
                  onChanged: controller.onDescriptionChanged,
                  maxLength: ProductFormValidator.descriptionMaxLength,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 6,
                ),
                const SizedBox(height: 8),
                _ActiveSwitch(controller: controller),
                Obx(() {
                  final message = controller.saveError.value;
                  if (message == null) return const SizedBox.shrink();

                  return Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: _SaveErrorBanner(message: message),
                  );
                }),
                const SizedBox(height: 24),
                _SubmitButton(controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductTextField extends StatelessWidget {
  const _ProductTextField({
    required this.label,
    required this.hint,
    required this.textController,
    required this.error,
    required this.isSaving,
    required this.onChanged,
    required this.maxLength,
    this.prefixText,
    this.hideCounter = false,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.minLines,
    this.maxLines = 1,
  });

  final String label;
  final String hint;
  final String? prefixText;
  final TextEditingController textController;
  final RxnString error;
  final RxBool isSaving;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final bool hideCounter;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final int? minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(
      () => TextField(
        controller: textController,
        enabled: !isSaving.value,
        onChanged: onChanged,
        maxLength: maxLength,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textCapitalization: textCapitalization,
        textInputAction: textInputAction,
        minLines: minLines,
        maxLines: maxLines,
        style: textTheme.bodyLarge?.copyWith(
          fontSize: 16,
          color: AppColors.charcoal,
        ),
        decoration: InputDecoration(
          // Label selalu tampil di atas isian (bukan hanya placeholder).
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintText: hint,
          hintStyle: textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: AppColors.mutedBrown,
          ),
          prefixText: prefixText,
          counterText: hideCounter ? '' : null,
          errorText: error.value,
          errorMaxLines: 3,
          filled: true,
          fillColor: AppColors.softWhite,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: _border(AppColors.borderSand),
          enabledBorder: _border(AppColors.borderSand),
          disabledBorder: _border(AppColors.borderSand),
          focusedBorder: _border(AppColors.heritageBrown, width: 1.5),
          errorBorder: _border(AppColors.error),
          focusedErrorBorder: _border(AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}

OutlineInputBorder _border(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );
}

/// Pilihan kategori berupa chip. Pilihan terpilih ditandai centang dan warna.
class _CategoryField extends StatelessWidget {
  const _CategoryField({required this.controller});

  final SellerProductFormController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final selected = controller.category.value;
      final error = controller.categoryError.value;
      final disabled = controller.isSaving.value;
      final options = controller.categoryOptions;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kategori',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                ChoiceChip(
                  label: Text(option),
                  selected: selected == option,
                  onSelected: disabled
                      ? null
                      : (_) => controller.onCategoryChanged(option),
                  showCheckmark: true,
                  checkmarkColor: AppColors.softWhite,
                  backgroundColor: AppColors.softWhite,
                  selectedColor: AppColors.heritageBrown,
                  side: const BorderSide(color: AppColors.borderSand),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelStyle: textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: selected == option
                        ? AppColors.softWhite
                        : AppColors.charcoal,
                  ),
                ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 16,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      error,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

/// Saklar tampil/sembunyi. Statusnya juga dijelaskan dengan teks.
class _ActiveSwitch extends StatelessWidget {
  const _ActiveSwitch({required this.controller});

  final SellerProductFormController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final active = controller.isActive.value;

      return SwitchListTile(
        value: active,
        onChanged: controller.isSaving.value
            ? null
            : controller.onActiveChanged,
        contentPadding: EdgeInsets.zero,
        title: Text(
          'Tampilkan di katalog pembeli',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.charcoal,
          ),
        ),
        subtitle: Text(
          active
              ? 'Produk dapat dilihat dan dibeli.'
              : 'Produk disembunyikan dari pembeli.',
          style: textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: AppColors.mutedBrown,
          ),
        ),
      );
    });
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.controller});

  final SellerProductFormController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final saving = controller.isSaving.value;

      return ElevatedButton(
        onPressed: saving ? null : () => _submit(context, controller),
        style: ElevatedButton.styleFrom(
          // Tetap terbaca saat menyimpan (tidak tampil pudar seperti nonaktif).
          disabledBackgroundColor: AppColors.heritageBrown.withValues(
            alpha: 0.7,
          ),
          disabledForegroundColor: AppColors.softWhite,
        ),
        child: saving
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.softWhite,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('Menyimpan…'),
                ],
              )
            : Text(controller.submitLabel),
      );
    });
  }
}

/// Pesan gagal simpan: ikon dan teks (tidak hanya warna), diumumkan ke
/// pembaca layar saat muncul.
class _SaveErrorBanner extends StatelessWidget {
  const _SaveErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
          ],
        ),
      ),
    );
  }
}

// Foto produk
const Color _photoInfoColor = Color(0xFF56758A);

enum _PhotoAction { camera, gallery, remove }

class _PhotoField extends StatelessWidget {
  const _PhotoField({required this.controller});

  final SellerProductFormController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final picked = controller.pickedPhoto.value;
      final removing = controller.removePhoto.value;
      final uploading = controller.isUploadingPhoto.value;
      final saving = controller.isSaving.value;
      final error = controller.photoError.value;
      final supported = controller.photoSupported;
      final currentUrl = removing ? null : controller.currentPhotoUrl;
      final hasPhoto = picked != null || currentUrl != null;
      final canEdit = supported && !saving;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Foto Produk',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Semantics(
                            button: canEdit,
                            label: hasPhoto
                                ? 'Foto produk. Ketuk untuk mengganti.'
                                : 'Tambah foto produk',
                            child: Material(
                              color: AppColors.warmSand,
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: InkWell(
                                onTap: canEdit
                                    ? () => _showPhotoSheet(context, controller)
                                    : null,
                                child: _buildContent(
                                  picked: picked,
                                  currentUrl: currentUrl,
                                  supported: supported,
                                  textTheme: textTheme,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (uploading)
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: const _UploadOverlay(),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (picked != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_upload_outlined,
                            size: 16,
                            color: _photoInfoColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Belum diunggah',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _photoInfoColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (removing)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 16,
                            color: _photoInfoColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Foto akan dihapus saat produk disimpan.',
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 12,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: saving
                                ? null
                                : controller.undoRemovePhoto,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.heritageBrown,
                              minimumSize: const Size(48, 48),
                            ),
                            child: const Text('Batalkan'),
                          ),
                        ],
                      ),
                    ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 16,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                error,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 12,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (supported)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: OutlinedButton.icon(
                        onPressed: canEdit
                            ? () => _showPhotoSheet(context, controller)
                            : null,
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(hasPhoto ? 'Ganti foto' : 'Tambah foto'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.heritageBrown,
                          side: const BorderSide(color: AppColors.borderSand),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildContent({
    required PickedProductPhoto? picked,
    required String? currentUrl,
    required bool supported,
    required TextTheme textTheme,
  }) {
    if (picked != null) {
      return Image.file(
        File(picked.path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _EmptyPhotoContent(
          text: 'Foto tidak dapat ditampilkan',
          icon: Icons.broken_image_outlined,
          textTheme: textTheme,
        ),
      );
    }

    if (currentUrl != null) {
      return AppNetworkImage(
        url: currentUrl,
        width: double.infinity,
        height: double.infinity,
      );
    }

    return CustomPaint(
      painter: const _DashedRRectPainter(
        color: AppColors.borderSand,
        radius: 16,
      ),
      child: _EmptyPhotoContent(
        text: supported
            ? 'Tambah foto produk'
            : ProductPhotoService.unsupportedMessage,
        icon: Icons.image_outlined,
        textTheme: textTheme,
      ),
    );
  }
}

class _EmptyPhotoContent extends StatelessWidget {
  const _EmptyPhotoContent({
    required this.text,
    required this.icon,
    required this.textTheme,
  });

  final String text;
  final IconData icon;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppColors.mutedBrown),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadOverlay extends StatelessWidget {
  const _UploadOverlay();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Mengunggah foto',
      child: Container(
        color: AppColors.charcoal.withValues(alpha: 0.6),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.softWhite,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Mengunggah foto…',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.softWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Garis tepi putus-putus untuk area foto kosong (Design System §14.1).
class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );

    const dash = 6.0;
    const gap = 4.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;

      while (distance < metric.length) {
        final end = distance + dash;
        canvas.drawPath(
          metric.extractPath(
            distance,
            end > metric.length ? metric.length : end,
          ),
          paint,
        );
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

Future<void> _showPhotoSheet(
  BuildContext context,
  SellerProductFormController controller,
) async {
  final hasNew = controller.pickedPhoto.value != null;
  final hasSaved =
      controller.currentPhotoUrl != null && !controller.removePhoto.value;

  final action = await showModalBottomSheet<_PhotoAction>(
    context: context,
    useSafeArea: true,
    backgroundColor: AppColors.ivoryCream,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Kamera'),
            onTap: () => Navigator.of(sheetContext).pop(_PhotoAction.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Galeri'),
            onTap: () => Navigator.of(sheetContext).pop(_PhotoAction.gallery),
          ),
          if (hasNew || hasSaved)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: Text(
                hasNew ? 'Batalkan foto baru' : 'Hapus foto',
                style: const TextStyle(color: AppColors.error),
              ),
              onTap: () => Navigator.of(sheetContext).pop(_PhotoAction.remove),
            ),
        ],
      ),
    ),
  );

  if (action == null || !context.mounted) return;

  switch (action) {
    case _PhotoAction.camera:
      await controller.pickPhoto(PhotoSource.camera);
    case _PhotoAction.gallery:
      await controller.pickPhoto(PhotoSource.gallery);
    case _PhotoAction.remove:
      // Membatalkan pilihan baru tidak perlu konfirmasi.
      if (controller.pickedPhoto.value != null) {
        controller.clearPickedPhoto();
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Hapus foto produk ini?'),
          content: const Text('Foto akan dihapus saat Anda menyimpan produk.'),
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

      if (confirmed == true) controller.removeCurrentPhoto();
  }
}
