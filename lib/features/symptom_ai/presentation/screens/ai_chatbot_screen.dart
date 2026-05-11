import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../../../core/config/router.dart';
import '../../domain/models/symptom_models.dart';
import '../providers/chat_provider.dart';
import '../../../emergency/domain/utils/emergency_utils.dart';

import '../../../../core/services/speech_service.dart';

/// MediBudget — Premium AI Chatbot Screen
class AiChatbotScreen extends ConsumerStatefulWidget {
  final String? initialMessage;
  const AiChatbotScreen({super.key, this.initialMessage});

  @override
  ConsumerState<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends ConsumerState<AiChatbotScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final SpeechService _speechService = SpeechService();
  bool _isListening = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleVoiceInput() async {
    if (!_isListening) {
      await _speechService.startListening(
        onResult: (text) => setState(() => _textController.text = text),
        onListeningStateChanged: (listening) => setState(() => _isListening = listening),
      );
    } else {
      await _speechService.stopListening();
      setState(() => _isListening = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen(chatNotifierProvider, (prev, next) {
      if (next.messages.length != prev?.messages.length) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Stack(
              children: [
                const CircleAvatar(radius: 18, backgroundColor: AppColors.primary, child: Icon(Icons.smart_toy_rounded, color: Colors.white, size: 20)),
                Positioned(right: 0, bottom: 0, child: Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.success, shape: BoxShape.circle, border: Border.all(color: AppColors.white, width: 2)))),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('MediBot AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(state.isLoading ? 'typing...' : 'online', style: TextStyle(fontSize: 11, color: state.isLoading ? AppColors.primary : AppColors.success)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: () => ref.refresh(chatNotifierProvider)),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // ── Messages Area ──
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: AppSpacing.xl),
              itemCount: state.messages.length + (state.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == state.messages.length) {
                  return const _TypingIndicator();
                }
                final message = state.messages[index];
                return _MessageBubble(message: message);
              },
            ),
          ),

          // ── Quick Actions ──
          if (!state.isLoading && state.messages.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (state.predictions.isEmpty)
                    Expanded(
                      child: AppButton(
                        text: 'Analyze Symptoms',
                        icon: Icons.analytics_outlined,
                        variant: AppButtonVariant.outline,
                        isLoading: state.isAnalyzing,
                        onPressed: () async {
                          await ref.read(chatNotifierProvider.notifier).analyze();
                          if (!mounted) return;
                          
                          final results = ref.read(chatNotifierProvider).predictions;
                          if (results.isNotEmpty) {
                            context.push(AppRoutes.costEstimation, extra: results.first.name);
                          }
                        },
                      ),
                    ),
                  if (state.predictions.isNotEmpty)
                    Expanded(
                      child: AppButton(
                        text: 'Estimate Medical Cost',
                        icon: Icons.account_balance_wallet_rounded,
                        onPressed: () => context.push(AppRoutes.costEstimation, extra: state.predictions.first.name),
                      ),
                    ),
                ],
              ),
            ),

          // ── Input Area ──
          Container(
            padding: const EdgeInsets.all(AppSpacing.base),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(_isListening ? Icons.stop_circle_rounded : Icons.mic_rounded),
                    onPressed: _handleVoiceInput,
                    color: _isListening ? AppColors.error : AppColors.primary,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      onSubmitted: (val) {
                        final emergencySymptom = EmergencyUtils.detectEmergencySymptom(val);
                        if (emergencySymptom != null) {
                          context.push(AppRoutes.emergencyTrigger, extra: emergencySymptom);
                        } else {
                          ref.read(chatNotifierProvider.notifier).sendMessage(val);
                        }
                        _textController.clear();
                      },
                      decoration: InputDecoration(
                        hintText: 'Describe your symptoms...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: isDark ? AppColors.cardDark : AppColors.grey100,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ScaleBounce(
                    onTap: () {
                      final val = _textController.text;
                      final emergencySymptom = EmergencyUtils.detectEmergencySymptom(val);
                      if (emergencySymptom != null) {
                        context.push(AppRoutes.emergencyTrigger, extra: emergencySymptom);
                      } else {
                        ref.read(chatNotifierProvider.notifier).sendMessage(val);
                      }
                      _textController.clear();
                    },
                    child: const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.send_rounded, color: AppColors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser) ...[
            const CircleAvatar(radius: 14, backgroundColor: AppColors.primarySurface, child: Icon(Icons.smart_toy_rounded, size: 14, color: AppColors.primary)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? AppColors.primary
                    : (isDark ? AppColors.cardDark : AppColors.grey100),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isUser ? 16 : 0),
                  bottomRight: Radius.circular(message.isUser ? 0 : 16),
                ),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: message.isUser
                      ? AppColors.white
                      : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (message.isUser) const SizedBox(width: 32), // Spacer for user bubble align
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const CircleAvatar(radius: 14, backgroundColor: AppColors.primarySurface, child: Icon(Icons.smart_toy_rounded, size: 14, color: AppColors.primary)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: (isDark ? AppColors.cardDark : AppColors.grey100), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: List.generate(3, (i) => Container(width: 4, height: 4, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle))),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalysisOverlay extends StatelessWidget {
  final List<PredictedCondition> predictions;

  const _AnalysisOverlay({required this.predictions});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        border: const Border(top: BorderSide(color: AppColors.primarySurface)),
      ),
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Text('Analysis Result', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              const Spacer(),
              TextButton(
                onPressed: () => context.push(AppRoutes.predictedConditions, extra: predictions),
                child: const Row(children: [Text('View Report'), Icon(Icons.chevron_right, size: 16)]),
              ),
            ],
          ),
          AppCard(
            variant: AppCardVariant.elevated,
            onTap: () => context.push(AppRoutes.predictedConditions, extra: predictions),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(predictions.first.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text('Estimated Probability: ${(predictions.first.probability * 100).toInt()}%', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: predictions.first.severity == 'critical' ? AppColors.error.withOpacity(0.1) : AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(predictions.first.severity.toUpperCase(), style: TextStyle(color: predictions.first.severity == 'critical' ? AppColors.error : AppColors.success, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Scale bounce helper widget
class ScaleBounce extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const ScaleBounce({super.key, required this.child, required this.onTap});

  @override
  State<ScaleBounce> createState() => _ScaleBounceState();
}

class _ScaleBounceState extends State<ScaleBounce> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: widget.child,
    );
  }
}
