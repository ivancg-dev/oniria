import 'package:flutter/material.dart';

import '../../main.dart';
import '../theme/app_colors.dart';

/// Selector compacto que permite alternar entre idiomas soportados.
class LanguageSelector extends StatelessWidget {
  final bool expanded;

  const LanguageSelector({super.key, this.expanded = false});

  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context).languageCode;
    final buttons = [
      _LanguageButton(
        label: 'ES',
        locale: const Locale('es'),
        isSelected: currentLocale == 'es',
      ),
      const SizedBox(width: 10),
      _LanguageButton(
        label: 'EN',
        locale: const Locale('en'),
        isSelected: currentLocale == 'en',
      ),
    ];

    if (expanded) {
      return Row(
        children: buttons
            .map(
              (button) => button is SizedBox ? button : Expanded(child: button),
            )
            .toList(),
      );
    }

    return Row(mainAxisSize: MainAxisSize.min, children: buttons);
  }
}

/// Boton individual del selector de idioma.
class _LanguageButton extends StatelessWidget {
  final String label;
  final Locale locale;
  final bool isSelected;

  const _LanguageButton({
    required this.label,
    required this.locale,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      label: label,
      child: OutlinedButton(
        onPressed: () {
          OniriaApp.setLocale(locale);
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: isSelected ? Colors.black : AppColors.goldLight,
          backgroundColor: isSelected ? AppColors.gold : Colors.transparent,
          side: const BorderSide(color: AppColors.gold),
          minimumSize: const Size(52, 42),
        ),
        child: Text(label),
      ),
    );
  }
}
