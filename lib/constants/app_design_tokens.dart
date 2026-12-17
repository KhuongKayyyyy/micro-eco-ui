import 'package:flutter/material.dart';

/// Corner radius tokens.
class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
}

/// Elevation tokens: `card` for resting surfaces, `raised` for floating
/// controls and sticky bars.
class AppShadows {
  static List<BoxShadow> card(Color color) => [
    BoxShadow(color: color, blurRadius: 12, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> raised(Color color) => [
    BoxShadow(color: color, blurRadius: 16, offset: const Offset(0, 8)),
  ];

  static List<BoxShadow> bar(Color color) => [
    BoxShadow(color: color, blurRadius: 10, offset: const Offset(0, -2)),
  ];
}

/// Icon sizes and the minimum touch target.
class AppSizes {
  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double minTouchTarget = 48;
}

/// Motion tokens. Always resolve durations through [AppMotion.duration] so
/// reduced-motion settings are honoured.
class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Curve curve = Curves.easeOutCubic;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(BuildContext context, Duration normal) =>
      reduced(context) ? Duration.zero : normal;
}
