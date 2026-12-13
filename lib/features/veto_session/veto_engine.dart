import 'dart:math';

import '../../core/models/decision_option.dart';

class VetoEngine {
  VetoEngine({
    required List<DecisionOption> options,
    required List<String> players,
    bool shuffle = true,
    Random? random,
  })  : assert(options.isNotEmpty, 'Options cannot be empty'),
        assert(players.isNotEmpty, 'Players cannot be empty'),
        _players = List<String>.unmodifiable(players),
        _remaining = List<DecisionOption>.from(options),
        _eliminated = [],
        _currentPlayerIndex = 0,
        _turnCount = 1,
        _needsHandover = options.length > 1 && players.length > 1 {
    if (shuffle && _remaining.length > 1) {
      _remaining.shuffle(random ?? Random());
    }
  }

  final List<String> _players;
  final List<DecisionOption> _remaining;
  final List<DecisionOption> _eliminated;
  int _currentPlayerIndex;
  int _turnCount;
  bool _needsHandover;

  List<String> get players => _players;
  List<DecisionOption> get remainingOptions => List.unmodifiable(_remaining);
  List<DecisionOption> get eliminatedOptions => List.unmodifiable(_eliminated);
  int get remainingCount => _remaining.length;
  int get eliminatedCount => _eliminated.length;
  int get totalInitialCount => _remaining.length + _eliminated.length;
  int get currentPlayerIndex => _currentPlayerIndex;
  String get currentPlayerName => _players[_currentPlayerIndex];
  int get turnCount => _turnCount;
  int get roundNumber => ((_turnCount - 1) ~/ _players.length) + 1;
  bool get needsHandover => _needsHandover && !isComplete;
  bool get isComplete => _remaining.length == 1;
  DecisionOption? get winner => isComplete ? _remaining.first : null;
  DecisionOption get currentCard => _remaining.first;
  DecisionOption? get nextCard =>
      _remaining.length > 1 ? _remaining[1] : null;

  void acknowledgeHandover() {
    _needsHandover = false;
  }

  void skipCurrentCard() {
    if (_remaining.length <= 1) return;
    final first = _remaining.removeAt(0);
    _remaining.add(first);
  }

  DecisionOption? vetoCurrentCard() {
    if (isComplete) return null;
    final removed = _remaining.removeAt(0);
    _eliminated.add(removed);

    if (!isComplete) {
      _turnCount += 1;
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _needsHandover = _players.length > 1;
    } else {
      _needsHandover = false;
    }
    return removed;
  }
}
