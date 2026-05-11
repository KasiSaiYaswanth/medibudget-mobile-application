import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../domain/entities/user_entity.dart';
import 'auth_provider.dart';
import '../../../../core/services/user_service.dart';
import '../../../../core/services/support_service.dart';

final userServiceProvider = Provider<UserService>((ref) {
  return UserService(SupabaseConfig.client);
});

final supportServiceProvider = Provider<SupportService>((ref) {
  return SupportService(SupabaseConfig.client);
});

/// Provider for the current user's detailed profile
final profileProvider = FutureProvider<UserEntity?>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;

  try {
    final userService = ref.read(userServiceProvider);
    final response = await userService.getProfile(user.id);

    return UserEntity(
      id: response['id'],
      email: response['email'],
      fullName: response['full_name'],
      phone: response['phone'],
      avatarUrl: response['avatar_url'],
      locality: response['locality'],
    );
  } catch (e) {
    return user;
  }
});

/// Notifier for profile updates
class ProfileNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  ProfileNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> updateProfile({
    String? fullName,
    String? phone,
    String? locality,
    String? avatarUrl,
  }) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    state = const AsyncValue.loading();
    try {
      final userService = _ref.read(userServiceProvider);
      await userService.updateProfile(
        userId: user.id,
        fullName: fullName,
        phone: phone,
        locality: locality,
        avatarUrl: avatarUrl,
      );
      
      _ref.invalidate(profileProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<String> uploadAvatar(File file) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) throw Exception('User not logged in');

    final userService = _ref.read(userServiceProvider);
    final url = await userService.uploadAvatar(user.id, file);
    
    // Update profile with new URL
    await updateProfile(avatarUrl: url);
    return url;
  }
}

final profileNotifierProvider = StateNotifierProvider<ProfileNotifier, AsyncValue<void>>((ref) {
  return ProfileNotifier(ref);
});
