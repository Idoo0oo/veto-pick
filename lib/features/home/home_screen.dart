import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/controllers/deck_controller.dart';
import '../../core/models/decision_deck.dart';
import '../../core/services/apk_share_service.dart';
import '../../core/widgets/deck_icon_badge.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../decks/deck_editor_screen.dart';
import '../decks/history_screen.dart';
import '../share/share_apk_sheet.dart';
import '../solo_picker/solo_filter_screen.dart';
import '../veto_session/veto_setup_sheet.dart';
import '../veto_session/veto_swipe_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    this.shareService = const ApkShareService(),
  });

  final DeckController controller;
  final ApkShareService shareService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedDeckId;

  DecisionDeck? _resolveSelectedDeck(List<DecisionDeck> decks) {
    if (decks.isEmpty) return null;
    if (_selectedDeckId != null) {
      for (final deck in decks) {
        if (deck.id == _selectedDeckId) return deck;
      }
    }
    return decks.first;
  }

  Future<void> _openCreateDeck() async {
    final created = await Navigator.of(context).push<DecisionDeck>(
      MaterialPageRoute<DecisionDeck>(
        builder: (_) => DeckEditorScreen(controller: widget.controller),
      ),
    );
    if (created != null && mounted) {
      setState(() => _selectedDeckId = created.id);
    }
  }

  Future<void> _openEditDeck(DecisionDeck deck) async {
    await Navigator.of(context).push<DecisionDeck>(
      MaterialPageRoute<DecisionDeck>(
        builder: (_) => DeckEditorScreen(
          controller: widget.controller,
          existingDeck: deck,
        ),
      ),
    );
  }

  Future<void> _startGroupVeto(DecisionDeck deck) async {
    if (deck.options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deck ini butuh minimal 2 opsi untuk memulai Veto.'),
        ),
      );
      return;
    }

    final config = await VetoSetupSheet.show(context, deck: deck);
    if (config == null || !mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VetoSwipeScreen(
          controller: widget.controller,
          deck: deck,
          players: config.players,
          respectCooldown: config.respectCooldown,
        ),
      ),
    );
  }

  Future<void> _startSoloPicker(DecisionDeck deck) async {
    if (deck.options.isEmpty) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SoloFilterScreen(
          controller: widget.controller,
          deck: deck,
        ),
      ),
    );
  }

  IconData _themeModeIcon(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final decks = widget.controller.decks;
        final selectedDeck = _resolveSelectedDeck(decks);

        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'VetoPick',
                              style: textTheme.headlineMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'ANTI-TERSERAH • OFFLINE',
                              style: tokens.monoBadge(
                                color: tokens.inkSecondary,
                                fontSize: 10,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bagikan APK VetoPick',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          ShareApkSheet.show(
                            context,
                            shareService: widget.shareService,
                          );
                        },
                        icon: const Icon(Icons.share_rounded),
                      ),
                      IconButton(
                        tooltip: 'Ubah tema (Sistem/Terang/Gelap)',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          widget.controller.cycleThemeMode();
                        },
                        icon: Icon(_themeModeIcon(widget.controller.themeMode)),
                      ),
                      IconButton(
                        tooltip: 'Riwayat & Cooldown',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HistoryScreen(
                                controller: widget.controller,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.history_rounded),
                      ),
                      IconButton(
                        tooltip: 'Buat Deck Baru',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: _openCreateDeck,
                        icon: const Icon(Icons.add_box_outlined),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                  child: Row(
                    children: [
                      Text('PILIH DECK', style: tokens.monoBadge(color: tokens.coral)),
                      const Spacer(),
                      Text(
                        '${decks.length} DECK TERSEDIA',
                        style: tokens.monoBadge(
                          color: tokens.inkSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: decks.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: EditorialCard(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Belum ada deck pilihan',
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Buat deck pertamamu untuk mulai Veto Bareng atau Pilih Sendiri.',
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 16),
                                  TactilePressButton(
                                    label: 'Buat Deck Pertama',
                                    icon: Icons.add_rounded,
                                    onPressed: _openCreateDeck,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                          itemCount: decks.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final deck = decks[index];
                            final isSelected = selectedDeck?.id == deck.id;
                            return _DeckListTile(
                              deck: deck,
                              isSelected: isSelected,
                              onSelect: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedDeckId = deck.id);
                              },
                              onEdit: () => _openEditDeck(deck),
                            );
                          },
                        ),
                ),
                if (selectedDeck != null)
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      border: Border(
                        top: BorderSide(color: tokens.border, width: 1.75),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'SIAP MAIN: ${selectedDeck.title.toUpperCase()}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.monoBadge(
                                  color: tokens.inkSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Text(
                              '${selectedDeck.options.length} OPSI',
                              style: tokens.monoCounter(
                                color: tokens.ink,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TactilePressButton(
                          label: 'Veto Bareng (2–4 Orang)',
                          subtitle: 'Pass-the-Phone • Coret sampai sisa 1',
                          icon: Icons.groups_rounded,
                          variant: TactileButtonVariant.primary,
                          onPressed: () => _startGroupVeto(selectedDeck),
                        ),
                        const SizedBox(height: 10),
                        TactilePressButton(
                          label: 'Pilih Sendiri (15 Detik)',
                          subtitle: 'Filter Energi × Budget × Waktu → Duel A/B',
                          icon: Icons.bolt_rounded,
                          variant: TactileButtonVariant.secondary,
                          onPressed: () => _startSoloPicker(selectedDeck),
                        ),
                      ],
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

class _DeckListTile extends StatelessWidget {
  const _DeckListTile({
    required this.deck,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
  });

  final DecisionDeck deck;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final cooldownCount = deck.cooldownCount();

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${deck.title}, ${deck.options.length} opsi',
      child: EditorialCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
        borderWidth: isSelected ? 2.2 : 1.5,
        borderColor: isSelected ? tokens.coral : tokens.border,
        hardShadow: isSelected,
        onTap: onSelect,
        child: Row(
          children: [
            DeckIconBadge(
              iconKey: deck.iconKey,
              accentColor: isSelected
                  ? tokens.coral.withValues(alpha: 0.16)
                  : tokens.muted,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        deck.categoryTag,
                        style: tokens.monoBadge(
                          color: isSelected ? tokens.coral : tokens.inkSecondary,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• ${deck.options.length} OPSI',
                        style: tokens.monoBadge(
                          color: tokens.inkSecondary,
                          fontSize: 10,
                        ),
                      ),
                      if (cooldownCount > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '• $cooldownCount CD',
                          style: tokens.monoBadge(
                            color: tokens.tagAmber,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    deck.title,
                    style: textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    deck.subtitle,
                    style: textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit deck ${deck.title}',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: onEdit,
              icon: Icon(
                Icons.tune_rounded,
                color: tokens.inkSecondary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
