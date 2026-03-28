class DashboardStats {
  final double totalRevenue;
  final double totalCollected;
  final double totalUnpaid;
  final int pendingQuotes;
  final int issuedInvoices;
  final int paidInvoices;
  final int overdueInvoices;
  final List<Map<String, dynamic>> recentActivity;
  final List<Map<String, dynamic>> topClients;

  const DashboardStats({
    this.totalRevenue = 0,
    this.totalCollected = 0,
    this.totalUnpaid = 0,
    this.pendingQuotes = 0,
    this.issuedInvoices = 0,
    this.paidInvoices = 0,
    this.overdueInvoices = 0,
    this.recentActivity = const [],
    this.topClients = const [],
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0,
      totalCollected: (json['total_collected'] as num?)?.toDouble() ?? 0,
      totalUnpaid: (json['total_unpaid'] as num?)?.toDouble() ?? 0,
      pendingQuotes: json['pending_quotes'] as int? ?? 0,
      issuedInvoices: json['issued_invoices'] as int? ?? 0,
      paidInvoices: json['paid_invoices'] as int? ?? 0,
      overdueInvoices: json['overdue_invoices'] as int? ?? 0,
      recentActivity: json['recent_activity'] != null
          ? (json['recent_activity'] as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList()
          : const [],
      topClients: json['top_clients'] != null
          ? (json['top_clients'] as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_revenue': totalRevenue,
      'total_collected': totalCollected,
      'total_unpaid': totalUnpaid,
      'pending_quotes': pendingQuotes,
      'issued_invoices': issuedInvoices,
      'paid_invoices': paidInvoices,
      'overdue_invoices': overdueInvoices,
      'recent_activity': recentActivity,
      'top_clients': topClients,
    };
  }

  DashboardStats copyWith({
    double? totalRevenue,
    double? totalCollected,
    double? totalUnpaid,
    int? pendingQuotes,
    int? issuedInvoices,
    int? paidInvoices,
    int? overdueInvoices,
    List<Map<String, dynamic>>? recentActivity,
    List<Map<String, dynamic>>? topClients,
  }) {
    return DashboardStats(
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalCollected: totalCollected ?? this.totalCollected,
      totalUnpaid: totalUnpaid ?? this.totalUnpaid,
      pendingQuotes: pendingQuotes ?? this.pendingQuotes,
      issuedInvoices: issuedInvoices ?? this.issuedInvoices,
      paidInvoices: paidInvoices ?? this.paidInvoices,
      overdueInvoices: overdueInvoices ?? this.overdueInvoices,
      recentActivity: recentActivity ?? this.recentActivity,
      topClients: topClients ?? this.topClients,
    );
  }

  @override
  String toString() {
    return 'DashboardStats(totalRevenue: $totalRevenue, totalCollected: $totalCollected, '
        'totalUnpaid: $totalUnpaid, pendingQuotes: $pendingQuotes, '
        'issuedInvoices: $issuedInvoices, paidInvoices: $paidInvoices, '
        'overdueInvoices: $overdueInvoices)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DashboardStats &&
        other.totalRevenue == totalRevenue &&
        other.totalCollected == totalCollected &&
        other.totalUnpaid == totalUnpaid &&
        other.pendingQuotes == pendingQuotes &&
        other.issuedInvoices == issuedInvoices &&
        other.paidInvoices == paidInvoices &&
        other.overdueInvoices == overdueInvoices;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      totalRevenue,
      totalCollected,
      totalUnpaid,
      pendingQuotes,
      issuedInvoices,
      paidInvoices,
      overdueInvoices,
    ]);
  }
}
