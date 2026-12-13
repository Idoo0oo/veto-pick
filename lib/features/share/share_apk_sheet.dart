import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/services/apk_share_service.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';

class ShareApkSheet extends StatefulWidget {
  const ShareApkSheet({
    super.key,
    this.shareService = const ApkShareService(),
  });

  final ApkShareService shareService;

  static Future<void> show(
    BuildContext context, {
    ApkShareService shareService = const ApkShareService(),
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShareApkSheet(shareService: shareService),
    );
  }

  @override
  State<ShareApkSheet> createState() => _ShareApkSheetState();
}

class _ShareApkSheetState extends State<ShareApkSheet> {
  bool _isSharing = false;
  String? _statusMessage;
  bool _isError = false;

  Future<void> _share(ApkShareTarget target) async {
    if (_isSharing) return;
    setState(() {
      _isSharing = true;
      _statusMessage = 'Menyiapkan file VetoPick.apk...';
      _isError = false;
    });

    final outcome = await widget.shareService.shareApk(target: target);
    if (!mounted) return;

    switch (outcome) {
      case ApkShareOutcome.sentToWhatsApp:
      case ApkShareOutcome.sentToChooser:
        Navigator.of(context).pop();
      case ApkShareOutcome.fallbackToChooser:
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'WhatsApp tidak terdeteksi — dibuka menu bagikan ke aplikasi lain.',
            ),
          ),
        );
      case ApkShareOutcome.unsupportedPlatform:
        setState(() {
          _isSharing = false;
          _isError = true;
          _statusMessage =
              'Berbagi file APK langsung hanya tersedia di perangkat Android.';
        });
      case ApkShareOutcome.failed:
        setState(() {
          _isSharing = false;
          _isError = true;
          _statusMessage =
              'Gagal menyiapkan file APK. Coba tekan tombol bagikan lagi.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: tokens.canvas,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(VetoTokens.radiusXl),
        ),
        border: Border(
          top: BorderSide(color: tokens.border, width: 2),
          left: BorderSide(color: tokens.border, width: 2),
          right: BorderSide(color: tokens.border, width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: tokens.border.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(VetoTokens.radiusFull),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'BAGIKAN APLIKASI',
                style: tokens.monoBadge(color: tokens.coral),
              ),
              const SizedBox(height: 4),
              Text(
                'Kirim VetoPick ke Teman',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'File VetoPick.apk langsung diekstrak dari HP ini — bebas kuota download ulang.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              if (_statusMessage != null) ...[
                EditorialCard(
                  backgroundColor: _isError
                      ? tokens.error.withValues(alpha: 0.10)
                      : tokens.muted,
                  borderColor: _isError ? tokens.error : tokens.border,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      if (_isSharing)
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: tokens.coral,
                          ),
                        )
                      else
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: _isError ? tokens.error : tokens.ink,
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _statusMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: _isError ? tokens.error : tokens.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              TactilePressButton(
                label: 'Kirim Langsung ke WhatsApp',
                subtitle: 'Otomatis buka WA dengan VetoPick.apk terlampir',
                icon: Icons.send_rounded,
                variant: TactileButtonVariant.winner,
                onPressed: _isSharing
                    ? null
                    : () => _share(ApkShareTarget.whatsapp),
              ),
              const SizedBox(height: 12),
              TactilePressButton(
                label: 'Kirim ke Mana Saja',
                subtitle: 'Telegram, Quick Share, Bluetooth, Drive, dll.',
                icon: Icons.share_rounded,
                variant: TactileButtonVariant.secondary,
                onPressed: _isSharing
                    ? null
                    : () => _share(ApkShareTarget.anywhere),
              ),
              const SizedBox(height: 16),
              EditorialCard(
                backgroundColor: tokens.muted,
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.android_rounded,
                      size: 20,
                      color: tokens.inkSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tips buat temanmu: tap file VetoPick.apk di chat -> izinkan sumber tidak dikenal -> jika muncul Play Protect pilih Detail selengkapnya -> Tetap instal.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
