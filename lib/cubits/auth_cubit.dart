import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/api_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final ApiService api;

  AuthCubit(this.api) : super(const AuthState(isChecking: true));

  Future<void> checkLogin() async {
    final token = await api.getToken();
    if (token == null || token.isEmpty) {
      emit(const AuthState());
      return;
    }

    final savedUser = await api.db.getSessionUser();
    if (savedUser == null) {
      await api.clearLocalAuth();
      emit(const AuthState());
      return;
    }

    emit(AuthState(user: savedUser));
    try {
      final user = await api.getMe();
      if (await api.getToken() != token) return;
      await api.db.updateSessionUser(user);
      emit(AuthState(user: user));
    } on ApiException catch (e) {
      if (await api.getToken() != token) return;
      if (e.statusCode == 401) {
        await api.clearLocalAuth();
        emit(AuthState(message: e.message, isError: true));
      } else {
        emit(AuthState(user: savedUser));
      }
    }
  }

  Future<bool> login(String email, String password) async {
    emit(const AuthState(isLoading: true));
    try {
      final user = await api.login(email, password);
      emit(
        AuthState(
          user: user,
          message: 'Login berhasil. Selamat datang, ${user.name}!',
        ),
      );
      return true;
    } on ApiException catch (e) {
      emit(AuthState(message: e.message, isError: true));
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(const AuthState(isLoading: true));
    try {
      await api.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      emit(const AuthState(message: 'Registrasi berhasil, silakan login.'));
      return true;
    } on ApiException catch (e) {
      emit(AuthState(message: e.message, isError: true));
      return false;
    }
  }

  Future<void> logout() async {
    emit(AuthState(user: state.user, isLoading: true));
    try {
      await api.logout();
    } on ApiException {
      emit(const AuthState(message: 'Sesi lokal berhasil dihapus.'));
      return;
    }
    emit(const AuthState(message: 'Logout berhasil.'));
  }

  Future<void> forceLogout([String? reason]) async {
    if (!state.isLoggedIn && !state.isChecking) return;
    await api.clearLocalAuth();
    emit(
      AuthState(
        message: reason ?? 'Sesi login habis, silakan login ulang.',
        isError: true,
      ),
    );
  }
}
