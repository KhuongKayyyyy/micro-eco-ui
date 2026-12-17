import 'package:flutter/material.dart';

/// Type scale. Sizes are in logical pixels and scale with the user's text
/// scale factor (clamped in `main.dart`). Minimum size is 11.
class AppTypography {
  static const String fontFamily = 'Pretendard';

  static TextTheme textTheme(Color color) {
    TextStyle s(double size, FontWeight weight, double height) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: 0,
      color: color,
    );

    return TextTheme(
      displaySmall: s(24, FontWeight.w700, 1.2),
      headlineMedium: s(20, FontWeight.w700, 1.25),
      headlineSmall: s(18, FontWeight.w700, 1.3),
      titleLarge: s(18, FontWeight.w600, 1.3),
      titleMedium: s(16, FontWeight.w700, 1.35),
      titleSmall: s(14, FontWeight.w600, 1.4),
      bodyLarge: s(16, FontWeight.w400, 1.5),
      bodyMedium: s(14, FontWeight.w500, 1.4),
      bodySmall: s(13, FontWeight.w500, 1.4),
      labelLarge: s(14, FontWeight.w600, 1.3),
      labelMedium: s(12, FontWeight.w600, 1.3),
      labelSmall: s(11, FontWeight.w600, 1.3),
    );
  }
}
