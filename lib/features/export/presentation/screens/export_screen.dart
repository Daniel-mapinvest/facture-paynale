import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/features/clients/data/clients_repository.dart';
import 'package:facturier_pro/features/export/data/csv_export_service.dart';
import 'package:facturier_pro/features/invoices/data/invoices_repository.dart';
import 'package:facturier_pro/features/settings/presentation/providers/settings_provider.dart';

/// Écran d'export comptable : génère des fichiers CSV (factures, paiements,
/// clients) sur une période choisie, puis les partage / télécharge.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  late DateTime _from;
  late DateTime _to;
  String? _busy; // clé de l'export en cours

  final _csv = CsvExportService();
  final _dateLabel = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _from = DateTime(now.year, 1, 1);
    _to = now;
  }

  String? get _companyId =>
      ref.read(settingsProvider).profile?.companyId ??
      ref.read(settingsProvider).company?.id;

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _from : _to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _from = picked;
        } else {
          _to = picked;
        }
      });
    }
  }

  Future<void> _exportInvoices() async {
    await _run('invoices', () async {
      final companyId = _companyId;
      if (companyId == null) throw 'Aucune entreprise active.';
      final invoices = await InvoicesRepository()
          .getAll(companyId, dateFrom: _from, dateTo: _to);
      final csv = _csv.invoicesCsv(invoices);
      await _share(csv, 'factures_${_stamp()}.csv');
      return invoices.length;
    });
  }

  Future<void> _exportPayments() async {
    await _run('payments', () async {
      final companyId = _companyId;
      if (companyId == null) throw 'Aucune entreprise active.';
      final invoices = await InvoicesRepository()
          .getAll(companyId, dateFrom: _from, dateTo: _to);
      final csv = _csv.paymentsCsv(invoices);
      await _share(csv, 'paiements_${_stamp()}.csv');
      return invoices.fold<int>(0, (sum, i) => sum + i.payments.length);
    });
  }

  Future<void> _exportClients() async {
    await _run('clients', () async {
      final companyId = _companyId;
      if (companyId == null) throw 'Aucune entreprise active.';
      final clients = await ClientsRepository().getAll(companyId);
      final csv = _csv.clientsCsv(clients);
      await _share(csv, 'clients_${_stamp()}.csv');
      return clients.length;
    });
  }

  Future<void> _run(String key, Future<int> Function() task) async {
    setState(() => _busy = key);
    try {
      final count = await task();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$count ligne(s) exportée(s).')),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e is String ? e : friendlyError(e, 'exporter les données');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  String _stamp() =>
      '${DateFormat('yyyyMMdd').format(_from)}_${DateFormat('yyyyMMdd').format(_to)}';

  Future<void> _share(String csv, String fileName) async {
    final bytes = Uint8List.fromList(utf8.encode(csv));
    if (kIsWeb) {
      await Share.shareXFiles([
        XFile.fromData(bytes, mimeType: 'text/csv', name: fileName),
      ], subject: fileName);
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: fileName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Export comptable')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Exportez vos données au format CSV (compatible Excel, '
            'LibreOffice et logiciels de comptabilité).',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),

          // ── Période ─────────────────────────────────────────────
          Text('Période',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(isFrom: true),
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text('Du ${_dateLabel.format(_from)}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(isFrom: false),
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text('Au ${_dateLabel.format(_to)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _ExportCard(
            icon: Icons.receipt_long_outlined,
            title: 'Factures',
            subtitle:
                'Numéro, dates, client, statut, HT, TVA, TTC, payé, restant dû',
            loading: _busy == 'invoices',
            disabled: _busy != null,
            onTap: _exportInvoices,
          ),
          const SizedBox(height: 12),
          _ExportCard(
            icon: Icons.payments_outlined,
            title: 'Paiements',
            subtitle: 'Journal des encaissements (date, facture, montant, mode)',
            loading: _busy == 'payments',
            disabled: _busy != null,
            onTap: _exportPayments,
          ),
          const SizedBox(height: 12),
          _ExportCard(
            icon: Icons.people_outline,
            title: 'Clients',
            subtitle: 'Carnet de clients (la période ne s\'applique pas)',
            loading: _busy == 'clients',
            disabled: _busy != null,
            onTap: _exportClients,
          ),
        ],
      ),
    );
  }
}

class _ExportCard extends StatelessWidget {
  const _ExportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.loading,
    required this.disabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool loading;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.download_outlined),
        onTap: disabled ? null : onTap,
      ),
    );
  }
}
