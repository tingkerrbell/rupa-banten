
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../data/providers/remote/firebase_messaging.dart';

class NotificationService extends GetxService {
  final FirebaseMessagingProvider _provider;

  NotificationService({
    FirebaseMessagingProvider? provider,
  }) : _provider = provider ?? FirebaseMessagingProvider();

  bool _initialized = false;

  final RxnString _installationId = RxnString();

  String? get installationId => _installationId.value;

  // Reactive FID stream for AuthController.
  RxnString get installationIdChanges => _installationId;

  String get platform {
    if (kIsWeb) return 'web';

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      default:
        return 'other';
    }
  }

  Future<void> initialize() async {
    if (_initialized) return;

    await _provider.requestPermission();

    // Listen before registering the installation.
    _provider.onRegistered.listen((id) {
      _installationId.value = id;
      debugPrint('RUPA_BANTEN_FID: $id');
    });

    // Foreground notifications.
    _provider.onMessage.listen((message) {
      final notification = message.notification;

      if (notification != null) {
        Get.snackbar(
          notification.title ?? 'Rupa Banten',
          notification.body ?? 'Ada notifikasi baru.',
          snackPosition: SnackPosition.TOP,
        );
      }
    });

    // Notification opened from background.
    _provider.onMessageOpenedApp.listen((message) {
      _handleNotificationOpened(message.data);
    });

    // Notification opened from terminated state.
    final initialMessage = await _provider.getInitialMessage();

    if (initialMessage != null) {
      _handleNotificationOpened(initialMessage.data);
    }

    await _provider.register();

    _initialized = true;
  }

  void _handleNotificationOpened(Map<String, dynamic> data) {
    // Navigation will be implemented later.
  }
}
