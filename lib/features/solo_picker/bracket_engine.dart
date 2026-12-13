import 'dart:math';

import '../../core/models/decision_deck.dart';
import '../../core/models/decision_option.dart';

class SoloFilterCriteria {
  const SoloFilterCriteria({
    this.energy,
    this.budget,
    this.timeSlot,
    this.respectCooldown = true,
  });

  final EnergyLevel? energy;
  final BudgetTier? budget;
  final TimeSlot? timeSlot;
  final bool respectCooldown;

  bool get hasAnyFilter =>
      energy != null || budget != null || timeSlot != null;

  SoloFilterCriteria copyWith({
    EnergyLevel? energy,
    BudgetTier? budget,
    TimeSlot? timeSlot,
    bool? respectCooldown,
    bool clearEnergy = false,
    bool clearBudget = false,
    bool clearTimeSlot = false,
  }) {
    return SoloFilterCriteria(
      energy: clearEnergy ? null : (energy ?? this.energy),
      budget: clearBudget ? null : (budget ?? this.budget),
      timeSlot: clearTimeSlot ? null : (timeSlot ?? this.timeSlot),
      respectCooldown: respectCooldown ?? this.respectCooldown,
    );
  }
}

class SoloFilterResult {
  const SoloFilterResult({
    required this.matches,
    required this.cooldownSkippedCount,
  });

  final List<DecisionOption> matches;
  final int cooldownSkippedCount;
}

class BracketPair {
  const BracketPair({required this.first, required this.second});

  final DecisionOption first;
  final DecisionOption second;
}

class BracketEngine {
  BracketEngine({
    required List<DecisionOption> options,
    bool shuffle = true,
    Random? random,
  })  : assert(options.isNotEmpty, 'Options cannot be empty'),
        _totalInitialCount = options.length,
        _roundQueue = List<DecisionOption>.from(options),
        _nextRound = [],
        _eliminatedCount = 0,
        _roundNumber = 1 {
    if (shuffle && _roundQueue.length > 1) {
      _roundQueue.shuffle(random ?? Random());
    }
    _advanceToNextMatch();
  }

  final int _totalInitialCount;
  List<DecisionOption> _roundQueue;
  List<DecisionOption> _nextRound;
  BracketPair? _currentPair;
  DecisionOption? _winner;
  int _eliminatedCount;
  int _roundNumber;

  int get totalInitialCount => _totalInitialCount;
  int get totalDuels => (_totalInitialCount - 1).clamp(0, 999);
  int get completedDuels => _eliminatedCount;
  int get eliminatedCount => _eliminatedCount;
  int get roundNumber => _roundNumber;
  BracketPair? get currentPair => _currentPair;
  DecisionOption? get winner => _winner;
  bool get isComplete => _winner != null;

  double get progress =>
      totalDuels == 0 ? 1.0 : (completedDuels / totalDuels).clamp(0.0, 1.0);

  void pickFirst() {
    final pair = _currentPair;
    if (pair == null) return;
    _recordMatchWinner(pair.first);
  }

  void pickSecond() {
    final pair = _currentPair;
    if (pair == null) return;
    _recordMatchWinner(pair.second);
  }

  void _recordMatchWinner(DecisionOption chosen) {
    _nextRound.add(chosen);
    _eliminatedCount += 1;
    _currentPair = null;
    _advanceToNextMatch();
  }

  void _advanceToNextMatch() {
    if (_roundQueue.length == 1 && _nextRound.isEmpty) {
      _winner = _roundQueue.removeAt(0);
      _currentPair = null;
      return;
    }

    if (_roundQueue.length >= 2) {
      final first = _roundQueue.removeAt(0);
      final second = _roundQueue.removeAt(0);
      _currentPair = BracketPair(first: first, second: second);
      return;
    }

    if (_roundQueue.length == 1) {
      _nextRound.add(_roundQueue.removeAt(0));
    }

    if (_nextRound.length == 1) {
      _winner = _nextRound.removeAt(0);
      _currentPair = null;
      return;
    }

    _roundQueue = List<DecisionOption>.from(_nextRound);
    _nextRound = [];
    _roundNumber += 1;
    _advanceToNextMatch();
  }

  static SoloFilterResult filterOptions(
    DecisionDeck deck,
    SoloFilterCriteria criteria, {
    DateTime? now,
  }) {
    final eligible = deck.eligibleOptions(
      respectCooldown: criteria.respectCooldown,
      now: now,
    );
    final skipped = deck.options.length - eligible.length;

    final matches = eligible.where((option) {
      if (criteria.energy != null && option.energy != criteria.energy) {
        return false;
      }
      if (criteria.budget != null && option.budget != criteria.budget) {
        return false;
      }
      if (criteria.timeSlot != null && option.timeSlot != criteria.timeSlot) {
        return false;
      }
      return true;
    }).toList();

    return SoloFilterResult(
      matches: List<DecisionOption>.unmodifiable(matches),
      cooldownSkippedCount: skipped,
    );
  }
}
