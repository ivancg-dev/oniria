import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';
import 'package:oniria_app/core/screens/auth/login_screen.dart';
import 'package:oniria_app/core/services/session_service.dart';
import 'package:oniria_app/core/theme/app_colors.dart';
import 'package:oniria_app/main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String userName = '';
  String userEmail = '';

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final name = await SessionService.getUserName();
    final email = await SessionService.getUserEmail();

    setState(() {
      userName = name ?? '';
      userEmail = email ?? '';
    });
  }

  Future<void> logout(BuildContext context) async {
    await SessionService.logout();

    if (!context.mounted) {
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: ListView(
          children: [
            Text(
              l10n.settings,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.languageAndAccount,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 32),
            _SettingsCard(
              title: l10n.account,
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.person_outline,
                    label: l10n.nameLabel,
                    value: userName,
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.alternate_email,
                    label: l10n.emailLabel,
                    value: userEmail,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SettingsCard(
              title: l10n.language,
              child: Row(
                children: [
                  _LanguageButton(
                    label: 'ES',
                    locale: const Locale('es'),
                  ),
                  const SizedBox(width: 12),
                  _LanguageButton(
                    label: 'EN',
                    locale: const Locale('en'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SettingsCard(
              title: l10n.logout,
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    logout(context);
                  },
                  icon: const Icon(Icons.logout),
                  label: Text(l10n.logout),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingsCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.gold.withOpacity(0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.gold,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 17,
                ),
              ),
            ],
          ),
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
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          OniriaApp.setLocale(locale);
        },
        child: Text(label),
      ),
    );
  }
}