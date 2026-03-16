enum MessageType { text, image }

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final MessageType type;
  final DateTime createdAt;
  final bool isRead;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.type,
    required this.createdAt,
    required this.isRead,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final chatData = json['chatId'] ?? json['chat'] ?? '';
    final chatId =
        (chatData is Map ? (chatData['_id'] ?? chatData['id']) : chatData)
            .toString();
    final senderId =
        (json['senderId'] ??
                (json['sender'] is Map
                    ? (json['sender']['_id'] ?? json['sender']['id'])
                    : json['sender']) ??
                '')
            .toString();
    final imageUrl = (json['imageUrl'] ?? '').toString();
    final rawContent = (json['content'] ?? '').toString();
    final typeStr = (json['type'] ?? '').toString();
    final isImage = typeStr == 'image' || imageUrl.isNotEmpty;

    return MessageModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      chatId: chatId,
      senderId: senderId,
      content: isImage
          ? (imageUrl.isNotEmpty ? imageUrl : rawContent)
          : rawContent,
      type: isImage ? MessageType.image : MessageType.text,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }
}
