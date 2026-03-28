import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/shared/models/dashboard_stats.dart';

/// Repository that aggregates dashboard statistics from multiple tables.
class DashboardRepository {
  DashboardRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Returns comprehensive dashboard statistics for a company.
  ///
  /// Queries invoices, quotes, and clients to build a complete
  /// overview of the business activity.
  Future<DashboardStats> getDashboardStats(String companyId) async {
    try {
      // Run queries in parallel for performance
      final results = await Future.wait([
        _fetchInvoiceStats(companyId),
        _fetchQuoteStats(companyId),
        _fetchRecentActivity(companyId),
        _fetchTopClients(companyId),
      ]);

      final invoiceStats = results[0] as _InvoiceStats;
      final quoteStats = results[1] as _QuoteStats;
      final recentActivity = results[2] as List<Map<String, dynamic>>;
      final topClients = results[3] as List<Map<String, dynamic>>;

      return DashboardStats(
        totalRevenue: invoiceStats.totalRevenue,
        totalCollected: invoiceStats.totalCollected,
        totalUnpaid: invoiceStats.totalUnpaid,
        pendingQuotes: quoteStats.pending,
        issuedInvoices: invoiceStats.issued,
        paidInvoices: invoiceStats.paid,
        overdueInvoices: invoiceStats.overdue,
        recentActivity: recentActivity,
        topClients: topClients,
      );
    } catch (e) {
      throw DashboardRepositoryException(
        'Impossible de charger les statistiques du tableau de bord : $e',
      );
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────

  Future<_InvoiceStats> _fetchInvoiceStats(String companyId) async {
    final data = await _client
        .from('invoices')
        .select('status, total_amount, amount_paid, amount_due')
        .eq('company_id', companyId)
        .neq('status', 'cancelled');

    double totalRevenue = 0;
    double totalCollected = 0;
    double totalUnpaid = 0;
    int issued = 0;
    int paid = 0;
    int overdue = 0;

    for (final row in data) {
      final status = row['status'] as String? ?? 'draft';
      totalRevenue += (row['total_amount'] as num?)?.toDouble() ?? 0;
      totalCollected += (row['amount_paid'] as num?)?.toDouble() ?? 0;
      totalUnpaid += (row['amount_due'] as num?)?.toDouble() ?? 0;

      switch (status) {
        case 'sent':
        case 'viewed':
        case 'partially_paid':
          issued++;
        case 'paid':
          paid++;
        case 'overdue':
          overdue++;
      }
    }

    return _InvoiceStats(
      totalRevenue: totalRevenue,
      totalCollected: totalCollected,
      totalUnpaid: totalUnpaid,
      issued: issued,
      paid: paid,
      overdue: overdue,
    );
  }

  Future<_QuoteStats> _fetchQuoteStats(String companyId) async {
    final data = await _client
        .from('quotes')
        .select('status')
        .eq('company_id', companyId);

    int pending = 0;

    for (final row in data) {
      final status = row['status'] as String? ?? 'draft';
      if (status == 'draft' || status == 'sent') {
        pending++;
      }
    }

    return _QuoteStats(pending: pending);
  }

  Future<List<Map<String, dynamic>>> _fetchRecentActivity(
    String companyId,
  ) async {
    final data = await _client
        .from('invoices')
        .select('id, invoice_number, total_amount, amount_due, status, '
            'issue_date, due_date, clients(name)')
        .eq('company_id', companyId)
        .order('created_at', ascending: false)
        .limit(5);

    return data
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
  }

  Future<List<Map<String, dynamic>>> _fetchTopClients(
    String companyId,
  ) async {
    try {
      // Use RPC for aggregation if available
      final data = await _client.rpc(
        'get_top_clients',
        params: {'p_company_id': companyId, 'p_limit': 5},
      );

      return (data as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      // Fallback: compute top clients from invoices client-side
      return _computeTopClientsLocally(companyId);
    }
  }

  Future<List<Map<String, dynamic>>> _computeTopClientsLocally(
    String companyId,
  ) async {
    final data = await _client
        .from('invoices')
        .select('client_id, total_amount, clients(id, name)')
        .eq('company_id', companyId)
        .neq('status', 'cancelled');

    // Aggregate by client
    final Map<String, _ClientAgg> aggregation = {};

    for (final row in data) {
      final clientData = row['clients'] as Map<String, dynamic>?;
      final clientId = row['client_id'] as String;
      final amount = (row['total_amount'] as num?)?.toDouble() ?? 0;

      aggregation.putIfAbsent(
        clientId,
        () => _ClientAgg(
          id: clientId,
          name: clientData?['name'] as String? ?? 'Client inconnu',
        ),
      );
      aggregation[clientId]!.totalRevenue += amount;
      aggregation[clientId]!.invoiceCount++;
    }

    final sorted = aggregation.values.toList()
      ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

    return sorted
        .take(5)
        .map(
          (agg) => <String, dynamic>{
            'client_id': agg.id,
            'name': agg.name,
            'total_revenue': agg.totalRevenue,
            'invoice_count': agg.invoiceCount,
          },
        )
        .toList();
  }
}

// ── Private data classes ────────────────────────────────────────────────

class _InvoiceStats {
  final double totalRevenue;
  final double totalCollected;
  final double totalUnpaid;
  final int issued;
  final int paid;
  final int overdue;

  const _InvoiceStats({
    required this.totalRevenue,
    required this.totalCollected,
    required this.totalUnpaid,
    required this.issued,
    required this.paid,
    required this.overdue,
  });
}

class _QuoteStats {
  final int pending;
  const _QuoteStats({required this.pending});
}

class _ClientAgg {
  final String id;
  final String name;
  double totalRevenue = 0;
  int invoiceCount = 0;

  _ClientAgg({required this.id, required this.name});
}

/// Exception thrown by [DashboardRepository].
class DashboardRepositoryException implements Exception {
  final String message;
  const DashboardRepositoryException(this.message);

  @override
  String toString() => 'DashboardRepositoryException: $message';
}
