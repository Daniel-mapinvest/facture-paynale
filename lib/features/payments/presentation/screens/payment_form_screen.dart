import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:facturier_pro/core/utils/currency_utils.dart';
import 'package:facturier_pro/shared/models/invoice.dart';
import 'package:facturier_pro/shared/widgets/currency_text.dart';
import 'package:facturier_pro/features/payments/presentation/providers/payments_provider.dart';

class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _paymentDate = DateTime.now();
  String _selectedMethod = 'cash';
  bool _isSaving = false;
  bool _amountInitialized = false;

  static const _paymentMethods = <String, String>{
    'cash': 'Espèces',
    'bank_transfer': 'Virement bancaire',
    'mobile_money': 'Mobile Money',
    'card': 'Carte bancaire',
    'check': 'Chèque',
    'other': 'Autre',
  };

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('fr', 'FR'),
      helpText: 'S\u00e9lectionner la date de paiement',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }

  Future<void> _onSave(Invoice invoice) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final amount = CurrencyUtils.parse(
          _amountController.text,
          currencyCode: 'XAF',
        ) ??
        double.tryParse(_amountController.text.replaceAll(RegExp(r'[^\d.,]'), '').replaceAll(',', '.')) ??
        0;

    final payment = await ref.read(paymentsProvider.notifier).recordPayment(
          invoiceId: widget.invoiceId,
          amount: amount,
          method: _selectedMethod,
          paymentDate: _paymentDate,
          reference: _referenceController.text.trim().isEmpty
              ? null
              : _referenceController.text.trim(),
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (payment != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Paiement enregistr\u00e9 avec succ\u00e8s'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      context.pop(true);
    } else {
      final error = ref.read(paymentsProvider).error;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error ?? 'Erreur lors de l\'enregistrement'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final invoiceAsync = ref.watch(invoiceForPaymentProvider(widget.invoiceId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrer un paiement'),
        centerTitle: true,
      ),
      body: invoiceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  'Impossible de charger la facture',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(invoiceForPaymentProvider(widget.invoiceId)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('R\u00e9essayer'),
                ),
              ],
            ),
          ),
        ),
        data: (invoice) {
          // Initialize amount field with remaining amount once
          if (!_amountInitialized) {
            _amountController.text = invoice.amountDue > 0
                ? invoice.amountDue.toStringAsFixed(
                    invoice.amountDue == invoice.amountDue.roundToDouble() ? 0 : 2,
                  )
                : '';
            _amountInitialized = true;
          }

          return _buildForm(invoice);
        },
      ),
    );
  }

  Widget _buildForm(Invoice invoice) {
    final theme = Theme.of(context);
    final remaining = invoice.amountDue;
    final dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Invoice Summary Card ──────────────────────────────────────────
          Card(
            elevation: 0,
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: theme.colorScheme.primaryContainer,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Facture ${invoice.invoiceNumber}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  if (invoice.client != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      invoice.client!.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const Divider(height: 24),
                  _InvoiceSummaryRow(
                    label: 'Montant total',
                    amount: invoice.totalAmount,
                  ),
                  const SizedBox(height: 4),
                  _InvoiceSummaryRow(
                    label: 'D\u00e9j\u00e0 pay\u00e9',
                    amount: invoice.amountPaid,
                    color: theme.colorScheme.primary,
                  ),
                  const Divider(height: 16),
                  _InvoiceSummaryRow(
                    label: 'Reste \u00e0 payer',
                    amount: remaining,
                    color: remaining > 0
                        ? theme.colorScheme.error
                        : Colors.green,
                    bold: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── Amount Field ──────────────────────────────────────────────────
          Text(
            'D\u00e9tails du paiement',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _amountController,
            decoration: InputDecoration(
              labelText: 'Montant *',
              hintText: 'Saisir le montant du paiement',
              prefixIcon: const Icon(Icons.payments_outlined),
              suffixText: 'FCFA',
              border: const OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.,\s]')),
            ],
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Le montant est requis';
              }
              final amount = CurrencyUtils.parse(value, currencyCode: 'XAF') ??
                  double.tryParse(value.replaceAll(RegExp(r'[^\d.,]'), '').replaceAll(',', '.'));
              if (amount == null) {
                return 'Montant invalide';
              }
              if (amount <= 0) {
                return 'Le montant doit \u00eatre sup\u00e9rieur \u00e0 0';
              }
              if (amount > remaining) {
                return 'Le montant ne peut pas d\u00e9passer ${CurrencyUtils.format(remaining)}';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // ── Payment Date ──────────────────────────────────────────────────
          InkWell(
            onTap: _selectDate,
            borderRadius: BorderRadius.circular(4),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date de paiement',
                prefixIcon: Icon(Icons.calendar_today_outlined),
                border: OutlineInputBorder(),
              ),
              child: Text(dateFormat.format(_paymentDate)),
            ),
          ),

          const SizedBox(height: 16),

          // ── Payment Method ────────────────────────────────────────────────
          DropdownButtonFormField<String>(
            value: _selectedMethod,
            decoration: const InputDecoration(
              labelText: 'Mode de paiement',
              prefixIcon: Icon(Icons.account_balance_wallet_outlined),
              border: OutlineInputBorder(),
            ),
            items: _paymentMethods.entries.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
            onChanged: (String? value) {
              if (value != null) {
                setState(() => _selectedMethod = value);
              }
            },
          ),

          const SizedBox(height: 16),

          // ── Reference ─────────────────────────────────────────────────────
          TextFormField(
            controller: _referenceController,
            decoration: const InputDecoration(
              labelText: 'R\u00e9f\u00e9rence',
              hintText: 'N\u00b0 de transaction, ch\u00e8que, etc.',
              prefixIcon: Icon(Icons.tag),
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.characters,
          ),

          const SizedBox(height: 16),

          // ── Notes ─────────────────────────────────────────────────────────
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes',
              hintText: 'Remarques sur ce paiement (optionnel)',
              prefixIcon: Icon(Icons.notes_outlined),
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            maxLines: 3,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
          ),

          const SizedBox(height: 32),

          // ── Save Button ───────────────────────────────────────────────────
          FilledButton.icon(
            onPressed: _isSaving ? null : () => _onSave(invoice),
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check),
            label: Text(_isSaving ? 'Enregistrement...' : 'Enregistrer le paiement'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              textStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Invoice Summary Row ────────────────────────────────────────────────────

class _InvoiceSummaryRow extends StatelessWidget {
  const _InvoiceSummaryRow({
    required this.label,
    required this.amount,
    this.color,
    this.bold = false,
  });

  final String label;
  final double amount;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
        CurrencyText(
          amount: amount,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
