import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AppLockService {
  AppLockService({
    FlutterSecureStorage? secureStorage,
    LocalAuthentication? localAuthentication,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _localAuthentication = localAuthentication ?? LocalAuthentication();

  static final instance = AppLockService();

  static const inactivityTimeout = Duration(minutes: 5);
  static const _enabledKey = 'appLockEnabled';
  static const _pinSaltKey = 'appLockPinSalt';
  static const _pinHashKey = 'appLockPinHash';
  static const _biometricEnabledKey = 'appLockBiometricEnabled';

  final FlutterSecureStorage _secureStorage;
  final LocalAuthentication _localAuthentication;

  Future<bool> isEnabled() async {
    return await _secureStorage.read(key: _enabledKey) == 'true';
  }

  Future<void> setupPin(String pin) async {
    _assertValidPin(pin);
    final salt = _createSalt();

    await _secureStorage.write(key: _pinSaltKey, value: salt);
    await _secureStorage.write(key: _pinHashKey, value: _hashPin(pin, salt));
    await _secureStorage.write(key: _enabledKey, value: 'true');
  }

  Future<bool> verifyPin(String pin) async {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      return false;
    }

    final salt = await _secureStorage.read(key: _pinSaltKey);
    final expectedHash = await _secureStorage.read(key: _pinHashKey);

    if (salt == null || expectedHash == null) {
      return false;
    }

    return _hashPin(pin, salt) == expectedHash;
  }

  Future<void> disable() async {
    await Future.wait([
      _secureStorage.delete(key: _enabledKey),
      _secureStorage.delete(key: _pinSaltKey),
      _secureStorage.delete(key: _pinHashKey),
      _secureStorage.delete(key: _biometricEnabledKey),
    ]);
  }

  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuthentication.isDeviceSupported() &&
          await _localAuthentication.canCheckBiometrics;
    } on Object {
      return false;
    }
  }

  Future<bool> isBiometricEnabled() async {
    return await _secureStorage.read(key: _biometricEnabledKey) == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (enabled && !await isBiometricAvailable()) {
      return;
    }

    await _secureStorage.write(
      key: _biometricEnabledKey,
      value: enabled ? 'true' : 'false',
    );
  }

  Future<bool> authenticateWithBiometrics(String reason) async {
    if (!await isBiometricEnabled()) {
      return false;
    }

    try {
      return await _localAuthentication.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } on Object {
      return false;
    }
  }

  void _assertValidPin(String pin) {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      throw ArgumentError.value(pin, 'pin', 'PIN must contain 4 digits.');
    }
  }

  String _createSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPin(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }
}
