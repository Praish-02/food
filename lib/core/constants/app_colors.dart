import 'package:flutter/material.dart';

/// All colours of the app: "Espresso & Terracotta Gold".
///
/// Names that end in Light or Dark come in pairs, one for each mode. In a
/// widget, don't choose between them: use `context.accentColor`,
/// `context.cardColor` and so on (see context_extensions.dart).
class AppColors {
  AppColors._();

  // ─── Brand ──────────────────────────────────────────────────────
  /// Buttons, ADD, active chips, the selected tab.
  static const Color accentLight = Color(0xFFD97706); // terracotta gold
  static const Color accentDark = Color(0xFFFF9A1F); // neon terracotta amber

  /// Text and icons on top of the accent.
  static const Color onAccentLight = Color(0xFFFFFFFF);
  static const Color onAccentDark = Color(0xFF1C110B);

  /// The accent for text such as links and prices. Deeper in light mode,
  /// because small letters in the normal accent are hard to read on white.
  static const Color accentTextLight = Color(0xFFB45309);
  static const Color accentTextDark = Color(0xFFFF9A1F);

  /// The bar at the top of every screen. Dark in both modes.
  static const Color headerLight = Color(0xFF2C1E16); // espresso dark brown
  static const Color headerDark = Color(0xFF231B14); // deep dark espresso
  static const Color onHeader = Color(0xFFF5F2EB);
  static const Color onHeaderMuted = Color(0xFFCDBCAB);

  /// Stars, badges and tags such as "Bestseller". The same in both modes.
  static const Color highlight = Color(0xFFF59E0B); // golden amber
  static const Color onHighlight = Color(0xFF1C110B);

  /// Very light version of the accent, behind chips and icons.
  static const Color tintLight = Color(0xFFFFF8EE); // warm gold tint
  static const Color tintDark = Color(0xFF2D1E12); // saffron charcoal

  // ─── Backgrounds ────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFFAF7F2); // alabaster cream
  static const Color backgroundDark = Color(0xFF0E0D12); // obsidian charcoal

  /// Cards, text fields, sheets and dialogs.
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1A1822); // deep espresso charcoal

  // ─── Text ───────────────────────────────────────────────────────
  static const Color textPrimaryLight = Color(0xFF1C110B); // deep espresso
  static const Color textPrimaryDark = Color(0xFFF5F2EB); // warm pearl white

  /// Descriptions, details and things that are switched off.
  static const Color textSecondaryLight = Color(0xFF736254); // warm taupe
  static const Color textSecondaryDark = Color(0xFF9C8D80); // warm gray

  // ─── Lines ──────────────────────────────────────────────────────
  static const Color borderLight = Color(0xFFEADFD2);
  static const Color borderDark = Color(0xFF302B38);

  // ─── Meaning ────────────────────────────────────────────────────
  static const Color success = Color(0xFF15803D);
  static const Color error = Color(0xFFDC2626);

  /// [error] for small letters in dark mode, where the normal red is too dark.
  static const Color errorTextDark = Color(0xFFF87171);
  static const Color info = Color(0xFF3498DB);
  static const Color vegGreen = Color(0xFF0F8A65);
  static const Color nonVegRed = Color(0xFFE23744);

  // ─── Neutral ────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkGrey = Color(0xFF4A3A2E); // "Closed", messages
  static const Color mediumGrey = Color(0xFF9C8D80); // icons in text fields
  static const Color shadow = Color(0x332C1E16); // soft and warm

  /// The two shadows under a dish card: a close, sharp one and a wide, soft
  /// one. Warm brown, like [shadow].
  static const Color shadowNear = Color(0x142C1E16);
  static const Color shadowFar = Color(0x1F2C1E16);

  /// Under cards in dark mode, and under labels on top of a picture.
  static const Color shadowBlack = Color(0x40000000);

  // ─── Menu sections ──────────────────────────────────────────────
  /// The colours of the section titles in a menu, used one after the other,
  /// so that sections next to each other never look the same. A deep shade
  /// for light mode and a bright one for dark mode: both can be read on a
  /// see-through version of themselves, which is the tag's background.
  static const List<({Color light, Color dark})> sectionTags = [
    (light: Color(0xFF92400E), dark: Color(0xFFFFB347)), // amber
    (light: Color(0xFF166534), dark: Color(0xFF4ADE80)), // green
    (light: Color(0xFF1D4ED8), dark: Color(0xFF8AB4FF)), // blue
    (light: Color(0xFFBE123C), dark: Color(0xFFFB7185)), // rose
    (light: Color(0xFF7E22CE), dark: Color(0xFFC99BFF)), // purple
    (light: Color(0xFF0F766E), dark: Color(0xFF2DD4BF)), // teal
  ];

  // ─── Loading shapes ─────────────────────────────────────────────
  static const Color shimmerBase = Color(0xFFEDE5DA);
  static const Color shimmerHighlight = Color(0xFFFAF5EE);
  static const Color shimmerBaseDark = Color(0xFF221F2B);
  static const Color shimmerHighlightDark = Color(0xFF322D3D);

  /// For PrimaryButton(useGradient: true).
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentLight, highlight],
  );
}
