import 'package:flutter/material.dart';
import '../../../../core/services/speech_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_button.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/router.dart';

/// MediBudget — Symptom Input Screen
/// Users describe symptoms for AI analysis using text or voice
class SymptomInputScreen extends StatefulWidget {
  const SymptomInputScreen({super.key});

  @override
  State<SymptomInputScreen> createState() => _SymptomInputScreenState();
}

class _SymptomInputScreenState extends State<SymptomInputScreen> {
  final _controller = TextEditingController();
  final SpeechService _speechService = SpeechService();
  bool _isListening = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
    if (!_isListening) {
      await _speechService.startListening(
        onResult: (text) => setState(() => _controller.text = text),
        onListeningStateChanged: (listening) => setState(() => _isListening = listening),
      );
    } else {
      await _speechService.stopListening();
      setState(() => _isListening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo_brand.png',
              height: 24,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            const Text('Symptom Checker'),
          ],
        ),
        titleSpacing: 0,
        leadingWidth: 48,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.psychology_rounded, size: 28, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text(
              'Describe Your Symptoms',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tell us what you\'re experiencing and our AI will help identify possible conditions.',
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.grey50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.grey200),
                ),
                child: Stack(
                  children: [
                    TextField(
                      controller: _controller,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'e.g. I have a headache, mild fever, and sore throat for 2 days...',
                        hintStyle: TextStyle(color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.all(20),
                      ),
                    ),
                    if (_isListening)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              SizedBox(
                                width: 12, height: 12,
                                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Listening...',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: AppButton(
                    text: _isListening ? 'Stop' : 'Voice',
                    icon: _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    variant: AppButtonVariant.outline,
                    onPressed: _listen,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    text: 'Analyze Symptoms',
                    icon: Icons.auto_awesome_rounded,
                    onPressed: () {
                      if (_controller.text.isNotEmpty) {
                        context.push(AppRoutes.aiChatbot, extra: _controller.text);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
