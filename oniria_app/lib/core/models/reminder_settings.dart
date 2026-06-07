/// Preferencias locales para programar el recordatorio diario de escritura.
class ReminderSettings {
  static const defaultHour = 21;
  static const defaultMinute = 0;

  final bool enabled;
  final int hour;
  final int minute;

  const ReminderSettings({
    this.enabled = false,
    this.hour = defaultHour,
    this.minute = defaultMinute,
  });

  /// Recupera la configuracion guardada de recordatorios.
  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      enabled: json['enabled'] == true,
      hour: _validHour(json['hour']),
      minute: _validMinute(json['minute']),
    );
  }

  ReminderSettings copyWith({bool? enabled, int? hour, int? minute}) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  /// Serializa los ajustes para guardarlos en preferencias locales.
  Map<String, dynamic> toJson() {
    return {'enabled': enabled, 'hour': hour, 'minute': minute};
  }

  static int _validHour(Object? value) {
    final hour = value is int ? value : int.tryParse(value?.toString() ?? '');
    if (hour == null || hour < 0 || hour > 23) {
      return defaultHour;
    }

    return hour;
  }

  static int _validMinute(Object? value) {
    final minute = value is int ? value : int.tryParse(value?.toString() ?? '');
    if (minute == null || minute < 0 || minute > 59) {
      return defaultMinute;
    }

    return minute;
  }
}
