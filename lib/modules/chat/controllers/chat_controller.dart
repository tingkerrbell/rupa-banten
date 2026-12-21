import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../presentation/controller/auth_controller.dart';

class ChatSummary {
  ChatSummary(this.id, this.data);

  final String id;
  final Map<String, dynamic> data;

  String get lastMessage => data['lastMessage'] as String? ?? '';

  DateTime? get lastAt => (data['lastMessageAt'] as Timestamp?)?.toDate();

  String titleFor(String myUid) {
    return data['buyerId'] == myUid
        ? (data['storeName'] as String? ?? 'Toko')
        : (data['buyerName'] as String? ?? 'Pembeli');
  }
}

class ChatMessage {
  ChatMessage(this.senderId, this.text, this.createdAt);

  final String senderId;
  final String text;
  final DateTime? createdAt;
}

class ChatListController extends GetxController {
  final _db = FirebaseFirestore.instance;
  final _auth = Get.find<AuthController>();

  final chats = <ChatSummary>[].obs;
  final isLoading = true.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  String get uid => _auth.currentUser.value!.uid;

  @override
  void onInit() {
    super.onInit();

    _subscription = _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .listen(
          (snapshot) {
            final list =
                snapshot.docs
                    .map((doc) => ChatSummary(doc.id, doc.data()))
                    .toList()
                  ..sort(
                    (a, b) => (b.lastAt ?? DateTime(0)).compareTo(
                      a.lastAt ?? DateTime(0),
                    ),
                  );

            chats.assignAll(list);
            isLoading.value = false;
          },
          onError: (error) {
            debugPrint('CHAT LIST ERROR: $error');
            isLoading.value = false;
          },
        );
  }

  @override
  void onClose() {
    unawaited(_subscription?.cancel());
    super.onClose();
  }
}

class ChatRoomController extends GetxController {
  final _db = FirebaseFirestore.instance;
  final _auth = Get.find<AuthController>();

  final args = Get.arguments as Map<String, dynamic>;

  final messages = <ChatMessage>[].obs;
  final isSending = false.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _messagesSubscription;

  bool _markReadInProgress = false;

  String get uid => _auth.currentUser.value!.uid;

  String get _buyerId => args['buyerId'] as String? ?? uid;

  String get _sellerId => args['sellerId'] as String;

  String get _storeId => args['storeId'] as String;

  late final String chatId = '${_buyerId}_$_storeId';

  String get title => uid == _buyerId
      ? (args['storeName'] as String? ?? 'Toko')
      : (args['buyerName'] as String? ?? 'Pembeli');

  DocumentReference<Map<String, dynamic>> get _chatRef =>
      _db.collection('chats').doc(chatId);

  @override
  void onInit() {
    super.onInit();

    _messagesSubscription = _chatRef
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            messages.assignAll(
              snapshot.docs.map((doc) {
                final data = doc.data();

                return ChatMessage(
                  data['senderId'] as String? ?? '',
                  data['text'] as String? ?? '',
                  (data['createdAt'] as Timestamp?)?.toDate(),
                );
              }),
            );

            // Jika ruang chat sedang dibuka, pesan masuk langsung dibaca.
            unawaited(_markAsRead());
          },
          onError: (error) {
            debugPrint('CHAT ROOM ERROR: $error');
          },
        );

    unawaited(_markAsRead());
  }

  Future<void> _markAsRead() async {
    if (_markReadInProgress) return;

    _markReadInProgress = true;

    try {
      await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(_chatRef);

        if (!snapshot.exists) return;

        final data = snapshot.data() ?? {};

        final counts = Map<String, dynamic>.from(
          data['unreadCounts'] as Map? ?? {},
        );

        final currentCount = counts[uid];

        if (currentCount is num && currentCount > 0) {
          counts[uid] = 0;

          transaction.update(_chatRef, {'unreadCounts': counts});
        }
      });
    } catch (error) {
      debugPrint('CHAT MARK READ ERROR: $error');
    } finally {
      _markReadInProgress = false;
    }
  }

  Future<void> send(String raw) async {
    final text = raw.trim();

    if (text.isEmpty || isSending.value) return;

    if (uid != _buyerId && uid != _sellerId) {
      Get.snackbar('Gagal', 'Akun tidak memiliki akses ke percakapan ini.');
      return;
    }

    isSending.value = true;

    try {
      final recipientId = uid == _buyerId ? _sellerId : _buyerId;

      final messageRef = _chatRef.collection('messages').doc();

      await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(_chatRef);

        final existingData = snapshot.data() ?? {};

        final unreadCounts = Map<String, dynamic>.from(
          existingData['unreadCounts'] as Map? ?? {},
        );

        final senderUnread = unreadCounts[uid];
        final recipientUnread = unreadCounts[recipientId];

        unreadCounts[uid] = senderUnread is num ? senderUnread.toInt() : 0;

        unreadCounts[recipientId] =
            (recipientUnread is num ? recipientUnread.toInt() : 0) + 1;

        transaction.set(_chatRef, {
          'participants': [_buyerId, _sellerId],
          'buyerId': _buyerId,
          'sellerId': _sellerId,
          'storeId': _storeId,
          'storeName': args['storeName'] ?? 'Toko',
          'buyerName':
              args['buyerName'] ?? _auth.currentUser.value?.name ?? 'Pembeli',
          'lastMessage': text,
          'lastMessageAt': FieldValue.serverTimestamp(),
          'lastSenderId': uid,
          'lastMessageId': messageRef.id,
          'unreadCounts': unreadCounts,
        }, SetOptions(merge: true));

        transaction.set(messageRef, {
          'senderId': uid,
          'text': text,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (error, stackTrace) {
      debugPrint('CHAT SEND ERROR: $error\n$stackTrace');

      Get.snackbar('Gagal', 'Pesan tidak terkirim.');
    } finally {
      isSending.value = false;
    }
  }

  @override
  void onClose() {
    unawaited(_messagesSubscription?.cancel());
    super.onClose();
  }
}
