import 'dart:ui';

import 'package:flutter/cupertino.dart';

/// Raw palette (tier 1). Widgets should prefer the semantic tokens in
/// `AppSemanticColors` (see `app_semantic_colors.dart`) instead of using these
/// values directly.
class AppColors {
  // Brand
  static Color primary = Color(0xFF000000);
  static Color sub = Color(0xFF6D9EF8);
  static Color background = Color(0xFFE7EFFE);

  // Blue ramp
  static Color blue50 = Color(0xFFEAF1FF);
  static Color blue200 = Color(0xFFCEDFFD);
  static Color blue500 = Color(0xFF4880EE);
  static Color blue700 = Color(0xFF2554B0);

  @Deprecated('Use AppColors.blue500')
  static Color get color4880EE => blue500;
  @Deprecated('Use AppColors.blue200')
  static Color get colorCEDFFD => blue200;

  // Red ramp (price and discount; 5.6:1 on white)
  static Color red50 = Color(0xFFFDECEA);
  static Color red700 = Color(0xFFC62828);

  // Violet ramp (promo)
  static Color violet50 = Color(0xFFF1ECFF);
  static Color violet700 = Color(0xFF5B3BC4);

  // Status
  static Color statusError = Color(0xFFEB3F50);
  static Color statusInfo = Color(0xFF3185EE);
  static Color statusWarn = Color(0xFFF8870F);
  static Color statusSuccess = Color(0xFF02B585);
  static Color success700 = Color(0xFF027A5A);
  static Color warn700 = Color(0xFFB45309);
  static Color amber500 = Color(0xFFF5A300);

  // Grayscale
  static Color white = Color(0xFFFFFFFF);
  static Color gray100 = Color(0xFFF6F7F8);
  static Color gray200 = Color(0xFFE4E6E9);
  static Color gray300 = Color(0xFFD3D7DD);
  static Color gray400 = Color(0xFF9FA8B6);
  static Color gray500 = Color(0xFFA5AFB9);
  // Muted text: 5.7:1 on white, 5.3:1 on gray100.
  static Color gray650 = Color(0xFF5F6773);
  static Color gray600 = Color(0xFF565E6B);
  static Color gray700 = Color(0xFF6E7285);
  static Color gray800 = Color(0xFF282C35);
  static Color gray900 = Color(0xFF10151F);

  static const Color black = Color(0xFF000000);

  // Dark surfaces
  static Color dark900 = Color(0xFF121212);
  static Color dark800 = Color(0xFF1E1E1E);
  static Color dark700 = Color(0xFF2C2C2C);
}
