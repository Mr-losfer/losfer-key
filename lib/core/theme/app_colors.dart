import 'dart:ui' show Color;

/// Precision-instrument palette: warm charcoal + matte brass + ivory.
/// Neutral tones lean toward the brass hue; no pure black or pure white.
abstract final class AppColors {
  static const Color canvas = Color(0xFF121411);
  static const Color surface = Color(0xFF1A1D18);
  static const Color surfaceElevated = Color(0xFF232720);
  static const Color hairline = Color(0x1AF3EFE6);
  static const Color hairlineStrong = Color(0x33F3EFE6);
  static const Color ink = Color(0xFFF3EFE6);
  static const Color inkMuted = Color(0xFF9D9C91);
  static const Color inkFaint = Color(0xFF6A6A61);
  static const Color brass = Color(0xFFC89B54);
  static const Color brassBright = Color(0xFFE0B873);
  static const Color brassWash = Color(0x24C89B54);
  static const Color sage = Color(0xFF86AE72);
  static const Color terracotta = Color(0xFFCD6D5B);
  static const Color scrim = Color(0xB8121411);

  static const Color lightCanvas = Color(0xFFF4F1E9);
  static const Color lightSurface = Color(0xFFEAE6DC);
  static const Color lightSurfaceElevated = Color(0xFFFFFDF7);
  static const Color lightInk = Color(0xFF232620);
  static const Color lightInkMuted = Color(0xFF6B6C62);
  static const Color lightBrass = Color(0xFF9C702B);
  static const Color lightHairline = Color(0x26232620);

  /// Deterministic muted accents for issuer monograms.
  static const List<Color> issuerAccents = <Color>[
    Color(0xFFC89B54),
    Color(0xFF86AE72),
    Color(0xFF7FA6A0),
    Color(0xFFC48A7E),
    Color(0xFFA99CC4),
    Color(0xFFB5A478),
  ];
}
