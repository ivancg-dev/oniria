import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../services/api_exception.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/localization_utils.dart';
import '../../widgets/language_selector.dart';
import '../main_screen.dart';
import 'register_screen.dart';

/// Pantalla de acceso que autentica y abre la zona privada.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = await ApiService.instance.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainScreen(user: user)),
      );
    } on ApiException catch (exception) {
      if (mounted) {
        _showMessage(localizedApiError(context, exception));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(26),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 52,
                  ),
                  child: IntrinsicHeight(
                    child: AutofillGroup(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Align(
                              alignment: Alignment.centerRight,
                              child: LanguageSelector(),
                            ),
                            const Spacer(),
                            const _MoonMark(),
                            const SizedBox(height: 24),
                            Text(
                              l10n.appName,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(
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
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppColors.mutedText,
                                    fontSize: 18,
                                    letterSpacing: 0.5,
                                  ),
                            ),
                            const SizedBox(height: 44),
                            _LoginCard(
                              emailController: _emailController,
                              passwordController: _passwordController,
                              isSubmitting: _isSubmitting,
                              onSubmit: _submit,
                            ),
                            const SizedBox(height: 20),
                            TextButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () async {
                                      final created =
                                          await Navigator.push<bool>(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const RegisterScreen(),
                                            ),
                                          );

                                      if (created == true && context.mounted) {
                                        _showMessage(l10n.registerSuccess);
                                      }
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Contenedor visual del formulario de login.
class _LoginCard extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const _LoginCard({
    required this.emailController,
    required this.passwordController,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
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
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: l10n.email,
              prefixIcon: const Icon(
                Icons.alternate_email,
                color: AppColors.goldLight,
              ),
            ),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) {
                return l10n.requiredField;
              }
              if (!email.contains('@') || !email.contains('.')) {
                return l10n.invalidEmail;
              }
              if (email.length > 254) {
                return l10n.emailTooLong;
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: passwordController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              labelText: l10n.password,
              prefixIcon: const Icon(
                Icons.lock_outline,
                color: AppColors.goldLight,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.requiredField;
              }
              if (value.length > 72) {
                return l10n.passwordTooLong;
              }
              return null;
            },
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.login),
            ),
          ),
        ],
      ),
    );
  }
}

/// Marca visual reutilizada en las pantallas de autenticacion.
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
