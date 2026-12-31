import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/lamaran.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import '../services/local_db.dart';
import 'lamaran_state.dart';

class LamaranCubit extends Cubit<LamaranState> {
  final ApiService api;
  final LocalDb db;

  LamaranCubit(this.api, this.db) : super(const LamaranState());

  Future<void> loadLamaran() async {
    final cached = await db.getLamaranList();
    final lastSync = await db.getLastSync();

    emit(
      state.copyWith(
        items: cached,
        lastSync: lastSync,
        isLoading: cached.isEmpty,
      ),
    );

    await syncLamaran();
  }

  Future<void> syncLamaran({bool notify = false}) async {
    if (state.isSyncing) return;

    final token = await api.getToken();
    if (token == null || token.isEmpty) {
      emit(const LamaranState());
      return;
    }

    emit(state.copyWith(isSyncing: true, isLoading: state.isLoading));

    try {
      final items = await api.getLamaranList();
      final now = DateTime.now();

      await db.replaceLamaran(items);
      await db.saveLastSync(now);

      emit(
        state.copyWith(
          items: items,
          isOffline: false,
          lastSync: now,
          message: notify ? 'Data lamaran berhasil disinkronkan.' : null,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isOffline: e.isNetwork,
          errorText: state.items.isEmpty ? e.message : null,
        ),
      );
    }
  }

  Future<bool> createLamaran({
    required int lowonganId,
    required String deskripsiLamaran,
    UploadFile? cv,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final created = await api.createLamaran(
        lowonganId: lowonganId,
        deskripsiLamaran: deskripsiLamaran,
        cv: cv,
      );
      await db.saveLamaran(created);
      emit(
        state.copyWith(
          items: [created, ...state.items],
          isOffline: false,
          message: 'Lamaran berhasil dikirim.',
        ),
      );
      return true;
    } on ApiException catch (e) {
      _emitMutationError(e);
      return false;
    }
  }

  Future<bool> updateLamaran(
    int id, {
    required int lowonganId,
    required String deskripsiLamaran,
    UploadFile? cv,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final updated = await api.updateLamaran(
        id,
        lowonganId: lowonganId,
        deskripsiLamaran: deskripsiLamaran,
        cv: cv,
      );
      await db.saveLamaran(updated);
      emit(
        state.copyWith(
          items: _replaceItem(updated),
          isOffline: false,
          message: 'Lamaran berhasil diperbarui.',
        ),
      );
      return true;
    } on ApiException catch (e) {
      _emitMutationError(e);
      return false;
    }
  }

  Future<bool> deleteLamaran(int id) async {
    emit(state.copyWith(isSaving: true));
    try {
      await api.deleteLamaran(id);
      await db.deleteLamaran(id);
      emit(
        state.copyWith(
          items: state.items.where((item) => item.id != id).toList(),
          isOffline: false,
          message: 'Lamaran berhasil dihapus.',
        ),
      );
      return true;
    } on ApiException catch (e) {
      _emitMutationError(e);
      return false;
    }
  }

  Future<void> clearLocal() async {
    await db.clearLamaran();
    emit(const LamaranState());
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

  List<Lamaran> _replaceItem(Lamaran updated) {
    return state.items.map((e) => e.id == updated.id ? updated : e).toList();
  }
}
