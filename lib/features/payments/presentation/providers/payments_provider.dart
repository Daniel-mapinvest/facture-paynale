import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/models/payment.dart';

// ── State ──────────────────────────────────────────────────────────────────

class PaymentsState {
  final bool isLoading;
  final String? error;
  final List<Payment> payments;

  const PaymentsState({
    this.isLoading = false,
    this.error,
    this.payments = const [],
  });

  PaymentsState copyWith({
    bool? isLoading,
    String? error,
    List<Payment>? payments,
    bool clearError = false,
  }) {
    return PaymentsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      payments: payments ?? this.payments,
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────

class PaymentsNotifier extends StateNotifier<PaymentsState> {
  PaymentsNotifier() : super(const PaymentsState());

  static final _supabase = Supabase.instance.client;

  // ── Record Payment ───────────────────────────────────────────────────────

  Future<Payment?> recordPayment({
    required String invoiceId,
    required double amount,
    required String method,
    required DateTime paymentDate,
    String? reference,
    String? notes,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      // company_id est obligatoire (NOT NULL + policy RLS) : on le récupère
      // depuis le profil de l'utilisateur connecté.
      final userId = _supabase.auth.currentUser!.id;
      final profile = await _supabase
          .from(SupabaseConstants.profilesTable)
          .select('company_id')
          .eq('id', userId)
          .single();

      final data = {
        'invoice_id': invoiceId,
        'company_id': profile['company_id'],
        'amount': amount,
        'payment_method': method,
        'payment_date': paymentDate.toIso8601String().split('T').first,
        'reference': reference,
        'notes': notes,
        'created_by': userId,
      };

      final response = await _supabase
          .from(SupabaseConstants.paymentsTable)
          .insert(data)
          .select()
          .single();

      final payment = Payment.fromJson(response);
      state = state.copyWith(
        isLoading: false,
        payments: [...state.payments, payment],
      );
      return payment;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'enregistrer le paiement'),
      );
      return null;
    }
  }

  // ── Load Payments for an Invoice ─────────────────────────────────────────

  Future<void> loadPaymentsByInvoice(String invoiceId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.paymentsTable)
          .select()
          .eq('invoice_id', invoiceId)
          .order('payment_date', ascending: false);

      final payments =
          (response as List).map((json) => Payment.fromJson(json)).toList();

      state = state.copyWith(isLoading: false, payments: payments);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger les paiements'),
      );
    }
  }

  // ── Clear ────────────────────────────────────────────────────────────────

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = const PaymentsState();
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final paymentsProvider =
    StateNotifierProvider<PaymentsNotifier, PaymentsState>((ref) {
  return PaymentsNotifier();
});

/// Fetches invoice detail with client info for the payment form.
final invoiceForPaymentProvider =
    FutureProvider.family<Invoice, String>((ref, invoiceId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.invoicesTable)
      .select('*, clients(*)')
      .eq('id', invoiceId)
      .single();
  return Invoice.fromJson(response);
});

/// Fetches all payments for a given invoice.
final paymentsByInvoiceProvider =
    FutureProvider.family<List<Payment>, String>((ref, invoiceId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.paymentsTable)
      .select()
      .eq('invoice_id', invoiceId)
      .order('payment_date', ascending: false);
  return (response as List).map((json) => Payment.fromJson(json)).toList();
});
