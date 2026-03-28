import 'package:flutter/material.dart';

import 'package:facturier_pro/core/utils/currency_utils.dart';

/// Widget that displays a formatted currency amount.
///
/// Formats amounts according to currency rules:
/// - XAF/XOF: "1 500 000 FCFA" (no decimals, space separators)
/// - EUR: "1 500,00 \u20ac" (2 decimals, comma decimal, symbol after)
/// - USD: "\$1,500.00" (2 decimals, dot decimal, symbol before)
class CurrencyText extends StatelessWidget {
  const CurrencyText({
    super.key,
    required this.amount,
    this.currency = 'XAF',
    this.style,
    this.bold = false,
    this.compact = false,
    this.showSymbol = true,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  /// The amount to display.
  final double amount;

  /// ISO 4217 currency code. Defaults to 'XAF'.
  final String currency;

  /// Text style to apply. If null, uses the default text style.
  final TextStyle? style;

  /// Whether to render the amount in bold.
  final bool bold;

  /// Whether to use compact notation (e.g., "1.5M FCFA").
  final bool compact;

  /// Whether to show the currency symbol/code.
  final bool showSymbol;

  /// Text alignment.
  final TextAlign? textAlign;

  /// Maximum number of lines.
  final int? maxLines;

  /// How to handle text overflow.
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final formatted = CurrencyUtils.format(
      amount,
      currencyCode: currency,
      showSymbol: showSymbol,
      compact: compact,
    );

    final effectiveStyle = (style ?? DefaultTextStyle.of(context).style).copyWith(
      fontWeight: bold ? FontWeight.bold : style?.fontWeight,
    );

    return Text(
      formatted,
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
