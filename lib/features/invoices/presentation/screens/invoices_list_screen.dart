import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/routing/app_router.dart';
import 'package:facturier_pro/features/invoices/presentation/providers/invoices_provider.dart';
import 'package:facturier_pro/shared/models/invoice.dart';

class InvoicesListScreen extends ConsumerStatefulWidget {
  const InvoicesListScreen({super.key});

  @override
  ConsumerState<InvoicesListScreen> createState() => _InvoicesListScreenState();
}

class _InvoicesListScreenState extends ConsumerState<InvoicesListScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final invoicesState = ref.watch(invoicesListProvider);
    final notifier = ref.read(invoicesListProvider.notifier);
    final invoices = invoicesState.filteredInvoices;

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rechercher une facture...',
                  border: InputBorder.none,
                ),
                onChanged: notifier.setSearchQuery,
              )
            : const Text('Factures'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            tooltip: _showSearch ? 'Fermer' : 'Rechercher',
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  notifier.setSearchQuery('');
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Status filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _StatusChip(
                  label: 'Toutes',
                  selected: invoicesState.statusFilter == null,
                  onSelected: (_) => notifier.setStatusFilter(null),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Brouillon',
                  selected: invoicesState.statusFilter == 'draft',
                  onSelected: (_) => notifier.setStatusFilter('draft'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Envoyee',
                  selected: invoicesState.statusFilter == 'sent',
                  onSelected: (_) => notifier.setStatusFilter('sent'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Partiel',
                  selected:
                      invoicesState.statusFilter == 'partially_paid',
                  onSelected: (_) =>
                      notifier.setStatusFilter('partially_paid'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Payee',
                  selected: invoicesState.statusFilter == 'paid',
                  onSelected: (_) => notifier.setStatusFilter('paid'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'En retard',
                  selected: invoicesState.statusFilter == 'overdue',
                  onSelected: (_) => notifier.setStatusFilter('overdue'),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  label: 'Annulee',
                  selected: invoicesState.statusFilter == 'cancelled',
                  onSelected: (_) =>
                      notifier.setStatusFilter('cancelled'),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: invoicesState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : invoicesState.error != null
                    ? _ErrorView(
                        message: invoicesState.error!,
                        onRetry: notifier.loadInvoices,
                      )
                    : invoices.isEmpty
                        ? _EmptyView(
                            hasFilter:
                                invoicesState.statusFilter != null ||
                                    invoicesState.searchQuery.isNotEmpty,
                          )
                        : RefreshIndicator(
                            onRefresh: notifier.loadInvoices,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: invoices.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final invoice = invoices[index];
                                return _InvoiceCard(
                                  invoice: invoice,
                                  onTap: () => context.push(
                                    '/invoices/${invoice.id}',
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.invoiceNew),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle facture'),
      ),
    );
  }
}

// ── Status filter chip ──────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
    );
  }
}

// ── Invoice card ────────────────────────────────────────────────────────────

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final Invoice invoice;
  final VoidCallback onTap;

  bool get _isOverdue {
    if (invoice.status == 'paid' || invoice.status == 'cancelled') {
      return false;
    }
    return invoice.dueDate?.isBefore(DateTime.now()) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverdue = _isOverdue;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: isOverdue
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: theme.colorScheme.error.withValues(alpha: 0.5),
                width: 1.5,
              ),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      invoice.invoiceNumber,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _InvoiceStatusChip(
                    status: isOverdue ? 'overdue' : invoice.status,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (invoice.client != null)
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        invoice.client!.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Issue date
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    invoice.issueDate.formatShort,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Due date
                  Icon(
                    Icons.event_outlined,
                    size: 14,
                    color: isOverdue
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    invoice.dueDate?.formatShort ?? '-',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isOverdue
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight:
                          isOverdue ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Amount paid progress
                  if (invoice.totalAmount > 0 &&
                      invoice.amountPaid > 0) ...[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (invoice.amountPaid /
                                      invoice.totalAmount)
                                  .clamp(0.0, 1.0),
                              minHeight: 4,
                              backgroundColor: theme
                                  .colorScheme.surfaceContainerHighest,
                              color: invoice.amountPaid >=
                                      invoice.totalAmount
                                  ? Colors.green
                                  : theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Paye : ${invoice.amountPaid.formatCurrency()}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                  ] else
                    const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        invoice.totalAmount.formatCurrency(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      if (invoice.amountDue > 0 &&
                          invoice.amountDue != invoice.totalAmount)
                        Text(
                          'Reste : ${invoice.amountDue.formatCurrency()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isOverdue
                                ? theme.colorScheme.error
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Status chip ─────────────────────────────────────────────────────────────

class _InvoiceStatusChip extends StatelessWidget {
  const _InvoiceStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusInfo(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  static (String, Color) _statusInfo(String status) {
    return switch (status) {
      'draft' => ('Brouillon', Colors.grey),
      'sent' => ('Envoyee', Colors.blue),
      'partially_paid' => ('Partiel', Colors.orange),
      'paid' => ('Payee', Colors.green),
      'overdue' => ('En retard', Colors.red),
      'cancelled' => ('Annulee', Colors.grey.shade700),
      _ => (status, Colors.grey),
    };
  }
}

// ── Empty view ──────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView({this.hasFilter = false});

  final bool hasFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasFilter
                  ? Icons.filter_list_off
                  : Icons.receipt_long_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilter
                  ? 'Aucune facture ne correspond a vos criteres'
                  : 'Aucune facture pour le moment',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (!hasFilter) ...[
              const SizedBox(height: 8),
              Text(
                'Creez votre premiere facture en appuyant sur le bouton ci-dessous.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Error view ──────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
