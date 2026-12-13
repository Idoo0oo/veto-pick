import 'package:flutter_test/flutter_test.dart';
import 'package:hello_app/core/models/decision_option.dart';
import 'package:hello_app/features/veto_session/veto_engine.dart';

void main() {
  final sampleOptions = [
    const DecisionOption(id: '1', title: 'Nasi Padang'),
    const DecisionOption(id: '2', title: 'Ramen'),
    const DecisionOption(id: '3', title: 'Sate'),
  ];

  group('VetoEngine', () {
    test('rotates players with handover overlay until 1 winner remains', () {
      final engine = VetoEngine(
        options: sampleOptions,
        players: const ['Andi', 'Budi'],
        shuffle: false,
      );

      expect(engine.needsHandover, isTrue);
      expect(engine.currentPlayerName, 'Andi');
      expect(engine.remainingCount, 3);

      engine.acknowledgeHandover();
      expect(engine.needsHandover, isFalse);

      // Andi vetoes Nasi Padang
      final firstRemoved = engine.vetoCurrentCard();
      expect(firstRemoved?.id, '1');
      expect(engine.isComplete, isFalse);
      expect(engine.currentPlayerName, 'Budi');
      expect(engine.needsHandover, isTrue);

      engine.acknowledgeHandover();
      // Budi skips Ramen, then vetoes Sate
      engine.skipCurrentCard();
      expect(engine.currentCard.id, '3');

      final secondRemoved = engine.vetoCurrentCard();
      expect(secondRemoved?.id, '3');
      expect(engine.isComplete, isTrue);
      expect(engine.needsHandover, isFalse);
      expect(engine.winner?.id, '2');
      expect(engine.eliminatedCount, 2);
    });

    test('completes immediately when initialized with a single option', () {
      final engine = VetoEngine(
        options: [sampleOptions.first],
        players: const ['Solo'],
        shuffle: false,
      );

      expect(engine.isComplete, isTrue);
      expect(engine.needsHandover, isFalse);
      expect(engine.winner?.id, '1');
    });
  });
}
