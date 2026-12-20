/// Argumen rute ruang chat.
class ChatRoomArgs {
  const ChatRoomArgs({this.chatId, this.storeId, this.storeName});

  final String? chatId;
  final String? storeId;
  final String? storeName;

  /// Mengurai nilai mentah `Get.arguments`. Tidak pernah melempar error.
  factory ChatRoomArgs.parse(Object? raw) {
    if (raw is ChatRoomArgs) return raw;

    if (raw is Map) {
      return ChatRoomArgs(
        chatId: _text(raw['chatId']),
        storeId: _text(raw['storeId']),
        storeName: _text(raw['storeName']),
      );
    }

    if (raw is String) return ChatRoomArgs(chatId: _text(raw));

    return const ChatRoomArgs();
  }

  /// Ada cukup informasi untuk membuka ruang chat.
  bool get isValid => chatId != null || storeId != null;

  static String? _text(Object? value) {
    if (value is! String) return null;

    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}