import '../models/lowongan.dart';

class LowonganState {
  final List<Lowongan> items;
  final bool isLoading;
  final bool isSaving;
  final bool isSyncing;
  final bool isOffline;
  final DateTime? lastSync;
  final String searchQuery;
  final String? errorText;
  final String? message;
  final bool isError;

  const LowonganState({
    this.items = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.isSyncing = false,
    this.isOffline = false,
    this.lastSync,
    this.searchQuery = '',
    this.errorText,
    this.message,
    this.isError = false,
  });

  LowonganState copyWith({
    List<Lowongan>? items,
    bool isLoading = false,
    bool isSaving = false,
    bool isSyncing = false,
    bool? isOffline,
    DateTime? lastSync,
    String? searchQuery,
    String? errorText,
    String? message,
    bool isError = false,
  }) {
    return LowonganState(
      items: items ?? this.items,
      isLoading: isLoading,
      isSaving: isSaving,
      isSyncing: isSyncing,
      isOffline: isOffline ?? this.isOffline,
      lastSync: lastSync ?? this.lastSync,
      searchQuery: searchQuery ?? this.searchQuery,
      errorText: errorText,
      message: message,
      isError: isError,
    );
  }
}
