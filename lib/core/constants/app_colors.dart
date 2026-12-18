import 'package:flutter/material.dart';

/// All colours of the app: "Rose Red".
///
/// Names that end in Light or Dark come in pairs, one for each mode. In a
/// widget, don't choose between them: use `context.accentColor`,
/// `context.cardColor` and so on (see context_extensions.dart).
class AppColors {
  AppColors._();

  // ─── Brand ──────────────────────────────────────────────────────
  /// Buttons, ADD, active chips, the selected tab, counts on the cart.
  static const Color accentLight = Color(0xFFFF0342); // rose red
  static const Color accentDark = Color(0xFFFF3465); // a little lighter at night

  /// Text and icons on top of the accent.
  static const Color onAccentLight = Color(0xFFFFFFFF);
  static const Color onAccentDark = Color(0xFFFFFFFF);

  /// The accent for text such as links and prices. Deeper in light mode,
  /// because small letters in the normal accent are hard to read on white.
  static const Color accentTextLight = Color(0xFFD90039);
  static const Color accentTextDark = Color(0xFFFF6B8A);

  /// The area at the top of a screen: blush pink by day, charcoal at night.
  static const Color headerLight = Color(0xFFFFE6EC);
  static const Color headerDark = Color(0xFF1A1A20);

  /// Text and icons on the header.
  static const Color onHeaderLight = Color(0xFF202124);
  static const Color onHeaderDark = Color(0xFFF5F5F7);
  static const Color onHeaderMutedLight = Color(0xFF5F5F66);
  static const Color onHeaderMutedDark = Color(0xFFA1A1AA);

  /// Stars and tags such as "Bestseller". The same in both modes.
  static const Color highlight = Color(0xFFF59E0B); // golden amber
  static const Color onHighlight = Color(0xFF202124);

  /// Very light version of the accent, behind chips and icons.
  static const Color tintLight = Color(0xFFFFF0F3); // rose mist
  static const Color tintDark = Color(0xFF331C25); // rose charcoal

  // ─── Backgrounds ────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundDark = Color(0xFF121216);

  /// Cards, sheets and dialogs.
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF202027);

  /// A step above a card: text fields and the search bar. At night it sets
  /// them apart from the card they are on; by day they are white.
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF292932);

  // ─── Text ───────────────────────────────────────────────────────
  static const Color textPrimaryLight = Color(0xFF202124);
  static const Color textPrimaryDark = Color(0xFFF5F5F7);

  /// Descriptions, details and things that are switched off.
  static const Color textSecondaryLight = Color(0xFF737373);
  static const Color textSecondaryDark = Color(0xFFA1A1AA);

  // ─── Lines ──────────────────────────────────────────────────────
  static const Color borderLight = Color(0xFFECECEF);
  static const Color borderDark = Color(0xFF353540);

  /// A button that can't be used yet: grey, so it doesn't look like it
  /// failed. (A busy one keeps its colour and shows a spinner.)
  static const Color disabledLight = Color(0xFFECECEF);
  static const Color disabledDark = Color(0xFF2A2A33);
  static const Color onDisabledLight = Color(0xFF9A9AA2);
  static const Color onDisabledDark = Color(0xFF6E6E78);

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
  static const Color darkGrey = Color(0xFF3F3F46); // "Closed", messages
  static const Color mediumGrey = Color(0xFF9A9AA2); // icons in text fields
  static const Color shadow = Color(0x29202124); // soft and neutral

  /// The two shadows under a card by day: a close, sharp, neutral one and a
  /// wide, soft one in rose (10 % of [accentLight]).
  static const Color shadowNear = Color(0x0D202124);
  static const Color shadowRose = Color(0x1AFF0342);

  /// Under cards in dark mode, and under labels on top of a picture.
  static const Color shadowBlack = Color(0x40000000);

  /// The rose glow around cards at night (18 % of [accentDark]).
  static const Color glowRoseDark = Color(0x2EFF3465);

  // ─── Menu sections ──────────────────────────────────────────────
  /// The colours of the section titles in a menu, used one after the other,
  /// so that sections next to each other never look the same. A deep shade
  /// for light mode and a bright one for dark mode: both can be read on a
  /// see-through version of themselves, which is the tag's background.
  static const List<({Color light, Color dark})> sectionTags = [
    (light: Color(0xFFBE123C), dark: Color(0xFFFB7185)), // rose
    (light: Color(0xFF166534), dark: Color(0xFF4ADE80)), // green
    (light: Color(0xFF1D4ED8), dark: Color(0xFF8AB4FF)), // blue
    (light: Color(0xFF92400E), dark: Color(0xFFFFB347)), // amber
    (light: Color(0xFF7E22CE), dark: Color(0xFFC99BFF)), // purple
    (light: Color(0xFF0F766E), dark: Color(0xFF2DD4BF)), // teal
  ];

  // ─── Loading shapes ─────────────────────────────────────────────
  static const Color shimmerBase = Color(0xFFEFEFF2);
  static const Color shimmerHighlight = Color(0xFFF8F8FA);
  static const Color shimmerBaseDark = Color(0xFF202027);
  static const Color shimmerHighlightDark = Color(0xFF2C2C35);

  /// For PrimaryButton(useGradient: true) and the circle with the user's
  /// first letter: rose red to pink.
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentLight, Color(0xFFFF5C8A)],
  );
}
