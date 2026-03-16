import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/socket_provider.dart';
import '../../chats/presentation/chats_list_screen.dart';
import '../../chats/presentation/status_screen.dart';
import '../../chats/presentation/calls_screen.dart';
import '../../chats/presentation/community_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeNotifier = ref.read(appThemeProvider.notifier);
    final socket = ref.watch(socketProvider);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.whatsappTeal,
          title: Text(
            'WhatsApp',
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.camera_alt_outlined),
              color: Colors.white,
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.search),
              color: Colors.white,
              onPressed: () {},
            ),
            PopupMenuButton<String>(
              iconColor: Colors.white,
              onSelected: (value) {
                if (value == 'theme') themeNotifier.toggleTheme();
                if (value == 'logout') ref.read(authProvider.notifier).logout();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'theme', child: Text('Toggle theme')),
                PopupMenuItem(value: 'logout', child: Text('Logout')),
              ],
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kToolbarHeight),
            child: Column(
              children: [
                TabBar(
                  indicatorWeight: 3,
                  tabs: const [
                    Tab(icon: Icon(Icons.groups),),
                    Tab(text: 'Chats'),
                    Tab(text: 'Status'),
                    Tab(text: 'Calls'),
                  ],
                ),
                if (!socket.connected)
                  Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    color: AppColors.whatsappTeal,
                    child: const Text(
                      'Connecting…',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            CommunityScreen(),
            ChatsListScreen(),
            StatusScreen(),
            CallsScreen(),
          ],
        ),
      ),
    );
  }
}

