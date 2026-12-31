import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/voice_auto_send_controller.dart';
import 'package:lotti/features/agents/ui/chat/agent_chat_view.dart';
import 'package:lotti/features/agents/ui/chat/agent_typing_indicator.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/transcript_correction_rows.dart';
import 'package:lotti/features/ai/util/inference_provider_resolver.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech_dictionary/repository/speech_dictionary_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';
import '../evolution/widgets/evolution_recorder_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  setUpAll(loadAppFonts);

  // A person's briefing agent is named after the person; the consumer must
  // be able to address the agent instead, while every other chat keeps
  // talking to the agent by its own name.
  for (final (label, emptyMessage, composerHint, expectEmpty, expectHint) in [
    (
      'defaults address the agent by name',
      null,
      null,
      'Start a conversation with Habitat Watcher.',
      'Talk to Habitat Watcher…',
    ),
    (
      'a consumer can word both itself',
      'Ask the watcher about the habitat.',
      'Ask about the habitat…',
      'Ask the watcher about the habitat.',
      'Ask about the habitat…',
    ),
  ]) {
    testWidgets('empty state and composer hint: $label', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'agent',
              agentName: 'Habitat Watcher',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              history: const AsyncData([]),
              emptyMessage: emptyMessage,
              composerHint: composerHint,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(expectEmpty), findsOneWidget);
      expect(find.text(expectHint), findsOneWidget);
    });
  }

  group('stopping and decorating', () {
    final history = AsyncData([
      AgentChatMessage(
        id: 'a',
        role: AgentChatRole.user,
        text: 'Monday?',
        createdAt: DateTime(2026, 9, 14),
      ),
      AgentChatMessage(
        id: 'b',
        role: AgentChatRole.agent,
        text: 'Monday.',
        createdAt: DateTime(2026, 9, 14, 1),
      ),
    ]);

    Future<void> pumpView(
      WidgetTester tester, {
      required bool isSending,
      VoidCallback? onStop,
      AgentUserMessageDecorator? decorator,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'agent',
              agentName: 'Habitat Watcher',
              draft: '',
              isSending: isSending,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              onStop: onStop,
              userMessageDecorator: decorator,
              history: history,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('while sending, the composer offers Stop, which the host '
        'is told of', (tester) async {
      var stops = 0;
      await pumpView(tester, isSending: true, onStop: () => stops++);

      await tester.tap(find.byKey(DesignSystemChatInputKeys.stop));
      await tester.pump();

      expect(stops, 1);
    });

    testWidgets('with nothing on its way there is no Stop', (tester) async {
      await pumpView(tester, isSending: false, onStop: () {});

      expect(find.byKey(DesignSystemChatInputKeys.stop), findsNothing);
      expect(find.byKey(DesignSystemChatInputKeys.mic), findsOneWidget);
    });

    testWidgets("the host's decorator wraps the user's bubbles, never "
        "the agent's", (tester) async {
      final decorated = <String>[];
      await pumpView(
        tester,
        isSending: false,
        decorator: (context, message, bubble) {
          decorated.add(message.id);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [bubble, Text('under ${message.id}')],
          );
        },
      );

      expect(decorated, ['a']);
      expect(find.text('under a'), findsOneWidget);
      expect(find.text('Monday?'), findsOneWidget);
      expect(find.text('Monday.'), findsOneWidget);
    });
  });

  testWidgets('a divider builder places its widget above a message, keyed '
      'to it, and is handed the message before', (tester) async {
    final seen = <(String, String?)>[];
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'agent',
            agentName: 'Habitat Watcher',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
            history: AsyncData([
              AgentChatMessage(
                id: 'a',
                role: AgentChatRole.user,
                text: 'Monday?',
                createdAt: DateTime(2026, 9, 14),
              ),
              AgentChatMessage(
                id: 'b',
                role: AgentChatRole.agent,
                text: 'Monday.',
                createdAt: DateTime(2026, 9, 14, 1),
              ),
              AgentChatMessage(
                id: 'c',
                role: AgentChatRole.user,
                text: 'Tuesday?',
                createdAt: DateTime(2026, 9, 15),
              ),
            ]),
            dividerBuilder: (_, message, previous) {
              seen.add((message.id, previous?.id));
              if (previous != null &&
                  previous.createdAt.day == message.createdAt.day) {
                return null;
              }
              return Text('Day ${message.createdAt.day}');
            },
          ),
        ),
      ),
    );
    await tester.pump();

    expect(seen, [('a', null), ('b', 'a'), ('c', 'b')]);
    expect(find.text('Day 14'), findsOneWidget);
    expect(find.text('Day 15'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-chat-divider-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-chat-divider-b')), findsNothing);
    expect(find.byKey(const ValueKey('goal-chat-divider-c')), findsOneWidget);
    // Above its message, not below.
    expect(
      tester.getBottomLeft(find.text('Day 15')).dy,
      lessThanOrEqualTo(
        tester.getTopLeft(find.byKey(const ValueKey('goal-chat-message-c'))).dy,
      ),
    );
  });

  testWidgets('an overlay floats over the thread, never the composer, and '
      'the thread keeps the inset free after its last message', (
    tester,
  ) async {
    var overlayTaps = 0;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'agent',
            agentName: 'Habitat Watcher',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
            history: AsyncData([
              AgentChatMessage(
                id: 'a',
                role: AgentChatRole.user,
                text: 'Monday?',
                createdAt: DateTime(2026, 9, 14),
              ),
            ]),
            threadOverlay: Align(
              alignment: Alignment.bottomRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => overlayTaps++,
                child: const SizedBox(
                  key: Key('overlay'),
                  width: 100,
                  height: 150,
                ),
              ),
            ),
            threadBottomInset: 166,
          ),
        ),
      ),
    );
    await tester.pump();

    final overlay = tester.getRect(find.byKey(const Key('overlay')));
    final composer = tester.getRect(find.byType(DesignSystemChatInput));
    // At the thread's foot, right above the composer, not over it.
    expect(overlay.bottom, lessThanOrEqualTo(composer.top));
    await tester.tap(find.byKey(const Key('overlay')));
    expect(overlayTaps, 1);
    final list = tester.widget<ListView>(find.byType(ListView));
    final tokens = tester.element(find.byType(ListView)).designTokens;
    expect(
      (list.padding! as EdgeInsets).bottom,
      tokens.spacing.step5 + 166,
    );
    // Where it does not paint, the thread is reachable.
    expect(find.text('Monday?').hitTestable(), findsOneWidget);
  });

  testWidgets('a wheel over the overlay scrolls the thread unless the overlay '
      'claims it, and an inset taller than the thread is capped at half of '
      'it', (tester) async {
    var claim = false;
    var claimed = 0;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'agent',
            agentName: 'Habitat Watcher',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
            history: AsyncData([
              for (var i = 0; i < 40; i++)
                AgentChatMessage(
                  id: 'm$i',
                  role: AgentChatRole.user,
                  text: 'Message $i',
                  createdAt: DateTime(2026, 9, 14),
                ),
            ]),
            // Covers the whole thread, as a card at Demo size does.
            threadOverlay: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerSignal: (event) {
                if (!claim) return;
                GestureBinding.instance.pointerSignalResolver.register(
                  event,
                  (_) => claimed++,
                );
              },
              child: const SizedBox.expand(key: Key('overlay')),
            ),
            threadBottomInset: 5000,
          ),
        ),
      ),
    );
    await tester.pump();

    final list = find.byType(ListView);
    final tokens = tester.element(list).designTokens;
    expect(
      (tester.widget<ListView>(list).padding! as EdgeInsets).bottom,
      tokens.spacing.step5 + tester.getSize(list).height / 2,
    );

    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)).first,
        )
        .position;
    // Following the thread: its end, still in view above the capped inset.
    expect(position.pixels, position.maxScrollExtent);
    final viewport = tester.getRect(list);
    final last = tester.getRect(find.text('Message 39'));
    expect(last.top, greaterThanOrEqualTo(viewport.top));
    expect(last.bottom, lessThanOrEqualTo(viewport.center.dy));

    Future<void> wheel() async {
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(find.byKey(const Key('overlay'))),
          scrollDelta: const Offset(0, -120),
        ),
      );
      await tester.pump();
    }

    final end = position.pixels;
    await wheel();
    expect(position.pixels, end - 120);

    claim = true;
    await wheel();
    expect(claimed, 1);
    expect(position.pixels, end - 120);
  });

  testWidgets('question recovery stays outside the user bubble', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'agent',
            agentName: 'Habitat Watcher',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
            history: AsyncData([
              AgentChatMessage(
                id: 'question',
                role: AgentChatRole.user,
                text: 'Which feeder?',
                createdAt: DateTime(2026, 9, 12),
              ),
            ]),
            conversationId: 'query',
            composerEnabled: false,
            groupAttachmentsWithReply: true,
            attachmentBuilder: (_, _) => const Text('Retry this question'),
          ),
        ),
      ),
    );
    await tester.pump();
    final bubble = find.byKey(const ValueKey('goal-chat-message-question'));
    final recovery = find.text('Retry this question');
    expect(find.descendant(of: bubble, matching: recovery), findsNothing);
    expect(
      tester.getTopLeft(recovery).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(bubble).dy),
    );
  });

  testWidgets("a host's composer leading takes the helper line's place, "
      'and without one the composer is as it was', (tester) async {
    Future<void> pump({Widget? leading}) => tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'agent',
            agentName: 'Habitat Watcher',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
            history: const AsyncData([]),
            composerLeading: leading,
          ),
        ),
      ),
    );

    await pump(leading: const Text('Penguin Operations', key: Key('chip')));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(DesignSystemChatInput),
        matching: find.byKey(const Key('chip')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(DesignSystemChatInputKeys.helper), findsNothing);

    await pump();
    await tester.pump();
    expect(find.byKey(const Key('chip')), findsNothing);
    expect(
      tester
          .widget<DesignSystemChatInput>(
            find.byType(DesignSystemChatInput),
          )
          .leading,
      isNull,
    );
  });

  testWidgets('reply links keep message attribution and accessible actions', (
    tester,
  ) async {
    // The clock is the device's, not the app language's.
    tester.platformDispatcher.localeTestValue = const Locale('fr');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final semantics = tester.ensureSemantics();
    final taps = <(AgentChatMessage, String, String)>[];
    final message = AgentChatMessage(
      id: 'feeder-reply',
      role: AgentChatRole.agent,
      text: 'See the [Decision](query-source:feeder).',
      createdAt: DateTime(2026, 9, 10, 9),
    );
    try {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'agent',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              composerEnabled: false,
              history: AsyncData([message]),
              onLinkTap: (message, url, title) =>
                  taps.add((message, url, title)),
            ),
          ),
          locale: const Locale('fr'),
        ),
      );
      await tester.pump();
      expect(find.bySemanticsLabel('Juno à 09:00'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Juno, 09:00 : ${message.text}'),
        findsNothing,
      );
      final link = find.bySemanticsLabel('Decision');
      expect(
        tester
            .getSemantics(link)
            .getSemanticsData()
            .hasAction(
              SemanticsAction.tap,
            ),
        isTrue,
      );
      await tester.tap(find.text('Decision', findRichText: true));
      expect(taps, [(message, 'query-source:feeder', 'Decision')]);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    }
  });

  testWidgets(
    'supporting evidence belongs to its reply surface and reading width',
    (tester) async {
      final message = AgentChatMessage(
        id: 'reply',
        role: AgentChatRole.agent,
        text: 'The feeder was approved.',
        createdAt: DateTime(2026, 9, 10),
      );
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'agent',
              agentName: 'Habitat Watcher',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              history: AsyncData([message]),
              conversationId: 'query',
              composerEnabled: false,
              groupAttachmentsWithReply: true,
              replyTextStyle: dsTokensLight.typography.styles.body.bodySmall,
              attachmentBuilder: (_, _) => const SizedBox(
                width: double.infinity,
                child: Text('Exact approved passage'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final reply = find.byKey(const ValueKey('goal-chat-message-reply'));
      final evidence = find.text('Exact approved passage');
      expect(find.descendant(of: reply, matching: evidence), findsOneWidget);
      expect(
        tester.getRect(reply).contains(tester.getTopLeft(evidence)),
        isTrue,
      );
      expect(tester.getSize(evidence).width, lessThanOrEqualTo(520));
      expect(
        tester.widget<GptMarkdown>(find.byType(GptMarkdown)).style!.fontSize,
        dsTokensLight.typography.styles.body.bodySmall.fontSize,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a scoped history bypasses the agent log and can disable composition',
    (tester) async {
      var logReads = 0;
      final message = AgentChatMessage(
        id: 'query-reply',
        role: AgentChatRole.agent,
        text: 'The feeder was approved.',
        createdAt: DateTime(2026, 9, 10),
      );
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'agent',
              agentName: 'Habitat Watcher',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              history: AsyncData([message]),
              conversationId: 'query-chat',
              composerEnabled: false,
              scrollOnReplies: false,
              attachmentBuilder: (_, _) => const Text('Exact approved passage'),
              footer: const Text('Archived fixture'),
            ),
          ),
          overrides: [
            agentChatProjectionProvider('agent').overrideWith((ref) async {
              logReads++;
              return [];
            }),
          ],
        ),
      );
      await tester.pump();
      expect(logReads, 0);
      expect(find.text('The feeder was approved.'), findsOneWidget);
      expect(find.text('Exact approved passage'), findsOneWidget);
      expect(find.text('Archived fixture'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    },
  );
  testWidgets('the visible message footer follows locale word order', (
    tester,
  ) async {
    // The clock is the device's, not the app language's.
    tester.platformDispatcher.localeTestValue = const Locale('fr');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'goal-1',
            agentName: 'Juno',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
          ),
        ),
        locale: const Locale('fr'),
        overrides: [
          agentChatProjectionProvider('goal-1').overrideWith(
            (ref) async => [
              AgentChatMessage(
                id: '1',
                role: AgentChatRole.agent,
                text: 'On y va.',
                createdAt: DateTime(2026, 8, 11, 9),
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Juno à 09:00'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Juno, 09:00 : On y va.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('On y va.'), findsNothing);
    expect(find.bySemanticsLabel('Juno à 09:00'), findsNothing);
  });

  testWidgets('renders persisted roles and forwards a composed message', (
    tester,
  ) async {
    var draft = '';
    var sent = false;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: draft,
              isSending: false,
              onDraftChanged: (value) => setState(() => draft = value),
              onSend: () => sent = true,
              onRetry: () {},
            ),
          ),
        ),
        overrides: [
          agentChatProjectionProvider('goal-1').overrideWith(
            (ref) async => [
              AgentChatMessage(
                id: '1',
                role: AgentChatRole.agent,
                text: 'How did the gym go?',
                createdAt: DateTime(2026, 8, 11, 9),
              ),
              AgentChatMessage(
                id: '2',
                role: AgentChatRole.user,
                text: 'I went this morning.',
                createdAt: DateTime(2026, 8, 11, 9, 1),
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('How did the gym go?'), findsOneWidget);
    expect(find.text('I went this morning.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Keep me honest.');
    await tester.pump();
    expect(draft, 'Keep me honest.');
    await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
    expect(sent, isTrue);
  });

  testWidgets('shows the in-flight and retry states without losing history', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'goal-1',
            agentName: 'Juno',
            draft: 'Still here',
            isSending: true,
            hasFailedTurn: true,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () => retried = true,
          ),
        ),
        overrides: [
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
        ],
      ),
    );
    // The waiting dots pulse for as long as she answers, so the
    // frame is pumped, not settled.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AgentTypingIndicator), findsOneWidget);
    expect(find.text("That didn't send."), findsOneWidget);
    expect(find.text('Juno is replying…'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    expect(retried, isTrue);
  });

  testWidgets(
    'custom activity label describes composer and thinking semantics',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Scaffold(
              body: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: '',
                isSending: true,
                sendingLabel: 'Searching linked notes and recordings…',
                history: const AsyncData([]),
                onDraftChanged: (_) {},
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          find.text('Searching linked notes and recordings…'),
          findsOneWidget,
        );
        expect(find.text('Juno is replying…'), findsNothing);
        expect(
          find.bySemanticsLabel(
            RegExp(RegExp.escape('Searching linked notes and recordings…')),
          ),
          findsWidgets,
        );
        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape('Juno is replying…'))),
          findsNothing,
        );
        expect(
          tester.widget<TextField>(find.byType(TextField)).enabled,
          isFalse,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('renders agent markdown and expands a collapsed long reply', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final longReply = List.generate(
        12,
        (index) => '${index + 1}. **Coaching point ${index + 1}** — details',
      ).join('\n');

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              onLinkTap: (_, _, _) {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider('goal-1').overrideWith(
              (ref) async => [
                AgentChatMessage(
                  id: 'long-reply',
                  role: AgentChatRole.agent,
                  text: longReply,
                  createdAt: DateTime(2026, 8, 11, 9),
                ),
              ],
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AgentMarkdownView), findsOneWidget);
      expect(
        tester.widget<GptMarkdown>(find.byType(GptMarkdown)).data,
        longReply,
      );
      // Height-based collapse: `GptMarkdown.maxLines` counts each block
      // element as one line, so it never truncated numbered coaching lists.
      // The clamp is a clipped viewport instead.
      const collapseClip = ValueKey('agent-reply-collapse');
      expect(find.byKey(collapseClip), findsOneWidget);
      final collapsedHeight = tester.getSize(find.byKey(collapseClip)).height;
      expect(find.text('Show more'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Show more'))
            .flagsCollection
            .isExpanded,
        Tristate.isFalse,
      );

      await tester.tap(find.text('Show more'));
      await tester.pumpAndSettle();

      expect(find.text('Show less'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Show less'))
            .flagsCollection
            .isExpanded,
        Tristate.isTrue,
      );
      expect(find.byKey(collapseClip), findsNothing);
      expect(
        tester.getSize(find.byType(AgentMarkdownView)).height,
        greaterThan(collapsedHeight),
      );

      await tester.tap(find.text('Show less'));
      await tester.pumpAndSettle();

      expect(find.byKey(collapseClip), findsOneWidget);
      expect(find.text('Show more'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    }
  });

  testWidgets('a reply that fits the collapsed viewport shows no toggle', (
    tester,
  ) async {
    // The toggle is measurement-driven: content that renders inside the
    // collapsed viewport must not offer a Show more that would do nothing.
    const wideShortReply = 'Nice work today — both habits are on track.';

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: AgentChatView(
            agentId: 'goal-1',
            agentName: 'Juno',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
          ),
        ),
        overrides: [
          agentChatProjectionProvider('goal-1').overrideWith(
            (ref) async => [
              AgentChatMessage(
                id: 'wide-short-reply',
                role: AgentChatRole.agent,
                text: wideShortReply,
                createdAt: DateTime(2026, 8, 11, 9),
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Show more'), findsNothing);
    expect(find.text('Show less'), findsNothing);
  });

  testWidgets('restores an externally retained draft and submits it from the '
      'keyboard', (tester) async {
    var draft = '';
    var sent = false;
    late StateSetter rebuild;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return Scaffold(
              body: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: draft,
                isSending: false,
                onDraftChanged: (value) => setState(() => draft = value),
                onSend: () => sent = true,
                onRetry: () {},
              ),
            );
          },
        ),
        overrides: [
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    rebuild(() => draft = 'Recovered draft');
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Recovered draft',
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(sent, isTrue);
  });

  testWidgets(
    'distinguishes a failed history load from an empty conversation',
    (
      tester,
    ) async {
      final harness = makeTestableWidgetWithContainer(
        Scaffold(
          body: AgentChatView(
            agentId: 'goal-1',
            agentName: 'Juno',
            draft: '',
            isSending: false,
            onDraftChanged: (_) {},
            onSend: () {},
            onRetry: () {},
          ),
        ),
        overrides: [
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => throw StateError('database offline')),
        ],
        retry: (_, _) => null,
      );
      addTearDown(harness.container.dispose);
      await tester.pumpWidget(harness.widget);
      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't load this conversation right now."),
        findsOneWidget,
      );
      expect(find.textContaining('Start a conversation'), findsNothing);
    },
  );

  testWidgets('editing a draft does not pull a scrolled conversation down', (
    tester,
  ) async {
    var draft = '';
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: SizedBox(
              height: 420,
              child: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: draft,
                isSending: false,
                onDraftChanged: (value) => setState(() => draft = value),
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
        ),
        overrides: [
          agentChatProjectionProvider('goal-1').overrideWith(
            (ref) async => [
              for (var index = 0; index < 30; index++)
                AgentChatMessage(
                  id: '$index',
                  role: AgentChatRole.agent,
                  text: 'Message $index with enough text to occupy a row.',
                  createdAt: DateTime(2026, 8, 11, 9, index),
                ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 5000));
    await tester.pumpAndSettle();
    expect(find.textContaining('Message 0'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Still reading');
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Message 0'), findsOneWidget);
    expect(find.textContaining('Message 29'), findsNothing);
  });

  group('under reduced motion, the reader’s own turn is landed on', () {
    Future<ScrollPosition Function()> catchUp(
      WidgetTester tester, {
      required List<AgentChatMessage> history,
      required String ownTurn,
    }) async {
      var thread = history;
      late StateSetter updateHost;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          StatefulBuilder(
            builder: (context, setState) {
              updateHost = setState;
              return Scaffold(
                body: MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(disableAnimations: true),
                  child: SizedBox(
                    height: 420,
                    child: AgentChatView(
                      agentId: 'goal-1',
                      agentName: 'Juno',
                      draft: '',
                      isSending: false,
                      history: AsyncData(thread),
                      scrollOnReplies: false,
                      onDraftChanged: (_) {},
                      onSend: () {},
                      onRetry: () {},
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 100000));
      await tester.pumpAndSettle();
      ScrollPosition position() => tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      expect(position().pixels, 0);

      updateHost(
        () => thread = [
          ...thread,
          AgentChatMessage(
            id: 'mine',
            role: AgentChatRole.user,
            text: ownTurn,
            createdAt: DateTime(2026, 8, 11, 11),
          ),
        ],
      );
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump();
      }
      return position;
    }

    testWidgets('past rows the list had only estimated, far below', (
      tester,
    ) async {
      // Short rows up top and tall ones below: from the top, the list's
      // guess at its end falls thousands of pixels short of the real one.
      final position = await catchUp(
        tester,
        history: [
          for (var index = 0; index < 60; index++)
            AgentChatMessage(
              id: '$index',
              role: AgentChatRole.agent,
              text: index < 30
                  ? 'Row $index'
                  : 'Row $index ${'with a great deal more to say ' * 12}',
              createdAt: DateTime(2026, 8, 11, 9, index),
            ),
        ],
        ownTurn: 'My own turn',
      );

      expect(position().extentAfter, 0);
      expect(find.text('My own turn'), findsOneWidget);
    });

    testWidgets('when only the turn itself outgrows the estimate', (
      tester,
    ) async {
      // Even rows, and a turn taller than them: the jump lands with the
      // end laid out but a little short of it.
      final position = await catchUp(
        tester,
        history: [
          for (var index = 0; index < 60; index++)
            AgentChatMessage(
              id: '$index',
              role: AgentChatRole.agent,
              text: 'Row $index',
              createdAt: DateTime(2026, 8, 11, 9, index),
            ),
        ],
        ownTurn: 'My own turn ${'and more of it ' * 30}',
      );

      expect(position().extentAfter, 0);
    });
  });

  testWidgets('without reply scrolling, only the reader’s own message pulls '
      'a scrolled conversation to the latest', (tester) async {
    AgentChatMessage message(int index, AgentChatRole role) => AgentChatMessage(
      id: '$index',
      role: role,
      text: 'Message $index with enough text to occupy a row.',
      createdAt: DateTime(2026, 8, 11, 9, index),
    );
    var history = [
      for (var index = 0; index < 30; index++)
        message(index, AgentChatRole.agent),
    ];
    late StateSetter updateHost;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        StatefulBuilder(
          builder: (context, setState) {
            updateHost = setState;
            return Scaffold(
              body: SizedBox(
                height: 420,
                child: AgentChatView(
                  agentId: 'goal-1',
                  agentName: 'Juno',
                  draft: '',
                  isSending: false,
                  history: AsyncData(history),
                  scrollOnReplies: false,
                  onDraftChanged: (_) {},
                  onSend: () {},
                  onRetry: () {},
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 5000));
    await tester.pumpAndSettle();
    expect(find.textContaining('Message 0'), findsOneWidget);

    updateHost(() => history = [...history, message(30, AgentChatRole.agent)]);
    await tester.pumpAndSettle();
    expect(find.textContaining('Message 0'), findsOneWidget);
    expect(find.textContaining('Message 30'), findsNothing);

    ScrollPosition position() => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    expect(position().pixels, 0);

    updateHost(() => history = [...history, message(31, AgentChatRole.user)]);
    await tester.pump();
    await tester.pump();
    // Caught up with by a glide, not jumped to.
    expect(position().pixels, lessThan(position().maxScrollExtent / 4));
    for (var frame = 0; frame < 15; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(position().extentAfter, 0);
    expect(find.textContaining('Message 31'), findsOneWidget);
    expect(find.textContaining('Message 0'), findsNothing);

    // An answer that starts growing while the catch-up still runs is not
    // followed: the reader keeps its beginning and evidence in view.
    updateHost(() => history = [...history, message(32, AgentChatRole.user)]);
    await tester.pump();
    await tester.pump();
    updateHost(
      () => history = [
        ...history,
        AgentChatMessage(
          id: 'answer',
          role: AgentChatRole.agent,
          text: 'Answer begins here. ${'More evidence follows. ' * 120}',
          createdAt: DateTime(2026, 8, 11, 10),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Message 32'), findsOneWidget);
    // The (collapsed) answer stands below, its first line in view.
    expect(position().extentAfter, greaterThan(200));
    expect(
      tester.getRect(find.textContaining('Answer begins here')).top,
      lessThan(tester.getRect(find.byType(ListView)).bottom),
    );
  });

  group('following the latest as the thread grows', () {
    late StateSetter updateHost;
    late double cardHeight;
    late bool reduceMotion;
    late bool sending;
    late List<AgentChatMessage> history;
    late String conversation;

    Future<void> pumpThread(
      WidgetTester tester, {
      bool scrollOnReplies = true,
      bool settle = true,
    }) async {
      cardHeight = 10;
      reduceMotion = false;
      sending = false;
      conversation = 'day-1';
      history = [
        for (var index = 0; index < 30; index++)
          AgentChatMessage(
            id: '$index',
            role: AgentChatRole.agent,
            text: 'Message $index with enough text to occupy a row.',
            createdAt: DateTime(2026, 8, 11, 9, index),
          ),
      ];
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          StatefulBuilder(
            builder: (context, setState) {
              updateHost = setState;
              return Scaffold(
                body: MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(disableAnimations: reduceMotion),
                  child: SizedBox(
                    height: 420,
                    child: AgentChatView(
                      agentId: 'goal-1',
                      agentName: 'Juno',
                      draft: '',
                      isSending: sending,
                      history: AsyncData(history),
                      conversationId: conversation,
                      scrollOnReplies: scrollOnReplies,
                      onDraftChanged: (_) {},
                      onSend: () {},
                      onRetry: () {},
                      // The latest reply's card arrives after the reply, as
                      // a door's answer does, and grows the thread with no
                      // new message.
                      attachmentBuilder: (context, message) =>
                          message.id == '29'
                          ? SizedBox(
                              key: const ValueKey('late-card'),
                              height: cardHeight,
                            )
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      if (settle) await tester.pumpAndSettle();
    }

    ScrollPosition position(WidgetTester tester) => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;

    Future<void> grow(WidgetTester tester) async {
      updateHost(() => cardHeight = 600);
      await tester.pumpAndSettle();
    }

    testWidgets('at the bottom, it follows a card that lands after the '
        'reply', (tester) async {
      await pumpThread(tester);
      expect(position(tester).extentAfter, 0);

      await grow(tester);

      expect(position(tester).extentAfter, 0);
      expect(
        tester.getRect(find.byKey(const ValueKey('late-card'))).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(ListView)).bottom),
      );
    });

    testWidgets('scrolled up to read, the reader keeps their place', (
      tester,
    ) async {
      await pumpThread(tester);
      await tester.drag(find.byType(ListView), const Offset(0, 5000));
      await tester.pumpAndSettle();

      await grow(tester);

      expect(position(tester).pixels, 0);
      expect(find.textContaining('Message 0'), findsOneWidget);
    });

    testWidgets('a host that keeps replies where they start is not '
        'followed as they grow', (tester) async {
      await pumpThread(tester, scrollOnReplies: false);
      await tester.drag(find.byType(ListView), const Offset(0, -20000));
      await tester.pumpAndSettle();
      final before = position(tester).extentAfter;

      await grow(tester);

      // The card grew by hundreds of pixels below the reader, who stayed.
      expect(position(tester).extentAfter, greaterThan(before + 400));
    });

    Future<void> wheel(WidgetTester tester, double dy) async {
      final center = tester.getCenter(find.byType(ListView));
      await tester.sendEventToBinding(PointerScrollEvent(position: center));
      await tester.sendEventToBinding(
        PointerScrollEvent(position: center, scrollDelta: Offset(0, dy)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('scrolled up with a wheel, the reader keeps their place too', (
      tester,
    ) async {
      await pumpThread(tester);
      await wheel(tester, -5000);
      final reading = position(tester).pixels;
      expect(reading, lessThan(position(tester).maxScrollExtent));

      await grow(tester);

      expect(position(tester).pixels, reading);
    });

    testWidgets('wheeled back to the bottom, it follows again', (tester) async {
      await pumpThread(tester);
      await wheel(tester, -5000);
      await wheel(tester, 20000);

      await grow(tester);

      expect(position(tester).extentAfter, 0);
    });

    testWidgets('dragged up from the bottom a little at a time, the reader '
        'gets all the way to the top', (tester) async {
      // Rows of very different heights, as a long thread has: each one laid
      // out above the viewport corrects the list's guess at its extent, so
      // the metrics change under every slow drag.
      final history = [
        for (var index = 0; index < 60; index++)
          AgentChatMessage(
            id: '$index',
            role: AgentChatRole.agent,
            text: 'Message $index ${'word ' * (index.isEven ? 40 : 2)}',
            createdAt: DateTime(2026, 8, 11, 9, index),
          ),
      ];
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: SizedBox(
              height: 420,
              child: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: '',
                isSending: false,
                history: AsyncData(history),
                onDraftChanged: (_) {},
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(position(tester).extentAfter, 0);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ListView)),
      );
      for (var step = 0; step < 1000; step++) {
        await gesture.moveBy(const Offset(0, 8));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(position(tester).pixels, 0);
      expect(find.textContaining('Message 0'), findsOneWidget);
    });

    /// A reply arrives after the thread opened, ending the opening's pin,
    /// and is followed to the end.
    Future<void> replyArrives(WidgetTester tester) async {
      updateHost(
        () => history = [
          ...history,
          AgentChatMessage(
            id: '30',
            role: AgentChatRole.agent,
            text: 'A new reply.',
            createdAt: DateTime(2026, 8, 11, 10),
          ),
        ],
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opening, it holds the end at once while what loads late '
        'lands — no glide', (tester) async {
      await pumpThread(tester);
      expect(position(tester).extentAfter, 0);

      // The latest reply's card loads after the thread opened: the end is
      // held the next frame, with nothing to watch scroll by.
      updateHost(() => cardHeight = 600);
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(position(tester).extentAfter, 0);
    });

    testWidgets("a reader who takes over in the opening's first frames is "
        'not pulled back down', (tester) async {
      // One frame: the opening jumps, and queues its check of the end.
      await pumpThread(tester, settle: false);

      // Before that check, the reader goes up and a late card lands.
      position(tester).jumpTo(0);
      updateHost(() => cardHeight = 600);
      await tester.pumpAndSettle();

      expect(position(tester).pixels, 0);
    });

    testWidgets('another conversation in the same view opens at its end at '
        'once', (tester) async {
      await pumpThread(tester);
      await replyArrives(tester);
      // The reader went up in the old thread.
      position(tester).jumpTo(0);
      await tester.pumpAndSettle();

      updateHost(
        () => (
          conversation = 'day-2',
          history = [
            for (var index = 0; index < 30; index++)
              AgentChatMessage(
                id: 'next-$index',
                role: AgentChatRole.agent,
                text: 'Tomorrow $index with enough text to occupy a row.',
                createdAt: DateTime(2026, 8, 12, 9, index),
              ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(position(tester).extentAfter, 0);
    });

    testWidgets('a query chat restored on an unanswered question keeps '
        'its place', (tester) async {
      final question = AgentChatMessage(
        id: 'q',
        role: AgentChatRole.user,
        text: 'Which feeder?',
        createdAt: DateTime(2026, 8, 11, 10),
      );
      final thread = [
        for (var index = 0; index < 30; index++)
          AgentChatMessage(
            id: '$index',
            role: AgentChatRole.agent,
            text: 'Message $index with enough text to occupy a row.',
            createdAt: DateTime(2026, 8, 11, 9, index),
          ),
        question,
      ];
      // Back from a cited source: the view is mounted afresh on a thread
      // that already ends in the reader's question.
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: SizedBox(
              height: 420,
              child: AgentChatView(
                agentId: 'query',
                agentName: 'Search',
                draft: '',
                isSending: false,
                history: AsyncData(thread),
                conversationId: 'query-chat',
                scrollOnReplies: false,
                onDraftChanged: (_) {},
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(position(tester).pixels, 0);
    });

    group('gliding to what arrives', () {
      Future<void> growWithoutSettling(
        WidgetTester tester, {
        bool arrive = true,
      }) async {
        if (arrive) await replyArrives(tester);
        updateHost(() => cardHeight = 600);
        // The card lays out; the glide starts after that frame.
        await tester.pump();
        await tester.pump();
      }

      testWidgets('the viewport stays put when the card lands, then glides '
          'down at reading pace to the end', (tester) async {
        await pumpThread(tester);
        await replyArrives(tester);
        final before = position(tester).pixels;

        await growWithoutSettling(tester, arrive: false);
        expect(position(tester).pixels, before);
        final distance = position(tester).maxScrollExtent - before;
        expect(distance, greaterThan(500));

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        final early = position(tester).pixels - before;
        // Moving, eased in, nowhere near a jump.
        expect(early, inExclusiveRange(0, 40));

        for (var frame = 0; frame < 10; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final afterOneSecond = position(tester).pixels - before;
        expect(afterOneSecond, inInclusiveRange(early + 50, 120));

        await tester.pumpAndSettle();
        expect(position(tester).extentAfter, 0);
      });

      testWidgets('a touch mid-glide hands the thread to the reader', (
        tester,
      ) async {
        await pumpThread(tester);
        await growWithoutSettling(tester);
        for (var frame = 0; frame < 10; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(ListView)),
        );
        await tester.pump();
        final held = position(tester).pixels;
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(position(tester).pixels, held);

        // Let go far from the end, the reader keeps that place.
        await gesture.up();
        await tester.pumpAndSettle();
        expect(position(tester).pixels, held);
        expect(position(tester).extentAfter, greaterThan(300));
      });

      testWidgets('a mouse click mid-glide stops it too', (tester) async {
        await pumpThread(tester);
        await growWithoutSettling(tester);
        for (var frame = 0; frame < 10; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        await tester.tapAt(
          tester.getCenter(find.byType(ListView)),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        final stopped = position(tester).pixels;
        await tester.pumpAndSettle();

        expect(position(tester).pixels, stopped);
        expect(position(tester).extentAfter, greaterThan(300));
      });

      testWidgets('under reduced motion, what arrives is jumped to at once', (
        tester,
      ) async {
        await pumpThread(tester);
        updateHost(() => reduceMotion = true);
        await tester.pump();

        await growWithoutSettling(tester);
        await tester.pump();

        expect(position(tester).extentAfter, 0);
      });

      testWidgets('reduced motion turned on mid-glide lands it at once', (
        tester,
      ) async {
        await pumpThread(tester);
        await growWithoutSettling(tester);
        for (var frame = 0; frame < 5; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(position(tester).extentAfter, greaterThan(300));

        updateHost(() => reduceMotion = true);
        await tester.pump();
        await tester.pump();

        expect(position(tester).extentAfter, 0);
      });

      testWidgets('a cancelled touch does not keep blocking the glide', (
        tester,
      ) async {
        await pumpThread(tester);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(ListView)),
        );
        await gesture.cancel();
        await tester.pump();

        await growWithoutSettling(tester);
        await tester.pumpAndSettle();

        expect(position(tester).extentAfter, 0);
      });

      // A finger holds the list (a scroll of the reader's); a pressed mouse
      // button — selecting text, holding the scrollbar — does not, so only
      // the pointer count keeps the catch-up off it.
      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        testWidgets('the reader’s own turn does not pull a thread held by '
            '${kind.name}', (tester) async {
          await pumpThread(tester);
          await tester.drag(find.byType(ListView), const Offset(0, 5000));
          await tester.pumpAndSettle();
          final gesture = await tester.startGesture(
            tester.getCenter(find.byType(ListView)),
            kind: kind,
          );
          await tester.pump();

          updateHost(() => sending = true);
          // The waiting dots pulse while sending, so frames are pumped.
          for (var frame = 0; frame < 20; frame++) {
            await tester.pump(const Duration(milliseconds: 100));
          }

          expect(position(tester).pixels, 0);
          await gesture.up();
          await tester.pump();
        });
      }

      testWidgets('reduced motion landing a held catch-up keeps it off '
          'the answer that grew under it', (tester) async {
        await pumpThread(tester, scrollOnReplies: false);
        await tester.drag(find.byType(ListView), const Offset(0, 5000));
        await tester.pumpAndSettle();

        updateHost(() => sending = true);
        await tester.pump();
        // Until the catch-up nears the end and holds it.
        while (position(tester).extentAfter > 200) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pump(const Duration(milliseconds: 16));
        final held = position(tester).maxScrollExtent;

        updateHost(() {
          cardHeight = 600;
          reduceMotion = true;
        });
        await tester.pump();
        await tester.pump();

        expect(position(tester).pixels, held);
        expect(position(tester).extentAfter, greaterThan(500));
      });

      testWidgets('nothing glides under a finger holding the thread', (
        tester,
      ) async {
        await pumpThread(tester);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(ListView)),
        );
        final before = position(tester).pixels;

        await growWithoutSettling(tester);
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(position(tester).pixels, before);
        await gesture.up();
      });
    });

    testWidgets('back at the bottom, it follows again', (tester) async {
      await pumpThread(tester);
      await tester.drag(find.byType(ListView), const Offset(0, 5000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -20000));
      await tester.pumpAndSettle();

      await grow(tester);

      expect(position(tester).extentAfter, 0);
    });
  });

  testWidgets('switching to an agent that is already sending keeps the '
      "reader's place instead of treating it as a new send", (tester) async {
    List<AgentChatMessage> transcript(String agentId) => [
      for (var index = 0; index < 30; index++)
        AgentChatMessage(
          id: '$agentId-$index',
          role: AgentChatRole.agent,
          text: 'Message $index with enough text to occupy a row.',
          createdAt: DateTime(2026, 8, 11, 9, index),
        ),
    ];
    var agentId = 'goal-1';
    var isSending = false;
    late StateSetter updateHost;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        StatefulBuilder(
          builder: (context, setState) {
            updateHost = setState;
            return Scaffold(
              body: SizedBox(
                height: 420,
                child: AgentChatView(
                  agentId: agentId,
                  agentName: 'Juno',
                  draft: '',
                  isSending: isSending,
                  history: AsyncData(transcript(agentId)),
                  scrollOnReplies: false,
                  onDraftChanged: (_) {},
                  onSend: () {},
                  onRetry: () {},
                ),
              ),
            );
          },
        ),
      ),
    );
    // The waiting dots pulse for as long as she answers, so the
    // frame is pumped, not settled.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.drag(find.byType(ListView), const Offset(0, 5000));
    // The waiting dots pulse for as long as she answers, so the
    // frame is pumped, not settled.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    ScrollPosition position() => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    expect(position().pixels, 0);

    updateHost(() {
      agentId = 'goal-2';
      isSending = true;
    });
    await tester.pump();
    await tester.pump();

    // The other agent's in-flight send predates this view, so it is not
    // the reader's own send: nothing pulls the transcript down.
    expect(position().pixels, 0);
    expect(find.textContaining('Message 0'), findsOneWidget);
  });

  group('voice input', () {
    testWidgets('shows a mic button when idle with no text', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              ChatRecorderController.new,
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(DesignSystemChatInputKeys.mic), findsOneWidget);
      expect(find.byKey(DesignSystemChatInputKeys.send), findsNothing);
    });

    testWidgets(
      'shows send beside the mic when text is present, and the mic alone when cleared',
      (
        tester,
      ) async {
        var draft = '';
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: AgentChatView(
                  agentId: 'goal-1',
                  agentName: 'Juno',
                  draft: draft,
                  isSending: false,
                  onDraftChanged: (v) => setState(() => draft = v),
                  onSend: () {},
                  onRetry: () {},
                ),
              ),
            ),
            overrides: [
              agentChatProjectionProvider(
                'goal-1',
              ).overrideWith((ref) async => const []),
              chatRecorderControllerProvider.overrideWith(
                ChatRecorderController.new,
              ),
            ],
          ),
        );
        // The waiting dots pulse for as long as she answers, so the
        // frame is pumped, not settled.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byKey(DesignSystemChatInputKeys.mic), findsOneWidget);
        expect(find.byKey(DesignSystemChatInputKeys.send), findsNothing);

        await tester.enterText(find.byType(TextField), 'Hello');
        await tester.pump();

        expect(find.byKey(DesignSystemChatInputKeys.send), findsOneWidget);
        // Voice is never taken away: the mic stays, beside send.
        expect(find.byKey(DesignSystemChatInputKeys.mic), findsOneWidget);

        await tester.enterText(find.byType(TextField), '');
        await tester.pump();

        expect(find.byKey(DesignSystemChatInputKeys.mic), findsOneWidget);
        expect(find.byKey(DesignSystemChatInputKeys.send), findsNothing);
      },
    );

    testWidgets('tapping the mic starts recording', (tester) async {
      var startCalled = false;
      late IdleCallbackController recorder;
      Future<ResolvedInferenceProvider> resolveTarget() async =>
          throw UnimplementedError();
      Future<List<TranscriptCorrection>> correct(
        String words,
        ResolvedInferenceProvider _,
      ) async => const [];
      Future<String?> category() async => 'family';
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              resolveTranscriptionTarget: resolveTarget,
              proposeCorrections: correct,
              resolveDictionaryCategory: category,
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => recorder = IdleCallbackController(
                onStartCalled: () => startCalled = true,
              ),
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();

      expect(startCalled, isTrue);
      // The host's route and its correction belong to the take it starts.
      expect(recorder.lastTranscriptionTargetResolver, same(resolveTarget));
      expect(recorder.lastCorrectionProposer, same(correct));
      expect(recorder.lastDictionaryCategoryResolver, same(category));
    });

    testWidgets('shows waveform, cancel and Done while recording', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              RecordingTestController.new,
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(DesignSystemChatInputKeys.waveform), findsOneWidget);
      expect(find.byIcon(LottiIcons.close), findsOneWidget);
      // Done, not send: the take's words land in the field to be read.
      expect(find.byIcon(LottiIcons.confirm), findsOneWidget);
      // The words already written stay in view, not editable while talking.
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    });

    testWidgets('cancel button calls the recorder', (tester) async {
      var cancelCalled = false;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => RecordingCallbackController(
                onCancelCalled: () => cancelCalled = true,
              ),
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pump();
      expect(cancelCalled, isTrue);

      // The controller transitions to idle, so the mic reappears.
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(DesignSystemChatInputKeys.mic), findsOneWidget);
    });

    testWidgets('stop button calls the recorder', (tester) async {
      var stopCalled = false;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => RecordingCallbackController(
                onStopCalled: () => stopCalled = true,
              ),
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(DesignSystemChatInputKeys.done));
      await tester.pump();
      expect(stopCalled, isTrue);
    });

    testWidgets('a finished transcript fills the text field', (tester) async {
      var draft = '';
      late TranscriptEmittingController controller;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: draft,
                isSending: false,
                onDraftChanged: (v) => setState(() => draft = v),
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => controller = TranscriptEmittingController(),
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      controller.emitTranscript('I walked this morning.');
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'I walked this morning.',
      );
      expect(draft, 'I walked this morning.');
      expect(find.byKey(DesignSystemChatInputKeys.send), findsOneWidget);

      // One said into a field on the page this lies over is not for here.
      controller
        ..isForField = true
        ..clearResult()
        ..emitTranscript('Make it shorter');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(draft, 'I walked this morning.');
    });

    group('with Send when I finish speaking', () {
      late MockSettingsDb settings;
      late TranscriptEmittingController controller;
      late List<String> sent;
      var sending = false;

      setUp(() {
        sent = [];
        sending = false;
        settings = MockSettingsDb();
        when(
          () => settings.itemByKey(voiceAutoSendSettingsKey),
        ).thenAnswer((_) async => 'true');
        when(
          () => settings.saveSettingsItem(any(), any()),
        ).thenAnswer((_) async => 1);
      });

      Future<void> pump(WidgetTester tester, {bool offers = true}) async {
        var draft = '';
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: AgentChatView(
                  agentId: 'goal-1',
                  agentName: 'Juno',
                  draft: draft,
                  isSending: sending,
                  offersAutoSend: offers,
                  onDraftChanged: (v) => setState(() => draft = v),
                  onSend: () {
                    sent.add(draft);
                    setState(() => draft = '');
                  },
                  onRetry: () {},
                ),
              ),
            ),
            overrides: [
              settingsDbProvider.overrideWithValue(settings),
              agentChatProjectionProvider(
                'goal-1',
              ).overrideWith((ref) async => const []),
              chatRecorderControllerProvider.overrideWith(
                () => controller = TranscriptEmittingController(),
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      Future<void> hear(WidgetTester tester, void Function() emit) async {
        emit();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      testWidgets('on, a final transcript is sent once and a partial one '
          'never', (tester) async {
        await pump(tester);
        await hear(tester, () => controller.emitPartialTranscript('I wal'));
        expect(sent, isEmpty);
        await hear(tester, () => controller.emitTranscript('I walked.'));
        await tester.pump(const Duration(seconds: 1));
        expect(sent, ['I walked.']);

        // The next utterance is a turn of its own.
        await hear(tester, () => controller.emitTranscript('I swam.'));
        expect(sent, ['I walked.', 'I swam.']);
      });

      testWidgets('words that may be misheard, and words for a chat that is '
          'still answering, wait for Send', (tester) async {
        await pump(tester);
        await hear(
          tester,
          () => controller.emitTranscript(
            correctedRecordingWords,
            corrections: correctedRecording().pendingCorrections,
          ),
        );
        expect(sent, isEmpty);

        sending = true;
        await pump(tester);
        await hear(tester, () => controller.emitTranscript('I walked.'));
        expect(sent, isEmpty);
      });

      testWidgets('switched off, the words wait in the field', (tester) async {
        await pump(tester);
        await tester.tap(find.byKey(const ValueKey('voice-auto-send')));
        await tester.pump();
        await hear(tester, () => controller.emitTranscript('I walked.'));

        expect(sent, isEmpty);
        await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
        await tester.pump();
        expect(sent, ['I walked.']);
      });

      testWidgets('a chat that does not offer it never sends by itself', (
        tester,
      ) async {
        await pump(tester, offers: false);
        expect(find.byKey(const ValueKey('voice-auto-send')), findsNothing);
        await hear(tester, () => controller.emitTranscript('I walked.'));
        expect(sent, isEmpty);
      });
    });

    testWidgets('dictated words land as heard, and a correction reaches '
        'the draft only when accepted', (tester) async {
      late TranscriptEmittingController controller;
      final dictionary = MockSpeechDictionaryRepository();
      when(
        () => dictionary.forgetMisheardForm(any()),
      ).thenAnswer((_) async {});
      when(
        () => dictionary.learnMisheardForms(any()),
      ).thenAnswer((_) async => 1);
      var draft = '';
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: draft,
                isSending: false,
                onDraftChanged: (v) => setState(() => draft = v),
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => controller = TranscriptEmittingController(),
            ),
            speechDictionaryRepositoryProvider.overrideWithValue(dictionary),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      controller.emitTranscript(
        correctedRecordingWords,
        corrections: correctedRecording().pendingCorrections,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(draft, correctedRecordingWords);
      expect(find.text('Opus 5.6 → Opus 4.5'), findsOneWidget);

      Future<void> decide(String id, IconData verdict) async {
        await tester.tap(
          find.descendant(
            of: find.byKey(ValueKey('transcript-correction-$id')),
            matching: find.byIcon(verdict),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      await decide('version', LottiIcons.close);
      expect(draft, correctedRecordingWords);
      await decide('name', LottiIcons.confirm);
      expect(draft, 'Wanja wants Opus 5.6 for the review bot.');
      expect(find.byType(TranscriptCorrectionRows), findsNothing);
    });

    testWidgets('a view covered by another route leaves the transcript '
        'pending, and takes it once it is in front again', (tester) async {
      var draft = '';
      late TranscriptEmittingController controller;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: draft,
                isSending: false,
                onDraftChanged: (v) => setState(() => draft = v),
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => controller = TranscriptEmittingController(),
            ),
          ],
        ),
      );
      await tester.pump();
      // A page over the chat, as the companion's stage covers hers.
      Navigator.of(tester.element(find.byType(AgentChatView))).push(
        MaterialPageRoute<void>(builder: (_) => const SizedBox.expand()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      controller.emitTranscript('I walked this morning.');
      await tester.pump();

      expect(draft, isEmpty);

      // Back from the page: the words that finished meanwhile land here.
      Navigator.of(tester.element(find.byType(SizedBox).last)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(draft, 'I walked this morning.');
      expect(controller.state.transcript, isNull, reason: 'taken once');
    });

    testWidgets('shows partial transcript while processing', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => ProcessingTestController(
                partialTranscript: 'Transcribing audio…',
              ),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('Transcribing audio…'), findsOneWidget);
      // The pill holds its place: the spinner where the send arrow was,
      // the way out still at its start.
      expect(
        find.byKey(DesignSystemChatInputKeys.transcribing),
        findsOneWidget,
      );
      expect(find.byKey(DesignSystemChatInputKeys.done), findsNothing);
      expect(find.byKey(DesignSystemChatInputKeys.cancel), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('shows progress indicator when processing with no partial', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => ProcessingTestController(partialTranscript: null),
            ),
          ],
        ),
      );
      await tester.pump();

      // The pill holds its place: the spinner where the send arrow was,
      // the way out still at its start.
      expect(
        find.byKey(DesignSystemChatInputKeys.transcribing),
        findsOneWidget,
      );
      expect(find.byKey(DesignSystemChatInputKeys.done), findsNothing);
      expect(find.byKey(DesignSystemChatInputKeys.cancel), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a transcription error shows a toast and clears the error', (
      tester,
    ) async {
      late TranscriptEmittingController controller;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => controller = TranscriptEmittingController(),
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      controller.emitError(
        'Microphone permission denied. Please enable it in Settings.',
        kind: ChatRecorderErrorKind.permissionDenied,
      );
      await tester.pump();
      await tester.pump();

      // The toast names the actual problem instead of the generic line.
      expect(
        find.textContaining("Lotti can't use the microphone"),
        findsOneWidget,
      );
      expect(find.textContaining('Recording failed'), findsNothing);
      expect(controller.clearResultCalls, greaterThan(0));
    });

    testWidgets('a missing audio model and a failed request read '
        'differently', (tester) async {
      late TranscriptEmittingController controller;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => controller = TranscriptEmittingController(),
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      controller.emitError(
        'No audio-capable models configured',
        kind: ChatRecorderErrorKind.noAudioModel,
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.textContaining('No transcription model is set up yet'),
        findsOneWidget,
      );

      controller.emitError(
        'network down',
        kind: ChatRecorderErrorKind.transcriptionFailed,
        keptInJournal: true,
      );
      await tester.pump();
      await tester.pump();
      // The take is not lost: the toast says where it is.
      expect(
        find.textContaining('Your recording is saved in the logbook'),
        findsOneWidget,
      );
      // The raw diagnostic English never reaches the toast.
      expect(find.textContaining('network down'), findsNothing);
    });

    testWidgets('an empty transcript is not written to the draft', (
      tester,
    ) async {
      var draft = '';
      late TranscriptEmittingController controller;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: AgentChatView(
                agentId: 'goal-1',
                agentName: 'Juno',
                draft: draft,
                isSending: false,
                onDraftChanged: (v) => setState(() => draft = v),
                onSend: () {},
                onRetry: () {},
              ),
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              () => controller = TranscriptEmittingController(),
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      controller.emitTranscript('   ');
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(draft, '');
      expect(controller.clearResultCalls, greaterThan(0));
      expect(find.byKey(DesignSystemChatInputKeys.mic), findsOneWidget);
    });

    testWidgets('the mic is off while sending', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: true,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => const []),
            chatRecorderControllerProvider.overrideWith(
              ChatRecorderController.new,
            ),
          ],
        ),
      );
      // The waiting dots pulse for as long as she answers, so the
      // frame is pumped, not settled.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The mic stays in its place, off until the answer is in.
      expect(
        tester
            .widget<IconButton>(
              find.descendant(
                of: find.byKey(DesignSystemChatInputKeys.mic),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed,
        isNull,
      );
      expect(find.byKey(DesignSystemChatInputKeys.send), findsNothing);
    });
  });

  testWidgets(
    'a long reply scrolled out and back is collapsed on its first frame',
    (tester) async {
      // The user-visible bug: ListView.builder disposes an item's State once
      // it passes the cache extent. Coming back, the reply re-measured from
      // scratch, so for one frame it laid out at FULL height — which grows
      // the content above the viewport and forces the scroll position to be
      // corrected. That correction is the flashing and bouncing reported
      // while scrolling a goal chat.
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // Comfortably more than the 8-line collapsed clamp.
      final longReply = List.generate(
        40,
        (line) => 'Line $line of a long agent reply that keeps going.',
      ).join('\n\n');
      final history = <AgentChatMessage>[
        AgentChatMessage(
          id: 'long',
          role: AgentChatRole.agent,
          text: longReply,
          createdAt: DateTime(2026, 8, 11, 9),
        ),
        // Enough trailing traffic to push the long reply well past the
        // cache extent once the view settles at the newest message.
        for (var i = 0; i < 120; i++)
          AgentChatMessage(
            id: 'filler-$i',
            role: i.isEven ? AgentChatRole.user : AgentChatRole.agent,
            text: 'Short follow-up $i.',
            createdAt: DateTime(2026, 8, 11, 9, i + 1),
          ),
      ];

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
            ),
          ),
          overrides: [
            agentChatProjectionProvider(
              'goal-1',
            ).overrideWith((ref) async => history),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final collapse = find.byKey(const ValueKey('agent-reply-collapse'));
      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            ),
          )
          .position;

      // The view settles at the newest message, far below the long reply,
      // whose State has been disposed by then.
      expect(
        find.byKey(const ValueKey('goal-chat-message-long')),
        findsNothing,
        reason:
            'the long reply must leave the cache extent for the recycle '
            'path to be exercised',
      );

      // Bring it back and look at the VERY FIRST frame it is rebuilt in.
      position.jumpTo(0);
      await tester.pump();

      expect(
        collapse,
        findsOneWidget,
        reason:
            'a recycled reply must lay out collapsed immediately, not '
            'after a measure-and-rebuild round trip',
      );
      // The symptom itself: laying the reply out at full height grows the
      // content above the viewport, and the scroll machinery corrects the
      // offset away from where the user put it. A collapsed first frame
      // leaves the requested offset alone.
      expect(
        position.pixels,
        0,
        reason:
            'a full-height first frame forces a scroll correction, '
            'which is what makes the list jump',
      );
    },
  );
  testWidgets(
    'messages scrolled well past the viewport stay built, so they come back '
    'at the height they left with',
    (tester) async {
      // A message rebuilt after eviction lays out before its async content
      // lands and re-enters at another height, correcting the offset under
      // the reader's finger. The 250 px default evicted a message barely
      // out of view; the thread keeps a few screens' worth.
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final history = <AgentChatMessage>[
        for (var i = 0; i < 80; i++)
          AgentChatMessage(
            id: 'm$i',
            role: i.isEven ? AgentChatRole.user : AgentChatRole.agent,
            text: 'Message $i.',
            createdAt: DateTime(2026, 8, 11, 9, i),
          ),
      ];
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'goal-1',
              agentName: 'Juno',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              history: AsyncData(history),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewportTop = tester.getTopLeft(find.byType(ListView)).dy;
      Finder message(int i) => find.byKey(
        ValueKey('goal-chat-message-m$i'),
        skipOffstage: false,
      );
      final firstBuilt = Iterable<int>.generate(
        history.length,
      ).firstWhere((i) => message(i).evaluate().isNotEmpty);

      expect(
        firstBuilt,
        greaterThan(0),
        reason: 'the oldest messages must be out of the cache for this test',
      );
      expect(
        viewportTop - tester.getBottomLeft(message(firstBuilt)).dy,
        greaterThan(1500),
        reason: 'what is kept above the viewport is a few screens, not 250 px',
      );
    },
  );
  testWidgets(
    'the recording clock crosses a minute without moving the Done control',
    (tester) async {
      var stopped = 0;
      final recorder = RecordingCallbackController(
        initialElapsed: const Duration(seconds: 59),
        onStopCalled: () => stopped++,
      );
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'agent',
              agentName: 'Habitat Watcher',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () {},
              onRetry: () {},
              history: const AsyncData([]),
            ),
          ),
          overrides: [
            chatRecorderControllerProvider.overrideWith(() => recorder),
          ],
        ),
      );
      final clock = tester.getRect(find.text('00:59'));
      final stop = tester.getRect(find.byKey(DesignSystemChatInputKeys.done));
      recorder.updateElapsed(const Duration(minutes: 1));
      await tester.pump();
      expect(tester.getRect(find.text('01:00')), clock);
      expect(tester.getRect(find.byKey(DesignSystemChatInputKeys.done)), stop);
      await tester.tap(find.byKey(DesignSystemChatInputKeys.done));
      // The recording row gives way to the controls as it ends.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(stopped, 1);
      expect(find.text('01:00'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'transcription can be cancelled without submitting partial text',
    (tester) async {
      var cancelled = 0;
      var sent = 0;
      final recorder = ProcessingTestController(
        partialTranscript: 'Feeder cali',
        onCancelCalled: () => cancelled++,
      );
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: AgentChatView(
              agentId: 'agent',
              agentName: 'Habitat Watcher',
              draft: '',
              isSending: false,
              onDraftChanged: (_) {},
              onSend: () => sent++,
              onRetry: () {},
              history: const AsyncData([]),
            ),
          ),
          overrides: [
            chatRecorderControllerProvider.overrideWith(() => recorder),
          ],
        ),
      );
      expect(find.text('Feeder cali'), findsOneWidget);
      await tester.tap(find.byKey(DesignSystemChatInputKeys.cancel));
      await tester.pump();
      expect(cancelled, 1);
      expect(sent, 0);
      expect(find.text('Feeder cali'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
