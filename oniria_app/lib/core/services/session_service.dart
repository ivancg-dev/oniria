import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/entry_draft.dart';
import '../models/json_utils.dart';

class SessionService {
  static const _tokenKey = 'authToken';
  static const _userKey = 'currentUser';
  static const _localeKey = 'locale';
  static const _entryDraftKey = 'entryDraft';

  static const _secureStorage = FlutterSecureStorage();
  static final authState = ValueNotifier<bool?>(null);

  static String? _cachedToken;

  static Future<void> saveSession({
    required String token,
    required AppUser user,
  }) async {
    _cachedToken = token;
    await _secureStorage.write(key: _tokenKey, value: token);
    await saveUser(user);
    authState.value = true;
  }

  static Future<void> saveUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  static Future<AppUser?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_userKey);

    if (value == null) {
      return null;
    }

    try {
      return AppUser.fromJson(expectJsonObject(jsonDecode(value), 'user'));
    } on Object {
      await prefs.remove(_userKey);
      return null;
    }
  }

  static Future<String?> getToken() async {
    _cachedToken ??= await _secureStorage.read(key: _tokenKey);
    authState.value = _cachedToken != null;
    return _cachedToken;
  }

  static String? get cachedToken => _cachedToken;

  static Future<void> saveLocale(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, languageCode);
  }

  static Future<String?> getLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey);
  }

  static Future<void> saveEntryDraft(EntryDraft draft) async {
    final prefs = await SharedPreferences.getInstance();

    if (draft.isEmpty) {
      await prefs.remove(_entryDraftKey);
      return;
    }

    await prefs.setString(_entryDraftKey, jsonEncode(draft.toJson()));
  }

  static Future<EntryDraft?> getEntryDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_entryDraftKey);

    if (value == null) {
      return null;
    }

    try {
      return EntryDraft.fromJson(expectJsonObject(jsonDecode(value), 'draft'));
    } on Object {
      await prefs.remove(_entryDraftKey);
      return null;
    }
  }

  static Future<void> clearEntryDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_entryDraftKey);
  }

  static Future<void> logout() async {
    _cachedToken = null;
    await _secureStorage.delete(key: _tokenKey);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_entryDraftKey);
    authState.value = false;
  }
}
