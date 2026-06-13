import 'client.dart';

/// Type de document secondaire géré de façon unifiée.
class DocumentKind {
  static const deliveryNote = 'delivery_note'; // Bon de livraison (BL)
  static const purchaseOrder = 'purchase_order'; // Bon de commande (BC)

  /// Libellé singulier.
  static String label(String kind) => switch (kind) {
        deliveryNote => 'Bon de livraison',
        purchaseOrder => 'Bon de commande',
        _ => 'Document',
      };

  /// Libellé pluriel.
  static String labelPlural(String kind) => switch (kind) {
        deliveryNote => 'Bons de livraison',
        purchaseOrder => 'Bons de commande',
        _ => 'Documents',
      };

  /// Titre pour le PDF (en capitales).
  static String pdfTitle(String kind) => switch (kind) {
        deliveryNote => 'BON DE LIVRAISON',
        purchaseOrder => 'BON DE COMMANDE',
        _ => 'DOCUMENT',
      };

  /// Segment d'URL.
  static String path(String kind) => switch (kind) {
        deliveryNote => 'delivery-notes',
        purchaseOrder => 'purchase-orders',
        _ => 'documents',
      };

  static String fromPath(String path) => switch (path) {
        'delivery-notes' => deliveryNote,
        'purchase-orders' => purchaseOrder,
        _ => deliveryNote,
      };
}

/// Ligne d'un [BusinessDocument] (structure identique aux lignes de devis).
class DocumentItem {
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

  const DocumentItem({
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
  });

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    return DocumentItem(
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
    );
  }
}

/// Document secondaire (bon de livraison / bon de commande).
class BusinessDocument {
  final String id;
  final String companyId;
  final String clientId;
  final String kind;
  final String documentNumber;
  final String status;
  final DateTime issueDate;
  final DateTime? dueDate;
  final double subtotal;
  final double totalTax;
  final double totalDiscount;
  final double totalAmount;
  final double globalDiscountPercent;
  final double globalDiscountAmount;
  final String? notes;
  final String? terms;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  final Client? client;
  final List<DocumentItem> items;

  const BusinessDocument({
    required this.id,
    required this.companyId,
    required this.clientId,
    required this.kind,
    required this.documentNumber,
    this.status = 'draft',
    required this.issueDate,
    this.dueDate,
    this.subtotal = 0,
    this.totalTax = 0,
    this.totalDiscount = 0,
    this.totalAmount = 0,
    this.globalDiscountPercent = 0,
    this.globalDiscountAmount = 0,
    this.notes,
    this.terms,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.client,
    this.items = const [],
  });

  factory BusinessDocument.fromJson(Map<String, dynamic> json) {
    return BusinessDocument(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      clientId: json['client_id'] as String,
      kind: json['kind'] as String,
      documentNumber: json['document_number'] as String,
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
      notes: json['notes'] as String?,
      terms: json['terms'] as String?,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      client: json['clients'] != null
          ? Client.fromJson(json['clients'] as Map<String, dynamic>)
          : null,
      items: json['document_items'] != null
          ? (json['document_items'] as List)
              .map((e) => DocumentItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }
}
