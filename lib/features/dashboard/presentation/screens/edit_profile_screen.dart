import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/profile_provider.dart';
import '../../../auth/domain/entities/user_entity.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _localityController = TextEditingController();
  bool _isInitialized = false;

  void _initializeControllers(UserEntity? profile) {
    if (profile != null && !_isInitialized) {
      _nameController.text = profile.fullName;
      _phoneController.text = profile.phone ?? '';
      _localityController.text = profile.locality ?? '';
      _isInitialized = true;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    
    if (image != null) {
      final notifier = ref.read(profileNotifierProvider.notifier);
      try {
        await notifier.uploadAvatar(File(image.path));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Avatar updated successfully!'))
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to upload image: $e'))
          );
        }
      }
    }
  }

  Future<void> _saveProfile() async {
    final notifier = ref.read(profileNotifierProvider.notifier);
    await notifier.updateProfile(
      fullName: _nameController.text,
      phone: _phoneController.text,
      locality: _localityController.text,
    );
    
    if (mounted) {
      final state = ref.read(profileNotifierProvider);
      if (state is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${state.error}'))
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated!'))
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final updateState = ref.watch(profileNotifierProvider);
    final isLoading = updateState is AsyncLoading;

    final profile = ref.watch(profileProvider).value;
    
    // Initialize controllers once data is available
    _initializeControllers(profile);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            // Avatar Picker
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: profile?.avatarUrl != null
                        ? CachedNetworkImage(
                            imageUrl: profile!.avatarUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                            errorWidget: (context, url, error) => const Icon(Icons.person, size: 50, color: AppColors.primary),
                          )
                        : const Icon(Icons.person, size: 50, color: AppColors.primary),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            AppTextField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'Enter your name',
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: AppSpacing.base),
            AppTextField(
              controller: _phoneController,
              label: 'Phone',
              hint: '9876543210',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppSpacing.base),
            AppTextField(
              controller: _localityController,
              label: 'Locality',
              hint: 'City / Area',
              prefixIcon: Icons.location_on_outlined,
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              text: 'Save Changes',
              isLoading: isLoading,
              onPressed: _saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}
