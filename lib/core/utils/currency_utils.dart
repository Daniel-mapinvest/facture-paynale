/// Currency formatting utility.
library;

import 'dart:math' as math;

import '../constants/app_constants.dart';

class CurrencyUtils {
  CurrencyUtils._();

  /// Format an amount in the given currency.
  ///
  /// - XAF/XOF: no decimals, space separators, symbol after (e.g., "150 000 FCFA")
  /// - EUR: 2 decimals, space separators, comma decimal, symbol after (e.g., "1 234,56 \u20AC")
  /// - USD: 2 decimals, comma separators, dot decimal, symbol before (e.g., "\$1,234.56")
  static String format(
    double amount, {
    String currencyCode = 'XAF',
    bool showSymbol = true,
    bool compact = false,
  }) {
    final info = AppConstants.supportedCurrencies[currencyCode];
    if (info == null) {
      return '${amount.toStringAsFixed(2)} $currencyCode';
    }

    if (compact) {
      return _formatCompact(amount, info, showSymbol: showSymbol);
    }

    final rounded = _round(amount, info.decimalDigits);
    final formatted = _formatWithSeparators(
      rounded,
      decimalDigits: info.decimalDigits,
      thousandSeparator: info.thousandSeparator,
      decimalSeparator: info.decimalSeparator,
    );

    if (!showSymbol) return formatted;

    return info.symbolAfter ? '$formatted ${info.symbol}' : '${info.symbol}$formatted';
  }

  /// Parse a user-entered currency string back to a double.
  ///
  /// Handles both comma and dot as decimal separators, strips non-numeric chars.
  static double? parse(String input, {String currencyCode = 'XAF'}) {
    if (input.trim().isEmpty) return null;

    final info = AppConstants.supportedCurrencies[currencyCode];
    var cleaned = input;

    // Remove currency symbol
    if (info != null) {
      cleaned = cleaned.replaceAll(info.symbol, '');
      cleaned = cleaned.replaceAll(info.code, '');
    }

    // Remove thousand separators and whitespace
    cleaned = cleaned.replaceAll(RegExp(r'[\s\u00A0]'), '');

    // Determine decimal separator
    if (info != null && info.decimalSeparator == ',') {
      cleaned = cleaned.replaceAll('.', ''); // Remove dot as thousand sep
      cleaned = cleaned.replaceAll(',', '.'); // Comma -> dot for parsing
    } else {
      cleaned = cleaned.replaceAll(',', ''); // Remove comma as thousand sep
    }

    // Remove any remaining non-numeric characters except dot and minus
    cleaned = cleaned.replaceAll(RegExp(r'[^\d.\-]'), '');

    return double.tryParse(cleaned);
  }

  /// Returns the number of decimal digits for a given currency.
  static int decimalDigitsFor(String currencyCode) {
    return AppConstants.supportedCurrencies[currencyCode]?.decimalDigits ?? 2;
  }

  /// Returns the symbol for a given currency code.
  static String symbolFor(String currencyCode) {
    return AppConstants.supportedCurrencies[currencyCode]?.symbol ?? currencyCode;
  }

  /// Round an amount to the correct number of decimals for a currency.
  static double roundForCurrency(double amount, {String currencyCode = 'XAF'}) {
    final decimals = decimalDigitsFor(currencyCode);
    return _round(amount, decimals);
  }

  // ── Private helpers ────────────────────────────────────────────────────

  static double _round(double value, int decimals) {
    final mod = math.pow(10.0, decimals);
    return (value * mod).roundToDouble() / mod;
  }

  static String _formatCompact(
    double amount,
    CurrencyInfo info, {
    bool showSymbol = true,
  }) {
    final isNegative = amount < 0;
    final abs = amount.abs();
    final sign = isNegative ? '-' : '';
    String compact;

    if (abs >= 1e9) {
      compact = '$sign${(abs / 1e9).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}Md';
    } else if (abs >= 1e6) {
      compact = '$sign${(abs / 1e6).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}M';
    } else if (abs >= 1e3) {
      compact = '$sign${(abs / 1e3).toStringAsFixed(0)}K';
    } else {
      return format(amount, currencyCode: info.code, showSymbol: showSymbol);
    }

    if (!showSymbol) return compact;
    return info.symbolAfter ? '$compact ${info.symbol}' : '${info.symbol}$compact';
  }

  static String _formatWithSeparators(
    double value, {
    required int decimalDigits,
    required String thousandSeparator,
    required String decimalSeparator,
  }) {
    final isNegative = value < 0;
    final absValue = value.abs();

    final intPart = absValue.truncate();
    final intStr = intPart.toString();

    final buffer = StringBuffer();
    for (var i = 0; i < intStr.length; i++) {
      if (i > 0 && (intStr.length - i) % 3 == 0) {
        buffer.write(thousandSeparator);
      }
      buffer.write(intStr[i]);
    }

    if (decimalDigits > 0) {
      final decPart = (absValue - intPart).toStringAsFixed(decimalDigits);
      buffer.write(decimalSeparator);
      buffer.write(decPart.substring(2)); // skip "0."
    }

    return isNegative ? '-${buffer.toString()}' : buffer.toString();
  }
}
