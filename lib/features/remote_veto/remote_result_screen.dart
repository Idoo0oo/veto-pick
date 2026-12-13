import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/models/decision_option.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../../core/widgets/ticket_divider.dart';
import '../../core/widgets/veto_stamp_badge.dart';
import 'remote_room_models.dart';
import 'remote_room_repository.dart';
import 'remote_veto_resolver.dart';

class RemoteResultScreen extends StatefulWidget {
  const RemoteResultScreen({
    super.key,
    required this.room,
    required this.repository,
    required this.currentUid,
    required this.onGoHome,
  });

  final RemoteRoom room;
  final RemoteRoomRepository repository;
  final String? currentUid;
  final VoidCallback onGoHome;

  @override
  State<RemoteResultScreen> createState() => _RemoteResultScreenState();
}

class _RemoteResultScreenState extends State<RemoteResultScreen> {
  bool _isFinalizing = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  Future<void> _finalizeWinner(DecisionOption winner) async {
    if (_isFinalizing) return;
    setState(() => _isFinalizing = true);
    try {
      await widget.repository.revealRoom(
        code: widget.room.code,
        winnerOptionId: winner.id,
      );
      HapticFeedback.heavyImpact();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengunci pemenang: $error')),
      );
    } finally {
      if (mounted) setState(() => _isFinalizing = false);
    }
  }

  Future<void> _copyWinnerToClipboard(
    DecisionOption winner,
    RemoteResolution resolution,
  ) async {
    final shareText =
        'DEAL! Hasil Veto Remote "${widget.room.deckTitle}":\n'
        '→ ${winner.title}\n'
        '(${resolution.totalVoters} orang ikut, ${resolution.totalVetoesCast} total coretan — VetoPick)';
    await Clipboard.setData(ClipboardData(text: shareText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil disalin — siap kirim ke grup WhatsApp!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final resolution = RemoteVetoResolver.resolve(widget.room);
    final isHost = widget.room.isHost(widget.currentUid);
    final finalWinner = widget.room.winnerOption ?? resolution.singleWinner;

    final sortedOptions = List<DecisionOption>.from(widget.room.options)
      ..sort(
        (a, b) => (resolution.vetoCounts[a.id] ?? 0)
            .compareTo(resolution.vetoCounts[b.id] ?? 0),
      );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HASIL VETO REMOTE',
                        style: tokens.monoBadge(color: tokens.coral),
                      ),
                      Text(
                        'ROOM ${widget.room.code} • ${resolution.totalVoters} PESERTA',
                        style: tokens.monoBadge(
                          color: tokens.inkSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Ke Beranda',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: widget.onGoHome,
                    icon: const Icon(Icons.home_outlined),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  if (finalWinner != null) ...[
                    EditorialCard(
                      radius: VetoTokens.radiusXl,
                      padding: EdgeInsets.zero,
                      hardShadow: true,
                      borderWidth: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tokens.winnerAccent,
                                        borderRadius: BorderRadius.circular(
                                          VetoTokens.radiusFull,
                                        ),
                                      ),
                                      child: Text(
                                        resolution.minVetoCount == 0
                                            ? '0 CORETAN'
                                            : 'PALING AMAN (${resolution.minVetoCount} CORET)',
                                        style: tokens.monoBadge(
                                          color: tokens.winnerOnAccent,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    VetoStampBadge(
                                      text: 'DEAL!',
                                      color: tokens.winnerAccent,
                                      angleDegrees: 8,
                                      fontSize: 14,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  widget.room.deckTitle.toUpperCase(),
                                  style: tokens.monoBadge(
                                    color: tokens.inkSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  finalWinner.title,
                                  style: textTheme.displaySmall,
                                ),
                                if (finalWinner.note.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    finalWinner.note,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: tokens.inkSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const TicketDivider(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
                            child: Text(
                              '${resolution.totalVoters} orang ikut • ${resolution.totalVetoesCast} total coretan',
                              style: tokens.monoBadge(
                                color: tokens.inkSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    EditorialCard(
                      radius: VetoTokens.radiusXl,
                      hardShadow: true,
                      borderWidth: 2,
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resolution.minVetoCount == 0
                                ? '${resolution.candidates.length} FINALIS LOLOS TANPA CORETAN'
                                : 'SERI — PALING SEDIKIT DICORET (${resolution.minVetoCount}×)',
                            style: tokens.monoBadge(color: tokens.coral),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isHost
                                ? 'Pilih 1 pemenang final atau acak adil!'
                                : 'Menunggu ${widget.room.hostName} menentukan tie-break...',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 16),
                          ...resolution.candidates.map(
                            (candidate) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: EditorialCard(
                                padding: const EdgeInsets.all(14),
                                borderColor: tokens.winnerAccent,
                                onTap: isHost && !_isFinalizing
                                    ? () => _finalizeWinner(candidate)
                                    : null,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            candidate.title,
                                            style: textTheme.titleMedium,
                                          ),
                                          if (candidate.note.isNotEmpty)
                                            Text(
                                              candidate.note,
                                              style: textTheme.bodySmall,
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isHost)
                                      Text(
                                        'PILIH',
                                        style: tokens.monoCounter(
                                          color: tokens.winnerAccent,
                                          fontSize: 12,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (isHost) ...[
                            const SizedBox(height: 8),
                            TactilePressButton(
                              label: 'Acak 1 Pemenang Sekarang',
                              icon: Icons.casino_outlined,
                              variant: TactileButtonVariant.winner,
                              onPressed: _isFinalizing
                                  ? null
                                  : () {
                                      final chosen =
                                          RemoteVetoResolver.pickTieBreakWinner(
                                        resolution.candidates,
                                      );
                                      _finalizeWinner(chosen);
                                    },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Text(
                    'RINGKASAN CORETAN',
                    style: tokens.monoBadge(color: tokens.inkSecondary),
                  ),
                  const SizedBox(height: 10),
                  ...sortedOptions.map((option) {
                    final count = resolution.vetoCounts[option.id] ?? 0;
                    final isWinner = finalWinner?.id == option.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: EditorialCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        borderColor:
                            isWinner ? tokens.winnerAccent : tokens.border,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option.title,
                                style: textTheme.titleSmall?.copyWith(
                                  decoration: count > 0 && !isWinner
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: count > 0 && !isWinner
                                      ? tokens.inkSecondary
                                      : tokens.ink,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: count == 0
                                    ? tokens.winnerAccent.withValues(alpha: 0.14)
                                    : tokens.coral.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(
                                  VetoTokens.radiusFull,
                                ),
                              ),
                              child: Text(
                                count == 0 ? 'AMAN' : '$count CORET',
                                style: tokens.monoBadge(
                                  color: count == 0
                                      ? tokens.winnerAccent
                                      : tokens.coral,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  if (finalWinner != null) ...[
                    TactilePressButton(
                      label: 'Salin Hasil ke Grup WA',
                      icon: Icons.share_rounded,
                      variant: TactileButtonVariant.winner,
                      onPressed: () =>
                          _copyWinnerToClipboard(finalWinner, resolution),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TactilePressButton(
                    label: 'Kembali ke Beranda',
                    variant: TactileButtonVariant.secondary,
                    onPressed: widget.onGoHome,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
