import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../../core/widgets/veto_stamp_badge.dart';
import 'remote_result_screen.dart';
import 'remote_room_models.dart';
import 'remote_room_repository.dart';

class RemoteJoinScreen extends StatefulWidget {
  const RemoteJoinScreen({
    super.key,
    required this.roomCode,
    required this.repository,
    required this.onGoHome,
    this.initialName,
    this.popOnSubmit = false,
  });

  final String roomCode;
  final RemoteRoomRepository repository;
  final VoidCallback onGoHome;
  final String? initialName;
  final bool popOnSubmit;

  @override
  State<RemoteJoinScreen> createState() => _RemoteJoinScreenState();
}

class _RemoteJoinScreenState extends State<RemoteJoinScreen> {
  late final TextEditingController _nameController;
  late Stream<RemoteRoom?> _roomStream;
  final Set<String> _selectedVetoIds = {};
  bool _isEditingVote = false;
  bool _isSubmitting = false;
  bool _didHydrateExistingVote = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _roomStream = widget.repository.watchRoom(widget.roomCode);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _retryConnection() {
    setState(() {
      _roomStream = widget.repository.watchRoom(widget.roomCode);
    });
  }

  void _toggleOption(String optionId, int maxVetoes) {
    if (_selectedVetoIds.contains(optionId)) {
      HapticFeedback.selectionClick();
      setState(() => _selectedVetoIds.remove(optionId));
      return;
    }
    if (_selectedVetoIds.length >= maxVetoes) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Maksimal $maxVetoes coretan. Batal coret 1 opsi dulu kalau mau ganti.',
          ),
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _selectedVetoIds.add(optionId));
  }

  Future<void> _submitSecretVote(RemoteRoom room) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama panggilanmu dulu (1 kata aja).')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.repository.submitVote(
        code: room.code,
        displayName: name,
        vetoedOptionIds: _selectedVetoIds.toList(),
      );
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      if (widget.popOnSubmit) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() => _isEditingVote = false);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim coretan: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<RemoteRoom?>(
      stream: _roomStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return _StatusScaffold(
            code: widget.roomCode,
            title: 'Membuka Room...',
            subtitle: 'Menghubungkan secara anonim tanpa login.',
            onGoHome: widget.onGoHome,
            showSpinner: true,
          );
        }

        if (snapshot.hasError) {
          return _StatusScaffold(
            code: widget.roomCode,
            title: 'Gagal terhubung ke Room',
            subtitle: '${snapshot.error}',
            onGoHome: widget.onGoHome,
            onRetry: _retryConnection,
          );
        }

        final room = snapshot.data;
        if (room == null) {
          return _StatusScaffold(
            code: widget.roomCode,
            title: 'Room tidak ditemukan',
            subtitle:
                'Pastikan kode "${normalizeRoomCode(widget.roomCode)}" benar atau minta link terbaru ke Host.',
            onGoHome: widget.onGoHome,
          );
        }

        if (room.isExpired()) {
          return _StatusScaffold(
            code: room.code,
            title: 'Room sudah kedaluwarsa',
            subtitle:
                'Room Veto Remote otomatis berlaku 24 jam. Buat room baru dari Beranda.',
            onGoHome: widget.onGoHome,
          );
        }

        final currentUid = widget.repository.currentUserId;
        if (room.status == RemoteRoomStatus.revealed) {
          return RemoteResultScreen(
            room: room,
            repository: widget.repository,
            currentUid: currentUid,
            onGoHome: widget.onGoHome,
          );
        }

        final existingVote = room.voteFor(currentUid);
        if (existingVote != null && !_didHydrateExistingVote) {
          _didHydrateExistingVote = true;
          if (_nameController.text.trim().isEmpty) {
            _nameController.text = existingVote.displayName;
          }
          _selectedVetoIds
            ..clear()
            ..addAll(existingVote.vetoedOptionIds);
        }

        if (existingVote != null && !_isEditingVote) {
          return _WaitingRoomView(
            room: room,
            myVote: existingVote,
            onEditMyVote: () => setState(() => _isEditingVote = true),
            onGoHome: widget.onGoHome,
          );
        }

        return _buildSecretVetoForm(context, room);
      },
    );
  }

  Widget _buildSecretVetoForm(BuildContext context, RemoteRoom room) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: widget.popOnSubmit
              ? () => Navigator.of(context).pop()
              : widget.onGoHome,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VETO RAHASIA • ${room.code}',
              style: tokens.monoBadge(color: tokens.coral, fontSize: 11),
            ),
            Text(
              room.deckTitle,
              style: textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  EditorialCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'HOST: ${room.hostName.toUpperCase()}',
                              style: tokens.monoBadge(
                                color: tokens.inkSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.coral,
                                borderRadius: BorderRadius.circular(
                                  VetoTokens.radiusFull,
                                ),
                              ),
                              child: Text(
                                'CORET ${_selectedVetoIds.length}/${room.maxVetoesPerUser}',
                                style: tokens.monoBadge(
                                  color: const Color(0xFFFFFDF8),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 30,
                          decoration: const InputDecoration(
                            labelText: 'Nama panggilanmu',
                            hintText: 'Mis. Raka',
                            counterText: '',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tap opsi yang PALING NGGAK kamu mau (maks ${room.maxVetoesPerUser}). Pilihanmu dirahasiakan sampai Host membuka hasil.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  ...room.options.map((option) {
                    final isVetoed = _selectedVetoIds.contains(option.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                        button: true,
                        selected: isVetoed,
                        label: isVetoed
                            ? '${option.title}, dicoret. Tap untuk batal coret.'
                            : '${option.title}. Tap untuk coret.',
                        child: EditorialCard(
                          padding: const EdgeInsets.all(16),
                          borderWidth: isVetoed ? 2.2 : 1.5,
                          borderColor: isVetoed ? tokens.coral : tokens.border,
                          backgroundColor: isVetoed
                              ? tokens.coral.withValues(alpha: 0.06)
                              : tokens.surface,
                          hardShadow: isVetoed,
                          onTap: () => _toggleOption(
                            option.id,
                            room.maxVetoesPerUser,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      option.title,
                                      style: textTheme.titleMedium?.copyWith(
                                        decoration: isVetoed
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: isVetoed
                                            ? tokens.inkSecondary
                                            : tokens.ink,
                                      ),
                                    ),
                                    if (option.note.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        option.note,
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    Text(
                                      '${option.budget.shortCode} • ${option.timeSlot.shortCode} • ${option.energy.label.toUpperCase()}',
                                      style: tokens.monoBadge(
                                        color: tokens.inkSecondary,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (isVetoed)
                                const VetoStampBadge(
                                  text: 'VETOED',
                                  angleDegrees: -8,
                                  fontSize: 11,
                                )
                              else
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: tokens.muted,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: tokens.border,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: tokens.inkSecondary,
                                  ),
                                ),
                            ],
                          ),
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
                label: _isSubmitting
                    ? 'Mengirim...'
                    : _selectedVetoIds.isEmpty
                        ? 'Kirim (Saya Oke Semua)'
                        : 'Kunci ${_selectedVetoIds.length} Coretan Rahasia',
                icon: Icons.lock_rounded,
                variant: TactileButtonVariant.primary,
                onPressed: _isSubmitting ? null : () => _submitSecretVote(room),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaitingRoomView extends StatelessWidget {
  const _WaitingRoomView({
    required this.room,
    required this.myVote,
    required this.onEditMyVote,
    required this.onGoHome,
  });

  final RemoteRoom room;
  final RemoteVote myVote;
  final VoidCallback onEditMyVote;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'ROOM ${room.code}',
                    style: tokens.monoCounter(color: tokens.coral),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Beranda',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: onGoHome,
                    icon: const Icon(Icons.home_outlined),
                  ),
                ],
              ),
              const Spacer(),
              EditorialCard(
                radius: VetoTokens.radiusXl,
                hardShadow: true,
                borderWidth: 2,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VetoStampBadge(
                      text: 'TERKUNCI',
                      color: tokens.winnerAccent,
                      angleDegrees: -6,
                      fontSize: 13,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Coretan ${myVote.displayName} sudah masuk!',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Menunggu ${room.hostName} mengungkap hasil. Layar ini otomatis berubah saat pemenang diumumkan.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'SUDAH IKUT (${room.votes.length})',
                      style: tokens.monoBadge(
                        color: tokens.inkSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: room.votes
                          .map(
                            (v) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.muted,
                                borderRadius: BorderRadius.circular(
                                  VetoTokens.radiusFull,
                                ),
                              ),
                              child: Text(
                                v.displayName,
                                style: tokens.monoBadge(fontSize: 11),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TactilePressButton(
                label: 'Ubah Coretanku',
                icon: Icons.edit_outlined,
                variant: TactileButtonVariant.secondary,
                onPressed: onEditMyVote,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusScaffold extends StatelessWidget {
  const _StatusScaffold({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.onGoHome,
    this.onRetry,
    this.showSpinner = false,
  });

  final String code;
  final String title;
  final String subtitle;
  final VoidCallback onGoHome;
  final VoidCallback? onRetry;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: EditorialCard(
              radius: VetoTokens.radiusXl,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'ROOM ${normalizeRoomCode(code)}',
                    style: tokens.monoBadge(color: tokens.coral),
                  ),
                  const SizedBox(height: 14),
                  if (showSpinner) ...[
                    CircularProgressIndicator(color: tokens.coral),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    title,
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  if (!showSpinner) ...[
                    const SizedBox(height: 20),
                    if (onRetry != null) ...[
                      TactilePressButton(
                        label: 'Coba Lagi',
                        onPressed: onRetry,
                      ),
                      const SizedBox(height: 10),
                    ],
                    TactilePressButton(
                      label: 'Ke Beranda VetoPick',
                      variant: TactileButtonVariant.secondary,
                      onPressed: onGoHome,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
