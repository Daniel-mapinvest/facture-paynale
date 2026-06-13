import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:facturier_pro/core/constants/app_constants.dart';
import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/core/errors/error_translator.dart';

// ── State ──────────────────────────────────────────────────────────────────

class CompanySetupState {
  final bool isLoading;
  final String? error;
  final int currentStep;

  // Step 1 – Company info
  final String companyName;
  final String companyEmail;
  final String companyPhone;
  final String companyAddress;
  final String companyCity;
  final String companyCountry;
  final String activityType;

  // Step 2 – Tax & invoicing settings
  final String taxId;
  final String tradeRegister;
  final double defaultTaxRate;
  final String taxName;
  final String invoicePrefix;
  final String quotePrefix;
  final String currency;
  final int defaultPaymentTerms;

  // Step 3 – Banking info
  final String bankName;
  final String bankAccountName;
  final String bankAccountNumber;
  final String bankIban;
  final String mobileMoneyProvider;
  final String mobileMoneyNumber;

  const CompanySetupState({
    this.isLoading = false,
    this.error,
    this.currentStep = 0,
    this.companyName = '',
    this.companyEmail = '',
    this.companyPhone = '',
    this.companyAddress = '',
    this.companyCity = '',
    this.companyCountry = AppConstants.defaultCountryName,
    this.activityType = '',
    this.taxId = '',
    this.tradeRegister = '',
    this.defaultTaxRate = AppConstants.defaultTaxRate,
    this.taxName = 'TVA',
    this.invoicePrefix = AppConstants.defaultInvoicePrefix,
    this.quotePrefix = AppConstants.defaultQuotePrefix,
    this.currency = AppConstants.defaultCurrency,
    this.defaultPaymentTerms = AppConstants.defaultPaymentTermDays,
    this.bankName = '',
    this.bankAccountName = '',
    this.bankAccountNumber = '',
    this.bankIban = '',
    this.mobileMoneyProvider = '',
    this.mobileMoneyNumber = '',
  });

  CompanySetupState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    int? currentStep,
    String? companyName,
    String? companyEmail,
    String? companyPhone,
    String? companyAddress,
    String? companyCity,
    String? companyCountry,
    String? activityType,
    String? taxId,
    String? tradeRegister,
    double? defaultTaxRate,
    String? taxName,
    String? invoicePrefix,
    String? quotePrefix,
    String? currency,
    int? defaultPaymentTerms,
    String? bankName,
    String? bankAccountName,
    String? bankAccountNumber,
    String? bankIban,
    String? mobileMoneyProvider,
    String? mobileMoneyNumber,
  }) {
    return CompanySetupState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      currentStep: currentStep ?? this.currentStep,
      companyName: companyName ?? this.companyName,
      companyEmail: companyEmail ?? this.companyEmail,
      companyPhone: companyPhone ?? this.companyPhone,
      companyAddress: companyAddress ?? this.companyAddress,
      companyCity: companyCity ?? this.companyCity,
      companyCountry: companyCountry ?? this.companyCountry,
      activityType: activityType ?? this.activityType,
      taxId: taxId ?? this.taxId,
      tradeRegister: tradeRegister ?? this.tradeRegister,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      taxName: taxName ?? this.taxName,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      quotePrefix: quotePrefix ?? this.quotePrefix,
      currency: currency ?? this.currency,
      defaultPaymentTerms: defaultPaymentTerms ?? this.defaultPaymentTerms,
      bankName: bankName ?? this.bankName,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankIban: bankIban ?? this.bankIban,
      mobileMoneyProvider: mobileMoneyProvider ?? this.mobileMoneyProvider,
      mobileMoneyNumber: mobileMoneyNumber ?? this.mobileMoneyNumber,
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────

class CompanySetupNotifier extends StateNotifier<CompanySetupState> {
  CompanySetupNotifier() : super(const CompanySetupState());

  static final _client = Supabase.instance.client;

  // ── Step navigation ──────────────────────────────────────────────────────

  void goToStep(int step) {
    state = state.copyWith(currentStep: step);
  }

  void nextStep() {
    if (state.currentStep < 2) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  // ── Field setters ────────────────────────────────────────────────────────

  void updateCompanyName(String v) =>
      state = state.copyWith(companyName: v, clearError: true);
  void updateCompanyEmail(String v) =>
      state = state.copyWith(companyEmail: v, clearError: true);
  void updateCompanyPhone(String v) =>
      state = state.copyWith(companyPhone: v, clearError: true);
  void updateCompanyAddress(String v) =>
      state = state.copyWith(companyAddress: v, clearError: true);
  void updateCompanyCity(String v) =>
      state = state.copyWith(companyCity: v, clearError: true);
  void updateCompanyCountry(String v) =>
      state = state.copyWith(companyCountry: v, clearError: true);
  void updateActivityType(String v) =>
      state = state.copyWith(activityType: v, clearError: true);
  void updateTaxId(String v) =>
      state = state.copyWith(taxId: v, clearError: true);
  void updateTradeRegister(String v) =>
      state = state.copyWith(tradeRegister: v, clearError: true);
  void updateDefaultTaxRate(double v) =>
      state = state.copyWith(defaultTaxRate: v, clearError: true);
  void updateTaxName(String v) => state = state.copyWith(
      taxName: v.trim().isEmpty ? 'TVA' : v.trim(), clearError: true);
  void updateInvoicePrefix(String v) =>
      state = state.copyWith(invoicePrefix: v, clearError: true);
  void updateQuotePrefix(String v) =>
      state = state.copyWith(quotePrefix: v, clearError: true);
  void updateCurrency(String v) =>
      state = state.copyWith(currency: v, clearError: true);
  void updateDefaultPaymentTerms(int v) =>
      state = state.copyWith(defaultPaymentTerms: v, clearError: true);
  void updateBankName(String v) =>
      state = state.copyWith(bankName: v, clearError: true);
  void updateBankAccountName(String v) =>
      state = state.copyWith(bankAccountName: v, clearError: true);
  void updateBankAccountNumber(String v) =>
      state = state.copyWith(bankAccountNumber: v, clearError: true);
  void updateBankIban(String v) =>
      state = state.copyWith(bankIban: v, clearError: true);
  void updateMobileMoneyProvider(String v) =>
      state = state.copyWith(mobileMoneyProvider: v, clearError: true);
  void updateMobileMoneyNumber(String v) =>
      state = state.copyWith(mobileMoneyNumber: v, clearError: true);

  void clearError() => state = state.copyWith(clearError: true);

  // ── Save ─────────────────────────────────────────────────────────────────

  Future<bool> saveCompany() async {
    // Validate required fields
    if (state.companyName.trim().isEmpty) {
      state = state.copyWith(
        error: 'Le nom de l\'entreprise est obligatoire.',
        currentStep: 0,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final userId = _client.auth.currentUser!.id;

      // 1. Generate ID locally, insert without SELECT (avoids RLS conflict)
      final companyId = const Uuid().v4();

      await _client.from('companies').insert({
        'id': companyId,
        'owner_id': userId,
        'name': state.companyName.trim(),
        'email': _nullIfEmpty(state.companyEmail),
        'phone': _nullIfEmpty(state.companyPhone),
        'address': _nullIfEmpty(state.companyAddress),
        'city': _nullIfEmpty(state.companyCity),
        'country': _nullIfEmpty(state.companyCountry),
        'default_tax_rate': state.defaultTaxRate,
        'tax_name': state.taxName,
        'invoice_prefix': state.invoicePrefix,
        'quote_prefix': state.quotePrefix,
        'default_payment_terms': state.defaultPaymentTerms,
      });

      // 2. Link company to user profile
      await _client.from('profiles').update({
        'company_id': companyId,
        'onboarding_completed': true,
      }).eq('id', userId);

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'créer votre entreprise'),
      );
      return false;
    }
  }

  String? _nullIfEmpty(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final companySetupProvider =
    StateNotifierProvider<CompanySetupNotifier, CompanySetupState>((ref) {
  return CompanySetupNotifier();
});
