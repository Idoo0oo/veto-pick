import 'package:flutter_test/flutter_test.dart';
import 'package:hello_app/core/controllers/deck_controller.dart';
import 'package:hello_app/core/data/local_storage_service.dart';
import 'package:hello_app/core/models/decision_deck.dart';
import 'package:hello_app/core/models/decision_option.dart';
import 'package:hello_app/main.dart';

void main() {
  Future<DeckController> createController({
    bool onboardingDone = false,
  }) async {
    final store = InMemoryKeyValueStore();
    final storage = LocalStorageService(store);
    if (onboardingDone) {
      await storage.saveOnboardingDone(true);
    }
    final controller = DeckController(storage);
    await controller.init();
    return controller;
  }

  testWidgets('Onboarding completes into Home Hub with starter decks',
      (tester) async {
    final controller = await createController(onboardingDone: false);

    await tester.pumpWidget(
      VetoPickApp(controller: controller, useGoogleFonts: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lewati'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(find.text('VetoPick'), findsOneWidget);
    expect(find.text('Makan Apa Hari Ini?'), findsOneWidget);
    expect(find.text('Veto Bareng (2–4 Orang)'), findsOneWidget);
    expect(find.text('Pilih Sendiri (15 Detik)'), findsOneWidget);
  });

  testWidgets('Group Veto flow reaches Winner screen and records history',
      (tester) async {
    final controller = await createController(onboardingDone: true);
    await controller.saveDeck(
      const DecisionDeck(
        id: 'tiny_deck',
        title: 'Tes Cepat',
        subtitle: '2 opsi saja',
        categoryTag: 'TES',
        iconKey: 'food',
        options: [
          DecisionOption(id: 'opt_1', title: 'Bakso'),
          DecisionOption(id: 'opt_2', title: 'Sate'),
        ],
      ),
    );

    await tester.pumpWidget(
      VetoPickApp(controller: controller, useGoogleFonts: false),
    );
    await tester.pumpAndSettle();

    // Open Veto Setup Sheet for top deck ('Tes Cepat')
    await tester.tap(find.text('Veto Bareng (2–4 Orang)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mulai Veto Sekarang'));
    await tester.pumpAndSettle();

    // Handover overlay for Pemain 1
    expect(find.text('Saya Pemain 1 — Buka Kartu'), findsOneWidget);
    await tester.tap(find.text('Saya Pemain 1 — Buka Kartu'));
    await tester.pumpAndSettle();

    // Veto one of the two options -> winner revealed!
    await tester.tap(find.text('Coret Ini'));
    await tester.pumpAndSettle();

    expect(find.text('HASIL FINAL'), findsOneWidget);
    expect(find.text('DEAL!'), findsOneWidget);
    expect(controller.history.length, 1);
  });

  testWidgets('Solo Context Filter and Bracket Duel reaches Winner screen',
      (tester) async {
    final controller = await createController(onboardingDone: true);
    await controller.saveDeck(
      const DecisionDeck(
        id: 'solo_deck',
        title: 'Solo Tes',
        subtitle: '2 opsi',
        categoryTag: 'TES',
        iconKey: 'watch',
        options: [
          DecisionOption(id: 's1', title: 'Komedi'),
          DecisionOption(id: 's2', title: 'Thriller'),
        ],
      ),
    );

    await tester.pumpWidget(
      VetoPickApp(controller: controller, useGoogleFonts: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pilih Sendiri (15 Detik)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mulai Duel Cepat (2 Opsi)'));
    await tester.pumpAndSettle();

    expect(find.text('VS'), findsOneWidget);
    await tester.tap(find.text('OPSI A'));
    await tester.pumpAndSettle();

    expect(find.text('HASIL FINAL'), findsOneWidget);
    expect(controller.history.length, 1);
  });
}
