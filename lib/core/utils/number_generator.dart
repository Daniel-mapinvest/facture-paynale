/// Generates sequential document numbers with prefix formatting.
library;

import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

class NumberGenerator {
  NumberGenerator._();

  /// Generate the next document number.
  ///
  /// Format: `{prefix}-{year}{month}-{sequence}`
  ///
  /// Examples:
  ///   - `FAC-202603-0001`
  ///   - `DEV-202603-0042`
  ///   - `AVO-202603-0001`
  static String generate({
    required String prefix,
    required int sequence,
    DateTime? date,
    int sequenceDigits = 4,
    String separator = '-',
  }) {
    final now = date ?? DateTime.now();
    final yearMonth = DateFormat('yyyyMM').format(now);
    final sequenceStr = sequence.toString().padLeft(sequenceDigits, '0');
    return '$prefix$separator$yearMonth$separator$sequenceStr';
  }

  /// Generate next invoice number.
  static String nextInvoiceNumber({
    required int sequence,
    DateTime? date,
    String? prefix,
  }) {
    return generate(
      prefix: prefix ?? AppConstants.defaultInvoicePrefix,
      sequence: sequence,
      date: date,
    );
  }

  /// Generate next quote number.
  static String nextQuoteNumber({
    required int sequence,
    DateTime? date,
    String? prefix,
  }) {
    return generate(
      prefix: prefix ?? AppConstants.defaultQuotePrefix,
      sequence: sequence,
      date: date,
    );
  }

  /// Generate next credit note number.
  static String nextCreditNoteNumber({
    required int sequence,
    DateTime? date,
    String? prefix,
  }) {
    return generate(
      prefix: prefix ?? AppConstants.defaultCreditNotePrefix,
      sequence: sequence,
      date: date,
    );
  }

  /// Generate next delivery note number.
  static String nextDeliveryNoteNumber({
    required int sequence,
    DateTime? date,
    String? prefix,
  }) {
    return generate(
      prefix: prefix ?? AppConstants.defaultDeliveryNotePrefix,
      sequence: sequence,
      date: date,
    );
  }

  /// Generate next purchase order number.
  static String nextPurchaseOrderNumber({
    required int sequence,
    DateTime? date,
    String? prefix,
  }) {
    return generate(
      prefix: prefix ?? AppConstants.defaultPurchaseOrderPrefix,
      sequence: sequence,
      date: date,
    );
  }

  /// Parse a document number to extract its components.
  ///
  /// Returns null if the format is not recognized.
  static DocumentNumber? parse(String number) {
    final parts = number.split('-');
    if (parts.length != 3) return null;

    final prefix = parts[0];
    final yearMonth = parts[1];
    final sequenceStr = parts[2];

    if (yearMonth.length != 6 || !RegExp(r'^\d{6}$').hasMatch(yearMonth)) {
      return null;
    }

    final year = int.tryParse(yearMonth.substring(0, 4));
    final month = int.tryParse(yearMonth.substring(4, 6));
    final sequence = int.tryParse(sequenceStr);

    if (year == null || month == null || sequence == null) return null;
    if (month < 1 || month > 12) return null;

    return DocumentNumber(
      prefix: prefix,
      year: year,
      month: month,
      sequence: sequence,
      raw: number,
    );
  }

  /// Extract the sequence number from a formatted document number.
  /// Returns 0 if parsing fails.
  static int extractSequence(String number) {
    return parse(number)?.sequence ?? 0;
  }

  /// Get the next sequence number from a list of existing document numbers.
  static int nextSequenceFrom(List<String> existingNumbers) {
    if (existingNumbers.isEmpty) return 1;

    var maxSequence = 0;
    for (final number in existingNumbers) {
      final seq = extractSequence(number);
      if (seq > maxSequence) maxSequence = seq;
    }
    return maxSequence + 1;
  }
}

/// Parsed document number.
class DocumentNumber {
  final String prefix;
  final int year;
  final int month;
  final int sequence;
  final String raw;

  const DocumentNumber({
    required this.prefix,
    required this.year,
    required this.month,
    required this.sequence,
    required this.raw,
  });

  @override
  String toString() => raw;
}
