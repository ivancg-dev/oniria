import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../services/api_exception.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../utils/localization_utils.dart';
import '../widgets/async_state_view.dart';
import 'auth/login_screen.dart';
import 'main_screen.dart';

/// Pantalla inicial que valida la sesion antes de entrar al flujo principal.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  ApiException? _error;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
    _checkSession();
  }

  Future<void> _checkSession() async {
    if (mounted) {
      setState(() {
        _isChecking = true;
        _error = null;
      });
    }

    await Future<void>.delayed(const Duration(milliseconds: 900));
    final token = await SessionService.getToken();

    if (!mounted) {
      return;
    }

    if (token == null) {
      _goToLogin();
      return;
    }

    try {
      final user = await ApiService.instance.getCurrentUser();
      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainScreen(user: user)),
      );
    } on ApiException catch (exception) {
      if (!mounted) {
        return;
      }

      if (exception.isUnauthorized) {
        _goToLogin();
        return;
      }

      setState(() {
        _isChecking = false;
        _error = exception;
      });
    }
  }

  void _goToLogin() {
    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
        child: SafeArea(
          child: _error != null && !_isChecking
              ? AsyncStateView(
                  icon: Icons.cloud_off_outlined,
                  message: localizedApiError(context, _error!),
                  onRetry: _checkSession,
                )
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const _SplashMoon(),
                        const SizedBox(height: 30),
                        const Text(
                          'ONIRIA',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.subtitle,
                          style: const TextStyle(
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
      ),
    );
  }
}

/// Icono animado de marca usado durante la comprobacion de sesion.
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
            AppColors.goldLight.withValues(alpha: 0.95),
            AppColors.gold.withValues(alpha: 0.45),
            Colors.transparent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.32),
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
