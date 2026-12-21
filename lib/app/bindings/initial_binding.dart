import 'package:get/get.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/services/supabase_storage_service.dart';

import '../../core/services/notification_service.dart';
import '../../core/services/cart_sync_service.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/repositories/checkout_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/store_repository.dart';

import '../../data/repositories/implementations/firebase_auth_repository.dart';
import '../../data/repositories/implementations/firestore_cart_repository.dart';
import '../../data/repositories/implementations/firestore_checkout_repository.dart';
import '../../data/repositories/implementations/firestore_order_repository.dart';
import '../../data/repositories/implementations/firestore_product_repository.dart';
import '../../data/repositories/implementations/firestore_store_repository.dart';

import '../../data/providers/local/connectivity_plus.dart';
import '../../data/providers/local/sqlite_provider.dart';

import '../../presentation/controller/auth_controller.dart';
import '../../presentation/controller/notification_controller.dart';

import '../../data/repositories/device_repository.dart';
import '../../data/repositories/implementations/firestore_device_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/implementations/firestore_notification_repository.dart';

import '../../modules/chat/controllers/chat_unread_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Services
    Get.put<NotificationService>(NotificationService(), permanent: true);

    unawaited(
      Get.find<NotificationService>().initialize().catchError((Object error) {
        debugPrint('Notification initialization error: $error');
      }),
    );

    Get.put<SupabaseStorageService>(SupabaseStorageService(), permanent: true);

    // Repositories
    Get.lazyPut<AuthRepository>(() => FirebaseAuthRepository(), fenix: true);

    Get.lazyPut<ProductRepository>(
      () => FirestoreProductRepository(
        sqliteProvider: Get.find<SQLiteProvider>(),
      ),
      fenix: true,
    );

    Get.lazyPut<StoreRepository>(
      () =>
          FirestoreStoreRepository(sqliteProvider: Get.find<SQLiteProvider>()),
      fenix: true,
    );

    Get.lazyPut<CartRepository>(() => FirestoreCartRepository(), fenix: true);

    Get.lazyPut<OrderRepository>(
      () =>
          FirestoreOrderRepository(sqliteProvider: Get.find<SQLiteProvider>()),
      fenix: true,
    );
    Get.lazyPut<CheckoutRepository>(
      () => FirestoreCheckoutRepository(),
      fenix: true,
    );

    Get.lazyPut<DeviceRepository>(
      () => FirestoreDeviceRepository(),
      fenix: true,
    );
    // Local Database & Connectivity
    Get.put<SQLiteProvider>(SQLiteProvider(), permanent: true);

    Get.put<ConnectivityProvider>(ConnectivityProvider(), permanent: true);

    // Cart Sync
    Get.lazyPut<CartSyncService>(
      () => CartSyncService(
        sqliteProvider: Get.find<SQLiteProvider>(),
        cartRepository: Get.find<CartRepository>(),
        connectivityProvider: Get.find<ConnectivityProvider>(),
      ),
      fenix: true,
    );

    // Global Authentication Controller
    Get.put<AuthController>(AuthController(), permanent: true);

    // Global Chat Unread Controller
    Get.put<ChatUnreadController>(ChatUnreadController(), permanent: true);

    Get.lazyPut<NotificationRepository>(
      () => FirestoreNotificationRepository(),
      fenix: true,
    );

    Get.lazyPut<NotificationController>(
      () => NotificationController(),
      fenix: true,
    );
  }
}
