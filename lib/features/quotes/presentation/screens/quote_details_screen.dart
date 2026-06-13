import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/features/quotes/presentation/providers/quotes_provider.dart';
import 'package:facturier_pro/features/settings/presentation/providers/settings_provider.dart';
import 'package:facturier_pro/services/pdf/pdf_service.dart';
import 'package:facturier_pro/services/pdf/pdf_share_service.dart';
import 'package:facturier_pro/shared/models/quote.dart';
import 'package:facturier_pro/shared/models/quote_item.dart';

class QuoteDetailsScreen extends ConsumerWidget {
  const QuoteDetailsScreen({super.key, required this.quoteId});

  final String quoteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteAsync = ref.watch(quoteDetailProvider(quoteId));

    return quoteAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Details du devis')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Details du devis')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Text('Erreur : $error'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.invalidate(quoteDetailProvider(quoteId)),
                child: const Text('Reessayer'),
              ),
            ],
          ),
        ),
      ),
      data: (quote) => _QuoteDetailsBody(quote: quote, quoteId: quoteId),
    );
  }
}

class _QuoteDetailsBody extends ConsumerWidget {
  const _QuoteDetailsBody({required this.quote, required this.quoteId});

  final Quote quote;
  final String quoteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(quote.quoteNumber),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) =>
                _handleAction(context, ref, action),
            itemBuilder: (ctx) => [
              if (quote.status == 'draft') ...[
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Modifier'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
                const PopupMenuItem(
                  value: 'send',
                  child: ListTile(
                    leading: Icon(Icons.send_outlined),
                    title: Text('Marquer comme envoye'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
              if (quote.status == 'sent') ...[
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Réviser le devis'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
                const PopupMenuItem(
                  value: 'accepted',
                  child: ListTile(
                    leading: Icon(Icons.check_circle_outline),
                    title: Text('Marquer comme accepte'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
                const PopupMenuItem(
                  value: 'rejected',
                  child: ListTile(
                    leading: Icon(Icons.cancel_outlined),
                    title: Text('Marquer comme refuse'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
              if (quote.status == 'accepted' &&
                  quote.convertedToInvoiceId == null)
                const PopupMenuItem(
                  value: 'convert',
                  child: ListTile(
                    leading: Icon(Icons.receipt_long_outlined),
                    title: Text('Convertir en facture'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              const PopupMenuItem(
                value: 'duplicate',
                child: ListTile(
                  leading: Icon(Icons.copy_outlined),
                  title: Text('Dupliquer'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ),
              const PopupMenuItem(
                value: 'pdf',
                child: ListTile(
                  leading: Icon(Icons.picture_as_pdf_outlined),
                  title: Text('Exporter PDF'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: ListTile(
                  leading: Icon(Icons.share_outlined),
                  title: Text('Partager'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ),
              if (quote.status == 'draft')
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline, color: Colors.red),
                    title: Text('Supprimer',
                        style: TextStyle(color: Colors.red)),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Header card ──────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          quote.quoteNumber,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _QuoteStatusBadge(status: quote.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: "Date d'emission",
                    value: quote.issueDate.formatLong,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.event_outlined,
                    label: 'Valide jusqu\'au',
                    value: quote.validityDate?.formatLong ?? '-',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Client card ──────────────────────────────────────────
          if (quote.client != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Client',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      quote.client!.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (quote.client!.email != null) ...[
                      const SizedBox(height: 4),
                      Text(quote.client!.email!,
                          style: theme.textTheme.bodyMedium),
                    ],
                    if (quote.client!.phone != null) ...[
                      const SizedBox(height: 4),
                      Text(quote.client!.phone!,
                          style: theme.textTheme.bodyMedium),
                    ],
                    if (quote.client!.address != null) ...[
                      const SizedBox(height: 4),
                      Text(quote.client!.address!,
                          style: theme.textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),

          // ── Line items ───────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lignes du devis',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (quote.items.isEmpty)
                    const Text('Aucune ligne')
                  else
                    ...quote.items.map(
                      (item) => _LineItemRow(item: item),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Totals ───────────────────────────────────────────────
          Card(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _TotalRow(
                    label: 'Sous-total HT',
                    value: quote.subtotal.formatCurrency(),
                  ),
                  if (quote.totalDiscount > 0)
                    _TotalRow(
                      label: 'Remises',
                      value: '-${quote.totalDiscount.formatCurrency()}',
                      color: theme.colorScheme.error,
                    ),
                  if (quote.globalDiscountAmount > 0)
                    _TotalRow(
                      label: 'Remise globale',
                      value:
                          '-${quote.globalDiscountAmount.formatCurrency()}',
                      color: theme.colorScheme.error,
                    ),
                  _TotalRow(
                    label: 'Total taxes',
                    value: quote.totalTax.formatCurrency(),
                  ),
                  const Divider(height: 16),
                  _TotalRow(
                    label: 'Total TTC',
                    value: quote.totalAmount.formatCurrency(),
                    isBold: true,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Notes ────────────────────────────────────────────────
          if (quote.notes != null && quote.notes!.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notes',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(quote.notes!, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),

          if (quote.terms != null && quote.terms!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Conditions generales',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(quote.terms!, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),

          // ── Quick action buttons ─────────────────────────────────
          if (quote.status == 'draft')
            FilledButton.icon(
              onPressed: () => context.push('/quotes/${quote.id}/edit'),
              icon: const Icon(Icons.edit),
              label: const Text('Modifier ce devis'),
            ),

          if (quote.status == 'accepted' &&
              quote.convertedToInvoiceId == null) ...[
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () =>
                  context.push('/invoices/new?fromQuote=${quote.id}'),
              icon: const Icon(Icons.receipt_long),
              label: const Text('Convertir en facture'),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _handleAction(
      BuildContext context, WidgetRef ref, String action) async {
    final notifier = ref.read(quotesListProvider.notifier);

    switch (action) {
      case 'edit':
        context.push('/quotes/$quoteId/edit');
      case 'send':
        final success = await notifier.updateStatus(quoteId, 'sent');
        if (success && context.mounted) {
          ref.invalidate(quoteDetailProvider(quoteId));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Devis marque comme envoye')),
          );
        }
      case 'accepted':
        final success = await notifier.updateStatus(quoteId, 'accepted');
        if (success && context.mounted) {
          ref.invalidate(quoteDetailProvider(quoteId));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Devis marque comme accepte')),
          );
        }
      case 'rejected':
        final success = await notifier.updateStatus(quoteId, 'rejected');
        if (success && context.mounted) {
          ref.invalidate(quoteDetailProvider(quoteId));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Devis marque comme refuse')),
          );
        }
      case 'convert':
        context.push('/invoices/new?fromQuote=$quoteId');
      case 'duplicate':
        final newId = await notifier.duplicateQuote(quote);
        if (newId != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Devis dupliqué.')),
          );
          context.pushReplacement('/quotes/$newId');
        } else if (context.mounted) {
          final error = ref.read(quotesListProvider).error ??
              'Échec de la duplication du devis.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      case 'delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Supprimer le devis ?'),
            content: const Text(
                'Cette action est irreversible. Voulez-vous continuer ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                ),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          final success = await notifier.deleteQuote(quoteId);
          if (success && context.mounted) {
            context.pop();
          }
        }
      case 'pdf':
        try {
          final company = ref.read(settingsProvider).company;
          if (company == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Veuillez d\'abord configurer votre entreprise dans Paramètres.')),
            );
            return;
          }
          final pdfBytes = await PdfService().generateQuotePdf(quote, company);
          final fileName = '${quote.quoteNumber}.pdf';
          await PdfShareService().sharePdf(pdfBytes, fileName);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur PDF: $e')),
            );
          }
        }
      case 'share':
        try {
          final company = ref.read(settingsProvider).company;
          if (company == null) return;
          final pdfBytes = await PdfService().generateQuotePdf(quote, company);
          final fileName = '${quote.quoteNumber}.pdf';
          await PdfShareService().sharePdf(pdfBytes, fileName);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur partage: $e')),
            );
          }
        }
    }
  }
}

// ── Info row ────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          '$label : ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

// ── Line item row ───────────────────────────────────────────────────────────

class _LineItemRow extends StatelessWidget {
  const _LineItemRow({required this.item});

  final QuoteItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.quantity.formatQuantity()} x ${item.unitPrice.formatCurrency()}'
                  '${item.discountPercent > 0 ? ' (-${item.discountPercent.formatPercent()})' : ''}'
                  '${item.taxRate > 0 ? ' Taxe ${item.taxRate.formatPercent()}' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            item.lineTotal.formatCurrency(),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status badge ────────────────────────────────────────────────────────────

class _QuoteStatusBadge extends StatelessWidget {
  const _QuoteStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusInfo(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  static (String, Color) _statusInfo(String status) {
    return switch (status) {
      'draft' => ('Brouillon', Colors.grey),
      'sent' => ('Envoye', Colors.blue),
      'accepted' => ('Accepte', Colors.green),
      'rejected' => ('Refuse', Colors.red),
      'expired' => ('Expire', Colors.orange),
      'converted' => ('Converti', Colors.teal),
      _ => (status, Colors.grey),
    };
  }
}

// ── Total row ───────────────────────────────────────────────────────────────

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.color,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isBold
        ? theme.textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold, color: color)
        : theme.textTheme.bodyMedium?.copyWith(color: color);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
