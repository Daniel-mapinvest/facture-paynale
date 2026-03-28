import 'client.dart';
import 'invoice_item.dart';
import 'payment.dart';

class Invoice {
  final String id;
  final String companyId;
  final String clientId;
  final String number;
  final String status;
  final DateTime issueDate;
  final DateTime? dueDate;
  final String? notes;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double total;
  final double amountPaid;
  final double amountDue;
  final String currencyCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Eager-loaded relations
  final Client? client;
  final List<InvoiceItem> items;
  final List<Payment> payments;

  const Invoice({
    required this.id,
    required this.companyId,
    required this.clientId,
    required this.number,
    this.status = 'draft',
    required this.issueDate,
    this.dueDate,
    this.notes,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.total = 0,
    this.amountPaid = 0,
    this.amountDue = 0,
    this.currencyCode = 'XAF',
    required this.createdAt,
    required this.updatedAt,
    this.client,
    this.items = const [],
    this.payments = const [],
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      clientId: json['client_id'] as String,
      number: json['number'] as String,
      status: json['status'] as String? ?? 'draft',
      issueDate: DateTime.parse(json['issue_date'] as String),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      notes: json['notes'] as String?,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0,
      amountDue: (json['amount_due'] as num?)?.toDouble() ?? 0,
      currencyCode: json['currency_code'] as String? ?? 'XAF',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      client: json['clients'] != null
          ? Client.fromJson(json['clients'] as Map<String, dynamic>)
          : null,
      items: json['invoice_items'] != null
          ? (json['invoice_items'] as List)
              .map((e) => InvoiceItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      payments: json['payments'] != null
          ? (json['payments'] as List)
              .map((e) => Payment.fromJson(e as Map<String, dynamic>))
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
      'due_date': dueDate?.toIso8601String().split('T').first,
      'notes': notes,
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'total': total,
      'amount_paid': amountPaid,
      'amount_due': amountDue,
      'currency_code': currencyCode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Invoice copyWith({
    String? id,
    String? companyId,
    String? clientId,
    String? number,
    String? status,
    DateTime? issueDate,
    DateTime? dueDate,
    String? notes,
    double? subtotal,
    double? discountAmount,
    double? taxAmount,
    double? total,
    double? amountPaid,
    double? amountDue,
    String? currencyCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    Client? client,
    List<InvoiceItem>? items,
    List<Payment>? payments,
  }) {
    return Invoice(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      clientId: clientId ?? this.clientId,
      number: number ?? this.number,
      status: status ?? this.status,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      total: total ?? this.total,
      amountPaid: amountPaid ?? this.amountPaid,
      amountDue: amountDue ?? this.amountDue,
      currencyCode: currencyCode ?? this.currencyCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      client: client ?? this.client,
      items: items ?? this.items,
      payments: payments ?? this.payments,
    );
  }

  @override
  String toString() {
    return 'Invoice(id: $id, number: $number, status: $status, total: $total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Invoice &&
        other.id == id &&
        other.companyId == companyId &&
        other.clientId == clientId &&
        other.number == number &&
        other.status == status &&
        other.issueDate == issueDate &&
        other.dueDate == dueDate &&
        other.notes == notes &&
        other.subtotal == subtotal &&
        other.discountAmount == discountAmount &&
        other.taxAmount == taxAmount &&
        other.total == total &&
        other.amountPaid == amountPaid &&
        other.amountDue == amountDue &&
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
      dueDate,
      notes,
      subtotal,
      discountAmount,
      taxAmount,
      total,
      amountPaid,
      amountDue,
      currencyCode,
      createdAt,
      updatedAt,
    ]);
  }
}
