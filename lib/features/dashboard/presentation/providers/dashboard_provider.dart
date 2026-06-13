import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  final double totalRevenue;
  final double collectedAmount;
  final double outstandingAmount;
  final int overdueCount;
  final List<Map<String, dynamic>> recentInvoices;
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

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      // Simple queries with correct column names
      final results = await Future.wait([
        // 0 - all non-draft, non-cancelled invoices
        _client
            .from('invoices')
            .select('total_amount, status, amount_paid, amount_due')
            .neq('status', 'draft')
            .neq('status', 'cancelled'),
        // 1 - recent invoices
        _client
            .from('invoices')
            .select('id, invoice_number, status, total_amount, amount_due, due_date, created_at, client_id')
            .order('created_at', ascending: false)
            .limit(5),
      ]);

      final allInvoices = results[0] as List<dynamic>;
      final recentRows = results[1] as List<dynamic>;

      double totalRevenue = 0;
      double collected = 0;
      double outstanding = 0;
      int overdueCount = 0;

      for (final inv in allInvoices) {
        final total = _toDouble(inv['total_amount']);
        final paid = _toDouble(inv['amount_paid']);
        final status = inv['status'] as String? ?? '';

        totalRevenue += total;
        collected += paid;
        if (status == 'overdue') overdueCount++;
      }
      outstanding = totalRevenue - collected;

      final recentInvoices = recentRows
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();

      state = state.copyWith(
        isLoading: false,
        stats: DashboardStats(
          totalRevenue: totalRevenue,
          collectedAmount: collected,
          outstandingAmount: outstanding,
          overdueCount: overdueCount,
          recentInvoices: recentInvoices,
          monthlyRevenue: const [],
        ),
      );
    } catch (e) {
      // If no company yet or no data, show empty dashboard (not error)
      state = state.copyWith(
        isLoading: false,
        stats: const DashboardStats(),
      );
    }
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
