import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:facturier_pro/core/constants/app_constants.dart';
import 'package:facturier_pro/features/company_setup/presentation/providers/company_setup_provider.dart';
import 'package:facturier_pro/routing/app_router.dart';

class CompanySetupScreen extends ConsumerStatefulWidget {
  const CompanySetupScreen({super.key});

  @override
  ConsumerState<CompanySetupScreen> createState() => _CompanySetupScreenState();
}

class _CompanySetupScreenState extends ConsumerState<CompanySetupScreen> {
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _step3Key = GlobalKey<FormState>();

  // Step 1 controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: AppConstants.defaultCountryName);
  final _activityCtrl = TextEditingController();

  // Step 2 controllers
  final _taxIdCtrl = TextEditingController();
  final _tradeRegCtrl = TextEditingController();
  final _taxRateCtrl = TextEditingController(
    text: AppConstants.defaultTaxRate.toString(),
  );
  final _taxNameCtrl = TextEditingController(text: 'TVA');
  final _invoicePrefixCtrl = TextEditingController(
    text: AppConstants.defaultInvoicePrefix,
  );
  final _quotePrefixCtrl = TextEditingController(
    text: AppConstants.defaultQuotePrefix,
  );

  // Step 3 controllers
  final _bankNameCtrl = TextEditingController();
  final _bankAccNameCtrl = TextEditingController();
  final _bankAccNumCtrl = TextEditingController();
  final _ibanCtrl = TextEditingController();
  final _momoProviderCtrl = TextEditingController();
  final _momoNumberCtrl = TextEditingController();

  String _selectedCurrency = AppConstants.defaultCurrency;
  int _selectedPaymentTerms = AppConstants.defaultPaymentTermDays;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _countryCtrl.dispose();
    _activityCtrl.dispose();
    _taxIdCtrl.dispose();
    _tradeRegCtrl.dispose();
    _taxRateCtrl.dispose();
    _taxNameCtrl.dispose();
    _invoicePrefixCtrl.dispose();
    _quotePrefixCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankAccNameCtrl.dispose();
    _bankAccNumCtrl.dispose();
    _ibanCtrl.dispose();
    _momoProviderCtrl.dispose();
    _momoNumberCtrl.dispose();
    super.dispose();
  }

  void _syncControllersToProvider() {
    final notifier = ref.read(companySetupProvider.notifier);
    notifier.updateCompanyName(_nameCtrl.text);
    notifier.updateCompanyEmail(_emailCtrl.text);
    notifier.updateCompanyPhone(_phoneCtrl.text);
    notifier.updateCompanyAddress(_addressCtrl.text);
    notifier.updateCompanyCity(_cityCtrl.text);
    notifier.updateCompanyCountry(_countryCtrl.text);
    notifier.updateActivityType(_activityCtrl.text);
    notifier.updateTaxId(_taxIdCtrl.text);
    notifier.updateTradeRegister(_tradeRegCtrl.text);
    notifier.updateDefaultTaxRate(
      double.tryParse(_taxRateCtrl.text) ?? AppConstants.defaultTaxRate,
    );
    notifier.updateTaxName(_taxNameCtrl.text);
    notifier.updateInvoicePrefix(_invoicePrefixCtrl.text);
    notifier.updateQuotePrefix(_quotePrefixCtrl.text);
    notifier.updateCurrency(_selectedCurrency);
    notifier.updateDefaultPaymentTerms(_selectedPaymentTerms);
    notifier.updateBankName(_bankNameCtrl.text);
    notifier.updateBankAccountName(_bankAccNameCtrl.text);
    notifier.updateBankAccountNumber(_bankAccNumCtrl.text);
    notifier.updateBankIban(_ibanCtrl.text);
    notifier.updateMobileMoneyProvider(_momoProviderCtrl.text);
    notifier.updateMobileMoneyNumber(_momoNumberCtrl.text);
  }

  Future<void> _onFinish() async {
    // Validate step 1 (required fields)
    if (!_step1Key.currentState!.validate()) {
      ref.read(companySetupProvider.notifier).goToStep(0);
      return;
    }

    _syncControllersToProvider();

    final success =
        await ref.read(companySetupProvider.notifier).saveCompany();

    if (!mounted) return;

    if (success) {
      context.go(AppRoutes.dashboard);
    } else {
      final error = ref.read(companySetupProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(companySetupProvider);
    final notifier = ref.read(companySetupProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuration de l\'entreprise'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // ── Loading indicator ──────────────────────────────
          if (setupState.isLoading) const LinearProgressIndicator(),

          // ── Stepper content ───────────────────────────────
          Expanded(
            child: Stepper(
              type: StepperType.horizontal,
              currentStep: setupState.currentStep,
              controlsBuilder: (context, details) {
                return const SizedBox.shrink();
              },
              onStepTapped: (step) => notifier.goToStep(step),
              steps: [
                Step(
                  title: const Text('Entreprise'),
                  isActive: setupState.currentStep >= 0,
                  state: setupState.currentStep > 0
                      ? StepState.complete
                      : StepState.indexed,
                  content: _buildStep1(theme),
                ),
                Step(
                  title: const Text('Fiscalité'),
                  isActive: setupState.currentStep >= 1,
                  state: setupState.currentStep > 1
                      ? StepState.complete
                      : StepState.indexed,
                  content: _buildStep2(theme),
                ),
                Step(
                  title: const Text('Banque'),
                  isActive: setupState.currentStep >= 2,
                  state: setupState.currentStep > 2
                      ? StepState.complete
                      : StepState.indexed,
                  content: _buildStep3(theme),
                ),
              ],
            ),
          ),

          // ── Bottom Navigation Buttons ─────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(
              children: [
                if (setupState.currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          setupState.isLoading ? null : notifier.previousStep,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Précédent',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                if (setupState.currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: setupState.isLoading
                        ? null
                        : () {
                            if (setupState.currentStep < 2) {
                              // Validate step 1 before moving on
                              if (setupState.currentStep == 0 &&
                                  !_step1Key.currentState!.validate()) {
                                return;
                              }
                              notifier.nextStep();
                            } else {
                              _onFinish();
                            }
                          },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: setupState.isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            setupState.currentStep < 2
                                ? 'Suivant'
                                : 'Terminer',
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 1: Info entreprise ───────────────────────────────────────────────

  Widget _buildStep1(ThemeData theme) {
    return Form(
      key: _step1Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Informations de l\'entreprise',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nom de l\'entreprise *',
              prefixIcon: Icon(Icons.business_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Le nom de l\'entreprise est obligatoire';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'E-mail de l\'entreprise',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Téléphone',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _addressCtrl,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Adresse',
              prefixIcon: Icon(Icons.location_on_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _cityCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Ville',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _countryCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Pays',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _activityCtrl,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Type d\'activité',
              hintText: 'ex. Consulting, Commerce, Services...',
              prefixIcon: Icon(Icons.category_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ── Step 2: Paramètres fiscaux ────────────────────────────────────────────

  Widget _buildStep2(ThemeData theme) {
    return Form(
      key: _step2Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Paramètres fiscaux et facturation',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _taxIdCtrl,
            decoration: const InputDecoration(
              labelText: 'Numéro d\'identification fiscale',
              prefixIcon: Icon(Icons.badge_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _tradeRegCtrl,
            decoration: const InputDecoration(
              labelText: 'Registre de commerce',
              prefixIcon: Icon(Icons.assignment_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _taxNameCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Libellé de la taxe',
              hintText: 'TVA, IGS, GST…',
              helperText: 'La taxe applicable dans votre pays',
              prefixIcon: Icon(Icons.label_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _taxRateCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Taux de taxe par défaut (%)',
              prefixIcon: Icon(Icons.percent),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _invoicePrefixCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Préfixe facture',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _quotePrefixCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Préfixe devis',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCurrency,
            decoration: const InputDecoration(
              labelText: 'Devise',
              prefixIcon: Icon(Icons.monetization_on_outlined),
              border: OutlineInputBorder(),
            ),
            items: AppConstants.supportedCurrencies.entries.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,
                child: Text('${entry.key} - ${entry.value.name}'),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedCurrency = value);
              }
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: _selectedPaymentTerms,
            decoration: const InputDecoration(
              labelText: 'Délai de paiement par défaut',
              prefixIcon: Icon(Icons.schedule_outlined),
              border: OutlineInputBorder(),
            ),
            items: AppConstants.paymentTermOptions.map((days) {
              final label = days == 0
                  ? 'Paiement immédiat'
                  : '$days jours';
              return DropdownMenuItem<int>(
                value: days,
                child: Text(label),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedPaymentTerms = value);
              }
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ── Step 3: Coordonnées bancaires ─────────────────────────────────────────

  Widget _buildStep3(ThemeData theme) {
    return Form(
      key: _step3Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Coordonnées bancaires',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ces informations apparaîtront sur vos factures.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bankNameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nom de la banque',
              prefixIcon: Icon(Icons.account_balance_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bankAccNameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Titulaire du compte',
              prefixIcon: Icon(Icons.person_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bankAccNumCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Numéro de compte',
              prefixIcon: Icon(Icons.numbers_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ibanCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'IBAN',
              prefixIcon: Icon(Icons.credit_card_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Mobile Money',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _momoProviderCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Opérateur Mobile Money',
              hintText: 'ex. MTN, Orange, Moov...',
              prefixIcon: Icon(Icons.smartphone_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _momoNumberCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Numéro Mobile Money',
              prefixIcon: Icon(Icons.phone_android_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
