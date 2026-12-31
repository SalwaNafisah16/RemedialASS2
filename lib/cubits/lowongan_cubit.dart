import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/lowongan.dart';
import '../services/api_service.dart';
import '../services/local_db.dart';
import 'lowongan_state.dart';

class LowonganCubit extends Cubit<LowonganState> {
  final ApiService api;
  final LocalDb db;

  LowonganCubit(this.api, this.db) : super(const LowonganState());

  Future<void> loadLowongan({String? search}) async {
    final query = (search ?? state.searchQuery).trim();

    final cachedAll = await db.getLowonganList();
    final cached = _filterLocal(cachedAll, query);
    final lastSync = await db.getLastSync();

    emit(
      state.copyWith(
        items: cached,
        lastSync: lastSync,
        searchQuery: query,
        isLoading: cached.isEmpty,
      ),
    );

    await syncLowongan(search: query);
  }

  Future<void> searchLowongan(String query) async {
    await loadLowongan(search: query);
  }

  Future<void> syncLowongan({String? search, bool notify = false}) async {
    if (state.isSyncing) return;
    final query = (search ?? state.searchQuery).trim();

    emit(
      state.copyWith(
        isSyncing: true,
        isLoading: state.isLoading,
        searchQuery: query,
      ),
    );

    try {
      final items = await api.getLowonganList(search: query);
      final now = DateTime.now();

      if (query.isEmpty) {
        await db.replaceLowongan(items);
        await db.saveLastSync(now);
      }

      emit(
        state.copyWith(
          items: items,
          isOffline: false,
          lastSync: query.isEmpty ? now : state.lastSync,
          searchQuery: query,
          message: notify ? 'Data berhasil disinkronkan.' : null,
        ),
      );
    } on ApiException catch (e) {
      final cachedAll = await db.getLowonganList();
      final filtered = _filterLocal(cachedAll, query);
      emit(
        state.copyWith(
          items: filtered.isNotEmpty || query.isNotEmpty
              ? filtered
              : state.items,
          isOffline: e.isNetwork,
          searchQuery: query,
          errorText: cachedAll.isEmpty ? e.message : null,
        ),
      );
    }
  }

  Future<void> loadDetail(int id) async {
    try {
      final item = await api.getLowonganDetail(id);
      await db.saveLowongan(item);
      emit(state.copyWith(items: _replaceItem(item), isOffline: false));
    } on ApiException catch (e) {
      if (e.isNetwork) {
        final cached = await db.getLowongan(id);
        emit(
          state.copyWith(
            items: cached == null ? state.items : _replaceItem(cached),
            isOffline: true,
          ),
        );
        return;
      }
      if (e.statusCode == 404) {
        await db.deleteLowongan(id);
      }
      emit(state.copyWith(message: e.message, isError: true));
    }
  }

  Future<bool> createLowongan({
    required String posisi,
    required String perusahaan,
    required String lokasiKerja,
    String? deskripsi,
    int? gaji,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final created = await api.createLowongan(
        posisi: posisi,
        perusahaan: perusahaan,
        lokasiKerja: lokasiKerja,
        deskripsi: deskripsi,
        gaji: gaji,
      );
      await db.saveLowongan(created);
      emit(
        state.copyWith(
          items: [created, ...state.items],
          isOffline: false,
          message: 'Lowongan berhasil ditambahkan.',
        ),
      );
      return true;
    } on ApiException catch (e) {
      _emitMutationError(e);
      return false;
    }
  }

  Future<bool> updateLowongan(
    int id, {
    required String posisi,
    required String perusahaan,
    required String lokasiKerja,
    String? deskripsi,
    int? gaji,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final updated = await api.updateLowongan(
        id,
        posisi: posisi,
        perusahaan: perusahaan,
        lokasiKerja: lokasiKerja,
        deskripsi: deskripsi,
        gaji: gaji,
      );
      await db.saveLowongan(updated);
      emit(
        state.copyWith(
          items: _replaceItem(updated),
          isOffline: false,
          message: 'Lowongan berhasil diperbarui.',
        ),
      );
      return true;
    } on ApiException catch (e) {
      _emitMutationError(e);
      return false;
    }
  }

  Future<bool> deleteLowongan(int id) async {
    emit(state.copyWith(isSaving: true));
    try {
      await api.deleteLowongan(id);
      await db.deleteLowongan(id);
      emit(
        state.copyWith(
          items: state.items.where((item) => item.id != id).toList(),
          isOffline: false,
          message: 'Lowongan berhasil dihapus.',
        ),
      );
      return true;
    } on ApiException catch (e) {
      _emitMutationError(e);
      return false;
    }
  }

  void _emitMutationError(ApiException e) {
    emit(
      state.copyWith(
        isOffline: e.isNetwork ? true : null,
        message: e.isNetwork
            ? 'Perubahan hanya dapat dilakukan saat online.'
            : e.message,
        isError: true,
      ),
    );
  }

  List<Lowongan> _replaceItem(Lowongan updated) {
    final exists = state.items.any((e) => e.id == updated.id);
    if (!exists) return [updated, ...state.items];
    return state.items.map((e) => e.id == updated.id ? updated : e).toList();
  }

  List<Lowongan> _filterLocal(List<Lowongan> list, String query) {
    if (query.isEmpty) return list;
    final lower = query.toLowerCase();
    return list.where((item) => item.searchText.contains(lower)).toList();
  }
}
