import 'client.dart';
import 'quote_item.dart';

class Quote {
  final String id;
  final String companyId;
  final String clientId;
  final String quoteNumber;
  final String status;
  final DateTime issueDate;
  final DateTime? validityDate;
  final double subtotal;
  final double totalTax;
  final double totalDiscount;
  final double totalAmount;
  final double globalDiscountPercent;
  final double globalDiscountAmount;
  final String? notes;
  final String? terms;
  final String? convertedToInvoiceId;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Eager-loaded relations
  final Client? client;
  final List<QuoteItem> items;

  const Quote({
    required this.id,
    required this.companyId,
    required this.clientId,
    required this.quoteNumber,
    this.status = 'draft',
    required this.issueDate,
    this.validityDate,
    this.subtotal = 0,
    this.totalTax = 0,
    this.totalDiscount = 0,
    this.totalAmount = 0,
    this.globalDiscountPercent = 0,
    this.globalDiscountAmount = 0,
    this.notes,
    this.terms,
    this.convertedToInvoiceId,
    this.createdBy,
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
      quoteNumber: json['quote_number'] as String,
      status: json['status'] as String? ?? 'draft',
      issueDate: DateTime.parse(json['issue_date'] as String),
      validityDate: json['validity_date'] != null
          ? DateTime.parse(json['validity_date'] as String)
          : null,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      totalTax: (json['total_tax'] as num?)?.toDouble() ?? 0,
      totalDiscount: (json['total_discount'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      globalDiscountPercent:
          (json['global_discount_percent'] as num?)?.toDouble() ?? 0,
      globalDiscountAmount:
          (json['global_discount_amount'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String?,
      terms: json['terms'] as String?,
      convertedToInvoiceId: json['converted_to_invoice_id'] as String?,
      createdBy: json['created_by'] as String?,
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
      'quote_number': quoteNumber,
      'status': status,
      'issue_date': issueDate.toIso8601String().split('T').first,
      'validity_date': validityDate?.toIso8601String().split('T').first,
      'subtotal': subtotal,
      'total_tax': totalTax,
      'total_discount': totalDiscount,
      'total_amount': totalAmount,
      'global_discount_percent': globalDiscountPercent,
      'global_discount_amount': globalDiscountAmount,
      'notes': notes,
      'terms': terms,
      'converted_to_invoice_id': convertedToInvoiceId,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Quote copyWith({
    String? id,
    String? companyId,
    String? clientId,
    String? quoteNumber,
    String? status,
    DateTime? issueDate,
    DateTime? validityDate,
    double? subtotal,
    double? totalTax,
    double? totalDiscount,
    double? totalAmount,
    double? globalDiscountPercent,
    double? globalDiscountAmount,
    String? notes,
    String? terms,
    String? convertedToInvoiceId,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    Client? client,
    List<QuoteItem>? items,
  }) {
    return Quote(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      clientId: clientId ?? this.clientId,
      quoteNumber: quoteNumber ?? this.quoteNumber,
      status: status ?? this.status,
      issueDate: issueDate ?? this.issueDate,
      validityDate: validityDate ?? this.validityDate,
      subtotal: subtotal ?? this.subtotal,
      totalTax: totalTax ?? this.totalTax,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      totalAmount: totalAmount ?? this.totalAmount,
      globalDiscountPercent:
          globalDiscountPercent ?? this.globalDiscountPercent,
      globalDiscountAmount:
          globalDiscountAmount ?? this.globalDiscountAmount,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      convertedToInvoiceId:
          convertedToInvoiceId ?? this.convertedToInvoiceId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      client: client ?? this.client,
      items: items ?? this.items,
    );
  }

  @override
  String toString() {
    return 'Quote(id: $id, quoteNumber: $quoteNumber, status: $status, totalAmount: $totalAmount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Quote &&
        other.id == id &&
        other.companyId == companyId &&
        other.clientId == clientId &&
        other.quoteNumber == quoteNumber &&
        other.status == status &&
        other.issueDate == issueDate &&
        other.validityDate == validityDate &&
        other.subtotal == subtotal &&
        other.totalTax == totalTax &&
        other.totalDiscount == totalDiscount &&
        other.totalAmount == totalAmount &&
        other.globalDiscountPercent == globalDiscountPercent &&
        other.globalDiscountAmount == globalDiscountAmount &&
        other.notes == notes &&
        other.terms == terms &&
        other.convertedToInvoiceId == convertedToInvoiceId &&
        other.createdBy == createdBy &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      companyId,
      clientId,
      quoteNumber,
      status,
      issueDate,
      validityDate,
      subtotal,
      totalTax,
      totalDiscount,
      totalAmount,
      globalDiscountPercent,
      globalDiscountAmount,
      notes,
      terms,
      convertedToInvoiceId,
      createdBy,
      createdAt,
      updatedAt,
    ]);
  }
}
