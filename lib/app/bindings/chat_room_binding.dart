import 'package:get/get.dart';

import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/implementations/firestore_chat_repository.dart';
import '../../presentation/controller/chat_room_controller.dart';

/// Binding halaman ruang chat (dipakai buyer dan seller).
class ChatRoomBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ChatRepository>()) {
      Get.lazyPut<ChatRepository>(
        () => FirestoreChatRepository(),
        fenix: true,
      );
    }

    Get.lazyPut<ChatRoomController>(() => ChatRoomController());
  }
}