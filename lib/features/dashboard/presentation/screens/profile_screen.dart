import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/config/router.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';

/// MediBudget — Profile Screen
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profileState = ref.watch(profileProvider);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profileState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading profile: $e')),
        data: (user) {
          if (user == null) return const Center(child: Text('No user found'));
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: user.avatarUrl != null
                      ? CachedNetworkImage(
                          imageUrl: user.avatarUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                          errorWidget: (context, url, error) => const Icon(Icons.person, size: 50, color: AppColors.primary),
                        )
                      : Center(
                          child: Text(
                            user.fullName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                Text(user.fullName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                Text(user.email, style: TextStyle(fontSize: 14, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                const SizedBox(height: 32),

                _ProfileTile(icon: Icons.edit_rounded, title: 'Edit Profile', onTap: () => context.push(AppRoutes.editProfile)),
                _ProfileTile(icon: Icons.settings_rounded, title: 'Settings', onTap: () => context.push(AppRoutes.settings)),
                _ProfileTile(icon: Icons.security_rounded, title: 'Security', onTap: () => context.push(AppRoutes.securitySettings)),
                _ProfileTile(icon: Icons.notifications_rounded, title: 'Notification Settings', onTap: () => context.push(AppRoutes.notificationSettings)),
                _ProfileTile(icon: Icons.privacy_tip_rounded, title: 'Privacy Policy', onTap: () => context.push(AppRoutes.privacyPolicy)),
                _ProfileTile(icon: Icons.description_rounded, title: 'Terms & Conditions', onTap: () => context.push(AppRoutes.terms)),
                _ProfileTile(icon: Icons.help_outline_rounded, title: 'Help & Support', onTap: () => context.push(AppRoutes.helpSupport)),
                const SizedBox(height: 16),
                _ProfileTile(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  isDestructive: true,
                  onTap: () {
                    ref.read(authNotifierProvider.notifier).logout();
                    context.go(AppRoutes.login);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _ProfileTile({required this.icon, required this.title, this.onTap, this.isDestructive = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDestructive ? AppColors.error : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight);

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: (isDestructive ? AppColors.error : AppColors.primary).withOpacity(isDark ? 0.15 : 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isDestructive ? AppColors.error : AppColors.primary, size: 20),
      ),
      title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: color)),
      trailing: Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.grey600 : AppColors.grey400),
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
    );
  }
}
