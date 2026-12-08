import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_estate/core/network/api_client.dart';
import 'package:indo_estate/features/ai_assistant/ai_action.dart';
import 'package:indo_estate/features/ai_assistant/data/ai_chat_remote_data_source.dart';
import 'package:indo_estate/features/ai_assistant/data/ai_chat_repository.dart';

import 'package:indo_estate/features/ai_assistant/models/ai_chat_message.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_response.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_language.dart';
import 'package:indo_estate/features/ai_assistant/presentation/ai_chat_screen.dart';
import 'package:indo_estate/features/ai_assistant/providers/ai_chat_provider.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_engine.dart';
import 'package:indo_estate/features/ai_assistant/voice/fake_voice_engines.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_chat_input.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_message_bubble.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_quick_questions.dart';
import 'package:indo_estate/features/role_switcher/data/app_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRepo extends AiChatRepository {
  _FakeRepo() : super(AiChatRemoteDataSource(ApiClient()));

  @override
  Future<List<AiLanguage>> languages() async => [AiLanguage.english];

  @override
  Future<AiChatResponse> sendMessage({
    required String message,
    String? sessionId,
    String? preferredLanguage,
  }) async =>
      AiChatResponse.fromJson({
        'sessionId': 's1',
        'title': 'Site visit',
        'language': 'en',
        'needsAdminSupport': false,
        'actions': [],
        'message': {
          'id': 'a1',
          'sessionId': 's1',
          'sender': 'ASSISTANT',
          'message': 'Open a property and tap Schedule Site Visit.',
          'language': 'en',
          'messageType': 'TEXT',
          'createdAt': '2026-11-28T10:00:00Z',
        },
      });
}

Widget _wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('quick questions differ for buyer and seller', (tester) async {
    String? tapped;
    await tester.pumpWidget(_wrap(
        AiQuickQuestions(mode: AppMode.buyer, onSelected: (q) => tapped = q)));
    expect(find.text('Find land near my location.'), findsOneWidget);
    expect(find.text('How do I add my property?'), findsNothing);
    await tester.tap(find.text('How can I book a site visit?'));
    expect(tapped, 'How can I book a site visit?');

    await tester.pumpWidget(
        _wrap(AiQuickQuestions(mode: AppMode.seller, onSelected: (_) {})));
    expect(find.text('How do I add my property?'), findsOneWidget);
    expect(find.text('Find land near my location.'), findsNothing);
  });

  testWidgets('assistant bubble shows actions and support prompt',
      (tester) async {
    AiAction? action;
    var supportTapped = false;
    final msg = AiChatMessage(
      id: 'm1',
      sessionId: 's1',
      sender: 'ASSISTANT',
      message: 'Here is one listing.',
      language: 'en',
      createdAt: DateTime(2026, 11, 28, 15, 5),
      actions: const [
        AiAction(type: 'OPEN_PROPERTY', propertyId: 'p1', propertyTitle: 'Farm')
      ],
      needsAdminSupport: true,
      supportReason: 'Needs a person.',
    );
    await tester.pumpWidget(_wrap(AiMessageBubble(
      message: msg,
      onAction: (a) => action = a,
      onCreateSupport: () => supportTapped = true,
    )));
    expect(find.text('Here is one listing.'), findsOneWidget);
    expect(find.text('3:05 PM'), findsOneWidget);
    await tester.tap(find.text('View Farm'));
    expect(action?.propertyId, 'p1');
    await tester.tap(find.text('Create support request'));
    expect(supportTapped, isTrue);
  });

  testWidgets('send button is disabled until there is text', (tester) async {
    var sent = 0;
    final controller = TextEditingController();
    final focus = FocusNode();
    Widget build(bool can) => MaterialApp(
          home: Scaffold(
            body: AiChatInput(
              controller: controller,
              focusNode: focus,
              canSend: can,
              onSend: () => sent++,
            ),
          ),
        );
    await tester.pumpWidget(build(false));
    await tester.tap(find.byTooltip('Send'));
    expect(sent, 0);
    await tester.pumpWidget(build(true));
    await tester.tap(find.byTooltip('Send'));
    expect(sent, 1);
  });

  testWidgets('chat screen: welcome, quick question, reply appears',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        aiChatRepositoryProvider.overrideWithValue(_FakeRepo()),
        aiSttEngineProvider.overrideWithValue(FakeStt()),
        aiTtsEngineProvider.overrideWithValue(FakeTts()),
      ],
      child: const MaterialApp(home: AiChatScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Indo Estate AI Assistant'), findsOneWidget);
    expect(find.textContaining('Welcome to Indo Estate'), findsOneWidget);
    expect(find.text('Find land near my location.'), findsOneWidget);

    await tester.tap(find.text('How can I book a site visit?'));
    await tester.pumpAndSettle();

    expect(find.text('How can I book a site visit?'), findsOneWidget);
    expect(find.textContaining('Schedule Site Visit'), findsOneWidget);
  });

  testWidgets('voice: mic fills the input for review and does not send',
      (tester) async {
    final stt = FakeStt();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        aiChatRepositoryProvider.overrideWithValue(_FakeRepo()),
        aiSttEngineProvider.overrideWithValue(stt),
        aiTtsEngineProvider.overrideWithValue(FakeTts()),
      ],
      child: const MaterialApp(home: AiChatScreen()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Speak your message'));
    await tester.pumpAndSettle();
    expect(find.text('Listening\u2026 speak now'), findsOneWidget);

    stt.resultCb!('show plots near Pondicherry', true, 0.9);
    await tester.pumpAndSettle();

    expect(find.text('show plots near Pondicherry'), findsOneWidget);
    expect(find.textContaining('check it before sending'), findsOneWidget);
    expect(find.textContaining('Schedule Site Visit'), findsNothing);
  });
}
