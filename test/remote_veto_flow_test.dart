import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hello_app/core/controllers/deck_controller.dart';
import 'package:hello_app/core/data/local_storage_service.dart';
import 'package:hello_app/core/models/decision_deck.dart';
import 'package:hello_app/core/models/decision_option.dart';
import 'package:hello_app/features/remote_veto/remote_room_models.dart';
import 'package:hello_app/features/remote_veto/remote_room_repository.dart';
import 'package:hello_app/main.dart';

void main() {
  Future<DeckController> createController() async {
    final storage = LocalStorageService(InMemoryKeyValueStore());
    await storage.saveOnboardingDone(true);
    final controller = DeckController(storage);
    await controller.init();
    return controller;
  }

  testWidgets('Host creates remote room, receives guest vote, and reveals DEAL',
      (tester) async {
    final controller = await createController();
    await controller.saveDeck(
      const DecisionDeck(
        id: 'remote_deck',
        title: 'Makan Malam Grup',
        subtitle: '3 opsi',
        categoryTag: 'KULINER',
        iconKey: 'food',
        options: [
          DecisionOption(id: 'o1', title: 'Bakso'),
          DecisionOption(id: 'o2', title: 'Ramen'),
          DecisionOption(id: 'o3', title: 'Sate'),
        ],
      ),
    );
    final repo = InMemoryRemoteRoomRepository(initialUid: 'host_uid');

    await tester.pumpWidget(
      VetoPickApp(
        controller: controller,
        remoteRepository: repo,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Veto Remote (1 Link WA)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buat Room & Dapatkan Link'));
    await tester.pumpAndSettle();

    expect(find.text('Lobby Veto Remote'), findsOneWidget);
    expect(find.text('Salin Link Undangan WA'), findsOneWidget);

    // Simulate two friends joining & submitting secret vetoes from their phones.
    final codeWidget = tester.widget<SelectableText>(
      find.byType(SelectableText).first,
    );
    final roomCode = codeWidget.data!;

    repo.setCurrentUser('guest_1');
    await repo.submitVote(
      code: roomCode,
      displayName: 'Budi',
      vetoedOptionIds: const ['o1'],
    );
    repo.setCurrentUser('guest_2');
    await repo.submitVote(
      code: roomCode,
      displayName: 'Citra',
      vetoedOptionIds: const ['o3'],
    );
    repo.setCurrentUser('host_uid');
    await tester.pumpAndSettle();

    expect(find.text('Ungkap Hasil Sekarang (2)'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('Citra'), findsOneWidget);

    await tester.tap(find.text('Ungkap Hasil Sekarang (2)'));
    await tester.pumpAndSettle();

    expect(find.text('DEAL!'), findsOneWidget);
    expect(find.text('Ramen'), findsWidgets);
  });

  testWidgets('Deep link opens Guest Secret Veto directly without onboarding',
      (tester) async {
    final storage = LocalStorageService(InMemoryKeyValueStore());
    final controller = DeckController(storage);
    await controller.init();

    final repo = InMemoryRemoteRoomRepository(initialUid: 'guest_ios');
    final now = DateTime.now();
    repo.seedRoom(
      RemoteRoom(
        code: 'K7M9PQ',
        hostUid: 'host_android',
        hostName: 'Dimas',
        deckId: 'starter_food',
        deckTitle: 'Makan Siang',
        categoryTag: 'KULINER',
        options: const [
          DecisionOption(id: 'a', title: 'Nasi Padang'),
          DecisionOption(id: 'b', title: 'Mie Ayam'),
        ],
        maxVetoesPerUser: 1,
        status: RemoteRoomStatus.open,
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 24)),
      ),
    );

    await tester.pumpWidget(
      VetoPickApp(
        controller: controller,
        remoteRepository: repo,
        initialRoomCode: 'K7M9PQ',
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VETO RAHASIA • K7M9PQ'), findsOneWidget);
    expect(find.text('Makan Siang'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'Raka');
    await tester.tap(find.text('Nasi Padang'));
    await tester.pumpAndSettle();

    expect(find.text('VETOED'), findsOneWidget);

    await tester.tap(find.text('Kunci 1 Coretan Rahasia'));
    await tester.pumpAndSettle();

    expect(find.text('TERKUNCI'), findsOneWidget);
    expect(find.text('Coretan Raka sudah masuk!'), findsOneWidget);

    // Host reveals the result -> Guest screen automatically switches to DEAL!
    await repo.revealRoom(code: 'K7M9PQ', winnerOptionId: 'b');
    await tester.pumpAndSettle();

    expect(find.text('DEAL!'), findsOneWidget);
    expect(find.text('Mie Ayam'), findsWidgets);
  });

  testWidgets('Expired room shows clear expired state', (tester) async {
    final controller = await createController();
    final repo = InMemoryRemoteRoomRepository(initialUid: 'guest_1');
    final past = DateTime.now().subtract(const Duration(hours: 30));
    repo.seedRoom(
      RemoteRoom(
        code: 'OLD123',
        hostUid: 'host_1',
        hostName: 'Dimas',
        deckId: 'd1',
        deckTitle: 'Lama',
        categoryTag: 'TES',
        options: const [
          DecisionOption(id: 'a', title: 'A'),
          DecisionOption(id: 'b', title: 'B'),
        ],
        maxVetoesPerUser: 1,
        status: RemoteRoomStatus.open,
        createdAt: past,
        expiresAt: past.add(const Duration(hours: 24)),
      ),
    );

    await tester.pumpWidget(
      VetoPickApp(
        controller: controller,
        remoteRepository: repo,
        initialRoomCode: 'OLD123',
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Room sudah kedaluwarsa'), findsOneWidget);
  });
}
