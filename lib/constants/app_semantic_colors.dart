import 'package:ecommerce_app/constants/app_color.dart';
import 'package:flutter/material.dart';

/// Semantic color tokens (tier 2). Components read these through
/// `context.appColors` and never pick raw palette steps directly.
/// Text pairs are verified for WCAG AA (4.5:1 body, 3:1 large) in light mode.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textInverse,
    required this.border,
    required this.borderStrong,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.price,
    required this.success,
    required this.warning,
    required this.dangerText,
    required this.successText,
    required this.warningText,
    required this.info,
    required this.infoBg,
    required this.badgeDiscount,
    required this.onBadgeDiscount,
    required this.promoBg,
    required this.promoFg,
    required this.star,
    required this.shadow,
  });

  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textInverse;
  final Color border;
  final Color borderStrong;
  final Color accent;
  final Color onAccent;
  final Color danger;
  final Color price;
  final Color success;
  final Color warning;
  final Color dangerText;
  final Color successText;
  final Color warningText;
  final Color info;
  final Color infoBg;
  final Color badgeDiscount;
  final Color onBadgeDiscount;
  final Color promoBg;
  final Color promoFg;
  final Color star;
  final Color shadow;

  static final AppSemanticColors light = AppSemanticColors(
    surface: AppColors.white,
    surfaceMuted: AppColors.gray100,
    textPrimary: AppColors.gray900,
    textSecondary: AppColors.gray600,
    textMuted: AppColors.gray650,
    textInverse: AppColors.white,
    border: AppColors.gray200,
    borderStrong: AppColors.gray300,
    accent: AppColors.primary,
    onAccent: AppColors.white,
    danger: AppColors.red700,
    price: AppColors.red700,
    success: AppColors.success700,
    warning: AppColors.warn700,
    dangerText: const Color(0xFFB71C1C),
    successText: const Color(0xFF016B4E),
    warningText: const Color(0xFF92400E),
    info: AppColors.blue700,
    infoBg: AppColors.blue50,
    badgeDiscount: AppColors.red700,
    onBadgeDiscount: AppColors.white,
    promoBg: AppColors.violet50,
    promoFg: AppColors.violet700,
    star: AppColors.amber500,
    shadow: const Color(0x14000000),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    surface: Color(0xFF121212),
    surfaceMuted: Color(0xFF1E1E1E),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFFC4C9D2),
    textMuted: Color(0xFFA0A8B5),
    textInverse: Color(0xFF121212),
    border: Color(0xFF2C2C2C),
    borderStrong: Color(0xFF3D3D3D),
    accent: Color(0xFFFFFFFF),
    onAccent: Color(0xFF000000),
    danger: Color(0xFFFF8A80),
    price: Color(0xFFFF8A80),
    success: Color(0xFF4ADE9F),
    warning: Color(0xFFFBBF24),
    dangerText: Color(0xFFFF8A80),
    successText: Color(0xFF4ADE9F),
    warningText: Color(0xFFFBBF24),
    info: Color(0xFF8AB4FF),
    infoBg: Color(0xFF1E2A44),
    badgeDiscount: Color(0xFFFF8A80),
    onBadgeDiscount: Color(0xFF121212),
    promoBg: Color(0xFF2A2350),
    promoFg: Color(0xFFC9B8FF),
    star: Color(0xFFFBBF24),
    shadow: Color(0x66000000),
  );

  @override
  AppSemanticColors copyWith({
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textInverse,
    Color? border,
    Color? borderStrong,
    Color? accent,
    Color? onAccent,
    Color? danger,
    Color? price,
    Color? success,
    Color? warning,
    Color? dangerText,
    Color? successText,
    Color? warningText,
    Color? info,
    Color? infoBg,
    Color? badgeDiscount,
    Color? onBadgeDiscount,
    Color? promoBg,
    Color? promoFg,
    Color? star,
    Color? shadow,
  }) {
    return AppSemanticColors(
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textInverse: textInverse ?? this.textInverse,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      danger: danger ?? this.danger,
      price: price ?? this.price,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      dangerText: dangerText ?? this.dangerText,
      successText: successText ?? this.successText,
      warningText: warningText ?? this.warningText,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
      badgeDiscount: badgeDiscount ?? this.badgeDiscount,
      onBadgeDiscount: onBadgeDiscount ?? this.onBadgeDiscount,
      promoBg: promoBg ?? this.promoBg,
      promoFg: promoFg ?? this.promoFg,
      star: star ?? this.star,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppSemanticColors(
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      textInverse: l(textInverse, other.textInverse),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      danger: l(danger, other.danger),
      price: l(price, other.price),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      dangerText: l(dangerText, other.dangerText),
      successText: l(successText, other.successText),
      warningText: l(warningText, other.warningText),
      info: l(info, other.info),
      infoBg: l(infoBg, other.infoBg),
      badgeDiscount: l(badgeDiscount, other.badgeDiscount),
      onBadgeDiscount: l(onBadgeDiscount, other.onBadgeDiscount),
      promoBg: l(promoBg, other.promoBg),
      promoFg: l(promoFg, other.promoFg),
      star: l(star, other.star),
      shadow: l(shadow, other.shadow),
    );
  }
}

extension AppThemeContext on BuildContext {
  /// Semantic color tokens of the active theme.
  AppSemanticColors get appColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;

  /// Type scale of the active theme.
  TextTheme get appText => Theme.of(this).textTheme;
}
