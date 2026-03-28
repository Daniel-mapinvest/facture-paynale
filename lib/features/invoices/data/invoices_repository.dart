import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/models/invoice_item.dart';
import 'package:facturier_pro/shared/models/dashboard_stats.dart';

/// Repository for CRUD operations on invoices and their line items via Supabase.
class InvoicesRepository {
  InvoicesRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _invoicesTable = 'invoices';
  static const _itemsTable = 'invoice_items';

  // ── Read ────────────────────────────────────────────────────────────

  /// Fetches all invoices for a company.
  ///
  /// Optionally filter by [status] and/or a date range on issue_date.
  /// Results are ordered by issue date descending.
  Future<List<Invoice>> getAll(
    String companyId, {
    String? status,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    try {
      var query = _client
          .from(_invoicesTable)
          .select('*, clients(*), invoice_items(*), payments(*)')
          .eq('company_id', companyId);

      if (status != null) {
        query = query.eq('status', status);
      }
      if (dateFrom != null) {
        query = query.gte(
          'issue_date',
          dateFrom.toIso8601String().split('T').first,
        );
      }
      if (dateTo != null) {
        query = query.lte(
          'issue_date',
          dateTo.toIso8601String().split('T').first,
        );
      }

      final data = await query.order('issue_date', ascending: false);

      return data.map((json) => Invoice.fromJson(json)).toList();
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de récupérer les factures : $e',
      );
    }
  }

  /// Fetches a single invoice by id, including items, client, and payments.
  Future<Invoice> getById(String id) async {
    try {
      final data = await _client
          .from(_invoicesTable)
          .select('*, clients(*), invoice_items(*), payments(*)')
          .eq('id', id)
          .single();

      return Invoice.fromJson(data);
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de récupérer la facture : $e',
      );
    }
  }

  // ── Create ──────────────────────────────────────────────────────────

  /// Creates an invoice with its line items.
  ///
  /// Uses an RPC call to generate the next invoice number.
  Future<Invoice> create(Invoice invoice, List<InvoiceItem> items) async {
    try {
      // Generate unique invoice number via RPC
      final numberResult = await _client.rpc(
        'generate_invoice_number',
        params: {'p_company_id': invoice.companyId},
      );
      final invoiceNumber = numberResult as String;

      // Prepare and insert the invoice
      final invoiceJson = invoice.toJson();
      invoiceJson.remove('id');
      invoiceJson.remove('created_at');
      invoiceJson.remove('updated_at');
      invoiceJson['invoice_number'] = invoiceNumber;

      final insertedInvoice = await _client
          .from(_invoicesTable)
          .insert(invoiceJson)
          .select()
          .single();

      final invoiceId = insertedInvoice['id'] as String;

      // Insert all line items
      if (items.isNotEmpty) {
        final itemsJson = items.map((item) {
          final json = item.toJson();
          json.remove('id');
          json.remove('created_at');
          json['invoice_id'] = invoiceId;
          return json;
        }).toList();

        await _client.from(_itemsTable).insert(itemsJson);
      }

      return getById(invoiceId);
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de créer la facture : $e',
      );
    }
  }

  // ── Update ──────────────────────────────────────────────────────────

  /// Updates an invoice and replaces its line items.
  Future<Invoice> update(Invoice invoice, List<InvoiceItem> items) async {
    try {
      final invoiceJson = invoice.toJson();
      invoiceJson.remove('id');
      invoiceJson.remove('created_at');
      invoiceJson.remove('updated_at');

      await _client
          .from(_invoicesTable)
          .update(invoiceJson)
          .eq('id', invoice.id);

      // Replace items: delete old, insert new
      await _client.from(_itemsTable).delete().eq('invoice_id', invoice.id);

      if (items.isNotEmpty) {
        final itemsJson = items.map((item) {
          final json = item.toJson();
          json.remove('id');
          json.remove('created_at');
          json['invoice_id'] = invoice.id;
          return json;
        }).toList();

        await _client.from(_itemsTable).insert(itemsJson);
      }

      return getById(invoice.id);
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de mettre à jour la facture : $e',
      );
    }
  }

  // ── Status ──────────────────────────────────────────────────────────

  /// Updates the status of an invoice.
  Future<Invoice> updateStatus(String invoiceId, String status) async {
    try {
      final updateData = <String, dynamic>{'status': status};

      // Set timestamp fields based on status transition
      final now = DateTime.now().toIso8601String();
      if (status == 'sent') {
        updateData['sent_at'] = now;
      } else if (status == 'paid') {
        updateData['paid_at'] = now;
      } else if (status == 'cancelled') {
        updateData['cancelled_at'] = now;
      }

      await _client
          .from(_invoicesTable)
          .update(updateData)
          .eq('id', invoiceId);

      return getById(invoiceId);
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de mettre à jour le statut de la facture : $e',
      );
    }
  }

  // ── Delete (soft) ───────────────────────────────────────────────────

  /// Soft-deletes an invoice by setting status to 'cancelled'.
  Future<void> delete(String id) async {
    try {
      await _client
          .from(_invoicesTable)
          .update({
            'status': 'cancelled',
            'cancelled_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de supprimer la facture : $e',
      );
    }
  }

  // ── Overdue ─────────────────────────────────────────────────────────

  /// Fetches all overdue invoices for a company.
  ///
  /// An invoice is overdue when its due date is in the past and it is
  /// not yet fully paid or cancelled.
  Future<List<Invoice>> getOverdueInvoices(String companyId) async {
    try {
      final today = DateTime.now().toIso8601String().split('T').first;

      final data = await _client
          .from(_invoicesTable)
          .select('*, clients(*), invoice_items(*), payments(*)')
          .eq('company_id', companyId)
          .lt('due_date', today)
          .inFilter('status', ['sent', 'viewed', 'partially_paid', 'overdue'])
          .order('due_date', ascending: true);

      return data.map((json) => Invoice.fromJson(json)).toList();
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de récupérer les factures en retard : $e',
      );
    }
  }

  // ── Dashboard stats ─────────────────────────────────────────────────

  /// Returns aggregated dashboard statistics for a company.
  Future<DashboardStats> getDashboardStats(String companyId) async {
    try {
      final invoicesData = await _client
          .from(_invoicesTable)
          .select('id, status, total_amount, amount_paid, amount_due, '
              'issue_date, due_date, invoice_number, client_id, clients(name)')
          .eq('company_id', companyId)
          .order('issue_date', ascending: false);

      double totalRevenue = 0;
      double totalCollected = 0;
      double totalUnpaid = 0;
      int issuedCount = 0;
      int paidCount = 0;
      int overdueCount = 0;

      for (final inv in invoicesData) {
        final status = inv['status'] as String? ?? 'draft';
        final total = (inv['total_amount'] as num?)?.toDouble() ?? 0;
        final paid = (inv['amount_paid'] as num?)?.toDouble() ?? 0;
        final due = (inv['amount_due'] as num?)?.toDouble() ?? 0;

        totalRevenue += total;
        totalCollected += paid;
        totalUnpaid += due;

        switch (status) {
          case 'sent':
          case 'viewed':
          case 'partially_paid':
            issuedCount++;
          case 'paid':
            paidCount++;
          case 'overdue':
            overdueCount++;
        }
      }

      // Recent invoices as raw maps for the dashboard
      final recentActivity = invoicesData
          .take(5)
          .map((inv) => <String, dynamic>{
                'id': inv['id'],
                'invoice_number': inv['invoice_number'],
                'client_name':
                    (inv['clients'] as Map<String, dynamic>?)?['name'] ??
                        'Client inconnu',
                'total_amount': inv['total_amount'],
                'amount_due': inv['amount_due'],
                'status': inv['status'],
                'issue_date': inv['issue_date'],
                'due_date': inv['due_date'],
              })
          .toList();

      return DashboardStats(
        totalRevenue: totalRevenue,
        totalCollected: totalCollected,
        totalUnpaid: totalUnpaid,
        issuedInvoices: issuedCount,
        paidInvoices: paidCount,
        overdueInvoices: overdueCount,
        recentActivity: recentActivity,
      );
    } catch (e) {
      throw InvoicesRepositoryException(
        'Impossible de calculer les statistiques : $e',
      );
    }
  }
}

/// Exception thrown by [InvoicesRepository].
class InvoicesRepositoryException implements Exception {
  final String message;
  const InvoicesRepositoryException(this.message);

  @override
  String toString() => 'InvoicesRepositoryException: $message';
}
