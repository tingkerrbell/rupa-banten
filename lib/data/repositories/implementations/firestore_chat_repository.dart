import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/chat_message_model.dart';
import '../../models/chat_model.dart';
import '../../providers/remote/firestore_provider.dart';
import '../chat_repository.dart';

class FirestoreChatRepository implements ChatRepository {
  // FirestoreProvider tidak menyediakan batch/transaction, sehingga instance
  // FirebaseFirestore dipegang langsung untuk dua kebutuhan itu.
  FirestoreChatRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _provider = FirestoreProvider(firestore: firestore);

  final FirebaseFirestore _firestore;
  final FirestoreProvider _provider;

  static const String _chats = 'chats';
  static const String _messages = 'messages';
  static const int _nameMaxLength = 100;
  static final RegExp _whitespace = RegExp(r'\s+');

  @override
  Future<ChatModel> getOrCreateChat({
    required String buyerId,
    required String buyerName,
    required String storeId,
    required String storeName,
  }) async {
    final buyer = buyerId.trim();
    final store = storeId.trim();

    if (buyer.isEmpty || store.isEmpty) {
      throw ArgumentError('buyerId dan storeId wajib diisi.');
    }
    if (buyer == store) {
      throw ArgumentError('Pembeli tidak dapat chat dengan tokonya sendiri.');
    }

    final chatId = ChatModel.buildId(buyerId: buyer, storeId: store);
    final ref = _provider.document('$_chats/$chatId');
    final safeBuyerName = _clip(buyerName, ChatModel.fallbackBuyerName);
    final safeStoreName = _clip(storeName, ChatModel.fallbackStoreName);

    // Transaksi: bila dua pihak memanggil bersamaan, percobaan kedua membaca
    // dokumen yang sudah dibuat dan tidak menimpanya.
    return _firestore.runTransaction<ChatModel>((tx) async {
      final snapshot = await tx.get(ref);

      if (snapshot.exists) {
        final existing = _chatFromDoc(snapshot);
        if (existing == null || !existing.isValid) {
          throw StateError('Data chat tidak valid.');
        }
        return existing;
      }

      tx.set(ref, {
        'id': chatId,
        'buyerId': buyer,
        'sellerId': store,
        'storeId': store,
        'buyerName': safeBuyerName,
        'storeName': safeStoreName,
        'participants': [buyer, store],
        'lastMessage': '',
        'lastMessageAt': null,
        'lastSenderId': null,
        'unreadByBuyer': 0,
        'unreadBySeller': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return ChatModel(
        id: chatId,
        buyerId: buyer,
        sellerId: store,
        storeId: store,
        buyerName: safeBuyerName,
        storeName: safeStoreName,
        participants: [buyer, store],
        createdAt: DateTime.now(),
      );
    });
  }

  @override
  Future<ChatModel?> getChatById(String chatId) async {
    final snapshot = await _provider.document('$_chats/$chatId').get();

    if (!snapshot.exists) return null;

    final chat = _chatFromDoc(snapshot);
    return (chat != null && chat.isValid) ? chat : null;
  }

  @override
  Stream<List<ChatModel>> watchChatsByUser({
    required String userId,
    required ChatRole role,
  }) {
    return _provider
        .collection(_chats)
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
          final chats = <ChatModel>[];
          for (final doc in snapshot.docs) {
            final chat = _chatFromDoc(doc);
            if (chat != null &&
                chat.isValid &&
                chat.isParticipant(userId) &&
                chat.hasMessages) {
              chats.add(chat);
            }
          }
          chats.sort(_compareNewestFirst);
          return chats;
        });
  }

  @override
  Stream<List<ChatMessageModel>> watchMessages(
    String chatId, {
    int limit = ChatRepository.defaultMessageLimit,
  }) {
    return _provider
        .collection('$_chats/$chatId/$_messages')
        .orderBy('createdAt', descending: true)
        .limit(limit.clamp(1, 200))
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(_messageFromDoc)
              .where((m) => m.senderId.isNotEmpty && m.text.isNotEmpty)
              .toList();
        });
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required ChatRole senderRole,
    required String text,
  }) async {
    final normalized = ChatMessageModel.normalizeText(text);
    final error = ChatMessageModel.validateText(normalized);

    if (error != null) throw ArgumentError(error);
    if (chatId.isEmpty || senderId.isEmpty) {
      throw ArgumentError('chatId dan senderId wajib diisi.');
    }

    final chatRef = _provider.document('$_chats/$chatId');
    final messageRef = _provider.collection('$_chats/$chatId/$_messages').doc();

    // Penghitung belum dibaca milik pihak lawan.
    final counterField = senderRole == ChatRole.buyer
        ? 'unreadBySeller'
        : 'unreadByBuyer';

    final batch = _firestore.batch();

    batch.set(messageRef, {
      'senderId': senderId,
      'text': normalized,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(chatRef, {
      'lastMessage': ChatMessageModel.previewOf(normalized),
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastSenderId': senderId,
      counterField: FieldValue.increment(1),
    });

    await batch.commit();
  }

  @override
  Future<void> markAsRead({
    required String chatId,
    required ChatRole role,
  }) async {
    final ref = _provider.document('$_chats/$chatId');
    final field = role == ChatRole.buyer ? 'unreadByBuyer' : 'unreadBySeller';

    await _firestore.runTransaction<void>((tx) async {
      final snapshot = await tx.get(ref);
      final data = snapshot.data();

      if (!snapshot.exists || data == null) return;

      final current = data[field];
      if (current is! num || current <= 0) return; // Sudah 0: tidak menulis.

      tx.update(ref, {field: 0});
    });
  }

  // Konversi dokumen
  ChatModel? _chatFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;

    final lastMessage = data['lastMessage'];
    final hasMessage = lastMessage is String && lastMessage.trim().isNotEmpty;

    return ChatModel.fromMap(
      doc.id,
      _plain(
        data,
        pending: doc.metadata.hasPendingWrites,
        estimateKeys: {'createdAt', if (hasMessage) 'lastMessageAt'},
      ),
    );
  }

  ChatMessageModel _messageFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return ChatMessageModel.fromMap(
      doc.id,
      _plain(
        doc.data() ?? const <String, dynamic>{},
        pending: doc.metadata.hasPendingWrites,
        estimateKeys: const {'createdAt'},
      ),
    );
  }

  /// Mengubah Timestamp menjadi DateTime. Bidang waktu yang masih null
  /// karena menunggu timestamp server (pending) diberi estimasi sekarang.
  Map<String, dynamic> _plain(
    Map<String, dynamic> data, {
    required bool pending,
    required Set<String> estimateKeys,
  }) {
    return data.map((key, value) {
      if (value is Timestamp) return MapEntry(key, value.toDate());

      if (value == null && pending && estimateKeys.contains(key)) {
        return MapEntry(key, DateTime.now());
      }

      return MapEntry(key, value);
    });
  }

  static String _clip(String value, String fallback) {
    final text = value.trim().replaceAll(_whitespace, ' ');
    if (text.isEmpty) return fallback;

    final runes = text.runes;
    if (runes.length <= _nameMaxLength) return text;

    return String.fromCharCodes(runes.take(_nameMaxLength));
  }

  /// Terbaru lebih dulu; tanpa tanggal ditaruh paling akhir.
  static int _compareNewestFirst(ChatModel a, ChatModel b) {
    final aTime = a.lastMessageAt ?? a.createdAt;
    final bTime = b.lastMessageAt ?? b.createdAt;

    if (aTime == null && bTime == null) return a.id.compareTo(b.id);
    if (aTime == null) return 1;
    if (bTime == null) return -1;

    return bTime.compareTo(aTime);
  }
}
