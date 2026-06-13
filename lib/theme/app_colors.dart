/// Color constants for Paynala Facture.
///
/// Palette alignée sur l'identité Paynala (paynala.com) :
/// rouge #DC2626 (primaire), #B91C1C (foncé), jaune #F59E0B (accent).
library;

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary palette (Paynala red) ─────────────────────────────────────
  static const Color primary = Color(0xFFDC2626);
  static const Color primaryLight = Color(0xFFEF4444);
  static const Color primaryDark = Color(0xFFB91C1C);
  static const Color primarySurface = Color(0xFFFEE2E2);

  // ── Secondary / Accent (Paynala yellow) ───────────────────────────────
  static const Color secondary = Color(0xFFF59E0B);
  static const Color secondaryLight = Color(0xFFFBBF24);
  static const Color secondaryDark = Color(0xFFD97706);
  static const Color secondarySurface = Color(0xFFFEF3C7);

  // ── Tertiary (warm orange, bridge between red and yellow) ─────────────
  static const Color tertiary = Color(0xFFEA580C);
  static const Color tertiaryLight = Color(0xFFFB923C);
  static const Color tertiaryDark = Color(0xFFC2410C);
  static const Color tertiarySurface = Color(0xFFFFEDD5);

  // ── Neutral ───────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF9FAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF3F4F6);
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFF0F1F3);

  // ── Text ──────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF171717);
  static const Color textSecondary = Color(0xFF525252);
  static const Color textTertiary = Color(0xFF8E95A3);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFF451A03);

  // ── Status / Semantic ─────────────────────────────────────────────────
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color successSurface = Color(0xFFF0FDF4);

  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningSurface = Color(0xFFFFFBEB);

  static const Color error = Color(0xFFE11D48);
  static const Color errorLight = Color(0xFFFFE4E6);
  static const Color errorSurface = Color(0xFFFFF1F2);

  static const Color info = Color(0xFF2563EB);
  static const Color infoLight = Color(0xFFDBEAFE);
  static const Color infoSurface = Color(0xFFEFF6FF);

  // ── Invoice statuses ──────────────────────────────────────────────────
  static const Color statusDraft = Color(0xFF6B7280);
  static const Color statusDraftBg = Color(0xFFF3F4F6);

  static const Color statusSent = Color(0xFF2563EB);
  static const Color statusSentBg = Color(0xFFDBEAFE);

  static const Color statusViewed = Color(0xFF9333EA);
  static const Color statusViewedBg = Color(0xFFF3E8FF);

  static const Color statusPartiallyPaid = Color(0xFFD97706);
  static const Color statusPartiallyPaidBg = Color(0xFFFEF3C7);

  static const Color statusPaid = Color(0xFF16A34A);
  static const Color statusPaidBg = Color(0xFFDCFCE7);

  static const Color statusOverdue = Color(0xFFDC2626);
  static const Color statusOverdueBg = Color(0xFFFEE2E2);

  static const Color statusCancelled = Color(0xFF64748B);
  static const Color statusCancelledBg = Color(0xFFF1F5F9);

  static const Color statusAccepted = Color(0xFF16A34A);
  static const Color statusAcceptedBg = Color(0xFFDCFCE7);

  static const Color statusDeclined = Color(0xFFDC2626);
  static const Color statusDeclinedBg = Color(0xFFFEE2E2);

  static const Color statusExpired = Color(0xFF78909C);
  static const Color statusExpiredBg = Color(0xFFECEFF1);

  // ── Dark theme variants ───────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF121214);
  static const Color darkSurface = Color(0xFF1B1B1E);
  static const Color darkSurfaceVariant = Color(0xFF242428);
  static const Color darkBorder = Color(0xFF333338);
  static const Color darkDivider = Color(0xFF2A2A2F);
  static const Color darkTextPrimary = Color(0xFFEDEDEF);
  static const Color darkTextSecondary = Color(0xFFA3A3AB);
  static const Color darkTextTertiary = Color(0xFF6B6B75);

  static const Color darkPrimary = Color(0xFFF87171);
  static const Color darkPrimaryContainer = Color(0xFF7F1D1D);
  static const Color darkSecondary = Color(0xFFFBBF24);
  static const Color darkSecondaryContainer = Color(0xFF78350F);

  // ── Brand gradient (logo / hero accents) ──────────────────────────────
  static const Gradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDC2626), Color(0xFFF59E0B)],
  );

  // ── Chart colors ──────────────────────────────────────────────────────
  static const List<Color> chartColors = [
    Color(0xFFDC2626),
    Color(0xFFF59E0B),
    Color(0xFF16A34A),
    Color(0xFF2563EB),
    Color(0xFFEA580C),
    Color(0xFF9333EA),
    Color(0xFF0D9488),
    Color(0xFFDB2777),
  ];
}
