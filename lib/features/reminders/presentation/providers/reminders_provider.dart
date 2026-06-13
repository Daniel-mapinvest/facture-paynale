import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/shared/models/invoice.dart';

// ── State ──────────────────────────────────────────────────────────────────

class RemindersState {
  final bool isLoading;
  final String? error;
  final List<Invoice> overdueInvoices;
  final Set<String> remindedInvoiceIds;

  const RemindersState({
    this.isLoading = false,
    this.error,
    this.overdueInvoices = const [],
    this.remindedInvoiceIds = const {},
  });

  RemindersState copyWith({
    bool? isLoading,
    String? error,
    List<Invoice>? overdueInvoices,
    Set<String>? remindedInvoiceIds,
    bool clearError = false,
  }) {
    return RemindersState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      overdueInvoices: overdueInvoices ?? this.overdueInvoices,
      remindedInvoiceIds: remindedInvoiceIds ?? this.remindedInvoiceIds,
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────

class RemindersNotifier extends StateNotifier<RemindersState> {
  RemindersNotifier() : super(const RemindersState()) {
    loadOverdueInvoices();
  }

  static final _supabase = Supabase.instance.client;

  // ── Load Overdue Invoices ────────────────────────────────────────────────

  Future<void> loadOverdueInvoices() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final today = DateTime.now().toIso8601String().split('T').first;

      final response = await _supabase
          .from(SupabaseConstants.invoicesTable)
          .select('*, clients(*)')
          .lt('due_date', today)
          .gt('amount_due', 0)
          .inFilter('status', ['sent', 'partially_paid', 'overdue'])
          .order('due_date', ascending: true);

      final invoices = (response as List)
          .map((json) => Invoice.fromJson(json))
          .toList();

      state = state.copyWith(isLoading: false, overdueInvoices: invoices);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger les factures en retard'),
      );
    }
  }

  // ── Create Reminder ──────────────────────────────────────────────────────

  /// Creates a reminder record for an overdue invoice.
  /// In a future version, this could trigger email/WhatsApp notifications.
  Future<bool> createReminder(String invoiceId) async {
    try {
      // company_id est obligatoire (NOT NULL + policy RLS).
      final userId = _supabase.auth.currentUser!.id;
      final profile = await _supabase
          .from(SupabaseConstants.profilesTable)
          .select('company_id')
          .eq('id', userId)
          .single();

      // Insert a reminder record into activity_logs as a lightweight approach
      await _supabase.from(SupabaseConstants.activityLogsTable).insert({
        'company_id': profile['company_id'],
        'user_id': userId,
        'entity_type': 'invoice',
        'entity_id': invoiceId,
        'action': 'reminder_sent',
        'details': {
          'type': 'payment_reminder',
          'sent_at': DateTime.now().toIso8601String(),
        },
      });

      // Update invoice status to overdue if not already
      await _supabase
          .from(SupabaseConstants.invoicesTable)
          .update({'status': 'overdue'})
          .eq('id', invoiceId)
          .neq('status', 'overdue');

      // Track locally that this invoice was reminded
      state = state.copyWith(
        remindedInvoiceIds: {...state.remindedInvoiceIds, invoiceId},
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        error: friendlyError(e, 'envoyer la relance'),
      );
      return false;
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Calculates the number of days an invoice is overdue.
  static int daysOverdue(Invoice invoice) {
    final now = DateTime.now();
    final due = invoice.dueDate;
    if (due == null) return 0;
    return now.difference(due).inDays;
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, RemindersState>((ref) {
  return RemindersNotifier();
});

/// Convenience provider for the count of overdue invoices.
final overdueCountProvider = Provider<int>((ref) {
  return ref.watch(remindersProvider).overdueInvoices.length;
});
