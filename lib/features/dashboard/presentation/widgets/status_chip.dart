import 'package:flutter/material.dart';

/// Status identifiers shared between invoices and quotes.
enum DocumentStatus {
  draft,
  sent,
  paid,
  overdue,
  partiallyPaid,
  cancelled,
}

/// A colour-coded chip that displays the French label for a [DocumentStatus].
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    this.small = false,
  });

  /// The document status to display.
  final DocumentStatus status;

  /// When `true`, uses a smaller font and tighter padding.
  final bool small;

  // ── Mapping helpers ────────────────────────────────────────────────────

  /// French label for each status.
  static String label(DocumentStatus status) {
    return switch (status) {
      DocumentStatus.draft => 'Brouillon',
      DocumentStatus.sent => 'Envoyée',
      DocumentStatus.paid => 'Payée',
      DocumentStatus.overdue => 'En retard',
      DocumentStatus.partiallyPaid => 'Partiel',
      DocumentStatus.cancelled => 'Annulée',
    };
  }

  /// Foreground (text / icon) colour.
  static Color foregroundColor(DocumentStatus status) {
    return switch (status) {
      DocumentStatus.draft => const Color(0xFF616161), // grey 700
      DocumentStatus.sent => const Color(0xFF1565C0), // blue 800
      DocumentStatus.paid => const Color(0xFF2E7D32), // green 800
      DocumentStatus.overdue => const Color(0xFFC62828), // red 800
      DocumentStatus.partiallyPaid => const Color(0xFFE65100), // orange 900
      DocumentStatus.cancelled => const Color(0xFF424242), // grey 800
    };
  }

  /// Background tint colour.
  static Color backgroundColor(DocumentStatus status) {
    return switch (status) {
      DocumentStatus.draft => const Color(0xFFEEEEEE), // grey 200
      DocumentStatus.sent => const Color(0xFFBBDEFB), // blue 100
      DocumentStatus.paid => const Color(0xFFC8E6C9), // green 100
      DocumentStatus.overdue => const Color(0xFFFFCDD2), // red 100
      DocumentStatus.partiallyPaid => const Color(0xFFFFE0B2), // orange 100
      DocumentStatus.cancelled => const Color(0xFFE0E0E0), // grey 300
    };
  }

  /// Parse a status string from the backend into a [DocumentStatus].
  ///
  /// Accepts values like `"draft"`, `"sent"`, `"paid"`, `"overdue"`,
  /// `"partially_paid"`, and `"cancelled"`. Defaults to [DocumentStatus.draft].
  static DocumentStatus fromString(String? value) {
    return switch (value?.toLowerCase()) {
      'draft' || 'brouillon' => DocumentStatus.draft,
      'sent' || 'envoyee' || 'envoyée' => DocumentStatus.sent,
      'paid' || 'payee' || 'payée' => DocumentStatus.paid,
      'overdue' || 'en_retard' => DocumentStatus.overdue,
      'partially_paid' || 'partiel' => DocumentStatus.partiallyPaid,
      'cancelled' || 'annulee' || 'annulée' => DocumentStatus.cancelled,
      _ => DocumentStatus.draft,
    };
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor(status);
    final bg = backgroundColor(status);
    final text = label(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: small ? 11 : 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
