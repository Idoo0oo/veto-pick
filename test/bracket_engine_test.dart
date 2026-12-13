import 'package:flutter_test/flutter_test.dart';
import 'package:hello_app/core/models/decision_deck.dart';
import 'package:hello_app/core/models/decision_option.dart';
import 'package:hello_app/features/solo_picker/bracket_engine.dart';

void main() {
  group('BracketEngine & SoloFilter', () {
    final now = DateTime(2026, 12, 13, 12, 0);
    final deck = DecisionDeck(
      id: 'd1',
      title: 'Test Deck',
      subtitle: 'Test',
      categoryTag: 'TEST',
      iconKey: 'food',
      options: [
        DecisionOption(
          id: 'a',
          title: 'Opsi A',
          energy: EnergyLevel.low,
          budget: BudgetTier.hemat,
          timeSlot: TimeSlot.quick,
          lastPickedAt: now.subtract(const Duration(hours: 12)),
        ),
        const DecisionOption(
          id: 'b',
          title: 'Opsi B',
          energy: EnergyLevel.low,
          budget: BudgetTier.hemat,
          timeSlot: TimeSlot.quick,
        ),
        const DecisionOption(
          id: 'c',
          title: 'Opsi C',
          energy: EnergyLevel.high,
          budget: BudgetTier.bebas,
          timeSlot: TimeSlot.long,
        ),
        const DecisionOption(
          id: 'd',
          title: 'Opsi D',
          energy: EnergyLevel.low,
          budget: BudgetTier.hemat,
          timeSlot: TimeSlot.quick,
        ),
      ],
    );

    test('filters by energy, budget, time, and respects cooldown', () {
      final result = BracketEngine.filterOptions(
        deck,
        const SoloFilterCriteria(
          energy: EnergyLevel.low,
          budget: BudgetTier.hemat,
          timeSlot: TimeSlot.quick,
          respectCooldown: true,
        ),
        now: now,
      );

      expect(result.cooldownSkippedCount, 1);
      expect(result.matches.map((o) => o.id), ['b', 'd']);
    });

    test('runs fair tournament bracket in N-1 duels to single winner', () {
      final engine = BracketEngine(
        options: deck.options,
        shuffle: false,
      );

      expect(engine.totalDuels, 3);
      expect(engine.isComplete, isFalse);

      // Duel 1: a vs b -> pick a
      expect(engine.currentPair?.first.id, 'a');
      expect(engine.currentPair?.second.id, 'b');
      engine.pickFirst();

      // Duel 2: c vs d -> pick d
      expect(engine.currentPair?.first.id, 'c');
      expect(engine.currentPair?.second.id, 'd');
      engine.pickSecond();

      // Final: a vs d -> pick d
      expect(engine.roundNumber, 2);
      expect(engine.currentPair?.first.id, 'a');
      expect(engine.currentPair?.second.id, 'd');
      engine.pickSecond();

      expect(engine.isComplete, isTrue);
      expect(engine.winner?.id, 'd');
      expect(engine.eliminatedCount, 3);
      expect(engine.progress, 1.0);
    });
  });
}
