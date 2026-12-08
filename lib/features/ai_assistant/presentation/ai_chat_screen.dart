// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/features/ai_assistant/voice/ai_voice_controls.dart';
// import 'package:indo_estate/features/ai_assistant/voice/ai_voice_provider.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_action_handler.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_chat_input.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_history_sheet.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_language_sheet.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_message_bubble.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_quick_questions.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_support_sheet.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_typing_indicator.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_voice_settings_sheet.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/user_message_bubble.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../role_switcher/data/app_mode_provider.dart';
// import '../models/ai_chat_message.dart';
// import '../providers/ai_chat_provider.dart';
//
// const _welcomeText =
//     'Hello! Welcome to Indo Estate. I am your AI Real Estate Assistant. '
//     'I can help you find properties, understand property details, sell your '
//     'land, learn about property valuation, and navigate the app. '
//     'How can I help you today?';
//
// class AiChatScreen extends ConsumerStatefulWidget {
//   const AiChatScreen({super.key});
//
//   @override
//   ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
// }
//
// class _AiChatScreenState extends ConsumerState<AiChatScreen> {
//   final _controller = TextEditingController();
//   final _focus = FocusNode();
//   final _scroll = ScrollController();
//   final DateTime _openedAt = DateTime.now();
//   bool _canSend = false;
//   String? _voiceText;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller.addListener(() {
//       final can = _controller.text.trim().isNotEmpty;
//       if (can != _canSend) setState(() => _canSend = can);
//       if (_voiceText != null && _controller.text != _voiceText) {
//         _voiceText = null;
//         ref.read(aiVoiceProvider.notifier).clearReview();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _focus.dispose();
//     _scroll.dispose();
//     super.dispose();
//   }
//
//   void _scrollToEnd({bool animate = true}) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!_scroll.hasClients) return;
//       final max = _scroll.position.maxScrollExtent;
//       if (animate) {
//         _scroll.animateTo(max,
//             duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
//       } else {
//         _scroll.jumpTo(max);
//       }
//     });
//   }
//
//   String _languageName(String code) {
//     final list = ref.read(aiLanguagesProvider).valueOrNull ?? const [];
//     return list.where((l) => l.code == code).map((l) => l.name).firstOrNull ??
//         code;
//   }
//
//   Future<void> _toggleMic() async {
//     final voice = ref.read(aiVoiceProvider.notifier);
//     if (ref.read(aiVoiceProvider).listening) {
//       await voice.stopListening();
//       return;
//     }
//     final code = ref.read(aiLanguagePreferenceProvider);
//     final base = _controller.text.trim();
//     await voice.startListening(
//       languageCode: code,
//       languageName: _languageName(code),
//       onTranscript: (spoken) {
//         final text = base.isEmpty ? spoken : '$base $spoken';
//         _voiceText = text;
//         _controller.value = TextEditingValue(
//           text: text,
//           selection: TextSelection.collapsed(offset: text.length),
//         );
//       },
//     );
//   }
//
//   Widget _speakControl(AiChatMessage m, String? speakingId) {
//     return AiSpeakButton(
//       speaking: speakingId == m.id,
//       onPressed: () => ref.read(aiVoiceProvider.notifier).speak(
//             messageId: m.id,
//             text: m.message,
//             languageCode: m.language,
//             languageName: _languageName(m.language),
//           ),
//     );
//   }
//
//   Future<void> _send([String? preset]) async {
//     final text = (preset ?? _controller.text).trim();
//     if (text.isEmpty || ref.read(aiChatProvider).isSending) return;
//     await ref.read(aiVoiceProvider.notifier).stopAll();
//     _voiceText = null;
//     _controller.clear();
//     await ref.read(aiChatProvider.notifier).send(text);
//   }
//
//   void _openSupport(AiChatMessage message) {
//     final chat = ref.read(aiChatProvider);
//     String? lastUserText;
//     for (final m in chat.messages.reversed) {
//       if (m.isUser) {
//         lastUserText = m.message;
//         break;
//       }
//     }
//     final subject = (lastUserText ?? 'Help needed').trim();
//     showAiSupportSheet(
//       context,
//       ref,
//       suggestedSubject:
//           subject.length > 150 ? subject.substring(0, 150) : subject,
//       reason: message.supportReason,
//       sessionId: chat.sessionId,
//       messageId: message.id,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final chat = ref.watch(aiChatProvider);
//     final mode = ref.watch(aiActiveModeProvider);
//     final langCode = ref.watch(aiLanguagePreferenceProvider);
//     final languages = ref.watch(aiLanguagesProvider).valueOrNull ?? const [];
//     final langLabel = languages
//             .where((l) => l.code == langCode)
//             .map((l) => l.nativeName)
//             .firstOrNull ??
//         langCode;
//
//     ref.listen<AiChatState>(aiChatProvider, (prev, next) {
//       final lastChanged =
//           prev?.messages.lastOrNull?.id != next.messages.lastOrNull?.id;
//       if (lastChanged || prev?.isSending != next.isSending) {
//         _scrollToEnd(animate: !(prev?.isLoadingHistory ?? false));
//       }
//     });
//
//     final voice = ref.watch(aiVoiceProvider);
//
//     final modeLabel =
//         mode == AppMode.seller ? 'Seller assistant' : 'Buyer assistant';
//     final status = chat.isSending ? 'Thinking…' : '$modeLabel • $langLabel';
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         titleSpacing: 0,
//         title: Row(
//           children: [
//             const AiAvatar(size: 34),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Indo Estate AI Assistant',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style:
//                           TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
//                   Text(status,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w500,
//                           color: AppColors.textSecondary)),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           IconButton(
//             tooltip: 'Conversation history',
//             icon: const Icon(Icons.history_rounded),
//             onPressed: () => showAiHistorySheet(context),
//           ),
//           IconButton(
//             tooltip: 'New conversation',
//             icon: const Icon(Icons.add_comment_outlined),
//             onPressed: chat.isSending
//                 ? null
//                 : () {
//                     ref.read(aiVoiceProvider.notifier).stopAll();
//                     ref.read(aiChatProvider.notifier).newConversation();
//                     _voiceText = null;
//                     _controller.clear();
//                   },
//           ),
//           PopupMenuButton<String>(
//             tooltip: 'More',
//             onSelected: (v) {
//               if (v == 'language') showAiLanguageSheet(context);
//               if (v == 'voice') showAiVoiceSettingsSheet(context);
//               if (v == 'support') context.push(AppRoutes.aiSupport);
//             },
//             itemBuilder: (_) => const [
//               PopupMenuItem(value: 'language', child: Text('Language')),
//               PopupMenuItem(value: 'voice', child: Text('Voice settings')),
//               PopupMenuItem(
//                   value: 'support', child: Text('My support requests')),
//             ],
//           ),
//         ],
//       ),
//       body: Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 760),
//           child: Column(
//             children: [
//               Expanded(child: _buildMessages(chat, mode)),
//               if (chat.error != null) _ErrorBanner(chat: chat),
//               if (voice.error != null)
//                 _VoiceErrorBanner(
//                   message: voice.error!,
//                   onDismiss: ref.read(aiVoiceProvider.notifier).clearError,
//                 ),
//               AiVoiceStatusBar(
//                 listening: voice.listening,
//                 transcript: voice.transcript,
//                 reviewPending: voice.reviewPending,
//                 lowConfidence: voice.lowConfidence,
//                 onStop: ref.read(aiVoiceProvider.notifier).stopListening,
//               ),
//               AiChatInput(
//                 controller: _controller,
//                 focusNode: _focus,
//                 canSend: _canSend && !chat.isSending,
//                 onSend: _send,
//                 micButton: AiMicButton(
//                   listening: voice.listening,
//                   onPressed: chat.isSending ? null : _toggleMic,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMessages(AiChatState chat, AppMode mode) {
//     final speakingId =
//         ref.watch(aiVoiceProvider.select((v) => v.speakingMessageId));
//     if (chat.isLoadingHistory) {
//       return const Center(child: CircularProgressIndicator());
//     }
//
//     if (chat.isEmpty) {
//       final welcome = AiChatMessage(
//         id: 'welcome',
//         sessionId: null,
//         sender: 'ASSISTANT',
//         message: _welcomeText,
//         language: 'en',
//         createdAt: _openedAt,
//       );
//       return ListView(
//         controller: _scroll,
//         padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
//         children: [
//           AiMessageBubble(
//             message: welcome,
//             onAction: (_) {},
//             onCreateSupport: () {},
//             voiceControls: _speakControl(welcome, speakingId),
//           ),
//           Padding(
//             padding: const EdgeInsets.only(left: 38),
//             child: AiQuickQuestions(
//               mode: mode,
//               onSelected: _send,
//               enabled: !chat.isSending,
//             ),
//           ),
//         ],
//       );
//     }
//
//     final showOlder = chat.hasMoreOlder;
//     final headerCount = showOlder ? 1 : 0;
//     final total = headerCount + chat.messages.length + (chat.isSending ? 1 : 0);
//
//     return ListView.builder(
//       controller: _scroll,
//       padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
//       itemCount: total,
//       itemBuilder: (context, index) {
//         if (showOlder && index == 0) {
//           return Padding(
//             padding: const EdgeInsets.only(bottom: 12),
//             child: Center(
//               child: chat.isLoadingOlder
//                   ? const SizedBox(
//                       height: 22,
//                       width: 22,
//                       child: CircularProgressIndicator(strokeWidth: 2))
//                   : TextButton.icon(
//                       onPressed: () =>
//                           ref.read(aiChatProvider.notifier).loadOlder(),
//                       icon: const Icon(Icons.expand_less_rounded),
//                       label: const Text('Load earlier messages'),
//                     ),
//             ),
//           );
//         }
//         final i = index - headerCount;
//         if (i >= chat.messages.length) return const AiTypingIndicator();
//
//         final m = chat.messages[i];
//         if (m.isUser) return UserMessageBubble(message: m);
//         return AiMessageBubble(
//           message: m,
//           onAction: (a) => handleAiAction(context, ref, a),
//           onCreateSupport: () => _openSupport(m),
//           voiceControls: _speakControl(m, speakingId),
//         );
//       },
//     );
//   }
// }
//
// class _ErrorBanner extends ConsumerWidget {
//   const _ErrorBanner({required this.chat});
//
//   final AiChatState chat;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final notifier = ref.read(aiChatProvider.notifier);
//     return Material(
//       color: const Color(0xFFFDECEC),
//       child: Padding(
//         padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
//         child: Row(
//           children: [
//             const Icon(Icons.error_outline_rounded,
//                 color: AppColors.error, size: 20),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(chat.error!,
//                   style: const TextStyle(fontSize: 13, height: 1.3)),
//             ),
//             if (chat.needsLogin)
//               TextButton(
//                 onPressed: () => context.go(AppRoutes.login),
//                 child: const Text('Sign in'),
//               )
//             else if (chat.failedText != null)
//               TextButton(
//                 onPressed: chat.isSending ? null : notifier.retry,
//                 child: const Text('Retry'),
//               ),
//             IconButton(
//               tooltip: 'Dismiss',
//               visualDensity: VisualDensity.compact,
//               icon: const Icon(Icons.close_rounded, size: 18),
//               onPressed: notifier.clearError,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _VoiceErrorBanner extends StatelessWidget {
//   const _VoiceErrorBanner({required this.message, required this.onDismiss});
//
//   final String message;
//   final VoidCallback onDismiss;
//
//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: const Color(0xFFFDECEC),
//       child: Padding(
//         padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
//         child: Row(
//           children: [
//             const Icon(Icons.mic_off_rounded, color: AppColors.error, size: 20),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(message,
//                   style: const TextStyle(fontSize: 13, height: 1.3)),
//             ),
//             IconButton(
//               tooltip: 'Dismiss',
//               visualDensity: VisualDensity.compact,
//               icon: const Icon(Icons.close_rounded, size: 18),
//               onPressed: onDismiss,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:indo_estate/features/ai_assistant/ai_action.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_controls.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_provider.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_action_handler.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_chat_input.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_history_sheet.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_language_sheet.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_message_bubble.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_quick_questions.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_support_sheet.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_typing_indicator.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_voice_settings_sheet.dart';
import 'package:indo_estate/features/ai_assistant/widgets/user_message_bubble.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../role_switcher/data/app_mode_provider.dart';
import '../models/ai_chat_message.dart';
import '../providers/ai_chat_provider.dart';

const _welcomeText =
    'Hello! Welcome to Indo Estate. I am your AI Real Estate Assistant. '
    'I can help you find properties, understand property details, sell your '
    'land, learn about property valuation, and navigate the app. '
    'How can I help you today?';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final DateTime _openedAt = DateTime.now();
  bool _canSend = false;
  String? _voiceText;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final can = _controller.text.trim().isNotEmpty;
      if (can != _canSend) setState(() => _canSend = can);
      if (_voiceText != null && _controller.text != _voiceText) {
        _voiceText = null;
        ref.read(aiVoiceProvider.notifier).clearReview();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(max,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      } else {
        _scroll.jumpTo(max);
      }
    });
  }

  String _languageName(String code) {
    final list = ref.read(aiLanguagesProvider).valueOrNull ?? const [];
    return list.where((l) => l.code == code).map((l) => l.name).firstOrNull ??
        code;
  }

  Future<void> _toggleMic() async {
    final voice = ref.read(aiVoiceProvider.notifier);
    if (ref.read(aiVoiceProvider).listening) {
      await voice.stopListening();
      return;
    }
    final code = ref.read(aiLanguagePreferenceProvider);
    final base = _controller.text.trim();
    await voice.startListening(
      languageCode: code,
      languageName: _languageName(code),
      onTranscript: (spoken) {
        final text = base.isEmpty ? spoken : '$base $spoken';
        _voiceText = text;
        _controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
    );
  }

  Widget _speakControl(AiChatMessage m, String? speakingId) {
    return AiSpeakButton(
      speaking: speakingId == m.id,
      onPressed: () => ref.read(aiVoiceProvider.notifier).speak(
            messageId: m.id,
            text: m.message,
            languageCode: m.language,
            languageName: _languageName(m.language),
          ),
    );
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || ref.read(aiChatProvider).isSending) return;
    await ref.read(aiVoiceProvider.notifier).stopAll();
    _voiceText = null;
    _controller.clear();
    await ref.read(aiChatProvider.notifier).send(text);
  }

  void _openSupport(AiChatMessage message) {
    final chat = ref.read(aiChatProvider);
    String? lastUserText;
    for (final m in chat.messages.reversed) {
      if (m.isUser) {
        lastUserText = m.message;
        break;
      }
    }
    final subject = (lastUserText ?? 'Help needed').trim();
    showAiSupportSheet(
      context,
      ref,
      suggestedSubject:
          subject.length > 150 ? subject.substring(0, 150) : subject,
      reason: message.supportReason,
      sessionId: chat.sessionId,
      messageId: message.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(aiChatProvider);
    final mode = ref.watch(aiActiveModeProvider);
    final langCode = ref.watch(aiLanguagePreferenceProvider);
    final languages = ref.watch(aiLanguagesProvider).valueOrNull ?? const [];
    final langLabel = languages
            .where((l) => l.code == langCode)
            .map((l) => l.nativeName)
            .firstOrNull ??
        langCode;

    ref.listen<AiChatState>(aiChatProvider, (prev, next) {
      final lastChanged =
          prev?.messages.lastOrNull?.id != next.messages.lastOrNull?.id;
      if (lastChanged || prev?.isSending != next.isSending) {
        _scrollToEnd(animate: !(prev?.isLoadingHistory ?? false));
      }
    });

    final voice = ref.watch(aiVoiceProvider);

    final modeLabel =
        mode == AppMode.seller ? 'Seller assistant' : 'Buyer assistant';
    final status = chat.isSending ? 'Thinking…' : '$modeLabel • $langLabel';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const AiAvatar(size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Indo Estate AI Assistant',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  Text(status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Conversation history',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => showAiHistorySheet(context),
          ),
          IconButton(
            tooltip: 'New conversation',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: chat.isSending
                ? null
                : () {
                    ref.read(aiVoiceProvider.notifier).stopAll();
                    ref.read(aiChatProvider.notifier).newConversation();
                    _voiceText = null;
                    _controller.clear();
                  },
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) {
              if (v == 'language') showAiLanguageSheet(context);
              if (v == 'voice') showAiVoiceSettingsSheet(context);
              if (v == 'support') context.push(AppRoutes.aiSupport);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'language', child: Text('Language')),
              PopupMenuItem(value: 'voice', child: Text('Voice settings')),
              PopupMenuItem(
                  value: 'support', child: Text('My support requests')),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Expanded(child: _buildMessages(chat, mode)),
              if (chat.error != null) _ErrorBanner(chat: chat),
              if (voice.error != null)
                _VoiceErrorBanner(
                  message: voice.error!,
                  onDismiss: ref.read(aiVoiceProvider.notifier).clearError,
                ),
              AiVoiceStatusBar(
                listening: voice.listening,
                transcript: voice.transcript,
                reviewPending: voice.reviewPending,
                lowConfidence: voice.lowConfidence,
                onStop: ref.read(aiVoiceProvider.notifier).stopListening,
              ),
              AiChatInput(
                controller: _controller,
                focusNode: _focus,
                canSend: _canSend && !chat.isSending,
                onSend: _send,
                micButton: AiMicButton(
                  listening: voice.listening,
                  onPressed: chat.isSending ? null : _toggleMic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessages(AiChatState chat, AppMode mode) {
    final speakingId =
        ref.watch(aiVoiceProvider.select((v) => v.speakingMessageId));
    if (chat.isLoadingHistory) {
      return const Center(child: CircularProgressIndicator());
    }

    if (chat.isEmpty) {
      final welcome = AiChatMessage(
        id: 'welcome',
        sessionId: null,
        sender: 'ASSISTANT',
        message: _welcomeText,
        language: 'en',
        createdAt: _openedAt,
      );
      return ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
        children: [
          AiMessageBubble(
            message: welcome,
            onAction: (_) {},
            onCreateSupport: () {},
            voiceControls: _speakControl(welcome, speakingId),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 38),
            child: AiQuickQuestions(
              mode: mode,
              onSelected: _send,
              enabled: !chat.isSending,
            ),
          ),
        ],
      );
    }

    final showOlder = chat.hasMoreOlder;
    final headerCount = showOlder ? 1 : 0;
    final total = headerCount + chat.messages.length + (chat.isSending ? 1 : 0);

    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
      itemCount: total,
      itemBuilder: (context, index) {
        if (showOlder && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Center(
              child: chat.isLoadingOlder
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : TextButton.icon(
                      onPressed: () =>
                          ref.read(aiChatProvider.notifier).loadOlder(),
                      icon: const Icon(Icons.expand_less_rounded),
                      label: const Text('Load earlier messages'),
                    ),
            ),
          );
        }
        final i = index - headerCount;
        if (i >= chat.messages.length) return const AiTypingIndicator();

        final m = chat.messages[i];
        if (m.isUser) return UserMessageBubble(message: m);
        return AiMessageBubble(
          message: m,
          onAction: (a) => handleAiAction(context, ref, a),
          onOpenProperty: (c) => handleAiAction(
            context,
            ref,
            AiAction(
                type: 'OPEN_PROPERTY',
                propertyId: c.id,
                propertyTitle: c.title),
          ),
          onCreateSupport: () => _openSupport(m),
          voiceControls: _speakControl(m, speakingId),
        );
      },
    );
  }
}

class _ErrorBanner extends ConsumerWidget {
  const _ErrorBanner({required this.chat});

  final AiChatState chat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(aiChatProvider.notifier);
    return Material(
      color: const Color(0xFFFDECEC),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.error, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(chat.error!,
                  style: const TextStyle(fontSize: 13, height: 1.3)),
            ),
            if (chat.needsLogin)
              TextButton(
                onPressed: () => context.go(AppRoutes.login),
                child: const Text('Sign in'),
              )
            else if (chat.failedText != null)
              TextButton(
                onPressed: chat.isSending ? null : notifier.retry,
                child: const Text('Retry'),
              ),
            IconButton(
              tooltip: 'Dismiss',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: notifier.clearError,
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceErrorBanner extends StatelessWidget {
  const _VoiceErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFDECEC),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
        child: Row(
          children: [
            const Icon(Icons.mic_off_rounded, color: AppColors.error, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style: const TextStyle(fontSize: 13, height: 1.3)),
            ),
            IconButton(
              tooltip: 'Dismiss',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
  }
}
