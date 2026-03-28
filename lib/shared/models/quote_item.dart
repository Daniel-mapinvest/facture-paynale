// TODO: Add quote_items table to Supabase when ready
// This is a stub class mirroring InvoiceItem structure so quote-related code does not crash.

class QuoteItem {
  final String id;
  final String quoteId;
  final String description;
  final double quantity;
  final double unitPrice;
  final double discountAmount;
  final double taxRate;
  final double lineTotal;
  final DateTime createdAt;

  const QuoteItem({
    required this.id,
    required this.quoteId,
    required this.description,
    this.quantity = 1,
    this.unitPrice = 0,
    this.discountAmount = 0,
    this.taxRate = 0,
    this.lineTotal = 0,
    required this.createdAt,
  });

  factory QuoteItem.fromJson(Map<String, dynamic> json) {
    return QuoteItem(
      id: json['id'] as String,
      quoteId: json['quote_id'] as String,
      description: json['description'] as String,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
      lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quote_id': quoteId,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'discount_amount': discountAmount,
      'tax_rate': taxRate,
      'line_total': lineTotal,
      'created_at': createdAt.toIso8601String(),
    };
  }

  QuoteItem copyWith({
    String? id,
    String? quoteId,
    String? description,
    double? quantity,
    double? unitPrice,
    double? discountAmount,
    double? taxRate,
    double? lineTotal,
    DateTime? createdAt,
  }) {
    return QuoteItem(
      id: id ?? this.id,
      quoteId: quoteId ?? this.quoteId,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discountAmount: discountAmount ?? this.discountAmount,
      taxRate: taxRate ?? this.taxRate,
      lineTotal: lineTotal ?? this.lineTotal,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'QuoteItem(id: $id, description: $description, quantity: $quantity, lineTotal: $lineTotal)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuoteItem &&
        other.id == id &&
        other.quoteId == quoteId &&
        other.description == description &&
        other.quantity == quantity &&
        other.unitPrice == unitPrice &&
        other.discountAmount == discountAmount &&
        other.taxRate == taxRate &&
        other.lineTotal == lineTotal &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      quoteId,
      description,
      quantity,
      unitPrice,
      discountAmount,
      taxRate,
      lineTotal,
      createdAt,
    ]);
  }
}
