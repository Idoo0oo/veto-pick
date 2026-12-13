import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/controllers/deck_controller.dart';
import '../../core/models/decision_deck.dart';
import '../../core/models/decision_option.dart';
import '../../core/widgets/context_chip.dart';
import '../../core/widgets/deck_icon_badge.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';

class DeckEditorScreen extends StatefulWidget {
  const DeckEditorScreen({
    super.key,
    required this.controller,
    this.existingDeck,
  });

  final DeckController controller;
  final DecisionDeck? existingDeck;

  @override
  State<DeckEditorScreen> createState() => _DeckEditorScreenState();
}

class _DeckEditorScreenState extends State<DeckEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  final TextEditingController _optionTitleController = TextEditingController();
  final TextEditingController _optionNoteController = TextEditingController();

  late String _iconKey;
  late List<DecisionOption> _options;
  EnergyLevel _draftEnergy = EnergyLevel.medium;
  BudgetTier _draftBudget = BudgetTier.sedang;
  TimeSlot _draftTime = TimeSlot.halfHour;

  bool get _isEditing => widget.existingDeck != null;

  @override
  void initState() {
    super.initState();
    final deck = widget.existingDeck;
    _titleController = TextEditingController(text: deck?.title ?? '');
    _subtitleController = TextEditingController(text: deck?.subtitle ?? '');
    _iconKey = deck?.iconKey ?? 'layers';
    _options = List<DecisionOption>.from(deck?.options ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _optionTitleController.dispose();
    _optionNoteController.dispose();
    super.dispose();
  }

  void _addOption() {
    final title = _optionTitleController.text.trim();
    if (title.isEmpty) return;

    final newOption = DecisionOption(
      id: 'opt_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      note: _optionNoteController.text.trim(),
      energy: _draftEnergy,
      budget: _draftBudget,
      timeSlot: _draftTime,
    );

    setState(() {
      _options.add(newOption);
      _optionTitleController.clear();
      _optionNoteController.clear();
    });
  }

  Future<void> _saveDeck() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama deck dulu ya.')),
      );
      return;
    }
    if (_options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan minimal 2 opsi supaya bisa di-veto.'),
        ),
      );
      return;
    }

    final deck = DecisionDeck(
      id: widget.existingDeck?.id ??
          'deck_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      subtitle: _subtitleController.text.trim().isEmpty
          ? '${_options.length} opsi siap dipilih cepat'
          : _subtitleController.text.trim(),
      categoryTag: widget.existingDeck?.categoryTag ?? 'CUSTOM',
      iconKey: _iconKey,
      isStarter: widget.existingDeck?.isStarter ?? false,
      options: List<DecisionOption>.unmodifiable(_options),
    );

    await widget.controller.saveDeck(deck);
    if (!mounted) return;
    Navigator.of(context).pop(deck);
  }

  Future<void> _confirmDeleteDeck() async {
    final deck = widget.existingDeck;
    if (deck == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus deck ini?'),
        content: Text('Deck "${deck.title}" akan dihapus dari penyimpanan HP.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteDeck(deck.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Deck' : 'Buat Deck Baru'),
        actions: [
          if (_isEditing && !(widget.existingDeck?.isStarter ?? false))
            IconButton(
              tooltip: 'Hapus deck',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: _confirmDeleteDeck,
              icon: Icon(Icons.delete_outline_rounded, color: tokens.error),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text('Nama Deck', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Mis. Warung Makan Siang Kantor',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Deskripsi singkat (opsional)', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _subtitleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Mis. Area Sudirman radius jalan kaki',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Ikon Deck', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: DeckIconBadge.selectableIcons.map((item) {
                      return ContextChip(
                        label: item.label.toUpperCase(),
                        icon: DeckIconBadge.resolveIcon(item.key),
                        selected: _iconKey == item.key,
                        onTap: () => setState(() => _iconKey = item.key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  EditorialCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TAMBAH OPSI BARU',
                          style: tokens.monoBadge(color: tokens.coral),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _optionTitleController,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addOption(),
                          decoration: const InputDecoration(
                            hintText: 'Nama opsi (mis. Soto Betawi Pak Kumis)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _optionNoteController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            hintText: 'Catatan singkat (opsional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ...EnergyLevel.values.map(
                              (e) => ContextChip(
                                label: e.label.toUpperCase(),
                                selected: _draftEnergy == e,
                                onTap: () => setState(() => _draftEnergy = e),
                              ),
                            ),
                            ...BudgetTier.values.map(
                              (b) => ContextChip(
                                label: b.shortCode,
                                selected: _draftBudget == b,
                                activeColor: tokens.tagAmber,
                                onTap: () => setState(() => _draftBudget = b),
                              ),
                            ),
                            ...TimeSlot.values.map(
                              (t) => ContextChip(
                                label: t.shortCode,
                                selected: _draftTime == t,
                                activeColor: tokens.tagCobalt,
                                onTap: () => setState(() => _draftTime = t),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TactilePressButton(
                          label: 'Tambahkan ke Daftar',
                          icon: Icons.add_rounded,
                          variant: TactileButtonVariant.secondary,
                          minHeight: 48,
                          onPressed: _addOption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('Daftar Opsi', style: textTheme.titleSmall),
                      const SizedBox(width: 8),
                      Text(
                        '(${_options.length})',
                        style: tokens.monoCounter(color: tokens.inkSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_options.isEmpty)
                    EditorialCard(
                      backgroundColor: tokens.muted,
                      child: Text(
                        'Belum ada opsi. Tambahkan minimal 2 opsi di atas.',
                        style: textTheme.bodySmall,
                      ),
                    )
                  else
                    ...List.generate(_options.length, (index) {
                      final option = _options[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: EditorialCard(
                          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      option.title,
                                      style: textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${option.energy.label} • ${option.budget.shortCode} • ${option.timeSlot.shortCode}',
                                      style: tokens.monoBadge(
                                        color: tokens.inkSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Hapus opsi',
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                onPressed: () =>
                                    setState(() => _options.removeAt(index)),
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: tokens.inkSecondary,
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
              child: TactilePressButton(
                label: _isEditing ? 'Simpan Perubahan' : 'Simpan Deck',
                icon: Icons.check_rounded,
                onPressed: _saveDeck,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
