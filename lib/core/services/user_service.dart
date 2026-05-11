import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/api_endpoints.dart';
import '../../features/auth/domain/entities/user_entity.dart';

/// UserService — Handles user profile data and file uploads
class UserService {
  final SupabaseClient _client;

  UserService(this._client);

  /// Fetches the full profile for the given user ID
  Future<Map<String, dynamic>> getProfile(String userId) async {
    return await _client
        .from(ApiEndpoints.usersTable)
        .select()
        .eq('id', userId)
        .single();
  }

  /// Updates profile information in the users table
  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? locality,
    String? avatarUrl,
    String? language,
    String? themeMode,
  }) async {
    final user = _client.auth.currentUser;
    final updates = {
      'id': userId,
      'email': user?.email, // Ensure email is included to satisfy NOT NULL constraint
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (locality != null) 'locality': locality,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (language != null) 'language': language,
      if (themeMode != null) 'theme_mode': themeMode,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _client.from(ApiEndpoints.usersTable).upsert(updates);
    
    // Also update auth metadata for faster access
    await _client.auth.updateUser(
      UserAttributes(
        data: {
          if (fullName != null) 'full_name': fullName,
          if (avatarUrl != null) 'avatar_url': avatarUrl,
        },
      ),
    );
  }

  /// Uploads an avatar image to Supabase Storage and returns the public URL
  Future<String> uploadAvatar(String userId, File imageFile) async {
    final fileExt = imageFile.path.split('.').last;
    final fileName = '$userId-${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final filePath = fileName;

    await _client.storage.from(ApiEndpoints.avatarsBucket).upload(
          filePath,
          imageFile,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );

    final imageUrl = _client.storage.from(ApiEndpoints.avatarsBucket).getPublicUrl(filePath);
    return '$imageUrl?t=${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Deletes user data and auth account (via RPC)
  Future<void> deleteAccount() async {
    await _client.rpc('delete_user_data');
    await _client.auth.signOut();
  }
}
