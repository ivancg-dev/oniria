import 'package:flutter/material.dart';

import 'package:oniria_app/core/screens/auth/login_screen.dart';
import 'package:oniria_app/core/screens/main_screen.dart';
import 'package:oniria_app/core/services/session_service.dart';
import 'package:oniria_app/core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> fadeAnimation;
  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    fadeAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ),
    );

    controller.forward();
    checkSession();
  }

  Future<void> checkSession() async {
    await Future.delayed(const Duration(milliseconds: 1800));

    final userId = await SessionService.getUserId();
    final userName = await SessionService.getUserName();
    final userEmail = await SessionService.getUserEmail();

    if (!mounted) {
      return;
    }

    if (userId == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainScreen(
          user: {
            'id': userId,
            'name': userName,
            'email': userEmail,
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: [
              Color(0xFF2A2418),
              AppColors.background,
              AppColors.background,
            ],
          ),
        ),
        child: FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SplashMoon(),
                SizedBox(height: 30),
                Text(
                  'ONIRIA',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Where words dream',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 18,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashMoon extends StatelessWidget {
  const _SplashMoon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.goldLight.withOpacity(0.95),
            AppColors.gold.withOpacity(0.45),
            Colors.transparent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.32),
            blurRadius: 48,
            spreadRadius: 6,
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.nightlight_round,
          color: AppColors.background,
          size: 44,
        ),
      ),
    );
  }
}