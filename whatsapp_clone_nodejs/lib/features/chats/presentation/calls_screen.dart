import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.whatsappTeal,
        onPressed: () {},
        child: const Icon(Icons.add_call),
      ),
      body: ListView(
        children: [
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.whatsappTeal,
              child: const Icon(Icons.link, color: Colors.white),
            ),
            title: const Text(
              'Create call link',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              'Share a link for your WhatsApp call',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              'Recent',
              style: TextStyle(color: Colors.black54),
            ),
          ),
          _CallTile(
            name: 'Wade',
            subtitle: 'Today, 7:50 am',
            isIncoming: false,
          ),
          _CallTile(
            name: 'Jorge',
            subtitle: 'Today, 7:25 am',
            isIncoming: true,
          ),
          const SizedBox(height: 28),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.lock, size: 14, color: Colors.black45),
                SizedBox(width: 6),
                Text(
                  'Your personal calls are ',
                  style: TextStyle(fontSize: 12, color: Colors.black45),
                ),
                Text(
                  'end-to-end encrypted',
                  style: TextStyle(fontSize: 12, color: AppColors.whatsappTeal),
                ),
              ],
            ),
          ),
          const SizedBox(height: 140),
        ],
      ),
    );
  }
}

class _CallTile extends StatelessWidget {
  const _CallTile({
    required this.name,
    required this.subtitle,
    required this.isIncoming,
  });

  final String name;
  final String subtitle;
  final bool isIncoming;

  @override
  Widget build(BuildContext context) {
    final arrow = isIncoming ? Icons.call_received : Icons.call_made;
    final arrowColor = isIncoming ? Colors.red : Colors.teal;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: const CircleAvatar(radius: 24, child: Icon(Icons.person)),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: isIncoming ? Colors.red : Colors.black,
        ),
      ),
      subtitle: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(arrow, size: 16, color: arrowColor),
          const SizedBox(width: 6),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
      trailing: const Icon(Icons.call, color: AppColors.whatsappTeal),
      onTap: () {},
    );
  }
}

