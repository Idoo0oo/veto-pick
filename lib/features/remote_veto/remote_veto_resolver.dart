import 'dart:math';

import '../../core/models/decision_option.dart';
import 'remote_room_models.dart';

enum ResolutionOutcome {
  unanimousWinner,
  tieAmongSurvivors,
  minimumVetoFallback,
  noOptions,
}

class RemoteResolution {
  const RemoteResolution({
    required this.outcome,
    required this.candidates,
    required this.vetoCounts,
    required this.minVetoCount,
    required this.totalVoters,
    required this.totalVetoesCast,
  });

  final ResolutionOutcome outcome;
  final List<DecisionOption> candidates;
  final Map<String, int> vetoCounts;
  final int minVetoCount;
  final int totalVoters;
  final int totalVetoesCast;

  DecisionOption? get singleWinner =>
      candidates.length == 1 ? candidates.first : null;
}

abstract final class RemoteVetoResolver {
  static int recommendedVetoBudget(int optionCount) {
    if (optionCount <= 2) return 1;
    final calculated = (optionCount / 3).floor();
    return calculated.clamp(1, optionCount - 1);
  }

  static RemoteResolution resolve(RemoteRoom room) {
    if (room.options.isEmpty) {
      return const RemoteResolution(
        outcome: ResolutionOutcome.noOptions,
        candidates: [],
        vetoCounts: {},
        minVetoCount: 0,
        totalVoters: 0,
        totalVetoesCast: 0,
      );
    }

    final validIds = {for (final opt in room.options) opt.id};
    final counts = <String, int>{for (final opt in room.options) opt.id: 0};
    var totalVetoes = 0;

    for (final vote in room.votes) {
      final uniqueIds = vote.vetoedOptionIds
          .where(validIds.contains)
          .take(room.maxVetoesPerUser)
          .toSet();
      for (final id in uniqueIds) {
        counts[id] = (counts[id] ?? 0) + 1;
        totalVetoes += 1;
      }
    }

    var minVetoes = counts.values.first;
    for (final value in counts.values) {
      if (value < minVetoes) minVetoes = value;
    }

    final candidates = room.options
        .where((opt) => (counts[opt.id] ?? 0) == minVetoes)
        .toList();

    final ResolutionOutcome outcome;
    if (minVetoes == 0 && candidates.length == 1) {
      outcome = ResolutionOutcome.unanimousWinner;
    } else if (minVetoes == 0) {
      outcome = ResolutionOutcome.tieAmongSurvivors;
    } else {
      outcome = ResolutionOutcome.minimumVetoFallback;
    }

    return RemoteResolution(
      outcome: outcome,
      candidates: List<DecisionOption>.unmodifiable(candidates),
      vetoCounts: Map<String, int>.unmodifiable(counts),
      minVetoCount: minVetoes,
      totalVoters: room.votes.length,
      totalVetoesCast: totalVetoes,
    );
  }

  static DecisionOption pickTieBreakWinner(
    List<DecisionOption> candidates, {
    Random? random,
  }) {
    if (candidates.isEmpty) {
      throw ArgumentError('Candidates cannot be empty');
    }
    if (candidates.length == 1) return candidates.first;
    final rng = random ?? Random();
    return candidates[rng.nextInt(candidates.length)];
  }
}
