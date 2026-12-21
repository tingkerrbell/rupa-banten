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

  // Judul = nama lawan bicara
  String titleFor(String myUid) =>
      data['buyerId'] == myUid
          ? (data['storeName'] as String? ?? 'Toko')
          : (data['buyerName'] as String? ?? 'Pembeli');
}

class ChatMessage {
  ChatMessage(this.senderId, this.text, this.createdAt);
  final String senderId, text;
  final DateTime? createdAt; // null = masih terkirim (pending)
}

// ---------- Daftar chat ----------
class ChatListController extends GetxController {
  final _db = FirebaseFirestore.instance;
  final _auth = Get.find<AuthController>();

  final chats = <ChatSummary>[].obs;
  final isLoading = true.obs;

  String get uid => _auth.currentUser.value!.uid;

  @override
  void onInit() {
    super.onInit();
    _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .listen((snap) {
      final list = snap.docs.map((d) => ChatSummary(d.id, d.data())).toList()
        ..sort((a, b) => (b.lastAt ?? DateTime(0)).compareTo(a.lastAt ?? DateTime(0)));
      chats.assignAll(list);
      isLoading.value = false;
    }, onError: (e) {
      debugPrint('CHAT LIST ERROR: $e');
      isLoading.value = false;
    });
  }
}

// ---------- Ruang chat ----------
class ChatRoomController extends GetxController {
  final _db = FirebaseFirestore.instance;
  final _auth = Get.find<AuthController>();

  // arguments: {storeId, storeName, sellerId, buyerId, buyerName?}
  final args = Get.arguments as Map<String, dynamic>;

  final messages = <ChatMessage>[].obs; // terbaru di index 0
  final isSending = false.obs;

  String get uid => _auth.currentUser.value!.uid;
  String get _buyerId => args['buyerId'] as String? ?? uid;
  late final String chatId = '${_buyerId}_${args['storeId']}';
  String get title => uid == _buyerId
      ? (args['storeName'] as String? ?? 'Toko')
      : (args['buyerName'] as String? ?? 'Pembeli');

  DocumentReference<Map<String, dynamic>> get _chatRef => _db.collection('chats').doc(chatId);

  @override
  void onInit() {
    super.onInit();
    _chatRef
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      messages.assignAll(snap.docs.map((d) {
        final m = d.data();
        return ChatMessage(
          m['senderId'] as String? ?? '',
          m['text'] as String? ?? '',
          (m['createdAt'] as Timestamp?)?.toDate(),
        );
      }));
    }, onError: (e) => debugPrint('CHAT ROOM ERROR: $e'));
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty) return;
    isSending.value = true;
    try {
      final batch = _db.batch();
      batch.set(
        _chatRef,
        {
          'participants': [_buyerId, args['sellerId']],
          'buyerId': _buyerId,
          'sellerId': args['sellerId'],
          'storeId': args['storeId'],
          'storeName': args['storeName'],
          'buyerName': args['buyerName'] ?? _auth.currentUser.value?.name ?? 'Pembeli',
          'lastMessage': text,
          'lastMessageAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      batch.set(_chatRef.collection('messages').doc(), {
        'senderId': uid,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } catch (e, st) {
      debugPrint('CHAT SEND ERROR: $e\n$st');
      Get.snackbar('Gagal', 'Pesan tidak terkirim.');
    }
    isSending.value = false;
  }
}