import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/services/secure_storage_service.dart';

/// MediBudget — Auth Repository Implementation using Supabase
class AuthRepositoryImpl implements AuthRepository {
  final supabase.SupabaseClient _client;
  final SecureStorageService _secureStorage;

  AuthRepositoryImpl(this._client, this._secureStorage);

  Future<UserEntity> _mapToEntity(supabase.User user) async {
    final mfaEnabled = await _secureStorage.isMfaEnabled();
    final bioEnabled = await _secureStorage.isBiometricEnabled();
    
    return UserEntity(
      id: user.id,
      email: user.email ?? '',
      fullName: user.userMetadata?['full_name'] ?? 'User',
      phone: user.phone,
      avatarUrl: user.userMetadata?['avatar_url'],
      locality: user.userMetadata?['locality'],
      mfaEnabled: mfaEnabled,
      biometricEnabled: bioEnabled,
    );
  }

  @override
  Future<UserEntity?> login(String email, String password) async {
    final response = await _client.auth.signInWithPassword(email: email, password: password);
    return response.user != null ? await _mapToEntity(response.user!) : null;
  }

  @override
  Future<UserEntity?> signup(String email, String password, Map<String, dynamic> metadata) async {
    final response = await _client.auth.signUp(email: email, password: password, data: metadata);
    return response.user != null ? await _mapToEntity(response.user!) : null;
  }

  @override
  Future<UserEntity?> signInWithGoogle() async {
    // Use Supabase browser OAuth — opens system browser for Google login.
    // This bypasses all native google_sign_in SDK issues (ApiException 10,
    // package name mismatch, SHA-1 requirements) entirely.
    // The redirect URI must match the intent-filter in AndroidManifest.xml.
    await _client.auth.signInWithOAuth(
      supabase.OAuthProvider.google,
      redirectTo: 'com.medibudget.mobile://login-callback/',
      authScreenLaunchMode: supabase.LaunchMode.externalApplication,
    );
    // The actual session is delivered via the deep-link callback handled by
    // Supabase's onAuthStateChange listener (authStateChanges stream).
    // We return null here — the AuthNotifier listens to onAuthStateChange
    // and will update state automatically when the session arrives.
    return null;
  }


  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  @override
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    await _client.auth.updateUser(supabase.UserAttributes(password: newPassword));
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    return user != null ? await _mapToEntity(user) : null;
  }

  @override
  Stream<UserEntity?> authStateChanges() {
    return _client.auth.onAuthStateChange.asyncMap((data) async {
      final user = data.session?.user;
      return user != null ? await _mapToEntity(user) : null;
    });
  }

  @override
  Future<void> verifyOTP(String token, {String? email}) async {
    if (email != null) {
      // Verifying email based OTP (Login or Recovery)
      await _client.auth.verifyOTP(
        token: token,
        type: supabase.OtpType.email,
        email: email,
      );
    } else {
      // Verifying a session/signup OTP
      await _client.auth.verifyOTP(
        token: token,
        type: supabase.OtpType.signup,
        email: _client.auth.currentUser?.email,
      );
    }
  }

  @override
  Future<String> enrollMFA() async {
    final res = await _client.auth.mfa.enroll(factorType: supabase.FactorType.totp);
    return res.totp?.uri ?? '';
  }

  @override
  Future<void> verifyMFA(String code, String factorId) async {
    await _client.auth.mfa.challengeAndVerify(
      factorId: factorId,
      code: code,
    );
  }

  @override
  Future<void> deleteAccount() async {
    // SECURITY NOTE: Deleting a user requires elevated permissions.
    // This RPC must be defined in your Supabase SQL editor to handle data cleanup (GDPR/Compliance).
    // Example:
    // create or replace function delete_user_data() returns void as $$
    // begin
    //   delete from auth.users where id = auth.uid();
    // end;
    // $$ language plv8; -- or plpgsql
    try {
      await _client.rpc('delete_user_data');
    } catch (e) {
      // Fallback: just sign out if RPC fails (allows user to leave app)
    }
    await _client.auth.signOut();
    await _secureStorage.clearAll();
  }
}
