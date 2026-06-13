import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/core/errors/error_translator.dart';
import 'package:facturier_pro/core/utils/calculation_utils.dart';
import 'package:facturier_pro/features/documents/data/documents_repository.dart';
import 'package:facturier_pro/shared/models/business_document.dart';
import 'package:facturier_pro/shared/models/catalog_item.dart';
import 'package:facturier_pro/shared/widgets/line_items_editor.dart';

// ══════════════════════════════════════════════════════════════════════════
// List
// ══════════════════════════════════════════════════════════════════════════

class DocumentsListState {
  final bool isLoading;
  final String? error;
  final List<BusinessDocument> documents;
  final String searchQuery;

  const DocumentsListState({
    this.isLoading = false,
    this.error,
    this.documents = const [],
    this.searchQuery = '',
  });

  List<BusinessDocument> get filtered {
    if (searchQuery.isEmpty) return documents;
    final q = searchQuery.toLowerCase();
    return documents.where((d) {
      return d.documentNumber.toLowerCase().contains(q) ||
          (d.client?.name.toLowerCase().contains(q) ?? false) ||
          (d.notes?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  DocumentsListState copyWith({
    bool? isLoading,
    String? error,
    List<BusinessDocument>? documents,
    String? searchQuery,
    bool clearError = false,
  }) {
    return DocumentsListState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      documents: documents ?? this.documents,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class DocumentsListNotifier extends StateNotifier<DocumentsListState> {
  DocumentsListNotifier(this.kind, this._repo)
      : super(const DocumentsListState()) {
    load();
  }

  final String kind;
  final DocumentsRepository _repo;
  static final _supabase = Supabase.instance.client;

  Future<String?> _companyId() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;
    final profile = await _supabase
        .from('profiles')
        .select('company_id')
        .eq('id', userId)
        .single();
    return profile['company_id'] as String?;
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final companyId = await _companyId();
      if (companyId == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Aucune entreprise active.',
        );
        return;
      }
      final docs = await _repo.getAll(companyId, kind: kind);
      state = state.copyWith(isLoading: false, documents: docs);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger les documents'),
      );
    }
  }

  Future<bool> updateStatus(String id, String status) async {
    try {
      await _repo.updateStatus(id, status);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: friendlyError(e, 'mettre à jour le statut'));
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _repo.delete(id);
      state = state.copyWith(
        documents: state.documents.where((d) => d.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: friendlyError(e, 'supprimer le document'));
      return false;
    }
  }

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);
}

// ══════════════════════════════════════════════════════════════════════════
// Form
// ══════════════════════════════════════════════════════════════════════════

class DocumentFormState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? clientId;
  final DateTime issueDate;
  final DateTime dueDate;
  final List<EditableLineItem> lineItems;
  final double globalDiscountPercent;
  final double globalDiscountAmount;
  final String? notes;
  final String? terms;
  final DocumentTotals totals;

  const DocumentFormState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.clientId,
    required this.issueDate,
    required this.dueDate,
    this.lineItems = const [],
    this.globalDiscountPercent = 0,
    this.globalDiscountAmount = 0,
    this.notes,
    this.terms,
    this.totals = const DocumentTotals(
      subtotal: 0,
      totalTax: 0,
      totalDiscount: 0,
      globalDiscountAmount: 0,
      grandTotal: 0,
      depositAmount: 0,
      amountPaid: 0,
      amountDue: 0,
      taxBreakdown: {},
    ),
  });

  DocumentFormState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? clientId,
    DateTime? issueDate,
    DateTime? dueDate,
    List<EditableLineItem>? lineItems,
    double? globalDiscountPercent,
    double? globalDiscountAmount,
    String? notes,
    String? terms,
    DocumentTotals? totals,
    bool clearError = false,
    bool clearClient = false,
  }) {
    return DocumentFormState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      clientId: clearClient ? null : (clientId ?? this.clientId),
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      lineItems: lineItems ?? this.lineItems,
      globalDiscountPercent:
          globalDiscountPercent ?? this.globalDiscountPercent,
      globalDiscountAmount: globalDiscountAmount ?? this.globalDiscountAmount,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      totals: totals ?? this.totals,
    );
  }
}

class DocumentFormNotifier extends StateNotifier<DocumentFormState> {
  DocumentFormNotifier({
    required this.kind,
    this.documentId,
    DocumentsRepository? repo,
  })  : _repo = repo ?? DocumentsRepository(),
        super(DocumentFormState(
          issueDate: DateTime.now(),
          dueDate: DateTime.now().add(const Duration(days: 7)),
          lineItems: documentId != null ? [] : [EditableLineItem()],
          isLoading: documentId != null,
        )) {
    if (documentId != null) _load();
  }

  final String kind;
  final String? documentId;
  final DocumentsRepository _repo;
  static final _supabase = Supabase.instance.client;

  bool get isEditing => documentId != null;

  Future<void> _load() async {
    try {
      final doc = await _repo.getById(documentId!);
      final items = doc.items.map((item) {
        return EditableLineItem(
          catalogItemId: item.catalogItemId,
          description: item.description,
          quantity: item.quantity,
          unit: item.unit,
          unitPrice: item.unitPrice,
          taxRate: item.taxRate,
          discountPercent: item.discountPercent,
        );
      }).toList();

      state = DocumentFormState(
        isLoading: false,
        clientId: doc.clientId,
        issueDate: doc.issueDate,
        dueDate: doc.dueDate ?? DateTime.now().add(const Duration(days: 7)),
        lineItems: items.isEmpty ? [EditableLineItem()] : items,
        globalDiscountPercent: doc.globalDiscountPercent,
        globalDiscountAmount: doc.globalDiscountAmount,
        notes: doc.notes,
        terms: doc.terms,
      );
      recalculateTotals();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: friendlyError(e, 'charger le document'),
      );
    }
  }

  void setClientId(String? clientId) {
    if (clientId == null) {
      state = state.copyWith(clearClient: true);
    } else {
      state = state.copyWith(clientId: clientId);
    }
  }

  void setIssueDate(DateTime date) => state = state.copyWith(issueDate: date);
  void setDueDate(DateTime date) => state = state.copyWith(dueDate: date);
  void setNotes(String? notes) => state = state.copyWith(notes: notes);
  void setTerms(String? terms) => state = state.copyWith(terms: terms);

  void setGlobalDiscountPercent(double percent) {
    state = state.copyWith(globalDiscountPercent: percent);
    recalculateTotals();
  }

  void setGlobalDiscountAmount(double amount) {
    state = state.copyWith(globalDiscountAmount: amount);
    recalculateTotals();
  }

  void updateLineItems(List<EditableLineItem> items) {
    state = state.copyWith(lineItems: items);
    recalculateTotals();
  }

  void applyCatalogItem(int index, CatalogItem catalogItem) {
    if (index < 0 || index >= state.lineItems.length) return;
    final item = state.lineItems[index];
    item.catalogItemId = catalogItem.id;
    item.description = catalogItem.description ?? catalogItem.name;
    item.unitPrice = catalogItem.unitPrice;
    item.taxRate = catalogItem.defaultTaxRate ?? 19.25;
    item.unit = catalogItem.unit;

    item.descriptionController.text = item.description;
    item.unitPriceController.text = item.unitPrice.toString();
    item.taxRateController.text = item.taxRate.toString();

    state = state.copyWith(lineItems: [...state.lineItems]);
    recalculateTotals();
  }

  void recalculateTotals() {
    final lines = state.lineItems
        .map((item) => LineInput(
              quantity: item.quantity,
              unitPrice: item.unitPrice,
              taxRate: item.taxRate,
              discountPercent: item.discountPercent,
            ))
        .toList();

    final totals = CalculationUtils.calculateDocumentTotals(
      lines: lines,
      globalDiscountPercent: state.globalDiscountPercent,
      globalDiscountAmount: state.globalDiscountAmount,
      depositAmount: 0,
    );
    state = state.copyWith(totals: totals);
  }

  Future<String?> save({bool asDraft = true}) async {
    if (state.clientId == null || state.clientId!.isEmpty) {
      state = state.copyWith(error: 'Veuillez sélectionner un client.');
      return null;
    }

    for (final item in state.lineItems) {
      item.description = item.descriptionController.text;
      item.quantity =
          double.tryParse(item.quantityController.text.replaceAll(',', '.')) ??
              item.quantity;
      item.unitPrice =
          double.tryParse(item.unitPriceController.text.replaceAll(',', '.')) ??
              item.unitPrice;
      item.taxRate =
          double.tryParse(item.taxRateController.text.replaceAll(',', '.')) ??
              item.taxRate;
      item.discountPercent =
          double.tryParse(item.discountController.text.replaceAll(',', '.')) ??
              item.discountPercent;
    }

    final validLines = state.lineItems
        .where((item) => item.description.trim().isNotEmpty)
        .toList();
    if (validLines.isEmpty) {
      state = state.copyWith(error: 'Veuillez ajouter au moins une ligne.');
      return null;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final totals = state.totals;
      final totalsMap = <String, dynamic>{
        'subtotal': totals.subtotal,
        'total_tax': totals.totalTax,
        'total_discount': totals.totalDiscount,
        'total_amount': totals.grandTotal,
      };
      final itemsData = _buildItems(validLines);
      final status = asDraft ? 'draft' : 'sent';

      if (isEditing) {
        await _repo.update(
          id: documentId!,
          clientId: state.clientId!,
          status: status,
          issueDate: state.issueDate,
          dueDate: state.dueDate,
          totals: totalsMap,
          items: itemsData,
          globalDiscountPercent: state.globalDiscountPercent,
          globalDiscountAmount: state.globalDiscountAmount,
          notes: state.notes,
          terms: state.terms,
        );
        state = state.copyWith(isSaving: false);
        return documentId;
      } else {
        final userId = _supabase.auth.currentUser?.id;
        final profile = await _supabase
            .from('profiles')
            .select('company_id')
            .eq('id', userId!)
            .single();
        final companyId = profile['company_id'] as String?;
        if (companyId == null) {
          state = state.copyWith(
            isSaving: false,
            error: 'Aucune entreprise active.',
          );
          return null;
        }

        final doc = await _repo.create(
          companyId: companyId,
          clientId: state.clientId!,
          kind: kind,
          status: status,
          issueDate: state.issueDate,
          dueDate: state.dueDate,
          totals: totalsMap,
          items: itemsData,
          globalDiscountPercent: state.globalDiscountPercent,
          globalDiscountAmount: state.globalDiscountAmount,
          notes: state.notes,
          terms: state.terms,
        );
        state = state.copyWith(isSaving: false);
        return doc.id;
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: friendlyError(e, 'enregistrer le document'),
      );
      return null;
    }
  }

  List<Map<String, dynamic>> _buildItems(List<EditableLineItem> lines) {
    return lines.asMap().entries.map((entry) {
      final item = entry.value;
      final t = item.totals;
      return {
        'catalog_item_id': item.catalogItemId,
        'description': item.description,
        'quantity': item.quantity,
        'unit': item.unit,
        'unit_price': item.unitPrice,
        'tax_rate': item.taxRate,
        'discount_percent': item.discountPercent,
        'discount_amount': t.discountAmount,
        'line_total': t.totalAmount,
        'sort_order': entry.key,
      };
    }).toList();
  }

  void clearError() => state = state.copyWith(clearError: true);

  @override
  void dispose() {
    for (final item in state.lineItems) {
      item.dispose();
    }
    super.dispose();
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Providers
// ══════════════════════════════════════════════════════════════════════════

final documentsListProvider = StateNotifierProvider.family<
    DocumentsListNotifier, DocumentsListState, String>((ref, kind) {
  return DocumentsListNotifier(kind, DocumentsRepository());
});

/// Clé du formulaire : (kind, documentId?).
typedef DocumentFormKey = ({String kind, String? id});

final documentFormProvider = StateNotifierProvider.autoDispose.family<
    DocumentFormNotifier, DocumentFormState, DocumentFormKey>((ref, key) {
  return DocumentFormNotifier(kind: key.kind, documentId: key.id);
});

final documentDetailProvider =
    FutureProvider.family<BusinessDocument, String>((ref, id) async {
  return DocumentsRepository().getById(id);
});
