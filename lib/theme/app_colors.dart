/// Color constants for Facturier Pro.
library;

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary palette ───────────────────────────────────────────────────
  static const Color primary = Color(0xFF1E3A5F);
  static const Color primaryLight = Color(0xFF2D5F8A);
  static const Color primaryDark = Color(0xFF0F1F33);
  static const Color primarySurface = Color(0xFFE8EEF5);

  // ── Secondary / Accent ────────────────────────────────────────────────
  static const Color secondary = Color(0xFF00897B);
  static const Color secondaryLight = Color(0xFF4DB6AC);
  static const Color secondaryDark = Color(0xFF005B4F);
  static const Color secondarySurface = Color(0xFFE0F2F1);

  // ── Tertiary ──────────────────────────────────────────────────────────
  static const Color tertiary = Color(0xFF5C6BC0);
  static const Color tertiaryLight = Color(0xFF8E99C9);
  static const Color tertiaryDark = Color(0xFF3949AB);

  // ── Neutral ───────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF8F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F8);
  static const Color border = Color(0xFFE2E5EB);
  static const Color divider = Color(0xFFEEEFF2);

  // ── Text ──────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1D26);
  static const Color textSecondary = Color(0xFF5F6572);
  static const Color textTertiary = Color(0xFF8E95A3);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // ── Status / Semantic ─────────────────────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color successSurface = Color(0xFFF1F8F1);

  static const Color warning = Color(0xFFEF6C00);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color warningSurface = Color(0xFFFFF8F0);

  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color errorSurface = Color(0xFFFFF5F5);

  static const Color info = Color(0xFF1565C0);
  static const Color infoLight = Color(0xFFE3F2FD);
  static const Color infoSurface = Color(0xFFF0F7FF);

  // ── Invoice statuses ──────────────────────────────────────────────────
  static const Color statusDraft = Color(0xFF90A4AE);
  static const Color statusDraftBg = Color(0xFFECEFF1);

  static const Color statusSent = Color(0xFF1565C0);
  static const Color statusSentBg = Color(0xFFE3F2FD);

  static const Color statusViewed = Color(0xFF7B1FA2);
  static const Color statusViewedBg = Color(0xFFF3E5F5);

  static const Color statusPartiallyPaid = Color(0xFFEF6C00);
  static const Color statusPartiallyPaidBg = Color(0xFFFFF3E0);

  static const Color statusPaid = Color(0xFF2E7D32);
  static const Color statusPaidBg = Color(0xFFE8F5E9);

  static const Color statusOverdue = Color(0xFFC62828);
  static const Color statusOverdueBg = Color(0xFFFFEBEE);

  static const Color statusCancelled = Color(0xFF546E7A);
  static const Color statusCancelledBg = Color(0xFFECEFF1);

  static const Color statusAccepted = Color(0xFF2E7D32);
  static const Color statusAcceptedBg = Color(0xFFE8F5E9);

  static const Color statusDeclined = Color(0xFFC62828);
  static const Color statusDeclinedBg = Color(0xFFFFEBEE);

  static const Color statusExpired = Color(0xFF78909C);
  static const Color statusExpiredBg = Color(0xFFECEFF1);

  // ── Dark theme variants ───────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF121218);
  static const Color darkSurface = Color(0xFF1C1C24);
  static const Color darkSurfaceVariant = Color(0xFF252530);
  static const Color darkBorder = Color(0xFF33333F);
  static const Color darkDivider = Color(0xFF2A2A35);
  static const Color darkTextPrimary = Color(0xFFE8E9ED);
  static const Color darkTextSecondary = Color(0xFFA0A4B0);
  static const Color darkTextTertiary = Color(0xFF6B7080);

  // ── Chart colors ──────────────────────────────────────────────────────
  static const List<Color> chartColors = [
    Color(0xFF1E3A5F),
    Color(0xFF00897B),
    Color(0xFF5C6BC0),
    Color(0xFFEF6C00),
    Color(0xFF2E7D32),
    Color(0xFFC62828),
    Color(0xFF7B1FA2),
    Color(0xFF00838F),
  ];
}
