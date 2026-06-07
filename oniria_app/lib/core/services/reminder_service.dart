import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_settings.dart';

/// Encapsula permisos, zona horaria y programacion de recordatorios diarios.
class ReminderService {
  ReminderService({
    FlutterLocalNotificationsPlugin? notificationsPlugin,
    Future<SharedPreferences> Function()? preferencesFactory,
  }) : _notificationsPlugin =
           notificationsPlugin ?? FlutterLocalNotificationsPlugin(),
       _preferencesFactory =
           preferencesFactory ?? SharedPreferences.getInstance;

  static final instance = ReminderService();

  static const _settingsKey = 'dailyReminderSettings';
  static const _notificationId = 7101;
  static const _channelId = 'daily_writing_reminder';
  static const _channelName = 'Daily writing reminders';
  static const _channelDescription = 'Daily reminders to write in Oniria.';
  static const _defaultTitle = 'Oniria';
  static const _defaultBody = 'Take a quiet minute to write today.';

  final FlutterLocalNotificationsPlugin _notificationsPlugin;
  final Future<SharedPreferences> Function() _preferencesFactory;

  bool _initialized = false;
  bool _timezoneConfigured = false;

  /// Indica si la plataforma actual soporta notificaciones locales.
  bool get isSupported {
    if (kIsWeb) {
      return false;
    }

    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS => true,
      _ => false,
    };
  }

  /// Inicializa el plugin y restaura el recordatorio si estaba activado.
  Future<void> initialize({String? title, String? body}) async {
    if (!await _ensureInitialized()) {
      return;
    }

    final settings = await getSettings();
    if (settings.enabled) {
      await _scheduleDailyReminder(
        settings,
        title: title ?? _defaultTitle,
        body: body ?? _defaultBody,
      );
    }
  }

  /// Lee los ajustes guardados del recordatorio diario.
  Future<ReminderSettings> getSettings() async {
    final prefs = await _preferencesFactory();
    final value = prefs.getString(_settingsKey);

    if (value == null) {
      return const ReminderSettings();
    }

    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) {
        return ReminderSettings.fromJson(decoded);
      }
      if (decoded is Map) {
        return ReminderSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on Object {
      await prefs.remove(_settingsKey);
    }

    return const ReminderSettings();
  }

  /// Guarda ajustes y programa o cancela la notificacion segun corresponda.
  Future<bool> saveSettings(
    ReminderSettings settings, {
    required String title,
    required String body,
  }) async {
    if (!isSupported && settings.enabled) {
      return false;
    }

    final prefs = await _preferencesFactory();

    if (!settings.enabled) {
      await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
      await _cancelReminder();
      return true;
    }

    if (!await _ensureInitialized()) {
      return false;
    }

    final permissionsGranted = await _requestPermissions();
    if (!permissionsGranted) {
      return false;
    }

    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
    await _scheduleDailyReminder(settings, title: title, body: body);
    return true;
  }

  Future<bool> _ensureInitialized() async {
    if (!isSupported) {
      return false;
    }

    if (_initialized) {
      return true;
    }

    try {
      await _configureLocalTimezone();
      await _notificationsPlugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          macOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _initialized = true;
      return true;
    } on Object {
      _initialized = false;
      return false;
    }
  }

  Future<void> _configureLocalTimezone() async {
    if (_timezoneConfigured) {
      return;
    }

    tz_data.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } on Object {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
    _timezoneConfigured = true;
  }

  Future<bool> _requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final granted = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      return granted ?? true;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final granted = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }

    if (defaultTargetPlatform == TargetPlatform.macOS) {
      final granted = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }

    return false;
  }

  Future<void> _scheduleDailyReminder(
    ReminderSettings settings, {
    required String title,
    required String body,
  }) async {
    final scheduledDate = _nextReminderDate(settings.hour, settings.minute);
    await _notificationsPlugin.cancel(id: _notificationId);
    await _notificationsPlugin.zonedSchedule(
      id: _notificationId,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _cancelReminder() async {
    if (!await _ensureInitialized()) {
      return;
    }

    await _notificationsPlugin.cancel(id: _notificationId);
  }

  tz.TZDateTime _nextReminderDate(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}
