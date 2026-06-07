import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../models/app_user.dart';
import '../../models/reminder_settings.dart';
import '../../services/app_lock_service.dart';
import '../../services/api_service.dart';
import '../../services/reminder_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/language_selector.dart';

/// Pantalla de preferencias: idioma, recordatorios, bloqueo y sesion.
class SettingsScreen extends StatefulWidget {
  final AppUser user;

  const SettingsScreen({super.key, required this.user});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoggingOut = false;
  bool _isLoadingSecurity = true;
  bool _isLoadingReminder = true;
  bool _isSavingReminder = false;
  bool _appLockEnabled = false;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  ReminderSettings _reminderSettings = const ReminderSettings();

  @override
  void initState() {
    super.initState();
    _loadSecuritySettings();
    _loadReminderSettings();
  }

  Future<void> _loadSecuritySettings() async {
    final appLockEnabled = await AppLockService.instance.isEnabled();
    final biometricAvailable = await AppLockService.instance
        .isBiometricAvailable();
    final biometricEnabled = await AppLockService.instance.isBiometricEnabled();

    if (!mounted) {
      return;
    }

    setState(() {
      _appLockEnabled = appLockEnabled;
      _biometricAvailable = biometricAvailable;
      _biometricEnabled = biometricEnabled;
      _isLoadingSecurity = false;
    });
  }

  Future<void> _logout() async {
    if (_isLoggingOut) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    await ApiService.instance.logout();

    if (mounted) {
      setState(() {
        _isLoggingOut = false;
      });
    }
  }

  Future<void> _setPin() async {
    final pin = await showDialog<String>(
      context: context,
      builder: (_) => const _PinSetupDialog(),
    );

    if (!mounted || pin == null) {
      return;
    }

    await AppLockService.instance.setupPin(pin);
    if (!mounted) {
      return;
    }
    await _loadSecuritySettings();
  }

  Future<void> _disablePin() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(l10n.disableAppLock),
          content: Text(l10n.disableAppLockMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.disable),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    await AppLockService.instance.disable();
    if (!mounted) {
      return;
    }
    await _loadSecuritySettings();
  }

  Future<void> _toggleBiometrics(bool enabled) async {
    await AppLockService.instance.setBiometricEnabled(enabled);
    if (!mounted) {
      return;
    }
    await _loadSecuritySettings();
  }

  Future<void> _loadReminderSettings() async {
    final reminderSettings = await ReminderService.instance.getSettings();

    if (!mounted) {
      return;
    }

    setState(() {
      _reminderSettings = reminderSettings;
      _isLoadingReminder = false;
    });
  }

  Future<void> _toggleReminder(bool enabled) async {
    await _saveReminderSettings(_reminderSettings.copyWith(enabled: enabled));
  }

  Future<void> _pickReminderTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _reminderSettings.hour,
        minute: _reminderSettings.minute,
      ),
    );

    if (!mounted || pickedTime == null) {
      return;
    }

    await _saveReminderSettings(
      _reminderSettings.copyWith(
        hour: pickedTime.hour,
        minute: pickedTime.minute,
      ),
    );
  }

  Future<void> _saveReminderSettings(ReminderSettings settings) async {
    if (_isSavingReminder) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isSavingReminder = true;
    });

    final saved = await ReminderService.instance.saveSettings(
      settings,
      title: l10n.reminderNotificationTitle,
      body: l10n.reminderNotificationBody,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      if (saved) {
        _reminderSettings = settings;
      }
      _isSavingReminder = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? l10n.reminderUpdated : l10n.reminderPermissionDenied,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remindersSupported = ReminderService.instance.isSupported;
    final reminderTimeLabel = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _reminderSettings.hour, minute: _reminderSettings.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(26),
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
            style: const TextStyle(color: AppColors.mutedText, fontSize: 18),
          ),
          const SizedBox(height: 32),
          _SettingsCard(
            title: l10n.account,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.person_outline,
                  label: l10n.nameLabel,
                  value: widget.user.name,
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  icon: Icons.alternate_email,
                  label: l10n.emailLabel,
                  value: widget.user.email,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SettingsCard(
            title: l10n.language,
            child: const LanguageSelector(expanded: true),
          ),
          const SizedBox(height: 18),
          _SettingsCard(
            title: l10n.reminders,
            child: _isLoadingReminder
                ? const LinearProgressIndicator()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        remindersSupported
                            ? l10n.reminderDescription
                            : l10n.remindersUnsupported,
                        style: const TextStyle(color: AppColors.mutedText),
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: remindersSupported && _reminderSettings.enabled,
                        title: Text(l10n.dailyReminder),
                        subtitle: Text(
                          _reminderSettings.enabled
                              ? l10n.reminderAt(reminderTimeLabel)
                              : l10n.reminderDisabled,
                        ),
                        secondary: _isSavingReminder
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.notifications_active_outlined,
                                color: AppColors.gold,
                              ),
                        onChanged: _isSavingReminder || !remindersSupported
                            ? null
                            : _toggleReminder,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _isSavingReminder || !remindersSupported
                            ? null
                            : _pickReminderTime,
                        icon: const Icon(Icons.schedule_outlined),
                        label: Text(l10n.chooseReminderTime),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          _SettingsCard(
            title: l10n.security,
            child: _isLoadingSecurity
                ? const LinearProgressIndicator()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _appLockEnabled
                            ? l10n.appLockEnabled
                            : l10n.appLockDisabled,
                        style: const TextStyle(color: AppColors.mutedText),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: _setPin,
                        icon: const Icon(Icons.pin_outlined),
                        label: Text(
                          _appLockEnabled ? l10n.changePin : l10n.enablePin,
                        ),
                      ),
                      if (_appLockEnabled) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _disablePin,
                          icon: const Icon(Icons.lock_open_outlined),
                          label: Text(l10n.disableAppLock),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _biometricEnabled,
                          title: Text(l10n.biometricUnlock),
                          subtitle: Text(
                            _biometricAvailable
                                ? l10n.biometricUnlockDescription
                                : l10n.biometricUnavailable,
                          ),
                          onChanged: _biometricAvailable
                              ? _toggleBiometrics
                              : null,
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          _SettingsCard(
            title: l10n.logout,
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isLoggingOut ? null : _logout,
                icon: _isLoggingOut
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout),
                label: Text(l10n.logout),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.gold,
                  side: const BorderSide(color: AppColors.gold),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

/// Dialogo para crear o sustituir el PIN de bloqueo local.
class _PinSetupDialog extends StatefulWidget {
  const _PinSetupDialog();

  @override
  State<_PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<_PinSetupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validatePin(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || !RegExp(r'^\d{4}$').hasMatch(value)) {
      return l10n.pinMustHaveFourDigits;
    }

    return null;
  }

  String? _validateConfirmation(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final pinError = _validatePin(value);
    if (pinError != null) {
      return pinError;
    }

    if (value != _pinController.text) {
      return l10n.pinsDoNotMatch;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(l10n.createPin),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _pinController,
              autofocus: true,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.enterPin,
                counterText: '',
              ),
              validator: _validatePin,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.confirmPin,
                counterText: '',
              ),
              validator: _validateConfirmation,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, _pinController.text);
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Bloque visual para agrupar ajustes relacionados.
class _SettingsCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingsCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.14)),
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

/// Fila de informacion de solo lectura en ajustes.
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
        Icon(icon, color: AppColors.gold),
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
              SelectableText(
                value,
                style: const TextStyle(color: AppColors.text, fontSize: 17),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
