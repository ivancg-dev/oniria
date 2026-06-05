import 'package:flutter_test/flutter_test.dart';
import 'package:oniria_app/core/models/reminder_settings.dart';

void main() {
  group('ReminderSettings', () {
    test('uses disabled 21:00 defaults', () {
      const settings = ReminderSettings();

      expect(settings.enabled, isFalse);
      expect(settings.hour, 21);
      expect(settings.minute, 0);
    });

    test('serializes and deserializes valid values', () {
      const settings = ReminderSettings(enabled: true, hour: 8, minute: 30);

      final decoded = ReminderSettings.fromJson(settings.toJson());

      expect(decoded.enabled, isTrue);
      expect(decoded.hour, 8);
      expect(decoded.minute, 30);
    });

    test('falls back to default time when stored values are invalid', () {
      final settings = ReminderSettings.fromJson({
        'enabled': true,
        'hour': 99,
        'minute': -4,
      });

      expect(settings.enabled, isTrue);
      expect(settings.hour, ReminderSettings.defaultHour);
      expect(settings.minute, ReminderSettings.defaultMinute);
    });
  });
}
