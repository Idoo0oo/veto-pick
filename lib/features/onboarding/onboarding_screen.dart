import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../../core/widgets/veto_stamp_badge.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextOrFinish() {
    if (_pageIndex == 0) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Text('VETOPICK', style: tokens.monoCounter()),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onComplete,
                    child: Text(
                      'Lewati',
                      style: textTheme.labelLarge?.copyWith(
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  children: [
                    _OnboardingSlide(
                      tag: '01 / ANTI-TERSERAH',
                      title: 'Coret yang nggak mau, sisakan 1 pemenang.',
                      description:
                          'Lebih gampang bilang apa yang TIDAK kamu mau daripada memilih dari nol. Serahkan HP bergantian, geser kiri untuk veto, beres dalam 15 detik.',
                      visual: EditorialCard(
                        radius: VetoTokens.radiusXl,
                        hardShadow: true,
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Align(
                              alignment: Alignment.topRight,
                              child: VetoStampBadge(
                                text: 'VETOED',
                                angleDegrees: -10,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Makan di tempat kemarin lagi?',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Geser kiri → langsung coret dari daftar!',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _OnboardingSlide(
                      tag: '02 / SOLO & OFFLINE-FIRST',
                      title: 'Pilih sesuai energi, budget, dan waktu.',
                      description:
                          'Lagi sendirian? Filter cepat kondisimu lalu adu cepat A vs B. Semua deck & riwayat tersimpan lokal di HP, 100% bisa dipakai tanpa internet.',
                      visual: EditorialCard(
                        radius: VetoTokens.radiusXl,
                        hardShadow: true,
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            VetoStampBadge(
                              text: 'DEAL!',
                              color: tokens.winnerAccent,
                              angleDegrees: 6,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Smart Cooldown 3 Hari',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pemenang hari ini otomatis istirahat sebentar biar pilihanmu selalu segar.',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(2, (index) {
                  final active = index == _pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? tokens.coral : tokens.muted,
                      borderRadius: BorderRadius.circular(VetoTokens.radiusFull),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              TactilePressButton(
                label: _pageIndex == 0 ? 'Lanjut' : 'Mulai Pakai VetoPick',
                icon: _pageIndex == 0
                    ? Icons.arrow_forward_rounded
                    : Icons.bolt_rounded,
                onPressed: _nextOrFinish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.tag,
    required this.title,
    required this.description,
    required this.visual,
  });

  final String tag;
  final String title;
  final String description;
  final Widget visual;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                visual,
                const SizedBox(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tag, style: tokens.monoBadge(color: tokens.coral)),
                    const SizedBox(height: 8),
                    Text(title, style: textTheme.headlineLarge),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      style: textTheme.bodyLarge?.copyWith(
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}
