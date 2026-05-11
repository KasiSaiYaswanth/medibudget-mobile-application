import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/shared/widgets/app_text_field.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../auth/presentation/providers/profile_provider.dart';

/// MediBudget — Help & Support Screen (Industry Grade)
class HelpSupportScreen extends ConsumerStatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  ConsumerState<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends ConsumerState<HelpSupportScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSending = false;

  Future<void> _sendMessage() async {
    if (_subjectController.text.trim().isEmpty || _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields'), backgroundColor: AppColors.warning),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final supportService = ref.read(supportServiceProvider);
      await supportService.sendSupportMessage(
        subject: _subjectController.text.trim(),
        message: _messageController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message sent! Our team will reach out soon.'), backgroundColor: AppColors.success),
        );
        _subjectController.clear();
        _messageController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final supportService = ref.read(supportServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Contact',
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.w800, 
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 24),
            
            // Email Card
            _ContactCard(
              icon: Icons.email_rounded,
              title: 'Email Us',
              subtitle: 'medibudget@gmail.com',
              onTap: () => supportService.launchEmailSupport(),
            ),
            const SizedBox(height: 16),
            
            // WhatsApp Card
            _ContactCard(
              icon: Icons.chat_bubble_rounded,
              title: 'WhatsApp Support',
              subtitle: 'Chat with us instantly',
              onTap: () => supportService.launchWhatsAppSupport(),
            ),
            
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 32),
            
            Text(
              'Send us a Message',
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.w800, 
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 20),
            
            AppTextField(
              controller: _subjectController,
              label: 'Subject',
              hint: 'Issue summary...',
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _messageController,
              label: 'Message',
              hint: 'Describe your issue in detail...',
              maxLines: 5,
            ),
            const SizedBox(height: 32),
            
            AppButton(
              text: 'Send Message',
              isLoading: _isSending,
              onPressed: _sendMessage,
              variant: AppButtonVariant.primary,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AppCard(
      variant: AppCardVariant.outlined,
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13, 
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
