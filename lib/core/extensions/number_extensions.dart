/// Currency and percentage formatting extensions for numbers.
library;

import 'dart:math' as math;

import '../constants/app_constants.dart';

extension NumCurrencyExtensions on num {
  /// Format as currency using the given currency code.
  ///
  /// Examples:
  /// - `150000.formatCurrency('XAF')` -> "150 000 FCFA"
  /// - `1234.56.formatCurrency('EUR')` -> "1 234,56 \u20AC"
  /// - `1234.56.formatCurrency('USD')` -> "\$1,234.56"
  String formatCurrency([String currencyCode = 'XAF']) {
    final info = AppConstants.supportedCurrencies[currencyCode];
    if (info == null) {
      return '$this $currencyCode';
    }

    final rounded = _roundToDecimals(toDouble(), info.decimalDigits);
    final formatted = _formatNumber(
      rounded,
      decimalDigits: info.decimalDigits,
      thousandSeparator: info.thousandSeparator,
      decimalSeparator: info.decimalSeparator,
    );

    if (info.symbolAfter) {
      return '$formatted ${info.symbol}';
    }
    return '${info.symbol}$formatted';
  }

  /// Format as compact currency (e.g., "150K FCFA", "1.2M FCFA").
  String formatCompactCurrency([String currencyCode = 'XAF']) {
    final info = AppConstants.supportedCurrencies[currencyCode];
    final symbol = info?.symbol ?? currencyCode;
    final after = info?.symbolAfter ?? true;

    String compact;
    final abs = toDouble().abs();
    final sign = toDouble() < 0 ? '-' : '';

    if (abs >= 1000000000) {
      compact = '$sign${(abs / 1000000000).toStringAsFixed(1)}Md';
    } else if (abs >= 1000000) {
      compact = '$sign${(abs / 1000000).toStringAsFixed(1)}M';
    } else if (abs >= 1000) {
      compact = '$sign${(abs / 1000).toStringAsFixed(0)}K';
    } else {
      return formatCurrency(currencyCode);
    }

    // Remove trailing ".0" for clean display
    compact = compact.replaceAll('.0', '');

    return after ? '$compact $symbol' : '$symbol$compact';
  }

  /// Format as a plain number with thousand separators.
  ///
  /// Example: `1234567.formatNumber()` -> "1 234 567"
  String formatNumber({int decimalDigits = 0}) {
    return _formatNumber(
      _roundToDecimals(toDouble(), decimalDigits),
      decimalDigits: decimalDigits,
      thousandSeparator: ' ',
      decimalSeparator: ',',
    );
  }

  /// Format as a percentage string.
  ///
  /// Example: `19.25.formatPercent()` -> "19,25 %"
  String formatPercent({int decimalDigits = 2, bool trimTrailingZeros = true}) {
    var value = _roundToDecimals(toDouble(), decimalDigits)
        .toStringAsFixed(decimalDigits)
        .replaceAll('.', ',');

    if (trimTrailingZeros) {
      // Remove trailing zeros after decimal separator
      if (value.contains(',')) {
        value = value.replaceAll(RegExp(r'0+$'), '');
        value = value.replaceAll(RegExp(r',$'), '');
      }
    }

    return '$value %';
  }

  /// Format as quantity (removes trailing zeros).
  ///
  /// Example: `3.0.formatQuantity()` -> "3", `2.5.formatQuantity()` -> "2,5"
  String formatQuantity({int maxDecimals = 3}) {
    final rounded = _roundToDecimals(toDouble(), maxDecimals);
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    var str = rounded.toStringAsFixed(maxDecimals);
    str = str.replaceAll(RegExp(r'0+$'), '');
    str = str.replaceAll(RegExp(r'\.$'), '');
    return str.replaceAll('.', ',');
  }
}

// ── Private helpers ──────────────────────────────────────────────────────

double _roundToDecimals(double value, int decimals) {
  final mod = math.pow(10.0, decimals);
  return (value * mod).roundToDouble() / mod;
}

String _formatNumber(
  double value, {
  required int decimalDigits,
  required String thousandSeparator,
  required String decimalSeparator,
}) {
  final isNegative = value < 0;
  final absValue = value.abs();

  // Split into integer and decimal parts
  final intPart = absValue.truncate();
  final decPart = absValue - intPart;

  // Format integer part with thousand separators
  final intStr = intPart.toString();
  final buffer = StringBuffer();

  for (var i = 0; i < intStr.length; i++) {
    if (i > 0 && (intStr.length - i) % 3 == 0) {
      buffer.write(thousandSeparator);
    }
    buffer.write(intStr[i]);
  }

  // Append decimal part
  if (decimalDigits > 0) {
    final decStr = decPart.toStringAsFixed(decimalDigits).substring(2);
    buffer.write(decimalSeparator);
    buffer.write(decStr);
  }

  if (isNegative) {
    return '-${buffer.toString()}';
  }
  return buffer.toString();
}
