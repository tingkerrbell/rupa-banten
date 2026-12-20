import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controller/seller_store_form_controller.dart';
import 'utils/store_form_validator.dart';
import 'utils/store_location_helper.dart';

/// [SellerStoreFormController]. Halaman ini harus dibuka bersama
/// SellerStoreFormBinding, mis.:
/// `Get.to(() => const SellerStoreFormView(), binding: SellerStoreFormBinding())`.
///
/// Menutup halaman dengan `Get.back(result: true)` bila toko berhasil
/// disimpan, agar pemanggil (dashboard) dapat memuat ulang datanya.
class SellerStoreFormView extends GetView<SellerStoreFormController> {
  const SellerStoreFormView({super.key});

  @override
  Widget build(BuildContext context) {
    // canPop: false agar tombol kembali (AppBar, gesture, tombol sistem)
    // selalu lewat _handleBack. Penutupan lewat Get.back() tidak diblokir.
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
              case StoreFormStatus.loading:
                return const _LoadingState();
              case StoreFormStatus.error:
                return _ErrorState(
                  message: controller.loadError.value,
                  onRetry: controller.loadStore,
                );
              case StoreFormStatus.ready:
                return _FormBody(controller: controller);
            }
          }),
        ),
      ),
    );
  }
}

// Aksi (kembali dan simpan)

Future<void> _handleBack(SellerStoreFormController controller) async {
  // Selama proses simpan, kembali diabaikan agar hasilnya tidak menggantung.
  if (controller.isSaving.value) return;

  if (!controller.hasUnsavedChanges) {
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
  SellerStoreFormController controller,
) async {
  FocusManager.instance.primaryFocus?.unfocus();

  final result = await controller.submit();
  if (!context.mounted) return;

  switch (result) {
    case StoreSaveResult.success:
      _showMessage(context, 'Toko berhasil disimpan.');
      Get.back(result: true);
    case StoreSaveResult.unchanged:
      _showMessage(context, 'Tidak ada perubahan yang perlu disimpan.');
      Get.back(result: false);
    case StoreSaveResult.invalid:
    case StoreSaveResult.offline:
    case StoreSaveResult.failed:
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
            'Memuat data toko…',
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
              'Data toko gagal dimuat',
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

  final SellerStoreFormController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
                Obx(() {
                  if (controller.isEditMode.value) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Lengkapi informasi toko agar pembeli dapat mengenal '
                      'produk lokal Anda.',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  );
                }),
                _StoreTextField(
                  label: 'Nama Toko',
                  hint: 'Contoh: Kerajinan Anyaman Baduy',
                  textController: controller.nameController,
                  error: controller.nameError,
                  isSaving: controller.isSaving,
                  onChanged: controller.onNameChanged,
                  maxLength: StoreFormValidator.nameMaxLength,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                _StoreTextField(
                  label: 'Alamat Toko',
                  hint: 'Jalan, desa/kelurahan, kecamatan, kota/kabupaten',
                  textController: controller.addressController,
                  error: controller.addressError,
                  isSaving: controller.isSaving,
                  onChanged: controller.onAddressChanged,
                  maxLength: StoreFormValidator.addressMaxLength,
                  keyboardType: TextInputType.streetAddress,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  minLines: 2,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                _LocationField(controller: controller),
                const SizedBox(height: 16),
                _StoreTextField(
                  label: 'Deskripsi (opsional)',
                  hint: 'Ceritakan singkat tentang toko dan produk Anda',
                  textController: controller.descriptionController,
                  error: controller.descriptionError,
                  isSaving: controller.isSaving,
                  onChanged: controller.onDescriptionChanged,
                  maxLength: StoreFormValidator.descriptionMaxLength,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 6,
                ),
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

class _StoreTextField extends StatelessWidget {
  const _StoreTextField({
    required this.label,
    required this.hint,
    required this.textController,
    required this.error,
    required this.isSaving,
    required this.onChanged,
    required this.maxLength,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.minLines,
    this.maxLines = 1,
  });

  final String label;
  final String hint;
  final TextEditingController textController;
  final RxnString error;
  final RxBool isSaving;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final TextInputType? keyboardType;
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

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.controller});

  final SellerStoreFormController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final saving = controller.isSaving.value;

      return ElevatedButton(
        onPressed: saving ? null : () => _submit(context, controller),
        style: ElevatedButton.styleFrom(
          // Tetap terbaca saat memuat (tidak tampil pudar seperti nonaktif).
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

/// Pesan gagal simpan. Ditandai ikon dan teks, tidak hanya warna, dan
/// diumumkan ke pembaca layar saat muncul.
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

class _LocationField extends StatelessWidget {
  const _LocationField({required this.controller});

  final SellerStoreFormController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final saving = controller.isSaving.value;
      final locating = controller.isLocating.value;
      final lat = controller.latitude.value;
      final lng = controller.longitude.value;
      final label = controller.locationLabel.value;
      final error = controller.locationError.value;
      final hasCoords = lat != null && lng != null;
      final hasAnyLocation = hasCoords || (label != null && label.isNotEmpty);
      final disabled = saving || locating;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lokasi Toko (GPS)',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ambil koordinat GPS perangkat, lalu pilih wilayah di Banten. '
            'Lokasi tampil bersama alamat toko.',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: AppColors.mutedBrown,
            ),
          ),
          const SizedBox(height: 8),
          if (hasCoords)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppColors.heritageBrown,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Koordinat: ${StoreLocationHelper.formatCoord(lat)}, '
                      '${StoreLocationHelper.formatCoord(lng)}',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final area in StoreLocationHelper.bantenAreas)
                ChoiceChip(
                  label: Text(area),
                  selected: label == area,
                  onSelected: disabled
                      ? null
                      : (_) => controller.onLocationLabelChanged(area),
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
                    color: label == area
                        ? AppColors.softWhite
                        : AppColors.charcoal,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: disabled ? null : controller.pickLocation,
                  icon: locating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.heritageBrown,
                          ),
                        )
                      : const Icon(Icons.my_location_outlined),
                  label: Text(
                    locating
                        ? 'Mengambil lokasi…'
                        : (hasCoords ? 'Perbarui Lokasi' : 'Ambil Lokasi'),
                  ),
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
              if (hasAnyLocation) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: disabled ? null : controller.clearLocation,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Hapus'),
                ),
              ],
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
