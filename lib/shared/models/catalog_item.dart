// TODO: No catalog_items table in Supabase yet. This is a local-only model for now.

class CatalogItem {
  final String id;
  final String companyId;
  final String itemType;
  final String name;
  final String? description;
  final double unitPrice;
  final String? unit;
  final double? defaultTaxRate;
  final String? sku;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CatalogItem({
    required this.id,
    required this.companyId,
    this.itemType = 'product',
    required this.name,
    this.description,
    required this.unitPrice,
    this.unit,
    this.defaultTaxRate,
    this.sku,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CatalogItem.fromJson(Map<String, dynamic> json) {
    return CatalogItem(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      itemType: json['item_type'] as String? ?? 'product',
      name: json['name'] as String,
      description: json['description'] as String?,
      unitPrice: (json['unit_price'] as num).toDouble(),
      unit: json['unit'] as String?,
      defaultTaxRate: (json['default_tax_rate'] as num?)?.toDouble(),
      sku: json['sku'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'item_type': itemType,
      'name': name,
      'description': description,
      'unit_price': unitPrice,
      'unit': unit,
      'default_tax_rate': defaultTaxRate,
      'sku': sku,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  CatalogItem copyWith({
    String? id,
    String? companyId,
    String? itemType,
    String? name,
    String? description,
    double? unitPrice,
    String? unit,
    double? defaultTaxRate,
    String? sku,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CatalogItem(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      itemType: itemType ?? this.itemType,
      name: name ?? this.name,
      description: description ?? this.description,
      unitPrice: unitPrice ?? this.unitPrice,
      unit: unit ?? this.unit,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      sku: sku ?? this.sku,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'CatalogItem(id: $id, name: $name, itemType: $itemType, unitPrice: $unitPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CatalogItem &&
        other.id == id &&
        other.companyId == companyId &&
        other.itemType == itemType &&
        other.name == name &&
        other.description == description &&
        other.unitPrice == unitPrice &&
        other.unit == unit &&
        other.defaultTaxRate == defaultTaxRate &&
        other.sku == sku &&
        other.isActive == isActive &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      companyId,
      itemType,
      name,
      description,
      unitPrice,
      unit,
      defaultTaxRate,
      sku,
      isActive,
      createdAt,
      updatedAt,
    ]);
  }
}
