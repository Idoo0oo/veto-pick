import 'package:material_ui/material_ui.dart';

@immutable
class VetoTokens extends ThemeExtension<VetoTokens> {
  const VetoTokens({
    required this.canvas,
    required this.surface,
    required this.muted,
    required this.ink,
    required this.inkSecondary,
    required this.border,
    required this.coral,
    required this.coralPressed,
    required this.winnerAccent,
    required this.winnerOnAccent,
    required this.tagCobalt,
    required this.tagAmber,
    required this.error,
    required this.shadow,
    required this.monoFontFamily,
  });

  final Color canvas;
  final Color surface;
  final Color muted;
  final Color ink;
  final Color inkSecondary;
  final Color border;
  final Color coral;
  final Color coralPressed;
  final Color winnerAccent;
  final Color winnerOnAccent;
  final Color tagCobalt;
  final Color tagAmber;
  final Color error;
  final Color shadow;
  final String? monoFontFamily;

  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;
  static const double radiusFull = 999;

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  static VetoTokens light({String? monoFontFamily}) => VetoTokens(
    canvas: const Color(0xFFF6F3EB),
    surface: const Color(0xFFFFFDF8),
    muted: const Color(0xFFEAE5D9),
    ink: const Color(0xFF151412),
    inkSecondary: const Color(0xFF57534E),
    border: const Color(0xFF151412),
    coral: const Color(0xFFE5482E),
    coralPressed: const Color(0xFFC53720),
    winnerAccent: const Color(0xFF1A7354),
    winnerOnAccent: const Color(0xFFFFFDF8),
    tagCobalt: const Color(0xFF2358D8),
    tagAmber: const Color(0xFFD97706),
    error: const Color(0xFFDC2626),
    shadow: const Color(0xFF151412),
    monoFontFamily: monoFontFamily,
  );

  static VetoTokens dark({String? monoFontFamily}) => VetoTokens(
    canvas: const Color(0xFF131210),
    surface: const Color(0xFF1E1C19),
    muted: const Color(0xFF2A2723),
    ink: const Color(0xFFF4F1EA),
    inkSecondary: const Color(0xFFA8A29E),
    border: const Color(0xFF3D3832),
    coral: const Color(0xFFE5482E),
    coralPressed: const Color(0xFFC53720),
    winnerAccent: const Color(0xFFC8F135),
    winnerOnAccent: const Color(0xFF151412),
    tagCobalt: const Color(0xFF60A5FA),
    tagAmber: const Color(0xFFF59E0B),
    error: const Color(0xFFEF4444),
    shadow: const Color(0xFF000000),
    monoFontFamily: monoFontFamily,
  );

  TextStyle monoBadge({Color? color, double fontSize = 12}) {
    return TextStyle(
      fontFamily: monoFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.2,
      letterSpacing: 0.7,
      color: color ?? ink,
    );
  }

  TextStyle monoCounter({Color? color, double fontSize = 14}) {
    return TextStyle(
      fontFamily: monoFontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: 1.1,
      letterSpacing: 0.5,
      color: color ?? ink,
    );
  }

  @override
  VetoTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? muted,
    Color? ink,
    Color? inkSecondary,
    Color? border,
    Color? coral,
    Color? coralPressed,
    Color? winnerAccent,
    Color? winnerOnAccent,
    Color? tagCobalt,
    Color? tagAmber,
    Color? error,
    Color? shadow,
    String? monoFontFamily,
  }) {
    return VetoTokens(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      muted: muted ?? this.muted,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      border: border ?? this.border,
      coral: coral ?? this.coral,
      coralPressed: coralPressed ?? this.coralPressed,
      winnerAccent: winnerAccent ?? this.winnerAccent,
      winnerOnAccent: winnerOnAccent ?? this.winnerOnAccent,
      tagCobalt: tagCobalt ?? this.tagCobalt,
      tagAmber: tagAmber ?? this.tagAmber,
      error: error ?? this.error,
      shadow: shadow ?? this.shadow,
      monoFontFamily: monoFontFamily ?? this.monoFontFamily,
    );
  }

  @override
  VetoTokens lerp(covariant ThemeExtension<VetoTokens>? other, double t) {
    if (other is! VetoTokens) return this;
    return VetoTokens(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t) ?? inkSecondary,
      border: Color.lerp(border, other.border, t) ?? border,
      coral: Color.lerp(coral, other.coral, t) ?? coral,
      coralPressed: Color.lerp(coralPressed, other.coralPressed, t) ?? coralPressed,
      winnerAccent: Color.lerp(winnerAccent, other.winnerAccent, t) ?? winnerAccent,
      winnerOnAccent: Color.lerp(winnerOnAccent, other.winnerOnAccent, t) ?? winnerOnAccent,
      tagCobalt: Color.lerp(tagCobalt, other.tagCobalt, t) ?? tagCobalt,
      tagAmber: Color.lerp(tagAmber, other.tagAmber, t) ?? tagAmber,
      error: Color.lerp(error, other.error, t) ?? error,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
      monoFontFamily: t < 0.5 ? monoFontFamily : other.monoFontFamily,
    );
  }
}

extension VetoThemeContext on BuildContext {
  VetoTokens get tokens =>
      Theme.of(this).extension<VetoTokens>() ?? VetoTokens.light();
}
