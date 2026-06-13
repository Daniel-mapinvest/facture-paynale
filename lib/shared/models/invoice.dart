import 'client.dart';
import 'invoice_item.dart';
import 'payment.dart';

class Invoice {
  final String id;
  final String companyId;
  final String clientId;
  final String? quoteId;
  final String invoiceNumber;
  final String status;
  final DateTime issueDate;
  final DateTime? dueDate;
  final double subtotal;
  final double totalTax;
  final double totalDiscount;
  final double totalAmount;
  final double globalDiscountPercent;
  final double globalDiscountAmount;
  final double depositAmount;
  final double amountPaid;
  final double amountDue;
  final String? notes;
  final String? terms;
  final String? paymentInstructions;
  final String? createdBy;
  final DateTime? sentAt;
  final DateTime? paidAt;
  final DateTime? cancelledAt;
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
    this.quoteId,
    required this.invoiceNumber,
    this.status = 'draft',
    required this.issueDate,
    this.dueDate,
    this.subtotal = 0,
    this.totalTax = 0,
    this.totalDiscount = 0,
    this.totalAmount = 0,
    this.globalDiscountPercent = 0,
    this.globalDiscountAmount = 0,
    this.depositAmount = 0,
    this.amountPaid = 0,
    this.amountDue = 0,
    this.notes,
    this.terms,
    this.paymentInstructions,
    this.createdBy,
    this.sentAt,
    this.paidAt,
    this.cancelledAt,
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
      quoteId: json['quote_id'] as String?,
      invoiceNumber: json['invoice_number'] as String,
      status: json['status'] as String? ?? 'draft',
      issueDate: DateTime.parse(json['issue_date'] as String),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      totalTax: (json['total_tax'] as num?)?.toDouble() ?? 0,
      totalDiscount: (json['total_discount'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      globalDiscountPercent:
          (json['global_discount_percent'] as num?)?.toDouble() ?? 0,
      globalDiscountAmount:
          (json['global_discount_amount'] as num?)?.toDouble() ?? 0,
      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0,
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0,
      amountDue: (json['amount_due'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String?,
      terms: json['terms'] as String?,
      paymentInstructions: json['payment_instructions'] as String?,
      createdBy: json['created_by'] as String?,
      sentAt: json['sent_at'] != null
          ? DateTime.parse(json['sent_at'] as String)
          : null,
      paidAt: json['paid_at'] != null
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.parse(json['cancelled_at'] as String)
          : null,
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
      'quote_id': quoteId,
      'invoice_number': invoiceNumber,
      'status': status,
      'issue_date': issueDate.toIso8601String().split('T').first,
      'due_date': dueDate?.toIso8601String().split('T').first,
      'subtotal': subtotal,
      'total_tax': totalTax,
      'total_discount': totalDiscount,
      'total_amount': totalAmount,
      'global_discount_percent': globalDiscountPercent,
      'global_discount_amount': globalDiscountAmount,
      'deposit_amount': depositAmount,
      'amount_paid': amountPaid,
      'amount_due': amountDue,
      'notes': notes,
      'terms': terms,
      'payment_instructions': paymentInstructions,
      'created_by': createdBy,
      'sent_at': sentAt?.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Invoice copyWith({
    String? id,
    String? companyId,
    String? clientId,
    String? quoteId,
    String? invoiceNumber,
    String? status,
    DateTime? issueDate,
    DateTime? dueDate,
    double? subtotal,
    double? totalTax,
    double? totalDiscount,
    double? totalAmount,
    double? globalDiscountPercent,
    double? globalDiscountAmount,
    double? depositAmount,
    double? amountPaid,
    double? amountDue,
    String? notes,
    String? terms,
    String? paymentInstructions,
    String? createdBy,
    DateTime? sentAt,
    DateTime? paidAt,
    DateTime? cancelledAt,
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
      quoteId: quoteId ?? this.quoteId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      status: status ?? this.status,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      subtotal: subtotal ?? this.subtotal,
      totalTax: totalTax ?? this.totalTax,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      totalAmount: totalAmount ?? this.totalAmount,
      globalDiscountPercent:
          globalDiscountPercent ?? this.globalDiscountPercent,
      globalDiscountAmount:
          globalDiscountAmount ?? this.globalDiscountAmount,
      depositAmount: depositAmount ?? this.depositAmount,
      amountPaid: amountPaid ?? this.amountPaid,
      amountDue: amountDue ?? this.amountDue,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      paymentInstructions: paymentInstructions ?? this.paymentInstructions,
      createdBy: createdBy ?? this.createdBy,
      sentAt: sentAt ?? this.sentAt,
      paidAt: paidAt ?? this.paidAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      client: client ?? this.client,
      items: items ?? this.items,
      payments: payments ?? this.payments,
    );
  }

  @override
  String toString() {
    return 'Invoice(id: $id, invoiceNumber: $invoiceNumber, status: $status, totalAmount: $totalAmount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Invoice &&
        other.id == id &&
        other.companyId == companyId &&
        other.clientId == clientId &&
        other.quoteId == quoteId &&
        other.invoiceNumber == invoiceNumber &&
        other.status == status &&
        other.issueDate == issueDate &&
        other.dueDate == dueDate &&
        other.subtotal == subtotal &&
        other.totalTax == totalTax &&
        other.totalDiscount == totalDiscount &&
        other.totalAmount == totalAmount &&
        other.globalDiscountPercent == globalDiscountPercent &&
        other.globalDiscountAmount == globalDiscountAmount &&
        other.depositAmount == depositAmount &&
        other.amountPaid == amountPaid &&
        other.amountDue == amountDue &&
        other.notes == notes &&
        other.terms == terms &&
        other.paymentInstructions == paymentInstructions &&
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
      quoteId,
      invoiceNumber,
      status,
      issueDate,
      dueDate,
      subtotal,
      totalTax,
      totalDiscount,
      totalAmount,
      globalDiscountPercent,
      globalDiscountAmount,
      depositAmount,
      amountPaid,
      amountDue,
      notes,
      terms,
      paymentInstructions,
      createdBy,
      createdAt,
      updatedAt,
    ]);
  }
}
