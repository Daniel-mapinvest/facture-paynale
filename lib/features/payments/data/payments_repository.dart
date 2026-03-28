import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/payment.dart';

/// Repository for CRUD operations on payments via Supabase.
///
/// When a payment is created or deleted, the server-side trigger
/// automatically recalculates the invoice's amount_paid, amount_due,
/// and status.
class PaymentsRepository {
  PaymentsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _table = 'payments';

  // ── Read ────────────────────────────────────────────────────────────

  /// Fetches all payments for a given invoice, ordered by payment date desc.
  Future<List<Payment>> getByInvoice(String invoiceId) async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('invoice_id', invoiceId)
          .order('payment_date', ascending: false);

      return data.map((json) => Payment.fromJson(json)).toList();
    } catch (e) {
      throw PaymentsRepositoryException(
        'Impossible de récupérer les paiements : $e',
      );
    }
  }

  /// Fetches a single payment by id.
  Future<Payment> getById(String id) async {
    try {
      final data = await _client.from(_table).select().eq('id', id).single();
      return Payment.fromJson(data);
    } catch (e) {
      throw PaymentsRepositoryException(
        'Impossible de récupérer le paiement : $e',
      );
    }
  }

  // ── Create ──────────────────────────────────────────────────────────

  /// Creates a new payment record.
  ///
  /// The server-side trigger will update the parent invoice's
  /// amount_paid, amount_due, and status automatically.
  Future<Payment> create(Payment payment) async {
    try {
      final json = payment.toJson();
      json.remove('id');
      json.remove('created_at');

      final data = await _client.from(_table).insert(json).select().single();
      return Payment.fromJson(data);
    } catch (e) {
      throw PaymentsRepositoryException(
        'Impossible d\'enregistrer le paiement : $e',
      );
    }
  }

  // ── Delete ──────────────────────────────────────────────────────────

  /// Deletes a payment permanently.
  ///
  /// The server-side trigger will recalculate the parent invoice totals.
  Future<void> delete(String id) async {
    try {
      await _client.from(_table).delete().eq('id', id);
    } catch (e) {
      throw PaymentsRepositoryException(
        'Impossible de supprimer le paiement : $e',
      );
    }
  }
}

/// Exception thrown by [PaymentsRepository].
class PaymentsRepositoryException implements Exception {
  final String message;
  const PaymentsRepositoryException(this.message);

  @override
  String toString() => 'PaymentsRepositoryException: $message';
}
