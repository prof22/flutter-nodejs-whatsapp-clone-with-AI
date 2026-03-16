import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';


import '../../../core/constants/app_colors.dart';
import '../../../models/message_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({super.key, required this.chatId, required this.title});

  final String chatId;
  final String title;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final _picker = ImagePicker();
  bool _showEmoji = false;
  bool _isTyping = false;


  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 60,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendText() async {
    final value = _text.text.trim();
    if (value.isEmpty) return;
    _text.clear();
    await ref
        .read(sendMessageProvider.notifier)
        .send(chatId: widget.chatId, content: value, type: MessageType.text);
    setState(() => _isTyping = false);
    _scrollToBottom();

  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    // TODO: upload to backend and replace with Cloudinary URL.
    await ref
        .read(sendMessageProvider.notifier)
        .send(
          chatId: widget.chatId,
          content: picked.path,
          type: MessageType.image,
        );
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final myId = auth.user?.id ?? '';
    final messagesAsync = ref.watch(messagesProvider(widget.chatId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.whatsappTeal,
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(radius: 16, child: Icon(Icons.person, size: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'online',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.videocam, color: Colors.white),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call, color: Colors.white),
          ),
          PopupMenuButton<String>(
            iconColor: Colors.white,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'view', child: Text('View contact')),
              PopupMenuItem(
                value: 'media',
                child: Text('Media, links, and docs'),
              ),
              PopupMenuItem(value: 'search', child: Text('Search')),
              PopupMenuItem(value: 'mute', child: Text('Unmute notifications')),
              PopupMenuItem(
                value: 'disappear',
                child: Text('Disappearing messages'),
              ),
              PopupMenuItem(value: 'wallpaper', child: Text('Wallpapers')),
              PopupMenuItem(value: 'more', child: Text('More  ▸')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: AppColors.chatBgLight,
              child: messagesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text(e.toString())),
                data: (messages) {
                  _scrollToBottom();
                  return ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final m = messages[index];
                      final mine = m.senderId == myId;
                      return _Bubble(message: m, isMine: mine);
                    },
                  );
                },
              ),
            ),
          ),
          _Composer(
            controller: _text,
            showEmoji: _showEmoji,
            isTyping: _isTyping,
            onChanged: (v) {
              setState(() => _isTyping = v.trim().isNotEmpty);
            },
            onToggleEmoji: () => setState(() => _showEmoji = !_showEmoji),
            onAttach: _pickImage,
            onSend: _sendText,
          ),

          if (_showEmoji)
            SizedBox(
              height: 260,
              child: EmojiPicker(
                onEmojiSelected: (_, emoji) {
                  _text.text += emoji.emoji;
                },
                config: const Config(
                  emojiViewConfig: EmojiViewConfig(
                    columns: 8,
                    emojiSizeMax: 26,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final bg = isMine ? AppColors.outgoingBubble : AppColors.incomingBubble;
    final align = isMine ? MainAxisAlignment.end : MainAxisAlignment.start;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
      bottomLeft: Radius.circular(isMine ? 12 : 0),
      bottomRight: Radius.circular(isMine ? 0 : 12),
    );

    Widget content;
    if (message.type == MessageType.image) {
      final isUrl = message.content.startsWith('http');
      content = ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: isUrl
            ? CachedNetworkImage(
                imageUrl: message.content,
                width: 220,
                height: 180,
                fit: BoxFit.cover,
                placeholder: (c, _) => const SizedBox(
                  width: 220,
                  height: 180,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (c, _, __) => const SizedBox(
                  width: 220,
                  height: 180,
                  child: Center(child: Icon(Icons.broken_image)),
                ),
              )
            : Image.file(
                File(message.content),
                width: 220,
                height: 180,
                fit: BoxFit.cover,
              ),
      );
    } else {
      content = Text(message.content, style: const TextStyle(fontSize: 15));
    }

    final ticks = isMine
        ? Icon(
            Icons.done_all,
            size: 16,
            color: message.isRead ? Colors.blue : Colors.black45,
          )
        : const SizedBox.shrink();

    final time = DateFormat('h:mm a').format(message.createdAt);

    return Row(
      mainAxisAlignment: align,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(color: bg, borderRadius: radius),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 10,
                    right: isMine ? 30 : 10,
                    top: 8,
                    bottom: 12,
                  ),
                  child: content,
                ),
                Positioned(
                  right: 8,
                  bottom: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black45,
                        ),
                      ),
                      if (isMine) ...[
                        const SizedBox(width: 4),
                        ticks,
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.showEmoji,
    required this.isTyping,
    required this.onChanged,
    required this.onToggleEmoji,
    required this.onAttach,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool showEmoji;
  final bool isTyping;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggleEmoji;
  final VoidCallback onAttach;
  final VoidCallback onSend;


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: onToggleEmoji,
                      icon: Icon(
                        showEmoji
                            ? Icons.keyboard
                            : Icons.emoji_emotions_outlined,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        onChanged: onChanged,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onAttach,
                      icon: Icon(
                        Icons.attach_file,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.camera_alt, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            FloatingActionButton(
              heroTag: 'send',
              mini: true,
              backgroundColor: AppColors.whatsappTeal,
              onPressed: onSend,
              child: const Icon(
                Icons.send,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
