import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:facturier_pro/core/constants/supabase_constants.dart';
import 'package:facturier_pro/shared/models/client.dart';

// ── State ──────────────────────────────────────────────────────────────────

class ClientsState {
  final bool isLoading;
  final String? error;
  final List<Client> clients;
  final String searchQuery;
  final bool? filterActive; // null = all, true = active, false = inactive

  const ClientsState({
    this.isLoading = false,
    this.error,
    this.clients = const [],
    this.searchQuery = '',
    this.filterActive,
  });

  /// Clients filtered by search query and active status.
  List<Client> get filteredClients {
    var result = clients;

    // Filter by active status
    if (filterActive != null) {
      result = result.where((c) => c.isActive == filterActive).toList();
    }

    // Filter by search query
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((c) {
        return c.name.toLowerCase().contains(query) ||
            (c.email?.toLowerCase().contains(query) ?? false) ||
            (c.phone?.toLowerCase().contains(query) ?? false) ||
            (c.city?.toLowerCase().contains(query) ?? false) ||
            (c.contactName?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return result;
  }

  ClientsState copyWith({
    bool? isLoading,
    String? error,
    List<Client>? clients,
    String? searchQuery,
    bool? filterActive,
    bool clearError = false,
    bool clearFilter = false,
  }) {
    return ClientsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      clients: clients ?? this.clients,
      searchQuery: searchQuery ?? this.searchQuery,
      filterActive: clearFilter ? null : (filterActive ?? this.filterActive),
    );
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────

class ClientsNotifier extends StateNotifier<ClientsState> {
  ClientsNotifier() : super(const ClientsState()) {
    loadClients();
  }

  static final _supabase = Supabase.instance.client;

  // ── Load ────────────────────────────────────────────────────────────────

  Future<void> loadClients() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Utilisateur non connecté.',
        );
        return;
      }

      final response = await _supabase
          .from(SupabaseConstants.clientsTable)
          .select()
          .order('name', ascending: true);

      final clients =
          (response as List).map((json) => Client.fromJson(json)).toList();

      state = state.copyWith(isLoading: false, clients: clients);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de charger les clients. Veuillez réessayer.',
      );
    }
  }

  // ── Create ──────────────────────────────────────────────────────────────

  Future<Client?> createClient(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.clientsTable)
          .insert(data)
          .select()
          .single();

      final client = Client.fromJson(response);
      state = state.copyWith(
        isLoading: false,
        clients: [...state.clients, client]..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
      );
      return client;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de créer le client. Veuillez réessayer.',
      );
      return null;
    }
  }

  // ── Update ──────────────────────────────────────────────────────────────

  Future<Client?> updateClient(String clientId, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _supabase
          .from(SupabaseConstants.clientsTable)
          .update(data)
          .eq('id', clientId)
          .select()
          .single();

      final updated = Client.fromJson(response);
      final clients = state.clients.map((c) {
        return c.id == clientId ? updated : c;
      }).toList();

      state = state.copyWith(isLoading: false, clients: clients);
      return updated;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de mettre à jour le client. Veuillez réessayer.',
      );
      return null;
    }
  }

  // ── Delete ──────────────────────────────────────────────────────────────

  Future<bool> deleteClient(String clientId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _supabase
          .from(SupabaseConstants.clientsTable)
          .delete()
          .eq('id', clientId);

      final clients = state.clients.where((c) => c.id != clientId).toList();
      state = state.copyWith(isLoading: false, clients: clients);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de supprimer le client. Veuillez réessayer.',
      );
      return false;
    }
  }

  // ── Toggle Active ───────────────────────────────────────────────────────

  Future<void> toggleActive(String clientId, bool isActive) async {
    await updateClient(clientId, {
      'is_active': isActive,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // ── Search / Filter ─────────────────────────────────────────────────────

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterActive(bool? active) {
    if (active == state.filterActive) {
      state = state.copyWith(clearFilter: true);
    } else {
      state = state.copyWith(filterActive: active);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  // ── Get Single ──────────────────────────────────────────────────────────

  Client? getClientById(String id) {
    try {
      return state.clients.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final clientsProvider =
    StateNotifierProvider<ClientsNotifier, ClientsState>((ref) {
  return ClientsNotifier();
});

/// Convenience provider to fetch a single client by ID.
final clientByIdProvider = Provider.family<Client?, String>((ref, id) {
  return ref.watch(clientsProvider).clients.cast<Client?>().firstWhere(
        (c) => c?.id == id,
        orElse: () => null,
      );
});

/// Provider that fetches a single client from Supabase (for detail screen).
final clientDetailProvider =
    FutureProvider.family<Client, String>((ref, clientId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.clientsTable)
      .select()
      .eq('id', clientId)
      .single();
  return Client.fromJson(response);
});

/// Provider that fetches invoices for a specific client.
final clientInvoicesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, clientId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.invoicesTable)
      .select()
      .eq('client_id', clientId)
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(response);
});

/// Provider that fetches quotes for a specific client.
final clientQuotesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, clientId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from(SupabaseConstants.quotesTable)
      .select()
      .eq('client_id', clientId)
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(response);
});
