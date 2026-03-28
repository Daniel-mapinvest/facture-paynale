// TODO: Add quotes table to Supabase when ready
// This is a stub class mirroring Invoice structure so quote-related code does not crash.

import 'client.dart';
import 'quote_item.dart';

class Quote {
  final String id;
  final String companyId;
  final String clientId;
  final String number;
  final String status;
  final DateTime issueDate;
  final DateTime? validityDate;
  final String? notes;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double total;
  final String currencyCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Eager-loaded relations
  final Client? client;
  final List<QuoteItem> items;

  const Quote({
    required this.id,
    required this.companyId,
    required this.clientId,
    required this.number,
    this.status = 'draft',
    required this.issueDate,
    this.validityDate,
    this.notes,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.total = 0,
    this.currencyCode = 'XAF',
    required this.createdAt,
    required this.updatedAt,
    this.client,
    this.items = const [],
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      clientId: json['client_id'] as String,
      number: json['number'] as String,
      status: json['status'] as String? ?? 'draft',
      issueDate: DateTime.parse(json['issue_date'] as String),
      validityDate: json['validity_date'] != null
          ? DateTime.parse(json['validity_date'] as String)
          : null,
      notes: json['notes'] as String?,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      currencyCode: json['currency_code'] as String? ?? 'XAF',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      client: json['clients'] != null
          ? Client.fromJson(json['clients'] as Map<String, dynamic>)
          : null,
      items: json['quote_items'] != null
          ? (json['quote_items'] as List)
              .map((e) => QuoteItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'client_id': clientId,
      'number': number,
      'status': status,
      'issue_date': issueDate.toIso8601String().split('T').first,
      'validity_date': validityDate?.toIso8601String().split('T').first,
      'notes': notes,
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'total': total,
      'currency_code': currencyCode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Quote copyWith({
    String? id,
    String? companyId,
    String? clientId,
    String? number,
    String? status,
    DateTime? issueDate,
    DateTime? validityDate,
    String? notes,
    double? subtotal,
    double? discountAmount,
    double? taxAmount,
    double? total,
    String? currencyCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    Client? client,
    List<QuoteItem>? items,
  }) {
    return Quote(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      clientId: clientId ?? this.clientId,
      number: number ?? this.number,
      status: status ?? this.status,
      issueDate: issueDate ?? this.issueDate,
      validityDate: validityDate ?? this.validityDate,
      notes: notes ?? this.notes,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      total: total ?? this.total,
      currencyCode: currencyCode ?? this.currencyCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      client: client ?? this.client,
      items: items ?? this.items,
    );
  }

  @override
  String toString() {
    return 'Quote(id: $id, number: $number, status: $status, total: $total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Quote &&
        other.id == id &&
        other.companyId == companyId &&
        other.clientId == clientId &&
        other.number == number &&
        other.status == status &&
        other.issueDate == issueDate &&
        other.validityDate == validityDate &&
        other.notes == notes &&
        other.subtotal == subtotal &&
        other.discountAmount == discountAmount &&
        other.taxAmount == taxAmount &&
        other.total == total &&
        other.currencyCode == currencyCode &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      companyId,
      clientId,
      number,
      status,
      issueDate,
      validityDate,
      notes,
      subtotal,
      discountAmount,
      taxAmount,
      total,
      currencyCode,
      createdAt,
      updatedAt,
    ]);
  }
}
