/// Text style constants for Paynala Facture.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Base font family ──────────────────────────────────────────────────

  static String get _fontFamily => GoogleFonts.inter().fontFamily!;

  static TextStyle get _base => TextStyle(
        fontFamily: _fontFamily,
        color: AppColors.textPrimary,
        letterSpacing: 0,
      );

  // ── Display ───────────────────────────────────────────────────────────

  static TextStyle get displayLarge => _base.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle get displayMedium => _base.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle get displaySmall => _base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  // ── Headings ──────────────────────────────────────────────────────────

  static TextStyle get headlineLarge => _base.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get headlineMedium => _base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get headlineSmall => _base.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  // ── Title ─────────────────────────────────────────────────────────────

  static TextStyle get titleLarge => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  static TextStyle get titleMedium => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  static TextStyle get titleSmall => _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  // ── Body ──────────────────────────────────────────────────────────────

  static TextStyle get bodyLarge => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  static TextStyle get bodyMedium => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  static TextStyle get bodySmall => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  // ── Label ─────────────────────────────────────────────────────────────

  static TextStyle get labelLarge => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.1,
      );

  static TextStyle get labelMedium => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.1,
      );

  static TextStyle get labelSmall => _base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.2,
      );

  // ── Semantic styles ───────────────────────────────────────────────────

  /// Large monetary amount (e.g., grand total on invoices).
  static TextStyle get amountLarge => _base.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Standard monetary amount.
  static TextStyle get amount => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Small monetary amount (e.g., in tables).
  static TextStyle get amountSmall => _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.4,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Status badge text.
  static TextStyle get status => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: 0.3,
      );

  /// Button text.
  static TextStyle get button => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: 0.2,
      );

  /// Caption / helper text.
  static TextStyle get caption => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textTertiary,
      );

  /// Overline text.
  static TextStyle get overline => _base.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 1.0,
        color: AppColors.textSecondary,
      );

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Apply secondary text color.
  static TextStyle secondary(TextStyle style) =>
      style.copyWith(color: AppColors.textSecondary);

  /// Apply tertiary text color.
  static TextStyle tertiary(TextStyle style) =>
      style.copyWith(color: AppColors.textTertiary);

  /// Apply primary color to text.
  static TextStyle primary(TextStyle style) =>
      style.copyWith(color: AppColors.primary);

  /// Apply error color to text.
  static TextStyle error(TextStyle style) =>
      style.copyWith(color: AppColors.error);

  /// Apply success color to text.
  static TextStyle success(TextStyle style) =>
      style.copyWith(color: AppColors.success);
}
