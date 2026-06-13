import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/constants/app_constants.dart';
import 'package:facturier_pro/shared/models/company.dart';
import 'package:facturier_pro/features/settings/presentation/providers/settings_provider.dart';

class CompanySettingsScreen extends ConsumerStatefulWidget {
  const CompanySettingsScreen({super.key});

  @override
  ConsumerState<CompanySettingsScreen> createState() =>
      _CompanySettingsScreenState();
}

class _CompanySettingsScreenState extends ConsumerState<CompanySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  bool _initialized = false;

  // Informations g\u00e9n\u00e9rales
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _activityTypeController = TextEditingController();
  String _currency = AppConstants.defaultCurrency;

  // Param\u00e8tres fiscaux
  final _taxIdController = TextEditingController();
  final _tradeRegisterController = TextEditingController();
  final _defaultTaxRateController = TextEditingController();
  final _taxNameController = TextEditingController();
  final _defaultPaymentTermsController = TextEditingController();

  // Num\u00e9rotation
  final _invoicePrefixController = TextEditingController();
  final _quotePrefixController = TextEditingController();
  final _invoiceNextNumberController = TextEditingController();
  final _quoteNextNumberController = TextEditingController();

  // Coordonn\u00e9es bancaires
  final _bankNameController = TextEditingController();
  final _bankAccountNameController = TextEditingController();
  final _bankAccountNumberController = TextEditingController();
  final _bankIbanController = TextEditingController();
  final _paymentInstructionsController = TextEditingController();

  // Mobile Money
  final _mobileMoneyNumberController = TextEditingController();
  final _mobileMoneyProviderController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _activityTypeController.dispose();
    _taxIdController.dispose();
    _tradeRegisterController.dispose();
    _defaultTaxRateController.dispose();
    _taxNameController.dispose();
    _defaultPaymentTermsController.dispose();
    _invoicePrefixController.dispose();
    _quotePrefixController.dispose();
    _invoiceNextNumberController.dispose();
    _quoteNextNumberController.dispose();
    _bankNameController.dispose();
    _bankAccountNameController.dispose();
    _bankAccountNumberController.dispose();
    _bankIbanController.dispose();
    _paymentInstructionsController.dispose();
    _mobileMoneyNumberController.dispose();
    _mobileMoneyProviderController.dispose();
    super.dispose();
  }

  void _populateFields(Company company) {
    _nameController.text = company.name;
    _emailController.text = company.email ?? '';
    _phoneController.text = company.phone ?? '';
    _addressController.text = company.address ?? '';
    _cityController.text = company.city ?? '';
    _countryController.text = company.country ?? '';
    _activityTypeController.text = company.activityType ?? '';
    _currency = company.currency;
    _taxIdController.text = company.taxId ?? '';
    _tradeRegisterController.text = company.tradeRegister ?? '';
    _defaultTaxRateController.text = company.defaultTaxRate.toString();
    _taxNameController.text = company.taxName;
    _defaultPaymentTermsController.text =
        company.defaultPaymentTerms.toString();
    _invoicePrefixController.text =
        company.invoicePrefix ?? AppConstants.defaultInvoicePrefix;
    _quotePrefixController.text =
        company.quotePrefix ?? AppConstants.defaultQuotePrefix;
    _invoiceNextNumberController.text =
        company.invoiceNextNumber.toString();
    _quoteNextNumberController.text =
        company.quoteNextNumber.toString();
    _bankNameController.text = company.bankName ?? '';
    _bankAccountNameController.text = company.bankAccountName ?? '';
    _bankAccountNumberController.text = company.bankAccountNumber ?? '';
    _bankIbanController.text = company.bankIban ?? '';
    _paymentInstructionsController.text = company.paymentInstructions ?? '';
    _mobileMoneyNumberController.text = company.mobileMoneyNumber ?? '';
    _mobileMoneyProviderController.text = company.mobileMoneyProvider ?? '';
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final data = <String, dynamic>{
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      'phone': _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      'address': _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      'city': _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      'country': _countryController.text.trim().isEmpty
          ? null
          : _countryController.text.trim(),
      'activity_type': _activityTypeController.text.trim().isEmpty
          ? null
          : _activityTypeController.text.trim(),
      'currency': _currency,
      'tax_id': _taxIdController.text.trim().isEmpty
          ? null
          : _taxIdController.text.trim(),
      'trade_register': _tradeRegisterController.text.trim().isEmpty
          ? null
          : _tradeRegisterController.text.trim(),
      'default_tax_rate':
          double.tryParse(_defaultTaxRateController.text) ?? 19.25,
      'tax_name': _taxNameController.text.trim().isEmpty
          ? 'TVA'
          : _taxNameController.text.trim(),
      'default_payment_terms':
          int.tryParse(_defaultPaymentTermsController.text) ?? 30,
      'invoice_prefix': _invoicePrefixController.text.trim().isEmpty
          ? null
          : _invoicePrefixController.text.trim(),
      'quote_prefix': _quotePrefixController.text.trim().isEmpty
          ? null
          : _quotePrefixController.text.trim(),
      'invoice_next_number':
          int.tryParse(_invoiceNextNumberController.text) ?? 1,
      'quote_next_number':
          int.tryParse(_quoteNextNumberController.text) ?? 1,
      'bank_name': _bankNameController.text.trim().isEmpty
          ? null
          : _bankNameController.text.trim(),
      'bank_account_name': _bankAccountNameController.text.trim().isEmpty
          ? null
          : _bankAccountNameController.text.trim(),
      'bank_account_number': _bankAccountNumberController.text.trim().isEmpty
          ? null
          : _bankAccountNumberController.text.trim(),
      'bank_iban': _bankIbanController.text.trim().isEmpty
          ? null
          : _bankIbanController.text.trim(),
      'payment_instructions':
          _paymentInstructionsController.text.trim().isEmpty
              ? null
              : _paymentInstructionsController.text.trim(),
      'mobile_money_number': _mobileMoneyNumberController.text.trim().isEmpty
          ? null
          : _mobileMoneyNumberController.text.trim(),
      'mobile_money_provider':
          _mobileMoneyProviderController.text.trim().isEmpty
              ? null
              : _mobileMoneyProviderController.text.trim(),
    };

    final success =
        await ref.read(settingsProvider.notifier).saveCompany(data);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content:
                const Text('Param\u00e8tres de l\'entreprise mis \u00e0 jour'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      context.pop();
    } else {
      final error = ref.read(settingsProvider).error;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error ?? 'Erreur lors de la sauvegarde'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final company = settings.company;

    // Populate fields once when company data is available
    if (company != null && !_initialized) {
      _populateFields(company);
      _initialized = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Param\u00e8tres entreprise'),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _onSave,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(_isSaving ? 'Sauvegarde...' : 'Enregistrer'),
          ),
        ],
      ),
      body: settings.isLoading && company == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Informations g\u00e9n\u00e9rales ──────────────────────────────
                  _buildSectionTitle(
                    theme,
                    Icons.business_outlined,
                    'Informations g\u00e9n\u00e9rales',
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom de l\'entreprise *',
                      prefixIcon: Icon(Icons.business),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Le nom est requis';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _activityTypeController,
                    decoration: const InputDecoration(
                      labelText: 'Secteur d\'activit\u00e9',
                      prefixIcon: Icon(Icons.category_outlined),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'T\u00e9l\u00e9phone',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Adresse',
                      prefixIcon: Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(
                            labelText: 'Ville',
                            prefixIcon: Icon(Icons.location_city_outlined),
                            border: OutlineInputBorder(),
                          ),
                          textCapitalization: TextCapitalization.words,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _countryController,
                          decoration: const InputDecoration(
                            labelText: 'Pays',
                            prefixIcon: Icon(Icons.flag_outlined),
                            border: OutlineInputBorder(),
                          ),
                          textCapitalization: TextCapitalization.words,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: AppConstants.supportedCurrencies.containsKey(_currency)
                        ? _currency
                        : AppConstants.defaultCurrency,
                    decoration: const InputDecoration(
                      labelText: 'Devise',
                      prefixIcon: Icon(Icons.currency_exchange),
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.supportedCurrencies.entries.map((e) {
                      return DropdownMenuItem(
                        value: e.key,
                        child: Text('${e.key} - ${e.value.name}'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _currency = value);
                    },
                  ),

                  const SizedBox(height: 28),

                  // ── Param\u00e8tres fiscaux ──────────────────────────────────────
                  _buildSectionTitle(
                    theme,
                    Icons.account_balance_outlined,
                    'Param\u00e8tres fiscaux',
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _taxIdController,
                    decoration: const InputDecoration(
                      labelText: 'Num\u00e9ro d\'identification fiscale (NIF)',
                      prefixIcon: Icon(Icons.numbers),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.characters,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _tradeRegisterController,
                    decoration: const InputDecoration(
                      labelText: 'Registre de commerce (RCCM)',
                      prefixIcon: Icon(Icons.description_outlined),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.characters,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _taxNameController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Libellé de la taxe',
                      hintText: 'TVA, IGS, GST…',
                      helperText: 'La taxe applicable dans votre pays',
                      prefixIcon: Icon(Icons.label_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _defaultTaxRateController,
                          decoration: const InputDecoration(
                            labelText: 'Taux de taxe (%)',
                            prefixIcon: Icon(Icons.percent),
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[\d.,]')),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _defaultPaymentTermsController,
                          decoration: const InputDecoration(
                            labelText: 'D\u00e9lai de paiement (jours)',
                            prefixIcon: Icon(Icons.timer_outlined),
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Num\u00e9rotation ──────────────────────────────────────────
                  _buildSectionTitle(
                    theme,
                    Icons.format_list_numbered,
                    'Num\u00e9rotation',
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _invoicePrefixController,
                          decoration: const InputDecoration(
                            labelText: 'Pr\u00e9fixe factures',
                            hintText: 'FAC',
                            border: OutlineInputBorder(),
                          ),
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _invoiceNextNumberController,
                          decoration: const InputDecoration(
                            labelText: 'Prochain n\u00b0',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _quotePrefixController,
                          decoration: const InputDecoration(
                            labelText: 'Pr\u00e9fixe devis',
                            hintText: 'DEV',
                            border: OutlineInputBorder(),
                          ),
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _quoteNextNumberController,
                          decoration: const InputDecoration(
                            labelText: 'Prochain n\u00b0',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Coordonn\u00e9es bancaires ─────────────────────────────────
                  _buildSectionTitle(
                    theme,
                    Icons.account_balance_outlined,
                    'Coordonn\u00e9es bancaires',
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _bankNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom de la banque',
                      prefixIcon: Icon(Icons.account_balance),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _bankAccountNameController,
                    decoration: const InputDecoration(
                      labelText: 'Titulaire du compte',
                      prefixIcon: Icon(Icons.person_outlined),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _bankAccountNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Num\u00e9ro de compte',
                      prefixIcon: Icon(Icons.numbers),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _bankIbanController,
                    decoration: const InputDecoration(
                      labelText: 'IBAN',
                      prefixIcon: Icon(Icons.credit_card_outlined),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.characters,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _paymentInstructionsController,
                    decoration: const InputDecoration(
                      labelText: 'Instructions de paiement',
                      prefixIcon: Icon(Icons.info_outlined),
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                  ),

                  const SizedBox(height: 28),

                  // ── Mobile Money ───────────────────────────────────────────
                  _buildSectionTitle(
                    theme,
                    Icons.phone_android_outlined,
                    'Mobile Money',
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _mobileMoneyProviderController,
                    decoration: const InputDecoration(
                      labelText: 'Op\u00e9rateur',
                      hintText: 'Ex : MTN, Orange, Moov',
                      prefixIcon: Icon(Icons.sim_card_outlined),
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _mobileMoneyNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Num\u00e9ro Mobile Money',
                      prefixIcon: Icon(Icons.phone_android),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 32),

                  // ── Save Button ────────────────────────────────────────────
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _onSave,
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
                    label: Text(
                      _isSaving ? 'Sauvegarde en cours...' : 'Enregistrer',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      textStyle: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
