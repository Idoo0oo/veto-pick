import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/controllers/deck_controller.dart';
import '../../core/models/decision_deck.dart';
import '../../core/models/decision_record.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../../core/widgets/ticket_divider.dart';
import 'remote_join_screen.dart';
import 'remote_result_screen.dart';
import 'remote_room_models.dart';
import 'remote_room_repository.dart';
import 'remote_veto_resolver.dart';

class RemoteLobbyScreen extends StatefulWidget {
  const RemoteLobbyScreen({
    super.key,
    required this.initialRoom,
    required this.deck,
    required this.deckController,
    required this.repository,
  });

  final RemoteRoom initialRoom;
  final DecisionDeck deck;
  final DeckController deckController;
  final RemoteRoomRepository repository;

  @override
  State<RemoteLobbyScreen> createState() => _RemoteLobbyScreenState();
}

class _RemoteLobbyScreenState extends State<RemoteLobbyScreen> {
  late final Stream<RemoteRoom?> _roomStream;
  bool _isRevealing = false;
  bool _recordedDecision = false;

  @override
  void initState() {
    super.initState();
    _roomStream = widget.repository.watchRoom(widget.initialRoom.code);
  }

  String _resolveShareUrl(RemoteRoom room) {
    if (kIsWeb &&
        (Uri.base.scheme == 'http' || Uri.base.scheme == 'https') &&
        Uri.base.host.isNotEmpty) {
      return room.shareUrl(baseUrl: Uri.base.origin);
    }
    return room.shareUrl();
  }

  Future<void> _copyInviteMessage(RemoteRoom room) async {
    final link = _resolveShareUrl(room);
    final message =
        'Ayo tentukan "${room.deckTitle}" tanpa bilang terserah!\n'
        'Buka link ini (Android & iPhone, tanpa install app) lalu coret maks ${room.maxVetoesPerUser} opsi yang paling nggak kamu mau:\n'
        '$link\n'
        'Kode Room: ${room.code}';

    await Clipboard.setData(ClipboardData(text: message));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Undangan & link disalin — tinggal tempel ke grup WA!'),
      ),
    );
  }

  Future<void> _openMySecretVote(RemoteRoom room) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RemoteJoinScreen(
          roomCode: room.code,
          repository: widget.repository,
          initialName: room.hostName,
          popOnSubmit: true,
          onGoHome: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
    );
  }

  Future<void> _revealResults(RemoteRoom room) async {
    if (_isRevealing) return;
    setState(() => _isRevealing = true);
    try {
      final resolution = RemoteVetoResolver.resolve(room);
      final singleWinner = resolution.singleWinner;

      await widget.repository.revealRoom(
        code: room.code,
        winnerOptionId: singleWinner?.id,
      );

      if (singleWinner != null && !_recordedDecision) {
        _recordedDecision = true;
        await widget.deckController.recordDecision(
          deck: widget.deck,
          winner: singleWinner,
          mode: DecisionMode.vetoGroup,
          eliminatedCount: (room.options.length - 1).clamp(0, 999),
          playerCount: room.votes.length.clamp(1, 99),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengungkap hasil: $error')),
      );
    } finally {
      if (mounted) setState(() => _isRevealing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<RemoteRoom?>(
      initialData: widget.initialRoom,
      stream: _roomStream,
      builder: (context, snapshot) {
        final room = snapshot.data ?? widget.initialRoom;
        final currentUid = widget.repository.currentUserId;

        if (room.status == RemoteRoomStatus.revealed) {
          final winner = room.winnerOption;
          if (winner != null && !_recordedDecision) {
            _recordedDecision = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.deckController.recordDecision(
                deck: widget.deck,
                winner: winner,
                mode: DecisionMode.vetoGroup,
                eliminatedCount: (room.options.length - 1).clamp(0, 999),
                playerCount: room.votes.length.clamp(1, 99),
              );
            });
          }

          return RemoteResultScreen(
            room: room,
            repository: widget.repository,
            currentUid: currentUid,
            onGoHome: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          );
        }

        final myVote = room.voteFor(currentUid);
        final shareUrl = _resolveShareUrl(room);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Lobby Veto Remote'),
            actions: [
              TextButton(
                onPressed: () => _copyInviteMessage(room),
                child: Text(
                  'Salin Link',
                  style: textTheme.labelLarge?.copyWith(color: tokens.coral),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      EditorialCard(
                        radius: VetoTokens.radiusXl,
                        padding: EdgeInsets.zero,
                        hardShadow: true,
                        borderWidth: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'KODE ROOM',
                                        style: tokens.monoBadge(
                                          color: tokens.coral,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'MAKS ${room.maxVetoesPerUser} CORET/ORANG',
                                        style: tokens.monoBadge(
                                          color: tokens.inkSecondary,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  SelectableText(
                                    room.code,
                                    style: tokens
                                        .monoCounter(fontSize: 32)
                                        .copyWith(letterSpacing: 4),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    room.deckTitle,
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  SelectableText(
                                    shareUrl,
                                    style: tokens.monoBadge(
                                      color: tokens.inkSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const TicketDivider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                              child: TactilePressButton(
                                label: 'Salin Link Undangan WA',
                                icon: Icons.share_rounded,
                                variant: TactileButtonVariant.primary,
                                minHeight: 52,
                                onPressed: () => _copyInviteMessage(room),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      EditorialCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              myVote != null
                                  ? Icons.check_circle_rounded
                                  : Icons.touch_app_rounded,
                              color: myVote != null
                                  ? tokens.winnerAccent
                                  : tokens.coral,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    myVote != null
                                        ? 'Coretanmu sudah terkunci'
                                        : 'Kamu belum ikut mencoret',
                                    style: textTheme.titleSmall,
                                  ),
                                  Text(
                                    myVote != null
                                        ? '${myVote.vetoedOptionIds.length} opsi dicoret rahasia.'
                                        : 'Host juga bisa ikut coret secara rahasia.',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => _openMySecretVote(room),
                              child: Text(
                                myVote != null ? 'Ubah' : 'Ikut Coret',
                                style: textTheme.labelLarge?.copyWith(
                                  color: tokens.coral,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Text(
                            'PESERTA SUDAH SUBMIT',
                            style: tokens.monoBadge(color: tokens.inkSecondary),
                          ),
                          const Spacer(),
                          Text(
                            '${room.votes.length} ORANG',
                            style: tokens.monoCounter(color: tokens.ink),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (room.votes.isEmpty)
                        EditorialCard(
                          backgroundColor: tokens.muted,
                          child: Text(
                            'Menunggu teman membuka link & mengirim coretan rahasia. Daftar nama akan muncul otomatis secara real-time di sini.',
                            style: textTheme.bodySmall,
                          ),
                        )
                      else
                        ...room.votes.map(
                          (vote) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: EditorialCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 18,
                                    color: tokens.winnerAccent,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      vote.displayName,
                                      style: textTheme.titleSmall,
                                    ),
                                  ),
                                  Text(
                                    'SUDAH CORET',
                                    style: tokens.monoBadge(
                                      color: tokens.winnerAccent,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: TactilePressButton(
                    label: _isRevealing
                        ? 'Membuka Hasil...'
                        : 'Ungkap Hasil Sekarang (${room.votes.length})',
                    icon: Icons.auto_awesome_rounded,
                    variant: TactileButtonVariant.winner,
                    onPressed: room.votes.isNotEmpty && !_isRevealing
                        ? () => _revealResults(room)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
