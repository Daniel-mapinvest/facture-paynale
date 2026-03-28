import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:facturier_pro/core/utils/currency_utils.dart';
import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/widgets/currency_text.dart';
import 'package:facturier_pro/features/reminders/presentation/providers/reminders_provider.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final remindersState = ref.watch(remindersProvider);
    final invoices = remindersState.overdueInvoices;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relances'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            onPressed: () =>
                ref.read(remindersProvider.notifier).loadOverdueInvoices(),
          ),
        ],
      ),
      body: remindersState.isLoading && invoices.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : invoices.isEmpty
              ? _buildEmptyState(theme)
              : RefreshIndicator(
                  onRefresh: () => ref
                      .read(remindersProvider.notifier)
                      .loadOverdueInvoices(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: invoices.length + 1, // +1 for header
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildHeader(theme, invoices);
                      }
                      return _OverdueInvoiceCard(
                        invoice: invoices[index - 1],
                        isReminded: remindersState.remindedInvoiceIds
                            .contains(invoices[index - 1].id),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Colors.green.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune facture en retard',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Toutes vos factures sont \u00e0 jour. Bravo !',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, List<Invoice> invoices) {
    final totalDue = invoices.fold<double>(
      0,
      (sum, inv) => sum + inv.amountDue,
    );

    return Card(
      elevation: 0,
      color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.errorContainer),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.error,
              radius: 24,
              child: Text(
                '${invoices.length}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onError,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoices.length == 1
                        ? '1 facture en retard'
                        : '${invoices.length} factures en retard',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Total d\u00fb : ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      CurrencyText(
                        amount: totalDue,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Overdue Invoice Card ───────────────────────────────────────────────────

class _OverdueInvoiceCard extends ConsumerWidget {
  const _OverdueInvoiceCard({
    required this.invoice,
    required this.isReminded,
  });

  final Invoice invoice;
  final bool isReminded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final daysLate = RemindersNotifier.daysOverdue(invoice);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: invoice number & days overdue
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  invoice.invoiceNumber,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _severityColor(daysLate).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    daysLate == 1
                        ? '1 jour de retard'
                        : '$daysLate jours de retard',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _severityColor(daysLate),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Client name
            if (invoice.client != null)
              Row(
                children: [
                  Icon(
                    Icons.person_outlined,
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

            // Amount due
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Montant d\u00fb',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                CurrencyText(
                  amount: invoice.amountDue,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Relancer button
            SizedBox(
              width: double.infinity,
              child: isReminded
                  ? OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Relance envoy\u00e9e'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: const BorderSide(color: Colors.green),
                      ),
                    )
                  : FilledButton.tonal(
                      onPressed: () => _onRemind(context, ref),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.notifications_active_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Relancer'),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onRemind(BuildContext context, WidgetRef ref) async {
    final success =
        await ref.read(remindersProvider.notifier).createReminder(invoice.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Relance enregistr\u00e9e pour ${invoice.invoiceNumber}'
                : 'Impossible d\'envoyer la relance',
          ),
          backgroundColor: success
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Color _severityColor(int days) {
    if (days > 30) return Colors.red.shade700;
    if (days > 14) return Colors.orange.shade700;
    return Colors.amber.shade700;
  }
}
