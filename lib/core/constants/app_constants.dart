/// App-wide constants for Paynala Facture.
library;

class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────────────────────
  static const String appName = 'Paynala Facture';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String appPackage = 'com.paynala.facture';

  // ── Supabase ────────────────────────────────────────────────────────
  static const String supabaseUrl = 'https://utntpfgomblvurgdeqxn.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV0bnRwZmdvbWJsdnVyZ2RlcXhuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY5NDgyOTEsImV4cCI6MjA5MjUyNDI5MX0.OfgTv2SCG2OB0avlrAu7Hzx6e8UCMIQE782iPwKOlek';

  // ── Currency ──────────────────────────────────────────────────────────
  static const String defaultCurrency = 'XAF';
  static const String defaultCurrencySymbol = 'FCFA';

  static const Map<String, CurrencyInfo> supportedCurrencies = {
    'XAF': CurrencyInfo(
      code: 'XAF',
      symbol: 'FCFA',
      name: 'Franc CFA (CEMAC)',
      decimalDigits: 0,
      thousandSeparator: ' ',
      decimalSeparator: '',
      symbolAfter: true,
    ),
    'XOF': CurrencyInfo(
      code: 'XOF',
      symbol: 'FCFA',
      name: 'Franc CFA (UEMOA)',
      decimalDigits: 0,
      thousandSeparator: ' ',
      decimalSeparator: '',
      symbolAfter: true,
    ),
    'EUR': CurrencyInfo(
      code: 'EUR',
      symbol: '\u20AC',
      name: 'Euro',
      decimalDigits: 2,
      thousandSeparator: ' ',
      decimalSeparator: ',',
      symbolAfter: true,
    ),
    'USD': CurrencyInfo(
      code: 'USD',
      symbol: '\$',
      name: 'Dollar US',
      decimalDigits: 2,
      thousandSeparator: ',',
      decimalSeparator: '.',
      symbolAfter: false,
    ),
    'GBP': CurrencyInfo(
      code: 'GBP',
      symbol: '\u00A3',
      name: 'Livre Sterling',
      decimalDigits: 2,
      thousandSeparator: ',',
      decimalSeparator: '.',
      symbolAfter: false,
    ),
    'CAD': CurrencyInfo(
      code: 'CAD',
      symbol: 'CA\$',
      name: 'Dollar Canadien',
      decimalDigits: 2,
      thousandSeparator: ' ',
      decimalSeparator: ',',
      symbolAfter: true,
    ),
    'MAD': CurrencyInfo(
      code: 'MAD',
      symbol: 'DH',
      name: 'Dirham Marocain',
      decimalDigits: 2,
      thousandSeparator: ' ',
      decimalSeparator: ',',
      symbolAfter: true,
    ),
  };

  // ── Tax ───────────────────────────────────────────────────────────────
  static const double defaultTaxRate = 19.25;
  static const double zeroTaxRate = 0.0;

  static const List<double> commonTaxRates = [
    0.0,
    5.5,
    10.0,
    19.25,
    20.0,
  ];

  // ── Date Formats ──────────────────────────────────────────────────────
  static const String dateFormatShort = 'dd/MM/yyyy';
  static const String dateFormatLong = 'dd MMMM yyyy';
  static const String dateFormatFull = 'EEEE dd MMMM yyyy';
  static const String dateFormatISO = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  static const String monthYearFormat = 'MMMM yyyy';

  // ── Invoice / Quote ───────────────────────────────────────────────────
  static const String defaultInvoicePrefix = 'FAC';
  static const String defaultQuotePrefix = 'DEV';
  static const String defaultCreditNotePrefix = 'AVO';
  static const String defaultDeliveryNotePrefix = 'BL';
  static const String defaultPurchaseOrderPrefix = 'BC';

  static const int defaultPaymentTermDays = 30;
  static const int defaultQuoteValidityDays = 30;

  static const List<int> paymentTermOptions = [0, 7, 15, 30, 45, 60, 90];

  // ── Pagination ────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // ── Validation ────────────────────────────────────────────────────────
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int maxNameLength = 100;
  static const int maxEmailLength = 254;
  static const int maxPhoneLength = 20;
  static const int maxAddressLength = 500;
  static const int maxNotesLength = 2000;
  static const int maxLineDescriptionLength = 500;
  static const int maxQuantityDigits = 10;
  static const double maxUnitPrice = 999999999.99;
  static const double maxDiscountPercent = 100.0;

  // ── Locale ────────────────────────────────────────────────────────────
  static const String defaultLocale = 'fr_FR';
  static const String defaultCountry = 'CM';
  static const String defaultCountryName = 'Cameroun';
}

/// Describes a supported currency and its formatting rules.
class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final int decimalDigits;
  final String thousandSeparator;
  final String decimalSeparator;
  final bool symbolAfter;

  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.decimalDigits,
    required this.thousandSeparator,
    required this.decimalSeparator,
    required this.symbolAfter,
  });
}
