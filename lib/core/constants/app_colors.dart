import 'package:flutter/material.dart';

/// Warm Spanish Modernism color palette for Solara.
/// Dark-mode-first with optional warm alabaster light mode.
abstract final class AppColors {
  // Brand & Semantic Accents (shared across themes)
  static const Color terracottaCoral = Color(0xFFE85D4A);
  static const Color terracottaGlow = Color(0xFFFF7A68);
  static const Color emeraldMastery = Color(0xFF10B981);
  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color falseFriendPurple = Color(0xFFA855F7);

  // App-Wide Gender Color Coding (Strict Specification)
  static const Color masculineTeal = Color(0xFF2DD4BF);
  static const Color feminineRose = Color(0xFFFB7185);

  // Dark Mode Surface Tokens (Default)
  static const Color darkBackground = Color(0xFF0E1014);
  static const Color darkSurface = Color(0xFF171A21);
  static const Color darkSurfaceElevated = Color(0xFF1F2430);
  static const Color darkBorder = Color(0xFF262B36);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextMuted = Color(0xFF6B7280);

  // Light Mode Surface Tokens (Optional toggle)
  static const Color lightBackground = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF3EFE8);
  static const Color lightBorder = Color(0xFFE6E0D6);
  static const Color lightTextPrimary = Color(0xFF16181D);
  static const Color lightTextSecondary = Color(0xFF5C6270);
  static const Color lightTextMuted = Color(0xFF8B92A0);
}

/// Theme-aware palette helper accessible via `context.solaraColors`.
class SolaraPalette extends ThemeExtension<SolaraPalette> {
  const SolaraPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.mastery,
    required this.amber,
    required this.masculine,
    required this.feminine,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color mastery;
  final Color amber;
  final Color masculine;
  final Color feminine;

  static const SolaraPalette dark = SolaraPalette(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceElevated: AppColors.darkSurfaceElevated,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    accent: AppColors.terracottaCoral,
    mastery: AppColors.emeraldMastery,
    amber: AppColors.warmAmber,
    masculine: AppColors.masculineTeal,
    feminine: AppColors.feminineRose,
  );

  static const SolaraPalette light = SolaraPalette(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceElevated: AppColors.lightSurfaceElevated,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    accent: AppColors.terracottaCoral,
    mastery: AppColors.emeraldMastery,
    amber: AppColors.warmAmber,
    masculine: Color(0xFF0D9488),
    feminine: Color(0xFFE11D48),
  );

  @override
  SolaraPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? mastery,
    Color? amber,
    Color? masculine,
    Color? feminine,
  }) {
    return SolaraPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      mastery: mastery ?? this.mastery,
      amber: amber ?? this.amber,
      masculine: masculine ?? this.masculine,
      feminine: feminine ?? this.feminine,
    );
  }

  @override
  SolaraPalette lerp(ThemeExtension<SolaraPalette>? other, double t) {
    if (other is! SolaraPalette) return this;
    return SolaraPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      mastery: Color.lerp(mastery, other.mastery, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      masculine: Color.lerp(masculine, other.masculine, t)!,
      feminine: Color.lerp(feminine, other.feminine, t)!,
    );
  }
}

extension SolaraThemeContextX on BuildContext {
  SolaraPalette get solaraColors =>
      Theme.of(this).extension<SolaraPalette>() ?? SolaraPalette.dark;
}
