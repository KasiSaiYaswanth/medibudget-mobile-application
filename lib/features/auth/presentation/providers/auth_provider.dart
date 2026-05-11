import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

/// Provider for SecureStorageService
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Provider for AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    SupabaseConfig.client,
    ref.watch(secureStorageProvider),
  );
});

/// Stream of auth state changes
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Auth State enum for more complex routing
enum AuthStatus { authenticated, unauthenticated, mfaRequired, unverified, loading }

/// Auth state wrapper
class AuthState {
  final UserEntity? user;
  final AuthStatus status;
  final String? errorMessage;

  AuthState({this.user, this.status = AuthStatus.loading, this.errorMessage});

  AuthState copyWith({UserEntity? user, AuthStatus? status, String? errorMessage}) {
    return AuthState(
      user: user ?? this.user,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Notifier for Login/Signup state with production-grade status handling
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final SecureStorageService _secureStorage;

  AuthNotifier(this._repository, this._secureStorage) : super(AuthState(status: AuthStatus.loading)) {
    _init();
    _listenToAuthState();
  }

  void _listenToAuthState() {
    _repository.authStateChanges().listen((user) {
      if (user != null) {
        state = state.copyWith(user: user, status: AuthStatus.authenticated);
      } else {
        state = state.copyWith(user: null, status: AuthStatus.unauthenticated);
      }
    });
  }

  Future<void> _init() async {
    final user = await _repository.getCurrentUser();
    if (user != null) {
      state = AuthState(user: user, status: AuthStatus.authenticated);
    } else {
      state = AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final user = await _repository.login(email, password);
      // Check if MFA is required (Supabase throws specific error or user flag)
      state = AuthState(user: user, status: AuthStatus.authenticated);
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: e.toString());
    }
  }

  Future<void> signInWithGoogle() async {
    // Browser OAuth is fire-and-forget: signInWithOAuth opens the system
    // browser and returns immediately. We keep the loading state visible so
    // the user sees feedback while the browser is open. The actual session
    // arrives via onAuthStateChange deep-link callback — _init() then picks
    // it up and updates state to authenticated automatically.
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      await _repository.signInWithGoogle();
      // Don't change state here — session will arrive via stream callback.
      // If user cancels the browser, reset to unauthenticated after a delay.
      await Future.delayed(const Duration(seconds: 1));
      if (state.status == AuthStatus.loading) {
        // Still loading = user cancelled or browser closed without completing
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: e.toString());
    }
  }

  /// Called when app resumes from OAuth browser redirect.
  /// Re-checks the current session — Supabase will have stored it via deep link.
  Future<void> handleOAuthCallback() async {
    await _init();
  }

  Future<void> signup(String email, String password, String fullName) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final user = await _repository.signup(email, password, {'full_name': fullName});
      
      // If Supabase is configured with "Confirm Email" = ON, the session might be null.
      // We check if we have a user but if they are verified.
      if (user != null) {
        state = AuthState(user: user, status: AuthStatus.authenticated);
      } else {
        // If user is null but no error, it usually means email confirmation is sent.
        state = state.copyWith(status: AuthStatus.unverified);
      }
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: e.toString());
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    await _secureStorage.clearAll();
    state = AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> deleteAccount() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _repository.deleteAccount();
      state = AuthState(status: AuthStatus.unauthenticated);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> enableBiometric(bool enabled) async {
    await _secureStorage.setBiometricEnabled(enabled);
    if (state.user != null) {
      state = state.copyWith(
        user: UserEntity(
          id: state.user!.id,
          email: state.user!.email,
          fullName: state.user!.fullName,
          phone: state.user!.phone,
          avatarUrl: state.user!.avatarUrl,
          locality: state.user!.locality,
          mfaEnabled: state.user!.mfaEnabled,
          biometricEnabled: enabled,
        ),
      );
    }
  }

  Future<void> updatePassword(String newPassword) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _repository.updatePassword(newPassword);
      state = state.copyWith(status: AuthStatus.authenticated);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.authenticated, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> refreshSession() async {
    await _init();
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});
