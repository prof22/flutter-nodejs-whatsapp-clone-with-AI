import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:whatsapp_clone_nodejs/features/providers/socket_provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../providers/chat_provider.dart';
import 'chat_room_screen.dart';
import 'select_contact_screen.dart';

class ChatsListScreen extends ConsumerWidget {
  const ChatsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(chatsProvider);
    final socket = ref.watch(socketProvider);

    return Scaffold(
      // appBar: AppBar(
      //   title: Column(
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     children: [
      //       const Text('WhatsApp'),
      //       if (!socket.connected)
      //         const Text(
      //           'Connecting...',
      //           style: TextStyle(fontSize: 12, color: Colors.white70),
      //         ),
      //     ],
      //   ),
      //   backgroundColor: AppColors.whatsappTeal,
      // ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.whatsappTeal,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SelectContactScreen()),
          );
        },
        child: const Icon(Icons.message),
      ),
      body: chatsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (chats) {
          if (chats.isEmpty) {
            return const Center(child: Text('No chats yet'));
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(chatsProvider.notifier).refresh(),
            child: ListView.separated(
              itemCount: chats.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final chat = chats[index];
                final last = chat.lastMessage;
                final time = last == null
                    ? ''
                    : DateFormat('h:mm a').format(last.createdAt);

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.grey.shade200,
                    child: Text(
                      chat.peer.name.isNotEmpty ? chat.peer.name[0] : '?',
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                  title: Text(
                    chat.peer.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    last?.content ?? 'Hello there! How’s your day going?',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        time,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (chat.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.whatsappTeal,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${chat.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChatRoomScreen(
                          chatId: chat.id,
                          title: chat.peer.name,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
