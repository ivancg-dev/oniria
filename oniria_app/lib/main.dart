import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:oniria_app/l10n/app_localizations.dart';
import 'core/screens/splash_screen.dart';
import 'core/screens/auth/login_screen.dart';
import 'core/theme/app_theme.dart';

final GlobalKey<_OniriaAppState> oniriaKey = GlobalKey<_OniriaAppState>();

void main() {
  runApp(OniriaApp(key: oniriaKey));
}

class OniriaApp extends StatefulWidget {
  const OniriaApp({super.key});

  static void setLocale(Locale locale) {
    oniriaKey.currentState?.changeLocale(locale);
  }

  @override
  State<OniriaApp> createState() => _OniriaAppState();
}

class _OniriaAppState extends State<OniriaApp> {
  Locale _locale = const Locale('en');

  void changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oniria',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('es'),
      ],
      home: const SplashScreen(),
    );
  }
}