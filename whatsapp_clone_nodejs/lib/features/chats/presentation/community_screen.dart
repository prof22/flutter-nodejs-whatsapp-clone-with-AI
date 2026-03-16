import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xFFDFF3F1),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.groups,
                size: 92,
                color: AppColors.whatsappGreen,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Stay connected with a community',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              "Communities bring members together in topic-based groups, and make\n"
              "it easy to get admin announcements. Any community you're added to\n"
              "will appear here.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.black54,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Text(
                'See example communities',
                style: TextStyle(color: AppColors.whatsappTeal),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.whatsappTeal,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              onPressed: () {},
              child: const Text('Start your community'),
            ),
          ),
        ],
      ),
    );
  }
}

