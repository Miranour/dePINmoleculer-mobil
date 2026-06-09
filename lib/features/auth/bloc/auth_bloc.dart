import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoggedIn>(_onLoggedIn);
    on<RegisterRequested>(_onRegisterRequested);
    on<OAuthLoggedIn>(_onOAuthLoggedIn);
    on<LoggedOut>(_onLoggedOut);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    try {
      final hasToken = await authRepository.hasToken();
      if (hasToken) {
        final profile = await authRepository.getUserProfile();
        final userMap = profile['user'] ?? profile; // Profil objesi direkt gelebilir veya user içinde olabilir
        final bool isVerified = userMap['is_verified'] ?? false;
        final String? role = userMap['role'];
        emit(AuthAuthenticated(isVerified: isVerified, role: role));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoggedIn(LoggedIn event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final data = await authRepository.loginWithEmail(event.email, event.password);
      final userMap = data['user'] ?? {};
      final bool isVerified = userMap['is_verified'] ?? false;
      final String? role = userMap['role'];
      emit(AuthAuthenticated(isVerified: isVerified, role: role));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onRegisterRequested(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final success = await authRepository.registerWithEmail(event.email, event.password);
      if (success) {
        emit(AuthRegisterSuccess());
        // Kayıt başarılı olduktan sonra Login ekranında kalmasını sağlamak için state'i Initial veya Unauthenticated'a çekiyoruz
        emit(AuthUnauthenticated());
      } else {
        emit(AuthFailure(error: 'Kayıt başarısız oldu.'));
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onOAuthLoggedIn(OAuthLoggedIn event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final data = await authRepository.loginWithOAuth(event.provider);
      final userMap = data['user'] ?? {};
      final bool isVerified = userMap['is_verified'] ?? false;
      final String? role = userMap['role'];
      emit(AuthAuthenticated(isVerified: isVerified, role: role));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoggedOut(LoggedOut event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await authRepository.logout();
    emit(AuthUnauthenticated());
  }
}
