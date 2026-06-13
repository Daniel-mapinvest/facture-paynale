import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/number_extensions.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../routing/app_router.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_chip.dart';

/// Main dashboard screen with stats, quick actions, and recent invoices.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashState = ref.watch(dashboardProvider);
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 768;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).loadDashboard(),
        child: dashState.isLoading
            ? _buildShimmer(context)
            : dashState.error != null
                ? _buildError(context, ref, dashState.error!)
                : CustomScrollView(
                    slivers: [
                      // ── App bar ──────────────────────────────────────────
                      SliverAppBar(
                        floating: true,
                        title: const Text('Tableau de bord'),
                        centerTitle: false,
                        backgroundColor: theme.colorScheme.surface,
                        surfaceTintColor: Colors.transparent,
                      ),

                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 24 : 16,
                          vertical: 8,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            // ── Greeting ───────────────────────────────────
                            _GreetingHeader(
                              name: user?.userMetadata?['full_name']
                                      as String? ??
                                  'Utilisateur',
                            ),
                            const SizedBox(height: 20),

                            // ── Stats grid ─────────────────────────────────
                            _StatsGrid(
                              stats: dashState.stats,
                              crossAxisCount: isWide ? 4 : 2,
                            ),
                            const SizedBox(height: 24),

                            // ── Quick actions ──────────────────────────────
                            _QuickActions(),
                            const SizedBox(height: 24),

                            // ── Monthly revenue placeholder ────────────────
                            _RevenueChartPlaceholder(
                              data: dashState.stats.monthlyRevenue,
                            ),
                            const SizedBox(height: 24),

                            // ── Recent invoices ────────────────────────────
                            _RecentInvoicesSection(
                              invoices: dashState.stats.recentInvoices,
                            ),
                            const SizedBox(height: 32),
                          ]),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  // ── Shimmer loading ──────────────────────────────────────────────────────

  Widget _buildShimmer(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.colorScheme.surfaceContainerHighest;
    final highlightColor = theme.colorScheme.surface;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            // Greeting placeholder
            Container(
              width: 200,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 140,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 24),
            // Stats row
            Row(
              children: List.generate(
                2,
                (_) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(
                2,
                (_) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // List items
            ...List.generate(
              4,
              (_) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Error state ──────────────────────────────────────────────────────────

  Widget _buildError(BuildContext context, WidgetRef ref, String message) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 56,
              color: theme.colorScheme.error.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () =>
                  ref.read(dashboardProvider.notifier).loadDashboard(),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Greeting Header ────────────────────────────────────────────────────────

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.name});

  final String name;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$_greeting, $name',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          now.formatFull,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ── Stats Grid ─────────────────────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.crossAxisCount});

  final DashboardStats stats;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      StatCard(
        title: 'CA total',
        value: stats.totalRevenue.formatCurrency(),
        icon: Icons.trending_up,
        color: const Color(0xFF1565C0),
      ),
      StatCard(
        title: 'Encaissé',
        value: stats.collectedAmount.formatCurrency(),
        icon: Icons.account_balance_wallet_outlined,
        color: const Color(0xFF2E7D32),
      ),
      StatCard(
        title: 'Impayé',
        value: stats.outstandingAmount.formatCurrency(),
        icon: Icons.hourglass_empty,
        color: const Color(0xFFE65100),
      ),
      StatCard(
        title: 'Factures en retard',
        value: '${stats.overdueCount}',
        icon: Icons.warning_amber_rounded,
        color: const Color(0xFFC62828),
      ),
    ];

    return GridView.count(
      crossAxisCount: crossAxisCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: crossAxisCount == 4 ? 1.5 : 1.6,
      children: cards,
    );
  }
}

// ── Quick Actions ──────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _ActionChip(
              icon: Icons.description_outlined,
              label: 'Nouveau devis',
              onTap: () => context.push(AppRoutes.quoteNew),
            ),
            _ActionChip(
              icon: Icons.receipt_long_outlined,
              label: 'Nouvelle facture',
              onTap: () => context.push(AppRoutes.invoiceNew),
            ),
            _ActionChip(
              icon: Icons.person_add_outlined,
              label: 'Nouveau client',
              onTap: () => context.push(AppRoutes.clientNew),
            ),
            _ActionChip(
              icon: Icons.local_shipping_outlined,
              label: 'Bons de livraison',
              onTap: () => context.push(AppRoutes.deliveryNotes),
            ),
            _ActionChip(
              icon: Icons.shopping_cart_outlined,
              label: 'Bons de commande',
              onTap: () => context.push(AppRoutes.purchaseOrders),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ActionChip(
      avatar: Icon(icon, size: 18, color: theme.colorScheme.primary),
      label: Text(label),
      onPressed: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: theme.colorScheme.outlineVariant),
      backgroundColor: theme.colorScheme.surface,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}

// ── Revenue Chart Placeholder ──────────────────────────────────────────────

class _RevenueChartPlaceholder extends StatelessWidget {
  const _RevenueChartPlaceholder({required this.data});

  final List<Map<String, dynamic>> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chiffre d\'affaires mensuel',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: SizedBox(
            height: 200,
            width: double.infinity,
            child: data.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Aucune donnée disponible',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : _SimpleBars(data: data),
          ),
        ),
      ],
    );
  }
}

/// A minimal bar chart drawn with basic Flutter widgets.
class _SimpleBars extends StatelessWidget {
  const _SimpleBars({required this.data});

  final List<Map<String, dynamic>> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxAmount = data.fold<double>(
      1,
      (prev, e) => _toDouble(e['amount']) > prev ? _toDouble(e['amount']) : prev,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((entry) {
          final amount = _toDouble(entry['amount']);
          final label = entry['month']?.toString() ?? '';
          final ratio = amount / maxAmount;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Bar
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    height: 140 * ratio,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.75),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Month label
                  Text(
                    label.length >= 3 ? label.substring(0, 3) : label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

// ── Recent Invoices Section ────────────────────────────────────────────────

class _RecentInvoicesSection extends StatelessWidget {
  const _RecentInvoicesSection({required this.invoices});

  final List<Map<String, dynamic>> invoices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Dernières factures',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.invoices),
              child: const Text('Tout voir'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (invoices.isEmpty)
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'Aucune facture pour le moment',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < invoices.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _InvoiceTile(invoice: invoices[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _InvoiceTile extends StatelessWidget {
  const _InvoiceTile({required this.invoice});

  final Map<String, dynamic> invoice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final number = invoice['number']?.toString() ?? '-';
    final clientName = invoice['client_name']?.toString() ?? 'Client inconnu';
    final totalTtc = _toDouble(invoice['total_ttc']);
    final status = StatusChip.fromString(invoice['status'] as String?);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Row(
        children: [
          Expanded(
            child: Text(
              number,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          StatusChip(status: status, small: true),
        ],
      ),
      subtitle: Text(
        clientName,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        totalTtc.formatCurrency(),
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () {
        final id = invoice['id']?.toString();
        if (id != null) {
          context.push('/invoices/$id');
        }
      },
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
