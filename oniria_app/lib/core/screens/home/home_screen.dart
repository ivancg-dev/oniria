import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  final Map<String, dynamic> user;

  const HomeScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Oniria',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome, ${user['name']}',
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}