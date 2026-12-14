import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hello_app/core/models/decision_option.dart';
import 'package:hello_app/features/remote_veto/remote_link_parser.dart';
import 'package:hello_app/features/remote_veto/remote_room_models.dart';
import 'package:hello_app/features/remote_veto/remote_veto_resolver.dart';

void main() {
  final now = DateTime(2026, 12, 13, 18, 0);
  const options = [
    DecisionOption(id: 'padang', title: 'Nasi Padang'),
    DecisionOption(id: 'ramen', title: 'Ramen'),
    DecisionOption(id: 'sate', title: 'Sate'),
  ];

  RemoteRoom buildRoom(List<RemoteVote> votes, {int maxVetoes = 1}) {
    return RemoteRoom(
      code: 'K7M9PQ',
      hostUid: 'host_1',
      hostName: 'Andi',
      deckId: 'food',
      deckTitle: 'Makan Malam',
      categoryTag: 'KULINER',
      options: options,
      maxVetoesPerUser: maxVetoes,
      status: RemoteRoomStatus.open,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
      votes: votes,
    );
  }

  group('RemoteVetoResolver', () {
    test('calculates sensible veto budgets across deck sizes', () {
      expect(RemoteVetoResolver.recommendedVetoBudget(2), 1);
      expect(RemoteVetoResolver.recommendedVetoBudget(4), 1);
      expect(RemoteVetoResolver.recommendedVetoBudget(6), 2);
      expect(RemoteVetoResolver.recommendedVetoBudget(9), 3);
    });

    test('returns unanimousWinner when exactly one option has 0 vetoes', () {
      final room = buildRoom([
        RemoteVote(
          uid: 'u1',
          displayName: 'Andi',
          vetoedOptionIds: const ['padang'],
          submittedAt: now,
        ),
        RemoteVote(
          uid: 'u2',
          displayName: 'Budi',
          vetoedOptionIds: const ['sate'],
          submittedAt: now,
        ),
      ]);

      final resolution = RemoteVetoResolver.resolve(room);
      expect(resolution.outcome, ResolutionOutcome.unanimousWinner);
      expect(resolution.singleWinner?.id, 'ramen');
      expect(resolution.minVetoCount, 0);
      expect(resolution.totalVoters, 2);
      expect(resolution.totalVetoesCast, 2);
    });

    test('returns tieAmongSurvivors when multiple options have 0 vetoes', () {
      final room = buildRoom([
        RemoteVote(
          uid: 'u1',
          displayName: 'Andi',
          vetoedOptionIds: const ['padang'],
          submittedAt: now,
        ),
      ]);

      final resolution = RemoteVetoResolver.resolve(room);
      expect(resolution.outcome, ResolutionOutcome.tieAmongSurvivors);
      expect(resolution.candidates.map((o) => o.id), ['ramen', 'sate']);

      final tieWinner = RemoteVetoResolver.pickTieBreakWinner(
        resolution.candidates,
        random: Random(1),
      );
      expect(['ramen', 'sate'], contains(tieWinner.id));
    });

    test('falls back to minimum veto count when every option is vetoed', () {
      final room = buildRoom([
        RemoteVote(
          uid: 'u1',
          displayName: 'Andi',
          vetoedOptionIds: const ['padang', 'sate'],
          submittedAt: now,
        ),
        RemoteVote(
          uid: 'u2',
          displayName: 'Budi',
          vetoedOptionIds: const ['ramen', 'padang'],
          submittedAt: now,
        ),
        RemoteVote(
          uid: 'u3',
          displayName: 'Citra',
          vetoedOptionIds: const ['sate'],
          submittedAt: now,
        ),
      ], maxVetoes: 2);

      final resolution = RemoteVetoResolver.resolve(room);
      expect(resolution.outcome, ResolutionOutcome.minimumVetoFallback);
      expect(resolution.minVetoCount, 1);
      expect(resolution.singleWinner?.id, 'ramen');
    });

    test('enforces maxVetoesPerUser cap against oversized payloads', () {
      final room = buildRoom([
        RemoteVote(
          uid: 'u1',
          displayName: 'Andi',
          vetoedOptionIds: const ['padang', 'ramen', 'sate'],
          submittedAt: now,
        ),
      ], maxVetoes: 1);

      final resolution = RemoteVetoResolver.resolve(room);
      expect(resolution.totalVetoesCast, 1);
      expect(resolution.vetoCounts['padang'], 1);
      expect(resolution.vetoCounts['ramen'], 0);
    });
  });

  group('RemoteLinkParser', () {
    test('extracts room codes from hash URLs, paths, query params, and codes', () {
      expect(
        RemoteLinkParser.extractRoomCodeFromUri(
          Uri.parse('https://vetopick-app.web.app/#/r/k7m9pq'),
        ),
        'K7M9PQ',
      );
      expect(
        RemoteLinkParser.extractRoomCodeFromRoute('/r/ab12cd'),
        'AB12CD',
      );
      expect(
        RemoteLinkParser.extractRoomCodeFromUri(
          Uri.parse('https://vetopick-app.web.app/?room=xy7890'),
        ),
        'XY7890',
      );
      expect(
        RemoteLinkParser.extractFromUserInput('  k7m9pq  '),
        'K7M9PQ',
      );
    });
  });
}
