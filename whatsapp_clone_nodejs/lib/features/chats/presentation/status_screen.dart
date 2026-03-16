import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Minimal placeholder matching WhatsApp structure.
    return Scaffold(
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'edit',
            mini: true,
            backgroundColor: Colors.grey.shade200,
            foregroundColor: Colors.black87,
            onPressed: () {},
            child: const Icon(Icons.edit),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'camera',
            backgroundColor: AppColors.whatsappTeal,
            onPressed: () {},
            child: const Icon(Icons.camera_alt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: const CircleAvatar(radius: 24, child: Icon(Icons.person)),
            title: const Text('My status'),
            subtitle: Text(
              'Tap to add status update',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text('Recent updates', style: TextStyle(color: Colors.black54)),
          ),
          _StatusTile(name: 'Wade', time: 'Today, 8:02 am'),
          _StatusTile(name: 'Jorge', time: 'Today, 7:10 am'),
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({required this.name, required this.time});
  final String name;
  final String time;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.whatsappTeal, width: 2),
        ),
        child: const CircleAvatar(child: Icon(Icons.person)),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(time, style: TextStyle(color: Colors.grey.shade600)),
      onTap: () {},
    );
  }
}

