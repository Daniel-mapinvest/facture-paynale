import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/extensions/date_extensions.dart';
import 'package:facturier_pro/core/extensions/number_extensions.dart';
import 'package:facturier_pro/features/documents/presentation/providers/documents_provider.dart';
import 'package:facturier_pro/features/settings/presentation/providers/settings_provider.dart';
import 'package:facturier_pro/services/pdf/pdf_service.dart';
import 'package:facturier_pro/services/pdf/pdf_share_service.dart';
import 'package:facturier_pro/shared/models/business_document.dart';

class DocumentDetailsScreen extends ConsumerWidget {
  const DocumentDetailsScreen({
    super.key,
    required this.kind,
    required this.documentId,
  });

  final String kind;
  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(documentDetailProvider(documentId));
    final label = DocumentKind.label(kind);

    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(label)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(label)),
        body: Center(child: Text('Erreur : $e')),
      ),
      data: (doc) => _Body(doc: doc, kind: kind),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.doc, required this.kind});

  final BusinessDocument doc;
  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final (statusLabel, statusColor) = _statusChip(doc.status);

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.documentNumber),
        actions: [
          PopupMenuButton<String>(
            onSelected: (a) => _handle(context, ref, a),
            itemBuilder: (_) => [
              if (doc.status == 'draft')
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Modifier'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              if (doc.status == 'draft')
                const PopupMenuItem(
                  value: 'validate',
                  child: ListTile(
                    leading: Icon(Icons.check_circle_outline),
                    title: Text('Valider'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              if (doc.status == 'sent')
                const PopupMenuItem(
                  value: 'complete',
                  child: ListTile(
                    leading: Icon(Icons.task_alt),
                    title: Text('Marquer terminé'),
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
              if (doc.status == 'draft')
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DocumentKind.label(kind),
                          style: theme.textTheme.titleMedium),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(statusLabel,
                            style: theme.textTheme.labelMedium
                                ?.copyWith(color: statusColor)),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _row('Client', doc.client?.name ?? '-'),
                  _row("Date d'émission", doc.issueDate.formatLong),
                  if (doc.dueDate != null)
                    _row(
                      kind == DocumentKind.deliveryNote
                          ? 'Date de livraison'
                          : 'Date souhaitée',
                      doc.dueDate!.formatLong,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Lignes ──────────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Articles', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  ...doc.items.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.description),
                                  Text(
                                    '${item.quantity.toStringAsFixed(item.quantity == item.quantity.roundToDouble() ? 0 : 2)} × ${item.unitPrice.formatCurrency()}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            Text(item.lineTotal.formatCurrency(),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      )),
                  const Divider(height: 24),
                  _row('Sous-total HT', doc.subtotal.formatCurrency()),
                  _row('Total taxes', doc.totalTax.formatCurrency()),
                  _row('Total TTC', doc.totalAmount.formatCurrency(),
                      bold: true),
                ],
              ),
            ),
          ),
          if (doc.notes != null && doc.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Notes', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(doc.notes!),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Builder(builder: (context) {
        final theme = Theme.of(context);
        final style = bold
            ? theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold)
            : theme.textTheme.bodyMedium;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            Flexible(child: Text(value, style: style, textAlign: TextAlign.end)),
          ],
        );
      }),
    );
  }

  (String, Color) _statusChip(String status) => switch (status) {
        'draft' => ('Brouillon', Colors.grey),
        'sent' => ('Validé', Colors.blue),
        'completed' => ('Terminé', Colors.green),
        'cancelled' => ('Annulé', Colors.red),
        _ => (status, Colors.grey),
      };

  Future<void> _handle(
      BuildContext context, WidgetRef ref, String action) async {
    final notifier = ref.read(documentsListProvider(kind).notifier);

    switch (action) {
      case 'edit':
        context.push('/${DocumentKind.path(kind)}/${doc.id}/edit');
      case 'validate':
        if (await notifier.updateStatus(doc.id, 'sent') && context.mounted) {
          ref.invalidate(documentDetailProvider(doc.id));
        }
      case 'complete':
        if (await notifier.updateStatus(doc.id, 'completed') &&
            context.mounted) {
          ref.invalidate(documentDetailProvider(doc.id));
        }
      case 'pdf':
      case 'share':
        await _exportPdf(context, ref);
      case 'delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Supprimer ?'),
            content: const Text('Cette action est irréversible.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler')),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(ctx).colorScheme.error),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          if (await notifier.delete(doc.id) && context.mounted) {
            context.pop();
          }
        }
    }
  }

  Future<void> _exportPdf(BuildContext context, WidgetRef ref) async {
    try {
      final company = ref.read(settingsProvider).company;
      if (company == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Veuillez d\'abord configurer votre entreprise dans Paramètres.')),
          );
        }
        return;
      }
      final bytes = await PdfService().generateDocumentPdf(doc, company);
      await PdfShareService().sharePdf(bytes, '${doc.documentNumber}.pdf');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur PDF : $e')),
        );
      }
    }
  }
}
