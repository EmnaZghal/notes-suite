import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<bool>>(
  (ref) => AuthNotifier(),
);

class AuthNotifier extends StateNotifier<AsyncValue<bool>> {
  final AuthService _authService = AuthService();

  AuthNotifier() : super(const AsyncData(false));

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final success = await _authService.login(email, password);
      state = AsyncData(success);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }

  Future<void> register(String email, String password) async {
    state = const AsyncLoading();
    try {
      final success = await _authService.register(email, password);
      state = AsyncData(success);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AsyncData(false);
  }
}
