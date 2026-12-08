import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_estate/core/network/api_client.dart';
import 'package:indo_estate/features/ai_assistant/data/ai_chat_remote_data_source.dart';

import 'package:indo_estate/features/ai_assistant/data/ai_chat_repository.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_message.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_response.dart';
import 'package:indo_estate/features/ai_assistant/providers/ai_chat_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRepo extends AiChatRepository {
  _FakeRepo() : super(AiChatRemoteDataSource(ApiClient()));

  int calls = 0;
  bool fail = true;

  @override
  Future<AiChatResponse> sendMessage({
    required String message,
    String? sessionId,
    String? preferredLanguage,
  }) async {
    calls++;
    if (fail) throw ApiException('Cannot reach the server.');
    return AiChatResponse.fromJson({
      'sessionId': 's1',
      'title': 'Hello',
      'language': 'en',
      'needsAdminSupport': false,
      'actions': [],
      'message': {
        'id': 'm2',
        'sessionId': 's1',
        'sender': 'ASSISTANT',
        'message': 'Hi there',
        'language': 'en',
        'messageType': 'TEXT',
        'createdAt': '2026-11-28T10:00:00.000Z',
      },
    });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('AiChatResponse parses message, actions and support flag', () {
    final r = AiChatResponse.fromJson({
      'sessionId': 's1',
      'title': 'Land',
      'language': 'ta',
      'needsAdminSupport': true,
      'supportReason': 'Dispute',
      'actions': [
        {'type': 'open_property', 'propertyId': 'p1', 'propertyTitle': 'Plot'}
      ],
      'message': {
        'id': 'm1',
        'sessionId': 's1',
        'sender': 'ASSISTANT',
        'message': 'வணக்கம்',
        'language': 'ta',
        'messageType': 'TEXT',
        'createdAt': '2026-11-28T10:00:00Z',
      },
    });
    expect(r.message.isAssistant, isTrue);
    expect(r.message.message, 'வணக்கம்');
    expect(r.message.needsAdminSupport, isTrue);
    expect(r.actions.single.type, 'OPEN_PROPERTY');
  });

  test('failed send keeps the text and retry succeeds', () async {
    final repo = _FakeRepo();
    final container = ProviderContainer(
      overrides: [aiChatRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(aiChatProvider.notifier);

    await notifier.send('Find land near Pondicherry');
    var s = container.read(aiChatProvider);
    expect(s.messages.single.status, AiMessageStatus.failed);
    expect(s.failedText, 'Find land near Pondicherry');
    expect(s.error, isNotNull);

    repo.fail = false;
    await notifier.retry();
    s = container.read(aiChatProvider);
    expect(repo.calls, 2);
    expect(s.sessionId, 's1');
    expect(s.messages.length, 2);
    expect(s.messages.first.status, AiMessageStatus.sent);
    expect(s.messages.last.isAssistant, isTrue);
    expect(s.error, isNull);
  });

  test('empty or whitespace messages are ignored', () async {
    final repo = _FakeRepo();
    final container = ProviderContainer(
      overrides: [aiChatRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    await container.read(aiChatProvider.notifier).send('   ');
    expect(repo.calls, 0);
    expect(container.read(aiChatProvider).messages, isEmpty);
  });
}
