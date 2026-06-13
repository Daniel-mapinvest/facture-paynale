import 'package:intl/intl.dart';

import 'package:facturier_pro/shared/models/client.dart';
import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/models/payment.dart';

/// Génère des fichiers CSV (compatibles Excel/LibreOffice/logiciels comptables)
/// à partir des données de l'application.
///
/// Format : séparateur `;` (Excel francophone), encodage UTF-8 avec BOM pour
/// que les accents s'affichent correctement, montants en nombres bruts
/// (décimale `.`) pour un import comptable sans ambiguïté.
class CsvExportService {
  static const _sep = ';';
  static const _bom = '﻿';

  final _dateFmt = DateFormat('yyyy-MM-dd');

  // ── Factures ──────────────────────────────────────────────────────────

  /// Export des factures : une ligne par facture.
  String invoicesCsv(List<Invoice> invoices) {
    final rows = <List<String>>[
      [
        'Numéro',
        "Date d'émission",
        "Date d'échéance",
        'Client',
        'Statut',
        'Montant HT',
        'TVA',
        'Total TTC',
        'Payé',
        'Restant dû',
      ],
    ];

    for (final inv in invoices) {
      rows.add([
        inv.invoiceNumber,
        _dateFmt.format(inv.issueDate),
        inv.dueDate != null ? _dateFmt.format(inv.dueDate!) : '',
        inv.client?.name ?? '',
        _invoiceStatusLabel(inv.status),
        _num(inv.subtotal),
        _num(inv.totalTax),
        _num(inv.totalAmount),
        _num(inv.amountPaid),
        _num(inv.amountDue),
      ]);
    }

    return _build(rows);
  }

  // ── Paiements (journal d'encaissements) ───────────────────────────────

  /// Export des paiements : une ligne par paiement, rattaché à sa facture.
  String paymentsCsv(List<Invoice> invoices) {
    final rows = <List<String>>[
      [
        'Date',
        'Facture',
        'Client',
        'Montant',
        'Mode',
        'Référence',
      ],
    ];

    final entries = <(Payment, Invoice)>[];
    for (final inv in invoices) {
      for (final p in inv.payments) {
        entries.add((p, inv));
      }
    }
    entries.sort((a, b) => a.$1.paymentDate.compareTo(b.$1.paymentDate));

    for (final (p, inv) in entries) {
      rows.add([
        _dateFmt.format(p.paymentDate),
        inv.invoiceNumber,
        inv.client?.name ?? '',
        _num(p.amount),
        _paymentMethodLabel(p.paymentMethod),
        p.reference ?? '',
      ]);
    }

    return _build(rows);
  }

  // ── Clients ───────────────────────────────────────────────────────────

  /// Export du carnet de clients.
  String clientsCsv(List<Client> clients) {
    final rows = <List<String>>[
      [
        'Nom',
        'Type',
        'Contact',
        'E-mail',
        'Téléphone',
        'Ville',
        'Pays',
        'NIF',
      ],
    ];

    for (final c in clients) {
      rows.add([
        c.name,
        c.clientType == 'company' ? 'Entreprise' : 'Particulier',
        c.contactName ?? '',
        c.email ?? '',
        c.phone ?? '',
        c.city ?? '',
        c.country ?? '',
        c.taxId ?? '',
      ]);
    }

    return _build(rows);
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  String _build(List<List<String>> rows) {
    final buffer = StringBuffer(_bom);
    for (final row in rows) {
      buffer.writeln(row.map(_escape).join(_sep));
    }
    return buffer.toString();
  }

  String _escape(String value) {
    if (value.contains(_sep) ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  String _num(double value) {
    // Décimale `.`, sans séparateur de milliers — neutre pour l'import.
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  String _invoiceStatusLabel(String status) => switch (status) {
        'draft' => 'Brouillon',
        'sent' => 'Envoyée',
        'viewed' => 'Vue',
        'partially_paid' => 'Partiellement payée',
        'paid' => 'Payée',
        'overdue' => 'En retard',
        'cancelled' => 'Annulée',
        _ => status,
      };

  String _paymentMethodLabel(String method) => switch (method) {
        'cash' => 'Espèces',
        'bank_transfer' => 'Virement bancaire',
        'mobile_money' => 'Mobile Money',
        'card' => 'Carte',
        'check' => 'Chèque',
        'other' => 'Autre',
        _ => method,
      };
}
