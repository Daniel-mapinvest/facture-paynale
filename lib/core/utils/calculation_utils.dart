/// Invoice and quote calculation utilities.
///
/// All monetary amounts are rounded to 2 decimal places except for XAF/XOF
/// which use 0 decimals. The [precision] parameter controls this.
library;

import 'dart:math' as math;

class CalculationUtils {
  CalculationUtils._();

  /// Default rounding precision (decimal places).
  /// Use 0 for XAF/XOF, 2 for EUR/USD.
  static const int defaultPrecision = 0;

  // ── Line-level calculations ───────────────────────────────────────────

  /// Calculate the total for a single invoice/quote line.
  ///
  /// Formula:
  ///   baseAmount = quantity * unitPrice
  ///   discountAmount = baseAmount * (discountPercent / 100)
  ///   amountBeforeTax = baseAmount - discountAmount
  ///   taxAmount = amountBeforeTax * (taxRate / 100)
  ///   lineTotal = amountBeforeTax + taxAmount
  static LineTotals calculateLineTotal({
    required double quantity,
    required double unitPrice,
    double taxRate = 0.0,
    double discountPercent = 0.0,
    int precision = defaultPrecision,
  }) {
    final baseAmount = _round(quantity * unitPrice, precision);
    final discountAmount = _round(baseAmount * discountPercent / 100, precision);
    final amountBeforeTax = _round(baseAmount - discountAmount, precision);
    final taxAmount = _round(amountBeforeTax * taxRate / 100, precision);
    final totalAmount = _round(amountBeforeTax + taxAmount, precision);

    return LineTotals(
      baseAmount: baseAmount,
      discountAmount: discountAmount,
      amountBeforeTax: amountBeforeTax,
      taxAmount: taxAmount,
      totalAmount: totalAmount,
    );
  }

  // ── Document-level calculations ───────────────────────────────────────

  /// Calculate the subtotal (sum of line amounts before tax, after line discounts).
  static double calculateSubtotal(
    List<LineInput> lines, {
    int precision = defaultPrecision,
  }) {
    var subtotal = 0.0;
    for (final line in lines) {
      final totals = calculateLineTotal(
        quantity: line.quantity,
        unitPrice: line.unitPrice,
        taxRate: 0.0, // tax is separate
        discountPercent: line.discountPercent,
        precision: precision,
      );
      subtotal += totals.amountBeforeTax;
    }
    return _round(subtotal, precision);
  }

  /// Calculate the total tax across all lines.
  static double calculateTotalTax(
    List<LineInput> lines, {
    int precision = defaultPrecision,
  }) {
    var totalTax = 0.0;
    for (final line in lines) {
      final totals = calculateLineTotal(
        quantity: line.quantity,
        unitPrice: line.unitPrice,
        taxRate: line.taxRate,
        discountPercent: line.discountPercent,
        precision: precision,
      );
      totalTax += totals.taxAmount;
    }
    return _round(totalTax, precision);
  }

  /// Calculate the total discount across all lines.
  static double calculateTotalDiscount(
    List<LineInput> lines, {
    int precision = defaultPrecision,
  }) {
    var totalDiscount = 0.0;
    for (final line in lines) {
      final totals = calculateLineTotal(
        quantity: line.quantity,
        unitPrice: line.unitPrice,
        taxRate: 0.0,
        discountPercent: line.discountPercent,
        precision: precision,
      );
      totalDiscount += totals.discountAmount;
    }
    return _round(totalDiscount, precision);
  }

  /// Calculate a breakdown of taxes grouped by tax rate.
  static Map<double, TaxBreakdown> calculateTaxBreakdown(
    List<LineInput> lines, {
    int precision = defaultPrecision,
  }) {
    final breakdown = <double, TaxBreakdown>{};

    for (final line in lines) {
      if (line.taxRate <= 0) continue;

      final totals = calculateLineTotal(
        quantity: line.quantity,
        unitPrice: line.unitPrice,
        taxRate: line.taxRate,
        discountPercent: line.discountPercent,
        precision: precision,
      );

      final existing = breakdown[line.taxRate];
      if (existing != null) {
        breakdown[line.taxRate] = TaxBreakdown(
          rate: line.taxRate,
          baseAmount: _round(existing.baseAmount + totals.amountBeforeTax, precision),
          taxAmount: _round(existing.taxAmount + totals.taxAmount, precision),
        );
      } else {
        breakdown[line.taxRate] = TaxBreakdown(
          rate: line.taxRate,
          baseAmount: totals.amountBeforeTax,
          taxAmount: totals.taxAmount,
        );
      }
    }

    return breakdown;
  }

  /// Calculate the grand total for a document.
  ///
  /// Formula:
  ///   totalBeforeGlobalDiscount = subtotal + totalTax
  ///   globalDiscount = max(globalDiscountAmount, totalBeforeGlobalDiscount * globalDiscountPercent / 100)
  ///   grandTotal = totalBeforeGlobalDiscount - globalDiscount
  static double calculateGrandTotal({
    required double subtotal,
    required double totalTax,
    double globalDiscountPercent = 0.0,
    double globalDiscountAmount = 0.0,
    double depositAmount = 0.0,
    int precision = defaultPrecision,
  }) {
    final totalBeforeGlobalDiscount = _round(subtotal + totalTax, precision);

    // Apply global discount (use the larger of percentage or fixed amount)
    final percentDiscount = _round(
      totalBeforeGlobalDiscount * globalDiscountPercent / 100,
      precision,
    );
    final effectiveDiscount = math.max(percentDiscount, globalDiscountAmount);

    final grandTotal = _round(
      totalBeforeGlobalDiscount - effectiveDiscount,
      precision,
    );

    return math.max(0.0, grandTotal);
  }

  /// Calculate the amount due after subtracting deposit and payments.
  static double calculateAmountDue({
    required double totalAmount,
    double depositAmount = 0.0,
    double amountPaid = 0.0,
    int precision = defaultPrecision,
  }) {
    final due = _round(totalAmount - depositAmount - amountPaid, precision);
    return math.max(0.0, due);
  }

  /// Calculate all totals for a full document at once.
  static DocumentTotals calculateDocumentTotals({
    required List<LineInput> lines,
    double globalDiscountPercent = 0.0,
    double globalDiscountAmount = 0.0,
    double depositAmount = 0.0,
    double amountPaid = 0.0,
    int precision = defaultPrecision,
  }) {
    final subtotal = calculateSubtotal(lines, precision: precision);
    final totalTax = calculateTotalTax(lines, precision: precision);
    final totalDiscount = calculateTotalDiscount(lines, precision: precision);
    final taxBreakdown = calculateTaxBreakdown(lines, precision: precision);

    final grandTotal = calculateGrandTotal(
      subtotal: subtotal,
      totalTax: totalTax,
      globalDiscountPercent: globalDiscountPercent,
      globalDiscountAmount: globalDiscountAmount,
      precision: precision,
    );

    final amountDue = calculateAmountDue(
      totalAmount: grandTotal,
      depositAmount: depositAmount,
      amountPaid: amountPaid,
      precision: precision,
    );

    return DocumentTotals(
      subtotal: subtotal,
      totalTax: totalTax,
      totalDiscount: totalDiscount,
      globalDiscountAmount: _round(
        math.max(
          grandTotal + _round(subtotal + totalTax, precision) - grandTotal != 0
              ? _round(subtotal + totalTax, precision) - grandTotal
              : 0,
          0,
        ),
        precision,
      ),
      grandTotal: grandTotal,
      depositAmount: depositAmount,
      amountPaid: amountPaid,
      amountDue: amountDue,
      taxBreakdown: taxBreakdown,
    );
  }

  // ── Deposit helpers ───────────────────────────────────────────────────

  /// Calculate a deposit amount from a percentage of the grand total.
  static double calculateDeposit({
    required double grandTotal,
    required double depositPercent,
    int precision = defaultPrecision,
  }) {
    return _round(grandTotal * depositPercent / 100, precision);
  }

  // ── Private ───────────────────────────────────────────────────────────

  static double _round(double value, int decimals) {
    final mod = math.pow(10.0, decimals);
    return (value * mod).roundToDouble() / mod;
  }
}

// ── Data classes ──────────────────────────────────────────────────────────

/// Input data for a single document line.
class LineInput {
  final double quantity;
  final double unitPrice;
  final double taxRate;
  final double discountPercent;

  const LineInput({
    required this.quantity,
    required this.unitPrice,
    this.taxRate = 0.0,
    this.discountPercent = 0.0,
  });
}

/// Calculated totals for a single line.
class LineTotals {
  final double baseAmount;
  final double discountAmount;
  final double amountBeforeTax;
  final double taxAmount;
  final double totalAmount;

  const LineTotals({
    required this.baseAmount,
    required this.discountAmount,
    required this.amountBeforeTax,
    required this.taxAmount,
    required this.totalAmount,
  });

  @override
  String toString() =>
      'LineTotals(base: $baseAmount, discount: $discountAmount, '
      'beforeTax: $amountBeforeTax, tax: $taxAmount, total: $totalAmount)';
}

/// Tax breakdown for a single rate.
class TaxBreakdown {
  final double rate;
  final double baseAmount;
  final double taxAmount;

  const TaxBreakdown({
    required this.rate,
    required this.baseAmount,
    required this.taxAmount,
  });

  @override
  String toString() =>
      'TaxBreakdown(rate: $rate%, base: $baseAmount, tax: $taxAmount)';
}

/// All calculated totals for a complete document.
class DocumentTotals {
  final double subtotal;
  final double totalTax;
  final double totalDiscount;
  final double globalDiscountAmount;
  final double grandTotal;
  final double depositAmount;
  final double amountPaid;
  final double amountDue;
  final Map<double, TaxBreakdown> taxBreakdown;

  const DocumentTotals({
    required this.subtotal,
    required this.totalTax,
    required this.totalDiscount,
    required this.globalDiscountAmount,
    required this.grandTotal,
    required this.depositAmount,
    required this.amountPaid,
    required this.amountDue,
    required this.taxBreakdown,
  });

  @override
  String toString() =>
      'DocumentTotals(subtotal: $subtotal, tax: $totalTax, '
      'discount: $totalDiscount, grand: $grandTotal, due: $amountDue)';
}
