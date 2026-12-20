/// نموذج الرسالة داخل المحادثة
class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime? createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
  });

  factory ChatMessage.fromDoc(dynamic doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    return ChatMessage(
      id: doc.id,
      senderId: (map['senderId'] ?? '') as String,
      text: (map['text'] ?? '') as String,
      createdAt: (map['createdAt'] as dynamic)?.toDate(),
    );
  }
}

/// نموذج المحادثة (بيانات القائمة)
class Chat {
  final String id;
  final List<String> participants;
  final Map<String, String> names;
  final Map<String, String> roles;
  final String lastMessage;
  final String? lastSenderId;
  final DateTime? lastMessageAt;

  const Chat({
    required this.id,
    required this.participants,
    this.names = const {},
    this.roles = const {},
    this.lastMessage = '',
    this.lastSenderId,
    this.lastMessageAt,
  });

  factory Chat.fromDoc(dynamic doc, String myUid) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    final namesRaw = map['names'] as Map<String, dynamic>? ?? {};
    final rolesRaw = map['roles'] as Map<String, dynamic>? ?? {};
    return Chat(
      id: doc.id,
      participants:
          (map['participants'] as List<dynamic>? ?? []).cast<String>(),
      names: namesRaw.map((k, v) => MapEntry(k, v.toString())),
      roles: rolesRaw.map((k, v) => MapEntry(k, v.toString())),
      lastMessage: (map['lastMessage'] ?? '') as String,
      lastSenderId: map['lastSenderId'] as String?,
      lastMessageAt: (map['lastMessageAt'] as dynamic)?.toDate(),
    );
  }

  /// اسم الطرف الآخر
  String otherName(String myUid) => names[participants.firstWhere(
        (p) => p != myUid,
        orElse: () => myUid,
      )] ?? 'مستخدم';
}
