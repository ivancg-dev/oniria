import 'package:flutter/widgets.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../services/api_exception.dart';

/// Devuelve el nombre localizado de un genero recibido desde la API.
String genreDisplayName(AppLocalizations l10n, String name) {
  return switch (name.toLowerCase()) {
    'poetry' => l10n.poetry,
    'tale' => l10n.tale,
    'thought' => l10n.thought,
    _ => name,
  };
}

/// Traduce nombres de dias de la semana que llegan como constantes del backend.
String weekdayDisplayName(AppLocalizations l10n, String? weekday) {
  return switch (weekday?.toUpperCase()) {
    'MONDAY' => l10n.monday,
    'TUESDAY' => l10n.tuesday,
    'WEDNESDAY' => l10n.wednesday,
    'THURSDAY' => l10n.thursday,
    'FRIDAY' => l10n.friday,
    'SATURDAY' => l10n.saturday,
    'SUNDAY' => l10n.sunday,
    _ => l10n.noneYet,
  };
}

/// Convierte errores tecnicos de API en mensajes localizados para la UI.
String localizedApiError(BuildContext context, ApiException exception) {
  final l10n = AppLocalizations.of(context)!;

  return switch (exception.kind) {
    ApiErrorKind.network => l10n.networkError,
    ApiErrorKind.timeout => l10n.timeoutError,
    ApiErrorKind.unauthorized => l10n.sessionExpired,
    ApiErrorKind.invalidResponse => l10n.invalidResponse,
    ApiErrorKind.server => l10n.serverError,
    ApiErrorKind.validation => exception.message,
    ApiErrorKind.unknown => l10n.genericError,
  };
}
