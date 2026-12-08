import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../models/ai_support_ticket.dart';
import '../providers/ai_chat_provider.dart';

Future<void> showAiSupportSheet(
  BuildContext context,
  WidgetRef ref, {
  String? suggestedSubject,
  String? reason,
  String? sessionId,
  String? messageId,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);

  final ticket = await showModalBottomSheet<AiSupportTicket>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SupportSheet(
      initialSubject: suggestedSubject ?? '',
      initialDescription: reason ?? '',
      sessionId: sessionId,
    ),
  );
  if (ticket == null) return;

  if (messageId != null) {
    ref.read(aiChatProvider.notifier).markSupportHandled(messageId);
  }
  ref.invalidate(aiMyTicketsProvider);
  messenger.showSnackBar(SnackBar(
    content: Text('Support request sent. Status: ${ticket.statusLabel}.'),
    action: SnackBarAction(
      label: 'View',
      onPressed: () => router.push(AppRoutes.aiSupport),
    ),
  ));
}

class _SupportSheet extends ConsumerStatefulWidget {
  const _SupportSheet({
    required this.initialSubject,
    required this.initialDescription,
    required this.sessionId,
  });

  final String initialSubject;
  final String initialDescription;
  final String? sessionId;

  @override
  ConsumerState<_SupportSheet> createState() => _SupportSheetState();
}

class _SupportSheetState extends ConsumerState<_SupportSheet> {
  late final TextEditingController _subject =
      TextEditingController(text: widget.initialSubject);
  late final TextEditingController _description =
      TextEditingController(text: widget.initialDescription);
  bool _share = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final subject = _subject.text.trim();
    final description = _description.text.trim();
    if (subject.isEmpty || description.isEmpty) {
      setState(() => _error = 'Please enter a subject and a description.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ticket = await ref.read(aiChatRepositoryProvider).createTicket(
            subject: subject,
            description: description,
            sessionId: widget.sessionId,
            shareConversation: _share,
          );
      if (mounted) Navigator.of(context).pop(ticket);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is ApiException
            ? e.message
            : 'Could not send the request. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ask the Admin team',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text(
              'Please do not include passwords, OTPs or card numbers.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _subject,
              enabled: !_busy,
              maxLength: 150,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Subject', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _description,
              enabled: !_busy,
              maxLength: 2000,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'What do you need help with?',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder()),
            ),
            if (widget.sessionId != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _share,
                onChanged:
                    _busy ? null : (v) => setState(() => _share = v ?? true),
                title: const Text('Share this conversation with the Admin team',
                    style: TextStyle(fontSize: 14)),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_error!,
                    style: const TextStyle(color: AppColors.error)),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Send request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
