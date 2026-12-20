import 'package:get/get.dart';

import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/implementations/firestore_chat_repository.dart';
import '../../presentation/controller/chat_list_controller.dart';

/// Binding halaman daftar chat (dipakai buyer dan seller).
class ChatListBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ChatRepository>()) {
      Get.lazyPut<ChatRepository>(
        () => FirestoreChatRepository(),
        fenix: true,
      );
    }

    Get.lazyPut<ChatListController>(() => ChatListController());
  }
}