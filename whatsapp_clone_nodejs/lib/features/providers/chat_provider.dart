import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/chat_model.dart';
import '../../models/message_model.dart';
import '../../services/api_service.dart';
import 'auth_provider.dart';
import 'socket_provider.dart';

final _uuid = const Uuid();

class ChatsNotifier extends AutoDisposeAsyncNotifier<List<ChatModel>> {
  @override
  Future<List<ChatModel>> build() async {
    final auth = ref.watch(authProvider);
    if (!auth.isAuthed) return const [];
    final api = ref.read(apiServiceProvider);
    final socket = ref.read(socketProvider.notifier).service;

    final chats = await api.fetchChats(currentUserId: auth.user!.id);

    void onChatUpdate(dynamic data) {
      try {
        final map = Map<String, dynamic>.from(data as Map);
        final chatId = map['chatId'].toString();
        final lastMsgMap = Map<String, dynamic>.from(map['lastMessage'] as Map);
        final lastMsg = MessageModel.fromJson(lastMsgMap);

        state.whenData((currentChats) {
          final index = currentChats.indexWhere((c) => c.id == chatId);
          if (index != -1) {
            final updated = List<ChatModel>.from(currentChats);
            updated[index] = updated[index].copyWith(
              lastMessage: lastMsg,
              // Optionally increment unreadCount if not from current user
              unreadCount: lastMsg.senderId != auth.user!.id 
                ? updated[index].unreadCount + 1 
                : updated[index].unreadCount,
            );
            // Move to top
            final chat = updated.removeAt(index);
            updated.insert(0, chat);
            state = AsyncData(updated);
          } else {
            // If it's a new chat not in list, maybe refresh
            refresh();
          }
        });
      } catch (e) {
        print('Error in onChatUpdate: $e');
      }
    }

    void onChatNew(dynamic data) {
      try {
        final map = Map<String, dynamic>.from(data as Map);
        final chat = ChatModel.fromJson(map, currentUserId: auth.user!.id);
        state.whenData((currentChats) {
          if (!currentChats.any((c) => c.id == chat.id)) {
            state = AsyncData([chat, ...currentChats]);
          }
        });
      } catch (e) {
        print('Error in onChatNew: $e');
      }
    }

    socket.on('chat:update', onChatUpdate);
    socket.on('chat:new', onChatNew);

    ref.onDispose(() {
      socket.off('chat:update', onChatUpdate);
      socket.off('chat:new', onChatNew);
    });

    return chats;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final auth = ref.read(authProvider);
      if (!auth.isAuthed) return const [];
      return ref.read(apiServiceProvider).fetchChats(currentUserId: auth.user!.id);
    });
  }
}

final chatsProvider =
    AutoDisposeAsyncNotifierProvider<ChatsNotifier, List<ChatModel>>(
        ChatsNotifier.new);

final messagesProvider =
    StreamProvider.family.autoDispose<List<MessageModel>, String>((ref, chatId) {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthed) return const Stream.empty();

  final api = ref.read(apiServiceProvider);
  final socket = ref.read(socketProvider.notifier).service;

  final controller = StreamController<List<MessageModel>>();
  var current = <MessageModel>[];

  Future<void> loadInitial() async {
    try {
      current = await api.fetchMessages(chatId: chatId);
      if (!controller.isClosed) controller.add(List.unmodifiable(current));
    } catch (e) {
      controller.addError(e);
    }
  }

  void onIncoming(dynamic data) {
    try {
      final map = Map<String, dynamic>.from(data as Map);
      final msg = MessageModel.fromJson(map);
      if (msg.chatId != chatId) return;
      current = [...current, msg];
      controller.add(List.unmodifiable(current));
    } catch (_) {}
  }

  loadInitial();
  
  void joinRoom() {
    print('Joining chat room: $chatId');
    socket.emit('chat:join', {'chatId': chatId});
  }

  joinRoom();
  socket.on('message:new', onIncoming);

  // Re-join on reconnection
  final connSub = ref.read(socketProvider.notifier).service.connectionStream.listen((connected) {
    if (connected) joinRoom();
  });

  ref.onDispose(() {
    connSub.cancel();
    socket.emit('chat:leave', {'chatId': chatId});
    socket.off('message:new', onIncoming);
    controller.close();
  });

  return controller.stream;
});

class SendMessageNotifier extends AutoDisposeNotifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> send({
    required String chatId,
    required String content,
    required MessageType type,
  }) async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthed) {
      state = AsyncError('Not authenticated', StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    try {
      final socket = ref.read(socketProvider.notifier).service;
      final api = ref.read(apiServiceProvider);

      if (socket.isConnected) {
        socket.emit('message:send', {
          'chatId': chatId,
          'content': type == MessageType.image ? null : content,
          'imageUrl': type == MessageType.image ? content : null,
        });
      } else {
        await api.sendMessage(chatId: chatId, content: content, type: type);
      }
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final sendMessageProvider =
    AutoDisposeNotifierProvider<SendMessageNotifier, AsyncValue<void>>(
        SendMessageNotifier.new);

