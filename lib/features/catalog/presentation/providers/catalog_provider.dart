import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/shared/models/catalog_item.dart';

// ── State ──────────────────────────────────────────────────────────────────

class CatalogState {
  final bool isLoading;
  final String? error;
  final List<CatalogItem> items;
  final String searchQuery;
  final String? filterType; // null = all, 'product', 'service'

  const CatalogState({
    this.isLoading = false,
    this.error,
    this.items = const [],
    this.searchQuery = '',
    this.filterType,
  });

  /// Items filtered by search query and type.
  List<CatalogItem> get filteredItems {
    var result = items.where((i) => i.isActive).toList();

    // Filter by type
    if (filterType != null) {
      result = result.where((i) => i.itemType == filterType).toList();
    }

    // Filter by search query
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((i) {
        return i.name.toLowerCase().contains(query) ||
            (i.description?.toLowerCase().contains(query) ?? false) ||
            (i.sku?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return result;
  }

  CatalogState copyWith({
    bool? isLoading,
    String? error,
    List<CatalogItem>? items,
    String? searchQuery,
    String? filterType,
    bool clearError = false,
    bool clearFilter = false,
  }) {
    return CatalogState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      items: items ?? this.items,
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: clearFilter ? null : (filterType ?? this.filterType),
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────

class CatalogNotifier extends StateNotifier<CatalogState> {
  CatalogNotifier() : super(const CatalogState()) {
    loadItems();
  }

  static final _supabase = Supabase.instance.client;

  // ── Load ────────────────────────────────────────────────────────────────

  Future<void> loadItems() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.catalogItemsTable)
          .select()
          .eq('is_active', true)
          .order('name', ascending: true);

      final items =
          (response as List).map((json) => CatalogItem.fromJson(json)).toList();

      state = state.copyWith(isLoading: false, items: items);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de charger le catalogue. Veuillez réessayer.',
      );
    }
  }

  // ── Create ──────────────────────────────────────────────────────────────

  Future<CatalogItem?> createItem(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.catalogItemsTable)
          .insert(data)
          .select()
          .single();

      final item = CatalogItem.fromJson(response);
      state = state.copyWith(
        isLoading: false,
        items: [...state.items, item]..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
      );
      return item;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de créer l\'article. Veuillez réessayer.',
      );
      return null;
    }
  }

  // ── Update ──────────────────────────────────────────────────────────────

  Future<CatalogItem?> updateItem(
      String itemId, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.catalogItemsTable)
          .update(data)
          .eq('id', itemId)
          .select()
          .single();

      final updated = CatalogItem.fromJson(response);
      final items = state.items.map((i) {
        return i.id == itemId ? updated : i;
      }).toList();

      state = state.copyWith(isLoading: false, items: items);
      return updated;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de mettre à jour l\'article. Veuillez réessayer.',
      );
      return null;
    }
  }

  // ── Soft Delete ─────────────────────────────────────────────────────────

  Future<bool> deleteItem(String itemId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _supabase
          .from(SupabaseConstants.catalogItemsTable)
          .update({
            'is_active': false,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', itemId);

      final items = state.items.map((i) {
        return i.id == itemId ? i.copyWith(isActive: false) : i;
      }).toList();

      state = state.copyWith(isLoading: false, items: items);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de supprimer l\'article. Veuillez réessayer.',
      );
      return false;
    }
  }

  // ── Search / Filter ─────────────────────────────────────────────────────

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterType(String? type) {
    if (type == state.filterType) {
      state = state.copyWith(clearFilter: true);
    } else {
      state = state.copyWith(filterType: type);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  // ── Get Single ──────────────────────────────────────────────────────────

  CatalogItem? getItemById(String id) {
    try {
      return state.items.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final catalogProvider =
    StateNotifierProvider<CatalogNotifier, CatalogState>((ref) {
  return CatalogNotifier();
});

/// Convenience provider to fetch a single catalog item by ID.
final catalogItemByIdProvider =
    Provider.family<CatalogItem?, String>((ref, id) {
  return ref.watch(catalogProvider).items.cast<CatalogItem?>().firstWhere(
        (i) => i?.id == id,
        orElse: () => null,
      );
});

/// Provider that fetches a single catalog item from Supabase.
final catalogItemDetailProvider =
    FutureProvider.family<CatalogItem, String>((ref, itemId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.catalogItemsTable)
      .select()
      .eq('id', itemId)
      .single();
  return CatalogItem.fromJson(response);
});
