import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/decision_deck.dart';
import '../models/decision_record.dart';

abstract class KeyValueStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<bool?> readBool(String key);
  Future<void> writeBool(String key, bool value);
}

class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore([this._prefs]);

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  @override
  Future<String?> readString(String key) async {
    final prefs = await _instance();
    return prefs.getString(key);
  }

  @override
  Future<void> writeString(String key, String value) async {
    final prefs = await _instance();
    await prefs.setString(key, value);
  }

  @override
  Future<bool?> readBool(String key) async {
    final prefs = await _instance();
    return prefs.getBool(key);
  }

  @override
  Future<void> writeBool(String key, bool value) async {
    final prefs = await _instance();
    await prefs.setBool(key, value);
  }
}

class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, Object> _data = {};

  @override
  Future<String?> readString(String key) async => _data[key] as String?;

  @override
  Future<void> writeString(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<bool?> readBool(String key) async => _data[key] as bool?;

  @override
  Future<void> writeBool(String key, bool value) async {
    _data[key] = value;
  }
}

class LocalStorageService {
  LocalStorageService(this._store);

  final KeyValueStore _store;

  static const _decksKey = 'vetopick_decks_v1';
  static const _historyKey = 'vetopick_history_v1';
  static const _onboardingKey = 'vetopick_onboarding_done_v1';
  static const _themeKey = 'vetopick_theme_mode_v1';

  Future<List<DecisionDeck>?> loadDecks() async {
    final raw = await _store.readString(_decksKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DecisionDeck.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDecks(List<DecisionDeck> decks) async {
    final encoded = jsonEncode(decks.map((d) => d.toJson()).toList());
    await _store.writeString(_decksKey, encoded);
  }

  Future<List<DecisionRecord>> loadHistory() async {
    final raw = await _store.readString(_historyKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DecisionRecord.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHistory(List<DecisionRecord> history) async {
    final trimmed = history.take(60).toList();
    final encoded = jsonEncode(trimmed.map((r) => r.toJson()).toList());
    await _store.writeString(_historyKey, encoded);
  }

  Future<bool> loadOnboardingDone() async {
    return (await _store.readBool(_onboardingKey)) ?? false;
  }

  Future<void> saveOnboardingDone(bool done) async {
    await _store.writeBool(_onboardingKey, done);
  }

  Future<ThemeMode> loadThemeMode() async {
    final raw = await _store.readString(_themeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _store.writeString(_themeKey, mode.name);
  }
}
