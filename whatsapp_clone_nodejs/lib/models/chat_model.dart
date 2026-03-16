import 'message_model.dart';
import 'user_model.dart';

class ChatModel {
  final String id;
  final UserModel peer;
  final MessageModel? lastMessage;
  final int unreadCount;
  final bool peerOnline;

  const ChatModel({
    required this.id,
    required this.peer,
    required this.lastMessage,
    required this.unreadCount,
    required this.peerOnline,
  });

  factory ChatModel.fromJson(
    Map<String, dynamic> json, {
    required String currentUserId,
  }) {
    final participants = (json['participants'] as List?) ?? const [];
    final users = participants
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final peer =
        users.firstWhere((u) => u.id != currentUserId, orElse: () => users[0]);

    final lastMessage = json['lastMessage'] == null
        ? null
        : MessageModel.fromJson(json['lastMessage'] as Map<String, dynamic>);

    return ChatModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      peer: peer,
      lastMessage: lastMessage,
      unreadCount: (json['unreadCount'] ?? 0) as int,
      peerOnline: peer.isOnline,
    );
  }

  ChatModel copyWith({
    MessageModel? lastMessage,
    int? unreadCount,
    bool? peerOnline,
  }) {
    return ChatModel(
      id: id,
      peer: peer,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      peerOnline: peerOnline ?? this.peerOnline,
    );
  }
}

