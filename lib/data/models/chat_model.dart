/// Peran seseorang dalam satu percakapan chat.
enum ChatRole { buyer, seller }

class ChatModel {
  const ChatModel({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.storeId,
    required this.buyerName,
    required this.storeName,
    this.lastMessage = '',
    this.lastMessageAt,
    this.lastSenderId,
    this.unreadByBuyer = 0,
    this.unreadBySeller = 0,
    this.createdAt,
    this.participants = const [],
  });

  final String id;
  final String buyerId;
  final String sellerId;
  final String storeId;
  final List<String> participants;

  /// Nama disalin saat chat dibuat (profil pengguna lain tidak dapat dibaca).
  final String buyerName;
  final String storeName;

  /// Cuplikan pesan terakhir. Kosong bila belum ada pesan.
  final String lastMessage;
  final DateTime? lastMessageAt;
  final String? lastSenderId;

  /// Jumlah pesan yang belum dibaca oleh masing-masing pihak.
  final int unreadByBuyer;
  final int unreadBySeller;

  final DateTime? createdAt;

  static const String fallbackBuyerName = 'Pembeli';
  static const String fallbackStoreName = 'Toko';

  /// ID percakapan: `{buyerId}_{storeId}`.
  static String buildId({required String buyerId, required String storeId}) {
    return '${buyerId}_$storeId';
  }

  factory ChatModel.fromMap(String id, Map<String, dynamic> map) {
    return ChatModel(
      id: id,
      buyerId: _string(map['buyerId']),
      sellerId: _string(map['sellerId']),
      storeId: _string(map['storeId']),
      buyerName: _nonEmpty(map['buyerName'], fallbackBuyerName),
      storeName: _nonEmpty(map['storeName'], fallbackStoreName),
      lastMessage: _string(map['lastMessage']),
      lastMessageAt: _date(map['lastMessageAt']),
      lastSenderId: _nullableString(map['lastSenderId']),
      unreadByBuyer: _count(map['unreadByBuyer']),
      unreadBySeller: _count(map['unreadBySeller']),
      createdAt: _date(map['createdAt']),
      participants: (map['participants'] is List)
          ? List<String>.from((map['participants'] as List).whereType<String>())
          : const [],
    );
  }

  /// Data minimum terisi dan ID sesuai `{buyerId}_{storeId}`.
  bool get isValid {
    return buyerId.isNotEmpty &&
        sellerId.isNotEmpty &&
        storeId.isNotEmpty &&
        id == buildId(buyerId: buyerId, storeId: storeId);
  }

  /// Sudah ada minimal satu pesan.
  bool get hasMessages => lastMessage.trim().isNotEmpty;

  bool isParticipant(String uid) =>
      uid == buyerId || uid == sellerId || participants.contains(uid);

  ChatRole? roleOf(String uid) {
    if (uid.isEmpty) return null;
    if (uid == buyerId) return ChatRole.buyer;
    if (uid == sellerId) return ChatRole.seller;
    return null;
  }

  int unreadFor(ChatRole role) {
    return role == ChatRole.buyer ? unreadByBuyer : unreadBySeller;
  }

  bool hasUnreadFor(ChatRole role) => unreadFor(role) > 0;

  /// Nama pihak lawan: pembeli melihat nama toko, seller melihat nama pembeli.
  String otherPartyName(ChatRole role) {
    return role == ChatRole.buyer ? storeName : buyerName;
  }

  static String _string(dynamic value) => value is String ? value : '';

  static String? _nullableString(dynamic value) {
    return value is String && value.isNotEmpty ? value : null;
  }

  static String _nonEmpty(dynamic value, String fallback) {
    return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
  }

  static int _count(dynamic value) {
    if (value is! num) return 0;
    final count = value.toInt();
    return count < 0 ? 0 : count;
  }

  static DateTime? _date(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
