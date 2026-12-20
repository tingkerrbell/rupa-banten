import '../models/chat_message_model.dart';
import '../models/chat_model.dart';

/// Kontrak akses data chat buyer-seller (1-ke-1).
abstract class ChatRepository {
  /// Jumlah pesan terbaru yang dimuat per percakapan.
  static const int defaultMessageLimit = 50;

  Future<ChatModel> getOrCreateChat({
    required String buyerId,
    required String buyerName,
    required String storeId,
    required String storeName,
  });

  /// Mengambil satu chat berdasarkan ID, atau null bila tidak ada.
  Future<ChatModel?> getChatById(String chatId);

  Stream<List<ChatModel>> watchChatsByUser({
    required String userId,
    required ChatRole role,
  });

  Stream<List<ChatMessageModel>> watchMessages(
    String chatId, {
    int limit = defaultMessageLimit,
  });

   Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required ChatRole senderRole,
    required String text,
  });

  /// Mengatur penghitung belum dibaca milik [role] menjadi 0.
  Future<void> markAsRead({required String chatId, required ChatRole role});
}