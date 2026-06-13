import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/features/invoices/presentation/providers/invoices_provider.dart';
import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/models/invoice_item.dart';
import 'package:facturier_pro/shared/models/payment.dart';
import 'package:facturier_pro/features/settings/presentation/providers/settings_provider.dart';
import 'package:facturier_pro/services/pdf/pdf_service.dart';
import 'package:facturier_pro/services/pdf/pdf_share_service.dart';
import 'package:facturier_pro/shared/widgets/confirm_dialog.dart';

class InvoiceDetailsScreen extends ConsumerWidget {
  const InvoiceDetailsScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoiceAsync = ref.watch(invoiceDetailProvider(invoiceId));

    return invoiceAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Details de la facture')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Details de la facture')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Text('Erreur : $error'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(invoiceDetailProvider(invoiceId)),
                child: const Text('Reessayer'),
              ),
            ],
          ),
        ),
      ),
      data: (invoice) =>
          _InvoiceDetailsBody(invoice: invoice, invoiceId: invoiceId),
    );
  }
}

class _InvoiceDetailsBody extends ConsumerWidget {
  const _InvoiceDetailsBody(
      {required this.invoice, required this.invoiceId});

  final Invoice invoice;
  final String invoiceId;

  bool get _isOverdue {
    if (invoice.status == 'paid' || invoice.status == 'cancelled') {
      return false;
    }
    return invoice.dueDate?.isBefore(DateTime.now()) ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isOverdue = _isOverdue;

    return Scaffold(
      appBar: AppBar(
        title: Text(invoice.invoiceNumber),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) =>
                _handleAction(context, ref, action),
            itemBuilder: (ctx) => [
              if (invoice.status == 'draft') ...[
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
                    title: Text('Marquer comme envoyee'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
              if (invoice.status == 'sent' ||
                  invoice.status == 'partially_paid' ||
                  isOverdue)
                const PopupMenuItem(
                  value: 'payment',
                  child: ListTile(
                    leading: Icon(Icons.payments_outlined),
                    title: Text('Enregistrer un paiement'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              if (invoice.status == 'sent' || isOverdue)
                const PopupMenuItem(
                  value: 'remind',
                  child: ListTile(
                    leading: Icon(Icons.notifications_outlined),
                    title: Text('Relancer'),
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
              if (invoice.status != 'cancelled' && invoice.status != 'paid')
                const PopupMenuItem(
                  value: 'cancel',
                  child: ListTile(
                    leading:
                        Icon(Icons.cancel_outlined, color: Colors.orange),
                    title: Text('Annuler',
                        style: TextStyle(color: Colors.orange)),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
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
                          invoice.invoiceNumber,
                          style:
                              theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _InvoiceStatusBadge(
                        status: isOverdue ? 'overdue' : invoice.status,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: "Date d'emission",
                    value: invoice.issueDate.formatLong,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.event_outlined,
                    label: "Date d'echeance",
                    value: invoice.dueDate?.formatLong ?? '-',
                    valueColor:
                        isOverdue ? theme.colorScheme.error : null,
                  ),
                  if (isOverdue) ...[
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 24),
                      child: Text(
                        invoice.dueDate?.dueDateLabel ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Client card ──────────────────────────────────────────
          if (invoice.client != null)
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
                      invoice.client!.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (invoice.client!.email != null) ...[
                      const SizedBox(height: 4),
                      Text(invoice.client!.email!,
                          style: theme.textTheme.bodyMedium),
                    ],
                    if (invoice.client!.phone != null) ...[
                      const SizedBox(height: 4),
                      Text(invoice.client!.phone!,
                          style: theme.textTheme.bodyMedium),
                    ],
                    if (invoice.client!.address != null) ...[
                      const SizedBox(height: 4),
                      Text(invoice.client!.address!,
                          style: theme.textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),

          // ── Payment progress ─────────────────────────────────────
          if (invoice.totalAmount > 0)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progression du paiement',
                          style:
                              theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color:
                                theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${((invoice.amountPaid / invoice.totalAmount) * 100).toStringAsFixed(0)} %',
                          style:
                              theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: invoice.amountPaid >=
                                    invoice.totalAmount
                                ? Colors.green
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (invoice.amountPaid /
                                invoice.totalAmount)
                            .clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: theme
                            .colorScheme.surfaceContainerHighest,
                        color: invoice.amountPaid >=
                                invoice.totalAmount
                            ? Colors.green
                            : theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        _MiniStat(
                          label: 'Paye',
                          value: invoice.amountPaid.formatCurrency(),
                          color: Colors.green,
                        ),
                        _MiniStat(
                          label: 'Reste',
                          value: invoice.amountDue.formatCurrency(),
                          color: isOverdue
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        _MiniStat(
                          label: 'Total',
                          value:
                              invoice.totalAmount.formatCurrency(),
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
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
                    'Lignes de la facture',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (invoice.items.isEmpty)
                    const Text('Aucune ligne')
                  else
                    ...invoice.items
                        .map((item) => _LineItemRow(item: item)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Totals ───────────────────────────────────────────────
          Card(
            color: theme.colorScheme.primaryContainer
                .withValues(alpha: 0.3),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _TotalRow(
                    label: 'Sous-total HT',
                    value: invoice.subtotal.formatCurrency(),
                  ),
                  if (invoice.totalDiscount > 0)
                    _TotalRow(
                      label: 'Remises',
                      value:
                          '-${invoice.totalDiscount.formatCurrency()}',
                      color: theme.colorScheme.error,
                    ),
                  if (invoice.globalDiscountAmount > 0)
                    _TotalRow(
                      label: 'Remise globale',
                      value:
                          '-${invoice.globalDiscountAmount.formatCurrency()}',
                      color: theme.colorScheme.error,
                    ),
                  _TotalRow(
                    label: 'Total taxes',
                    value: invoice.totalTax.formatCurrency(),
                  ),
                  const Divider(height: 16),
                  _TotalRow(
                    label: 'Total TTC',
                    value: invoice.totalAmount.formatCurrency(),
                    isBold: true,
                  ),
                  if (invoice.depositAmount > 0)
                    _TotalRow(
                      label: 'Acompte',
                      value:
                          '-${invoice.depositAmount.formatCurrency()}',
                      color: Colors.teal,
                    ),
                  if (invoice.amountPaid > 0)
                    _TotalRow(
                      label: 'Paiements recus',
                      value:
                          '-${invoice.amountPaid.formatCurrency()}',
                      color: Colors.green,
                    ),
                  const Divider(height: 16),
                  _TotalRow(
                    label: 'Reste a payer',
                    value: invoice.amountDue.formatCurrency(),
                    isBold: true,
                    color: invoice.amountDue > 0
                        ? (isOverdue
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary)
                        : Colors.green,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Payments list ────────────────────────────────────────
          if (invoice.payments.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paiements enregistres',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...invoice.payments
                        .map((p) => _PaymentRow(payment: p)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),

          // ── Payment instructions ─────────────────────────────────
          if (invoice.paymentInstructions != null &&
              invoice.paymentInstructions!.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instructions de paiement',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(invoice.paymentInstructions!,
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),

          // ── Notes ────────────────────────────────────────────────
          if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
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
                    Text(invoice.notes!,
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],

          if (invoice.terms != null &&
              invoice.terms!.isNotEmpty) ...[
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
                    Text(invoice.terms!,
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),

          // ── Quick actions ────────────────────────────────────────
          if (invoice.status == 'draft')
            FilledButton.icon(
              onPressed: () =>
                  context.push('/invoices/${invoice.id}/edit'),
              icon: const Icon(Icons.edit),
              label: const Text('Modifier cette facture'),
            ),

          if (invoice.status == 'sent' ||
              invoice.status == 'partially_paid' ||
              isOverdue) ...[
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => context.push(
                  '/invoices/${invoice.id}/payment/new'),
              icon: const Icon(Icons.payments),
              label: const Text('Enregistrer un paiement'),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _handleAction(
      BuildContext context, WidgetRef ref, String action) async {
    final notifier = ref.read(invoicesListProvider.notifier);

    switch (action) {
      case 'edit':
        context.push('/invoices/$invoiceId/edit');
      case 'send':
        final success =
            await notifier.updateStatus(invoiceId, 'sent');
        if (success && context.mounted) {
          ref.invalidate(invoiceDetailProvider(invoiceId));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Facture marquee comme envoyee')),
          );
        }
      case 'payment':
        context.push('/invoices/$invoiceId/payment/new');
      case 'remind':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Relance en cours de developpement')),
        );
      case 'cancel':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Annuler la facture ?'),
            content: const Text(
                'Cette action marquera la facture comme annulee. Voulez-vous continuer ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Non'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      Theme.of(ctx).colorScheme.error,
                ),
                child: const Text('Annuler la facture'),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          final success =
              await notifier.updateStatus(invoiceId, 'cancelled');
          if (success && context.mounted) {
            ref.invalidate(invoiceDetailProvider(invoiceId));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Facture annulee')),
            );
          }
        }
      case 'duplicate':
        try {
          final newId = await notifier.duplicateInvoice(invoice);
          if (newId != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Facture dupliquée')),
            );
            context.go('/invoices/$newId');
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur: $e')),
            );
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
          final pdfBytes = await PdfService().generateInvoicePdf(invoice, company);
          final fileName = '${invoice.invoiceNumber}.pdf';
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
          final pdfBytes = await PdfService().generateInvoicePdf(invoice, company);
          final fileName = '${invoice.invoiceNumber}.pdf';
          await PdfShareService().sharePdf(pdfBytes, fileName);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur partage: $e')),
            );
          }
        }
      case 'delete':
        final confirmed = await showConfirmDialog(
          context: context,
          title: 'Supprimer la facture',
          message:
              'Cette action est irréversible. La facture ${invoice.invoiceNumber} et toutes ses données seront définitivement supprimées.',
          confirmText: 'Supprimer',
          isDestructive: true,
        );
        if (confirmed && context.mounted) {
          final success = await notifier.deleteInvoice(invoiceId);
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Facture supprimée')),
            );
            context.pop();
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
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon,
            size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          '$label : ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: valueColor,
            fontWeight: valueColor != null ? FontWeight.w600 : null,
          ),
        ),
      ],
    );
  }
}

// ── Mini stat ───────────────────────────────────────────────────────────────

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ── Line item row ───────────────────────────────────────────────────────────

class _LineItemRow extends StatelessWidget {
  const _LineItemRow({required this.item});

  final InvoiceItem item;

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

// ── Payment row ─────────────────────────────────────────────────────────────

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final Payment payment;

  String get _methodLabel {
    return switch (payment.paymentMethod) {
      'cash' => 'Especes',
      'bank_transfer' => 'Virement',
      'mobile_money' => 'Mobile Money',
      'cheque' => 'Cheque',
      'card' => 'Carte',
      _ => payment.paymentMethod,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.payments_outlined,
                color: Colors.green, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.amount.formatCurrency(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${payment.paymentDate.formatShort} - $_methodLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (payment.reference != null)
                  Text(
                    'Ref. : ${payment.reference}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status badge ────────────────────────────────────────────────────────────

class _InvoiceStatusBadge extends StatelessWidget {
  const _InvoiceStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusInfo(status);
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
      'sent' => ('Envoyee', Colors.blue),
      'partially_paid' => ('Paiement partiel', Colors.orange),
      'paid' => ('Payee', Colors.green),
      'overdue' => ('En retard', Colors.red),
      'cancelled' => ('Annulee', Colors.grey.shade700),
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
