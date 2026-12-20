import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../data/models/chat_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/chat_repository.dart';
import 'auth_controller.dart';

/// Kondisi layar daftar chat.
enum ChatListStatus { loading, empty, ready, error }

/// Controller daftar chat (dipakai buyer dan seller).
class ChatListController extends GetxController {
  ChatListController({
    ChatRepository? chatRepository,
    UserModel? Function()? currentUserResolver,
  }) : _chatRepository = chatRepository ?? Get.find<ChatRepository>(),
       _currentUserResolver = currentUserResolver ?? _defaultUserResolver;

  static const String sessionMessage =
      'Sesi akun tidak ditemukan. Silakan login ulang.';
  static const String loadFailedMessage =
      'Gagal memuat percakapan. Periksa koneksi lalu coba lagi.';

  final ChatRepository _chatRepository;
  final UserModel? Function() _currentUserResolver;

  static UserModel? _defaultUserResolver() {
    return Get.find<AuthController>().currentUser.value;
  }

  // State layar.
  final Rx<ChatListStatus> status = ChatListStatus.loading.obs;
  final RxString errorMessage = ''.obs;

  /// Pesan bila stream gagal tetapi daftar lama masih ditampilkan.
  final RxnString refreshError = RxnString();

  // Data.
  final RxList<ChatModel> chats = <ChatModel>[].obs;

  StreamSubscription<List<ChatModel>>? _subscription;

  /// UID pengguna saat ini, atau null bila belum login.
  String? get currentUid => _currentUserResolver()?.uid;

  /// Peran daftar ini, mengikuti peran aktif akun.
  ChatRole get role {
    return _currentUserResolver()?.activeRole == 'seller'
        ? ChatRole.seller
        : ChatRole.buyer;
  }

  @override
  void onReady() {
    super.onReady();
    _subscribe();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _subscription = null;
    super.onClose();
  }

  /// Memuat ulang dengan layar loading (tombol "Coba Lagi").
  void retry() => _subscribe();

  void _subscribe() {
    _subscription?.cancel();
    _subscription = null;

    refreshError.value = null;
    status.value = ChatListStatus.loading;

    final uid = currentUid;

    if (uid == null || uid.isEmpty) {
      _fail(sessionMessage);
      return;
    }

    _subscription = _chatRepository
        .watchChatsByUser(userId: uid, role: role)
        .listen(
          (list) {
            if (isClosed) return;

            refreshError.value = null;
            chats.assignAll(list);
            status.value = list.isEmpty
                ? ChatListStatus.empty
                : ChatListStatus.ready;
          },
          onError: (Object error) {
            debugPrint('Chat list: stream gagal: $error');
            if (isClosed) return;

            // Stream Firestore berhenti setelah error. Data lama tetap
            // ditampilkan; "Coba Lagi" memasang stream baru.
            if (chats.isNotEmpty) {
              refreshError.value = loadFailedMessage;
            } else {
              _fail(loadFailedMessage);
            }
          },
        );
  }

  void _fail(String message) {
    errorMessage.value = message;
    status.value = ChatListStatus.error;
  }

  /// Peran pengguna pada chat ini; cadangan: peran daftar.
  ChatRole roleIn(ChatModel chat) => chat.roleOf(currentUid ?? '') ?? role;

  /// Nama pihak lawan (pembeli melihat nama toko, seller melihat nama pembeli).
  String nameOf(ChatModel chat) => chat.otherPartyName(roleIn(chat));

  /// Jumlah pesan belum dibaca oleh pengguna saat ini pada chat ini.
  int unreadOf(ChatModel chat) => chat.unreadFor(roleIn(chat));

  /// Pesan terakhir dikirim oleh pengguna saat ini.
  bool lastSentByMe(ChatModel chat) {
    final uid = currentUid;
    return uid != null && uid.isNotEmpty && chat.lastSenderId == uid;
  }

  /// Total pesan belum dibaca di seluruh chat. Panggil di dalam Obx.
  int get totalUnread => chats.fold(0, (sum, chat) => sum + unreadOf(chat));
}