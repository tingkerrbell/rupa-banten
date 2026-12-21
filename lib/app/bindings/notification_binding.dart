import 'package:get/get.dart';

import '../../presentation/controller/notification_controller.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NotificationController>()) {
      Get.lazyPut<NotificationController>(
        () => NotificationController(),
        fenix: true,
      );
    }
  }
}
