import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../authentication/data/auth_repository.dart';

enum ConversationKind {
  contact,
  support,
}

typedef ConversationKey = ({ConversationKind kind, String id});

class ConversationMessage {
  const ConversationMessage({
    required this.fromUser,
    required this.text,
    this.at,
  });

  final bool fromUser;
  final String text;
  final DateTime? at;
}

class Conversation {
  const Conversation({
    required this.id,
    required this.kind,
    required this.subject,
    required this.status,
    required this.messages,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final ConversationKind kind;
  final String subject;
  final String status;
  final List<ConversationMessage> messages;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ConversationKey get key => (kind: kind, id: id);

  ConversationMessage? get last => messages.isEmpty ? null : messages.last;

  bool get awaitingUser => last != null && !last!.fromUser;

  DateTime? get sortTime => updatedAt ?? createdAt;

  String get statusLabel => switch (status) {
        'NEW' => 'Sent',
        'READ' => 'Seen',
        'REPLIED' => 'Replied',
        'OPEN' => 'Open',
        'IN_PROGRESS' => 'In progress',
        'RESOLVED' => 'Resolved',
        'CLOSED' => 'Closed',
        _ => status.isEmpty ? 'Open' : status,
      };

  String get kindLabel =>
      kind == ConversationKind.contact ? 'Contact Us' : 'Support request';

  static String _s(dynamic v) => (v ?? '').toString();

  static DateTime? _d(dynamic v) {
    final raw = _s(v);
    return raw.isEmpty ? null : DateTime.tryParse(raw)?.toLocal();
  }

  static List<ConversationMessage> _replies(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final r in raw.whereType<Map>())
        ConversationMessage(
          fromUser: _s(r['sender']).toUpperCase() == 'USER',
          text: _s(r['text']),
          at: _d(r['createdAt']),
        ),
    ];
  }

  factory Conversation.fromContactJson(Map<String, dynamic> j) => Conversation(
        id: _s(j['id']),
        kind: ConversationKind.contact,
        subject: _s(j['subject']),
        status: _s(j['status']).toUpperCase(),
        createdAt: _d(j['createdAt']),
        updatedAt: _d(j['updatedAt']),
        messages: [
          ConversationMessage(
            fromUser: true,
            text: _s(j['message']),
            at: _d(
              j['createdAt'],
            ),
          ),
          ..._replies(j['replies']),
        ],
      );

  factory Conversation.fromTicketJson(Map<String, dynamic> j) {
    final replies = _replies(j['replies']);
    final legacyAnswer = _s(j['adminResponse']);
    return Conversation(
      id: _s(j['id']),
      kind: ConversationKind.support,
      subject: _s(j['subject']),
      status: _s(j['status']).toUpperCase(),
      createdAt: _d(j['createdAt']),
      updatedAt: _d(j['updatedAt']),
      messages: [
        ConversationMessage(
          fromUser: true,
          text: _s(j['description']),
          at: _d(
            j['createdAt'],
          ),
        ),
        if (replies.isEmpty && legacyAnswer.trim().isNotEmpty)
          ConversationMessage(
            fromUser: false,
            text: legacyAnswer,
            at: _d(
              j['updatedAt'],
            ),
          ),
        ...replies,
      ],
    );
  }
}

String _basePath(ConversationKey k) {
  final id = Uri.encodeComponent(k.id);
  return k.kind == ConversationKind.contact
      ? '/api/v1/contact/$id'
      : '/api/v1/ai/support/$id';
}

Conversation _parse(ConversationKind kind, Map<String, dynamic> json) =>
    kind == ConversationKind.contact
        ? Conversation.fromContactJson(json)
        : Conversation.fromTicketJson(json);

final conversationProvider = FutureProvider.autoDispose
    .family<Conversation, ConversationKey>((ref, key) async {
  final json = await ref.watch(apiClientProvider).getJson(_basePath(key));
  return _parse(key.kind, json);
});

final myConversationsProvider =
    FutureProvider.autoDispose<List<Conversation>>((ref) async {
  if (!ref.watch(authProvider.select((a) => a.isLoggedIn))) return const [];
  final api = ref.watch(apiClientProvider);

  final all = <Conversation>[];
  Object? contactError;
  Object? supportError;
  var contactOk = false;
  var supportOk = false;

  try {
    final rows = await api.getListJson('/api/v1/contact/mine');
    all.addAll(rows.map(Conversation.fromContactJson));
    contactOk = true;
  } catch (e) {
    contactError = e;
  }
  try {
    final page = await api.getJson('/api/v1/ai/support?page=0&size=50');
    final items = page['items'];
    if (items is List) {
      all.addAll(items.whereType<Map>().map(
          (m) => Conversation.fromTicketJson(Map<String, dynamic>.from(m))));
    }
    supportOk = true;
  } catch (e) {
    supportError = e;
  }

  if (!contactOk && !supportOk) throw contactError ?? supportError!;
  all.sort((a, b) => (b.sortTime ?? DateTime.fromMillisecondsSinceEpoch(0))
      .compareTo(a.sortTime ?? DateTime.fromMillisecondsSinceEpoch(0)));
  return all;
});

Future<void> sendConversationReply(
  WidgetRef ref,
  ConversationKey key,
  String text,
) async {
  await ref
      .read(apiClientProvider)
      .postJson('${_basePath(key)}/replies', {'message': text.trim()});
  refreshConversations(ref, key);
}

void refreshConversations(WidgetRef ref, [ConversationKey? key]) {
  if (key != null) {
    ref.invalidate(conversationProvider(key));
  } else {
    ref.invalidate(conversationProvider);
  }
  ref.invalidate(myConversationsProvider);
}

Future<void> markConversationNotificationsRead(
    WidgetRef ref, String relatedId) async {
  try {
    await ref.read(apiClientProvider).postJson(
        '/api/v1/notifications/read-related/${Uri.encodeComponent(relatedId)}',
        const {});
  } catch (_) {}
}

Color statusColor(String status) => switch (status) {
      'REPLIED' || 'RESOLVED' => const Color(0xFF1E9C2F),
      'IN_PROGRESS' || 'READ' => const Color(0xFFE18A24),
      'CLOSED' => const Color(0xFF6B7C70),
      _ => const Color(0xFFF2A20C),
    };
