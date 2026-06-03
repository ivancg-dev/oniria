import 'package:flutter/material.dart';
import 'package:oniria_app/core/screens/auth/register_screen.dart';
import 'package:oniria_app/core/screens/main_screen.dart';
import 'package:oniria_app/l10n/app_localizations.dart';
import 'package:oniria_app/main.dart';
import '../../services/api_service.dart';
import '../..//theme/app_colors.dart';
import '../home/home_screen.dart';
import '../../services/session_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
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
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LanguageSelector(),
                const Spacer(),
                const _MoonMark(),
                const SizedBox(height: 24),
                Text(
                  l10n.appName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: AppColors.gold,
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.mutedText,
                    fontSize: 18,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 44),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.card.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.08),
                        blurRadius: 32,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: l10n.email,
                          prefixIcon: const Icon(
                            Icons.alternate_email,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: l10n.password,
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final user = await ApiService.login(
                              email: emailController.text,
                              password: passwordController.text,
                            );

                            if (!mounted) return;

                            if (user == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Invalid credentials'),
                                ),
                              );
                              return;
                            }

                            await SessionService.saveUser(user);

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MainScreen(user: user),
                              ),
                            );
                          },
                          child: Text(l10n.login),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    );
                  },
                  child: Text(
                    l10n.register,
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 16,
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _LanguageButton(
          label: 'ES',
          locale: const Locale('es'),
        ),
        const Text(
          '|',
          style: TextStyle(color: AppColors.mutedText),
        ),
        _LanguageButton(
          label: 'EN',
          locale: const Locale('en'),
        ),
      ],
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String label;
  final Locale locale;

  const _LanguageButton({
    required this.label,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        OniriaApp.setLocale(locale);
      },
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.goldLight,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _MoonMark extends StatelessWidget {
  const _MoonMark();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 82,
        height: 82,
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
              color: AppColors.gold.withValues(alpha: 0.28),
              blurRadius: 42,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.nightlight_round,
            color: AppColors.background,
            size: 38,
          ),
        ),
      ),
    );
  }
}