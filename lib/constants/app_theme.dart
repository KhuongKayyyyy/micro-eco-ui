import 'package:ecommerce_app/constants/app_color.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_typography.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme => _build(
    brightness: Brightness.light,
    tokens: AppSemanticColors.light,
    scaffold: AppColors.white,
    appBarBackground: Colors.transparent,
  );

  static ThemeData get darkTheme => _build(
    brightness: Brightness.dark,
    tokens: AppSemanticColors.dark,
    scaffold: AppColors.black,
    appBarBackground: AppColors.black,
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppSemanticColors tokens,
    required Color scaffold,
    required Color appBarBackground,
  }) {
    final textTheme = AppTypography.textTheme(tokens.textPrimary);
    return ThemeData(
      brightness: brightness,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: scaffold,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBackground,
        foregroundColor: tokens.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: tokens.textPrimary),
        titleTextStyle: textTheme.titleLarge,
      ),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      fontFamily: AppTypography.fontFamily,
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      textTheme: textTheme,
    );
  }
}
