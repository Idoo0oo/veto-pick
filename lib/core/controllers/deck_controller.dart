import 'package:material_ui/material_ui.dart';

import '../data/local_storage_service.dart';
import '../data/starter_decks.dart';
import '../models/decision_deck.dart';
import '../models/decision_option.dart';
import '../models/decision_record.dart';

class DeckController extends ChangeNotifier {
  DeckController(this._storage);

  final LocalStorageService _storage;

  List<DecisionDeck> _decks = const [];
  List<DecisionRecord> _history = const [];
  bool _isLoaded = false;
  bool _hasCompletedOnboarding = false;
  ThemeMode _themeMode = ThemeMode.system;

  List<DecisionDeck> get decks => List.unmodifiable(_decks);
  List<DecisionRecord> get history => List.unmodifiable(_history);
  bool get isLoaded => _isLoaded;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  ThemeMode get themeMode => _themeMode;

  Future<void> init() async {
    final savedDecks = await _storage.loadDecks();
    _decks = (savedDecks == null || savedDecks.isEmpty)
        ? StarterDecks.defaults()
        : savedDecks;
    _history = await _storage.loadHistory();
    _hasCompletedOnboarding = await _storage.loadOnboardingDone();
    _themeMode = await _storage.loadThemeMode();
    _isLoaded = true;
    notifyListeners();
  }

  DecisionDeck? findDeck(String deckId) {
    for (final deck in _decks) {
      if (deck.id == deckId) return deck;
    }
    return null;
  }

  Future<void> saveDeck(DecisionDeck deck) async {
    final index = _decks.indexWhere((item) => item.id == deck.id);
    if (index >= 0) {
      _decks = [
        ..._decks.sublist(0, index),
        deck,
        ..._decks.sublist(index + 1),
      ];
    } else {
      _decks = [deck, ..._decks];
    }
    notifyListeners();
    await _storage.saveDecks(_decks);
  }

  Future<void> deleteDeck(String deckId) async {
    _decks = _decks.where((deck) => deck.id != deckId).toList();
    notifyListeners();
    await _storage.saveDecks(_decks);
  }

  Future<DecisionRecord> recordDecision({
    required DecisionDeck deck,
    required DecisionOption winner,
    required DecisionMode mode,
    required int eliminatedCount,
    required int playerCount,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final record = DecisionRecord(
      id: 'rec_${timestamp.microsecondsSinceEpoch}',
      deckId: deck.id,
      deckTitle: deck.title,
      optionId: winner.id,
      optionTitle: winner.title,
      mode: mode,
      eliminatedCount: eliminatedCount,
      playerCount: playerCount,
      decidedAt: timestamp,
    );

    _history = [record, ..._history];
    _decks = _decks.map((item) {
      if (item.id != deck.id) return item;
      return item.copyWith(
        options: item.options
            .map(
              (opt) => opt.id == winner.id
                  ? opt.copyWith(lastPickedAt: timestamp)
                  : opt,
            )
            .toList(),
      );
    }).toList();

    notifyListeners();
    await Future.wait([
      _storage.saveHistory(_history),
      _storage.saveDecks(_decks),
    ]);
    return record;
  }

  Future<void> clearOptionCooldown(String deckId, String optionId) async {
    _decks = _decks.map((deck) {
      if (deck.id != deckId) return deck;
      return deck.copyWith(
        options: deck.options
            .map(
              (opt) => opt.id == optionId
                  ? opt.copyWith(clearLastPickedAt: true)
                  : opt,
            )
            .toList(),
      );
    }).toList();
    notifyListeners();
    await _storage.saveDecks(_decks);
  }

  Future<void> resetAllCooldowns() async {
    _decks = _decks
        .map(
          (deck) => deck.copyWith(
            options: deck.options
                .map((opt) => opt.copyWith(clearLastPickedAt: true))
                .toList(),
          ),
        )
        .toList();
    notifyListeners();
    await _storage.saveDecks(_decks);
  }

  Future<void> clearHistory() async {
    _history = const [];
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _storage.saveOnboardingDone(true);
  }

  Future<void> cycleThemeMode() async {
    _themeMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    notifyListeners();
    await _storage.saveThemeMode(_themeMode);
  }
}
