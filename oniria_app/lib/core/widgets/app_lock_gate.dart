import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../services/app_lock_service.dart';
import '../theme/app_colors.dart';

/// Puerta de seguridad que bloquea la UI tras inactividad o al volver a la app.
class AppLockGate extends StatefulWidget {
  final Widget child;
  final AppLockService appLockService;

  AppLockGate({super.key, required this.child, AppLockService? appLockService})
    : appLockService = appLockService ?? AppLockService.instance;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  Timer? _idleTimer;
  int _idleTimerRequest = 0;
  bool _isChecking = true;
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadLockState();
  }

  @override
  void dispose() {
    _idleTimerRequest++;
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _lockIfEnabled();
    }
  }

  Future<void> _loadLockState() async {
    final enabled = await widget.appLockService.isEnabled();
    if (!mounted) {
      return;
    }

    setState(() {
      _isChecking = false;
      _isLocked = enabled;
    });

    if (!enabled) {
      _scheduleIdleTimer();
    }
  }

  Future<void> _lockIfEnabled() async {
    final enabled = await widget.appLockService.isEnabled();
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocked = enabled;
    });
    if (enabled) {
      _idleTimer?.cancel();
    }
  }

  Future<void> _unlock() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocked = false;
    });
    _scheduleIdleTimer();
  }

  Future<void> _scheduleIdleTimer() async {
    _idleTimer?.cancel();
    final request = ++_idleTimerRequest;
    final enabled = await widget.appLockService.isEnabled();
    if (!mounted || request != _idleTimerRequest || !enabled || _isLocked) {
      return;
    }

    _idleTimer = Timer(AppLockService.inactivityTimeout, () {
      if (mounted) {
        setState(() {
          _isLocked = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Stack(
      children: [
        Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _isLocked ? null : (_) => _scheduleIdleTimer(),
          child: ExcludeSemantics(
            excluding: _isLocked,
            child: IgnorePointer(ignoring: _isLocked, child: widget.child),
          ),
        ),
        if (_isLocked)
          Positioned.fill(
            child: _LockScreen(
              appLockService: widget.appLockService,
              onUnlocked: _unlock,
            ),
          ),
      ],
    );
  }
}

/// Pantalla local que pide PIN o biometria para desbloquear la app.
class _LockScreen extends StatefulWidget {
  final AppLockService appLockService;
  final VoidCallback onUnlocked;

  const _LockScreen({required this.appLockService, required this.onUnlocked});

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  final _pinController = TextEditingController();
  bool _isChecking = false;
  bool _biometricAvailable = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBiometrics();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _loadBiometrics() async {
    final available =
        await widget.appLockService.isBiometricAvailable() &&
        await widget.appLockService.isBiometricEnabled();
    if (!mounted) {
      return;
    }

    setState(() {
      _biometricAvailable = available;
    });

    if (available) {
      await _unlockWithBiometrics();
    }
  }

  Future<void> _unlockWithPin() async {
    final l10n = AppLocalizations.of(context)!;
    if (_pinController.text.length != 4 || _isChecking) {
      return;
    }

    setState(() {
      _isChecking = true;
      _error = null;
    });

    final valid = await widget.appLockService.verifyPin(_pinController.text);
    if (!mounted) {
      return;
    }

    if (valid) {
      widget.onUnlocked();
      return;
    }

    setState(() {
      _isChecking = false;
      _error = l10n.invalidPin;
      _pinController.clear();
    });
  }

  Future<void> _unlockWithBiometrics() async {
    final l10n = AppLocalizations.of(context)!;
    final unlocked = await widget.appLockService.authenticateWithBiometrics(
      l10n.unlockToContinue,
    );

    if (unlocked && mounted) {
      widget.onUnlocked();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    color: AppColors.gold,
                    size: 64,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.locked,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.unlockToContinue,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _pinController,
                    autofocus: true,
                    obscureText: true,
                    maxLength: 4,
                    enabled: !_isChecking,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: l10n.enterPin,
                      counterText: '',
                      errorText: _error,
                    ),
                    onSubmitted: (_) => _unlockWithPin(),
                    onChanged: (value) {
                      if (value.length == 4) {
                        _unlockWithPin();
                      }
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isChecking ? null : _unlockWithPin,
                      child: _isChecking
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.unlock),
                    ),
                  ),
                  if (_biometricAvailable) ...[
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _unlockWithBiometrics,
                      icon: const Icon(Icons.fingerprint),
                      label: Text(l10n.unlockWithBiometrics),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
