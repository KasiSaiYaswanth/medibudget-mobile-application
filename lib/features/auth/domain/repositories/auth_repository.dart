import '../entities/user_entity.dart';

/// MediBudget — Auth Repository Interface
abstract class AuthRepository {
  Future<UserEntity?> login(String email, String password);
  Future<UserEntity?> signup(String email, String password, Map<String, dynamic> metadata);
  Future<UserEntity?> signInWithGoogle();
  Future<void> logout();
  Future<void> resetPassword(String email);
  Future<void> updatePassword(String newPassword);
  Future<UserEntity?> getCurrentUser();
  Stream<UserEntity?> authStateChanges();
  
  // MFA & Security
  Future<void> verifyOTP(String token, {String? email});
  Future<String> enrollMFA();
  Future<void> verifyMFA(String code, String factorId);
  Future<void> deleteAccount();
}
