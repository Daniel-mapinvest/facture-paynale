class InvoiceItem {
  final String id;
  final String invoiceId;
  final String? catalogItemId;
  final String description;
  final double quantity;
  final double unitPrice;
  final String? unit;
  final double taxRate;
  final double discountPercent;
  final double discountAmount;
  final double lineTotal;
  final int sortOrder;
  final DateTime createdAt;

  const InvoiceItem({
    required this.id,
    required this.invoiceId,
    this.catalogItemId,
    required this.description,
    this.quantity = 1,
    this.unitPrice = 0,
    this.unit,
    this.taxRate = 0,
    this.discountPercent = 0,
    this.discountAmount = 0,
    this.lineTotal = 0,
    this.sortOrder = 0,
    required this.createdAt,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      id: json['id'] as String,
      invoiceId: json['invoice_id'] as String,
      catalogItemId: json['catalog_item_id'] as String?,
      description: json['description'] as String,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String?,
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
      discountPercent: (json['discount_percent'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'catalog_item_id': catalogItemId,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'unit': unit,
      'tax_rate': taxRate,
      'discount_percent': discountPercent,
      'discount_amount': discountAmount,
      'line_total': lineTotal,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }

  InvoiceItem copyWith({
    String? id,
    String? invoiceId,
    String? catalogItemId,
    String? description,
    double? quantity,
    double? unitPrice,
    String? unit,
    double? taxRate,
    double? discountPercent,
    double? discountAmount,
    double? lineTotal,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      catalogItemId: catalogItemId ?? this.catalogItemId,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unit: unit ?? this.unit,
      taxRate: taxRate ?? this.taxRate,
      discountPercent: discountPercent ?? this.discountPercent,
      discountAmount: discountAmount ?? this.discountAmount,
      lineTotal: lineTotal ?? this.lineTotal,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'InvoiceItem(id: $id, description: $description, quantity: $quantity, lineTotal: $lineTotal)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InvoiceItem &&
        other.id == id &&
        other.invoiceId == invoiceId &&
        other.catalogItemId == catalogItemId &&
        other.description == description &&
        other.quantity == quantity &&
        other.unitPrice == unitPrice &&
        other.unit == unit &&
        other.taxRate == taxRate &&
        other.discountPercent == discountPercent &&
        other.discountAmount == discountAmount &&
        other.lineTotal == lineTotal &&
        other.sortOrder == sortOrder &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      invoiceId,
      catalogItemId,
      description,
      quantity,
      unitPrice,
      unit,
      taxRate,
      discountPercent,
      discountAmount,
      lineTotal,
      sortOrder,
      createdAt,
    ]);
  }
}
