import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import 'core/screens/splash_screen.dart';
import 'core/services/api_service.dart';
import 'core/services/reminder_service.dart';
import 'core/services/session_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

/// Punto de entrada de Flutter: inicializa servicios y valida la API.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ReminderService.instance.initialize();
  final configurationError = ApiService.validateConfiguration();

  runApp(
    configurationError == null
        ? const OniriaApp()
        : ConfigurationErrorApp(message: configurationError),
  );
}

/// Widget raiz de Oniria con tema, idioma y ruta inicial.
class OniriaApp extends StatefulWidget {
  const OniriaApp({super.key});

  static final localeNotifier = ValueNotifier<Locale?>(null);

  /// Cambia el idioma en caliente y lo guarda como preferencia.
  static void setLocale(Locale locale) {
    localeNotifier.value = locale;
    unawaited(SessionService.saveLocale(locale.languageCode));
  }

  @override
  State<OniriaApp> createState() => _OniriaAppState();
}

class _OniriaAppState extends State<OniriaApp> {
  @override
  void initState() {
    super.initState();
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final languageCode = await SessionService.getLocale();
    if (languageCode != null) {
      OniriaApp.localeNotifier.value = Locale(languageCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: OniriaApp.localeNotifier,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'Oniria',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('es')],
          home: const SplashScreen(),
        );
      },
    );
  }
}

/// Pantalla minima que se muestra cuando la configuracion impide arrancar.
class ConfigurationErrorApp extends StatelessWidget {
  final String message;

  const ConfigurationErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.settings_outlined,
                  color: AppColors.gold,
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Configuration error',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
