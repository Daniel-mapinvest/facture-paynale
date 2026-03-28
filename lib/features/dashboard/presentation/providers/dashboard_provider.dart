import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';

// ── State ────────────────────────────────────────────────────────────────────

class DashboardStats {
  const DashboardStats({
    this.totalRevenue = 0,
    this.collectedAmount = 0,
    this.outstandingAmount = 0,
    this.overdueCount = 0,
    this.recentInvoices = const [],
    this.monthlyRevenue = const [],
  });

  /// Total revenue (sum of all invoice totals).
  final double totalRevenue;

  /// Amount already collected (paid invoices).
  final double collectedAmount;

  /// Amount still outstanding (sent + overdue).
  final double outstandingAmount;

  /// Number of overdue invoices.
  final int overdueCount;

  /// Last 5 invoices for the quick list.
  final List<Map<String, dynamic>> recentInvoices;

  /// Monthly revenue data (list of {month, amount}).
  final List<Map<String, dynamic>> monthlyRevenue;
}

class DashboardState {
  const DashboardState({
    this.stats = const DashboardStats(),
    this.isLoading = false,
    this.error,
  });

  final DashboardStats stats;
  final bool isLoading;
  final String? error;

  DashboardState copyWith({
    DashboardStats? stats,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return DashboardState(
      stats: stats ?? this.stats,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ── Notifier ─────────────────────────────────────────────────────────────────

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(const DashboardState()) {
    loadDashboard();
  }

  static final _client = Supabase.instance.client;

  /// Load all dashboard data. Can be called to refresh.
  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Utilisateur non connecté.',
        );
        return;
      }

      // Try calling the RPC function first. If it is not available,
      // fall back to individual queries.
      final stats = await _fetchWithRpc(userId).catchError((_) {
        return _fetchWithQueries(userId);
      });

      state = state.copyWith(stats: stats, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de charger le tableau de bord. '
            'Vérifiez votre connexion.',
      );
    }
  }

  // ── RPC-based fetch (preferred) ──────────────────────────────────────────

  Future<DashboardStats> _fetchWithRpc(String userId) async {
    final result = await _client.rpc(
      SupabaseConstants.rpcDashboardStats,
      params: {'p_user_id': userId},
    );

    final data = result as Map<String, dynamic>? ?? {};

    // Fetch recent invoices separately for the list.
    final recentInvoices = await _fetchRecentInvoices(userId);
    final monthlyRevenue = await _fetchMonthlyRevenue(userId);

    return DashboardStats(
      totalRevenue: _toDouble(data['total_revenue']),
      collectedAmount: _toDouble(data['collected_amount']),
      outstandingAmount: _toDouble(data['outstanding_amount']),
      overdueCount: _toInt(data['overdue_count']),
      recentInvoices: recentInvoices,
      monthlyRevenue: monthlyRevenue,
    );
  }

  // ── Query-based fetch (fallback) ─────────────────────────────────────────

  Future<DashboardStats> _fetchWithQueries(String userId) async {
    final invoices = SupabaseConstants.invoicesTable;

    // Run queries in parallel.
    final results = await Future.wait([
      // 0 - total revenue
      _client
          .from(invoices)
          .select('total_ttc')
          .neq('status', 'draft')
          .neq('status', 'cancelled'),
      // 1 - collected
      _client.from(invoices).select('total_ttc').eq('status', 'paid'),
      // 2 - overdue invoices (just select id, count in Dart)
      _client.from(invoices).select('id').eq('status', 'overdue'),
      // 3 - recent invoices
      _fetchRecentInvoices(userId),
      // 4 - monthly revenue
      _fetchMonthlyRevenue(userId),
    ]);

    final totalRows = results[0] as List<dynamic>;
    final paidRows = results[1] as List<dynamic>;
    final overdueRows = results[2] as List<dynamic>;
    final recentInvoices = results[3] as List<Map<String, dynamic>>;
    final monthlyRevenue = results[4] as List<Map<String, dynamic>>;

    final totalRevenue = totalRows.fold<double>(
      0,
      (sum, row) => sum + _toDouble(row['total_ttc']),
    );
    final collected = paidRows.fold<double>(
      0,
      (sum, row) => sum + _toDouble(row['total_ttc']),
    );

    final overdueCount = overdueRows.length;

    return DashboardStats(
      totalRevenue: totalRevenue,
      collectedAmount: collected,
      outstandingAmount: totalRevenue - collected,
      overdueCount: overdueCount,
      recentInvoices: recentInvoices,
      monthlyRevenue: monthlyRevenue,
    );
  }

  // ── Shared helpers ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> _fetchRecentInvoices(String userId) async {
    try {
      final rows = await _client
          .from(SupabaseConstants.invoicesTable)
          .select('id, number, client_name, total_ttc, status, due_date, created_at')
          .order('created_at', ascending: false)
          .limit(5);
      return List<Map<String, dynamic>>.from(rows);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _fetchMonthlyRevenue(
    String userId,
  ) async {
    try {
      final result = await _client.rpc(
        SupabaseConstants.rpcRevenueByMonth,
        params: {'p_user_id': userId},
      );
      return List<Map<String, dynamic>>.from(result ?? []);
    } catch (_) {
      return [];
    }
  }

  // ── Type coercions ───────────────────────────────────────────────────────

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
