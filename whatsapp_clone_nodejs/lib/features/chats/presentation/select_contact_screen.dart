import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/socket_provider.dart';
import '../../../services/api_service.dart';
import 'chat_room_screen.dart';

class SelectContactScreen extends ConsumerStatefulWidget {
  const SelectContactScreen({super.key});

  @override
  ConsumerState<SelectContactScreen> createState() => _SelectContactScreenState();
}

class _SelectContactScreenState extends ConsumerState<SelectContactScreen> {
  late Future<List<UserModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(apiServiceProvider).fetchUsers();
  }

  Future<void> _startChat(UserModel user) async {
    final api = ref.read(apiServiceProvider);
    final chatId = await api.ensureChat(otherUserId: user.id);

    if (!mounted) return;

    // Ensure socket is connected; token is set during login/register
    ref.read(socketProvider);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(chatId: chatId, title: user.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.whatsappTeal,
        title: const Text('Select contact'),
      ),
      body: auth.isAuthed
          ? FutureBuilder<List<UserModel>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }
                final users = snapshot.data ?? const <UserModel>[];
                if (users.isEmpty) {
                  return const Center(child: Text('No users found'));
                }

                return ListView.separated(
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final u = users[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey.shade200,
                        child: Text(u.name.isNotEmpty ? u.name[0] : '?'),
                      ),
                      title: Text(u.name),
                      subtitle: Text(u.email),
                      trailing: u.isOnline
                          ? const Icon(Icons.circle, size: 10, color: Colors.green)
                          : null,
                      onTap: () => _startChat(u),
                    );
                  },
                );
              },
            )
          : const Center(child: Text('Please login')),
    );
  }
}

