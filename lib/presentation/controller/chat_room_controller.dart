import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/repositories/chat_repository.dart';
import 'auth_controller.dart';
import 'chat_room_args.dart';

/// Kondisi pemuatan ruang chat.
enum ChatRoomStatus { loading, ready, error }

/// Hasil percobaan mengirim pesan.
enum ChatSendResult {
  /// Terkirim; input dikosongkan.
  success,

  /// Teks tidak valid; pesan ada di [ChatRoomController.sendError].
  invalid,

  /// Offline; pesan ada di [ChatRoomController.sendError].
  offline,

  /// Gagal; teks dipertahankan, pesan ada di [ChatRoomController.sendError].
  failed,
}

/// Controller ruang chat (dipakai buyer dan seller).
class ChatRoomController extends GetxController {
  ChatRoomController({
    ChatRepository? chatRepository,
    UserModel? Function()? currentUserResolver,
    Future<bool> Function()? connectivityChecker,
    ChatRoomArgs? args,
  }) : _chatRepository = chatRepository ?? Get.find<ChatRepository>(),
       _currentUserResolver = currentUserResolver ?? _defaultUserResolver,
       _connectivityChecker =
           connectivityChecker ?? _defaultConnectivityChecker,
       _args = args ?? ChatRoomArgs.parse(Get.arguments);

  static const Duration sendTimeout = Duration(seconds: 15);

  static const String sessionMessage =
      'Sesi akun tidak ditemukan. Silakan login ulang.';
  static const String notFoundMessage = 'Percakapan tidak ditemukan.';
  static const String noAccessMessage =
      'Anda tidak memiliki akses ke percakapan ini.';
  static const String selfChatMessage =
      'Anda tidak dapat mengirim pesan ke toko sendiri.';
  static const String offlineOpenMessage =
      'Anda sedang offline. Percakapan tidak dapat dibuka.';
  static const String loadFailedMessage =
      'Gagal membuka percakapan. Periksa koneksi lalu coba lagi.';
  static const String messagesFailedMessage =
      'Pesan gagal dimuat. Periksa koneksi lalu coba lagi.';
  static const String offlineSendMessage =
      'Anda sedang offline. Pesan tidak dapat dikirim.';
  static const String sendFailedMessage =
      'Pesan gagal dikirim. Periksa koneksi lalu coba lagi.';
  static const String sendTimeoutMessage =
      'Koneksi lambat. Pesan mungkin sudah terkirim; periksa percakapan '
      'sebelum mengirim ulang.';

  static const int maxTextLength = ChatMessageModel.maxTextLength;

  final ChatRepository _chatRepository;
  final UserModel? Function() _currentUserResolver;
  final Future<bool> Function() _connectivityChecker;
  final ChatRoomArgs _args;

  static UserModel? _defaultUserResolver() {
    return Get.find<AuthController>().currentUser.value;
  }

  static Future<bool> _defaultConnectivityChecker() {
    return Get.find<ConnectivityProvider>().isConnected;
  }

  // Input.
  final TextEditingController inputController = TextEditingController();
  final RxBool hasText = false.obs;

  // State layar.
  final Rx<ChatRoomStatus> status = ChatRoomStatus.loading.obs;
  final RxString loadError = ''.obs;
  final RxBool isSending = false.obs;
  final RxnString sendError = RxnString();

  /// Pesan bila stream pesan gagal setelah ruang terbuka.
  final RxnString messagesError = RxnString();

  // Data.
  final Rxn<ChatModel> chat = Rxn<ChatModel>();

  /// Pesan terbaru di atas (urutan dari repository).
  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;

  StreamSubscription<List<ChatMessageModel>>? _messagesSubscription;
  bool _isLoading = false;
  bool _firstSnapshot = true;
  String? _newestIncomingId;

  String get currentUid => _currentUserResolver()?.uid ?? '';

  /// Peran pengguna pada chat ini (cadangan: buyer sebelum chat termuat).
  ChatRole get myRole => chat.value?.roleOf(currentUid) ?? ChatRole.buyer;

  /// Judul layar: nama pihak lawan, atau nama toko dari argumen saat memuat.
  String get title {
    final room = chat.value;
    if (room != null) return room.otherPartyName(myRole);

    return _args.storeName ?? 'Percakapan';
  }

  bool get canSend =>
      status.value == ChatRoomStatus.ready &&
      hasText.value &&
      !isSending.value;

  bool isMine(ChatMessageModel message) => message.isSentBy(currentUid);

  @override
  void onInit() {
    super.onInit();
    inputController.addListener(_onInputChanged);
  }

  @override
  void onReady() {
    super.onReady();
    loadRoom();
  }

  @override
  void onClose() {
    _messagesSubscription?.cancel();
    _messagesSubscription = null;
    inputController.removeListener(_onInputChanged);
    inputController.dispose();
    super.onClose();
  }

  void _onInputChanged() {
    final has = inputController.text.trim().isNotEmpty;
    if (hasText.value != has) hasText.value = has;

    if (sendError.value != null) sendError.value = null;
  }

 // Membuka ruang
  
  /// Memuat ulang ruang (tombol "Coba Lagi").
  Future<void> retry() => loadRoom();

  Future<void> loadRoom() async {
    if (_isLoading) return;
    _isLoading = true;

    await _messagesSubscription?.cancel();
    _messagesSubscription = null;
    _firstSnapshot = true;
    _newestIncomingId = null;

    status.value = ChatRoomStatus.loading;
    loadError.value = '';
    messagesError.value = null;

    try {
      final user = _currentUserResolver();
      final uid = user?.uid ?? '';

      if (uid.isEmpty) {
        _failLoad(sessionMessage);
        return;
      }
      if (!_args.isValid) {
        _failLoad(notFoundMessage);
        return;
      }

      final ChatModel room;
      final chatId = _args.chatId;

      if (chatId != null) {
        final loaded = await _chatRepository.getChatById(chatId);
        if (isClosed) return;

        if (loaded == null) {
          _failLoad(notFoundMessage);
          return;
        }
        if (!loaded.isParticipant(uid)) {
          _failLoad(noAccessMessage);
          return;
        }

        room = loaded;
      } else {
        final storeId = _args.storeId!;

        if (storeId == uid) {
          _failLoad(selfChatMessage);
          return;
        }
        if (!await _isOnline()) {
          _failLoad(offlineOpenMessage);
          return;
        }

        room = await _chatRepository.getOrCreateChat(
          buyerId: uid,
          buyerName: user?.name ?? '',
          storeId: storeId,
          storeName: _args.storeName ?? ChatModel.fallbackStoreName,
        );
        if (isClosed) return;
      }

      chat.value = room;
      _subscribeMessages(room.id);

      // Sudah ada pesan belum dibaca saat ruang dibuka.
      final role = room.roleOf(uid) ?? ChatRole.buyer;
      if (room.unreadFor(role) > 0) _markRead();

      status.value = ChatRoomStatus.ready;
    } catch (e) {
      debugPrint('Chat room: gagal membuka ruang: $e');
      if (!isClosed) _failLoad(loadFailedMessage);
    } finally {
      _isLoading = false;
    }
  }

  void _failLoad(String message) {
    loadError.value = message;
    status.value = ChatRoomStatus.error;
  }

 // Pesan realtime dan penanda dibaca
 void _subscribeMessages(String chatId) {
    _messagesSubscription = _chatRepository
        .watchMessages(chatId)
        .listen(
          _onMessages,
          onError: (Object error) {
            debugPrint('Chat room: stream pesan gagal: $error');
            if (!isClosed) messagesError.value = messagesFailedMessage;
          },
        );
  }

  void _onMessages(List<ChatMessageModel> list) {
    if (isClosed) return;

    messagesError.value = null;
    messages.assignAll(list);

    final newest = list.isEmpty ? null : list.first;
    final incoming = newest != null && !newest.isSentBy(currentUid);

    // Emisi pertama hanya mencatat pesan terakhir; penanda dibaca saat
    // membuka ruang sudah ditangani di loadRoom.
    if (_firstSnapshot) {
      _firstSnapshot = false;
      _newestIncomingId = incoming ? newest.id : null;
      return;
    }

    // Pesan baru dari lawan selama ruang terbuka. Repository hanya menulis
    // bila penghitung belum dibaca masih lebih dari 0.
    if (incoming && newest.id != _newestIncomingId) {
      _newestIncomingId = newest.id;
      _markRead();
    }
  }

  void _markRead() {
    final room = chat.value;
    if (room == null) return;

    _chatRepository.markAsRead(chatId: room.id, role: myRole).catchError((
      Object error,
    ) {
      // Gagal menandai dibaca tidak perlu mengganggu pengguna.
      debugPrint('Chat room: markAsRead gagal: $error');
    });
  }

  // Mengirim
   Future<ChatSendResult> send() async {
    final room = chat.value;

    if (isSending.value || room == null || status.value != ChatRoomStatus.ready) {
      return ChatSendResult.failed;
    }

    final original = inputController.text;
    final text = ChatMessageModel.normalizeText(original);
    final error = ChatMessageModel.validateText(text);

    if (error != null) {
      sendError.value = error;
      return ChatSendResult.invalid;
    }

    if (!await _isOnline()) {
      sendError.value = offlineSendMessage;
      return ChatSendResult.offline;
    }

    isSending.value = true;
    sendError.value = null;

    try {
      await _chatRepository
          .sendMessage(
            chatId: room.id,
            senderId: currentUid,
            senderRole: myRole,
            text: text,
          )
          .timeout(sendTimeout);

      // Kosongkan hanya bila pengguna belum mengetik teks lain.
      if (inputController.text == original) inputController.clear();

      return ChatSendResult.success;
    } on TimeoutException catch (e) {
      debugPrint('Chat room: kirim timeout: $e');
      sendError.value = sendTimeoutMessage;
      return ChatSendResult.failed;
    } catch (e) {
      debugPrint('Chat room: gagal mengirim: $e');
      sendError.value = sendFailedMessage;
      return ChatSendResult.failed;
    } finally {
      if (!isClosed) isSending.value = false;
    }
  }

  /// Jika koneksi tidak bisa ditentukan, biarkan operasi dicoba.
  Future<bool> _isOnline() async {
    try {
      return await _connectivityChecker();
    } catch (e) {
      debugPrint('Chat room: cek koneksi gagal: $e');
      return true;
    }
  }
}