/// Satu pesan teks dalam percakapan.
class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime? createdAt;

  /// Panjang pesan maksimal (sama dengan Firestore Rules).
  static const int maxTextLength = 1000;

  /// Panjang cuplikan untuk `lastMessage`. Rules mengizinkan 200; dikurangi
  /// sebagai batas aman bila rules menghitung byte, bukan karakter.
  static const int previewLength = 180;

  factory ChatMessageModel.fromMap(String id, Map<String, dynamic> map) {
    return ChatMessageModel(
      id: id,
      senderId: map['senderId'] is String ? map['senderId'] as String : '',
      text: map['text'] is String ? map['text'] as String : '',
      createdAt: _date(map['createdAt']),
    );
  }

  bool isSentBy(String uid) => uid.isNotEmpty && senderId == uid;

  // Aturan teks pesan
  static final RegExp _manyNewlines = RegExp(r'\n{3,}');
  static final RegExp _anyWhitespace = RegExp(r'\s+');

  /// Merapikan teks sebelum dikirim: seragamkan akhir baris, batasi baris
  /// kosong beruntun, dan buang spasi di tepi.
  static String normalizeText(String? value) {
    if (value == null) return '';

    return value
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim()
        .replaceAll(_manyNewlines, '\n\n');
  }

  /// Pesan galat Indonesia, atau null bila teks (setelah dirapikan) valid.
  static String? validateText(String? value) {
    final text = normalizeText(value);

    if (text.isEmpty) return 'Pesan tidak boleh kosong.';
    if (text.runes.length > maxTextLength) {
      return 'Pesan maksimal $maxTextLength karakter.';
    }

    return null;
  }

  /// Cuplikan satu baris untuk `lastMessage` (dipotong dengan "…").
  static String previewOf(String text) {
    final singleLine = text.trim().replaceAll(_anyWhitespace, ' ');
    final runes = singleLine.runes.toList();

    if (runes.length <= previewLength) return singleLine;

    return '${String.fromCharCodes(runes.take(previewLength - 1))}…';
  }

  static DateTime? _date(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}