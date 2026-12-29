import 'dart:async';

import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_quick_reply_button.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/chat/agent_chat_view.dart';
import 'package:lotti/features/agents/ui/chat/agent_typing_indicator.dart';
import 'package:lotti/features/agents/wake/wake_audit.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/ai/util/inference_provider_resolver.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    show dayPlannerChatServiceProvider;
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_offer_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_briefing.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_chat_pane.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_opener.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../tts/test_utils.dart';
import '../../test_utils.dart';
import '../pages/day_page_test_helpers.dart';

final _day = DateTime(2026, 6, 8);

const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '3366CC');

PlanDiff _diff() {
  final plan = DraftPlan.emptyForDay(_day);
  PlanDiffChange change(String id, String title) => PlanDiffChange(
    id: id,
    kind: PlanDiffChangeKind.moved,
    title: title,
    category: _category,
    reason: 'Protect the review.',
    fromStart: DateTime(2026, 6, 8, 13),
    fromEnd: DateTime(2026, 6, 8, 14),
    toStart: DateTime(2026, 6, 8, 13, 30),
    toEnd: DateTime(2026, 6, 8, 14, 30),
  );
  return PlanDiff(
    id: 'diff-1',
    changes: [
      change('ch-1', 'Move sardines later'),
      change('ch-2', 'Feeder after the buffer'),
    ],
    currentPlan: plan,
  );
}

// Never called by these tests: only its identity is compared.
Future<ResolvedInferenceProvider> _dictation() =>
    throw UnimplementedError('dictation target');

void main() {
  setUpAll(loadAppFonts);
  late MockDayPlannerChatService service;
  late MockDayRecapKeeper recaps;
  setUp(() => recaps = MockDayRecapKeeper());
  late RecordingDayAgent agent;

  setUp(() {
    service = MockDayPlannerChatService();
    when(
      () => service.send(
        day: any(named: 'day'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) async {});
    agent = RecordingDayAgent();
  });

  List<Override> overrides({
    List<AgentChatMessage> chat = const [],
    List<AgentChatMessage> Function()? thread,
    List<PlanDiff> diffs = const [],
    bool readAloud = false,
    bool voiceFails = false,
    ResolvedAgentSetup? plannerSetup,
    DraftPlan? plan,
    List<DayMissedTask> missed = const [],
    DayGoalOffer? offer,
  }) {
    final prompts = MockEveningPlanPrompts();
    when(() => prompts.onDayPlanned(any())).thenAnswer((_) async {});
    return [
      dayPlannerChatServiceProvider.overrideWithValue(service),
      eveningPlanPromptsProvider.overrideWithValue(prompts),
      dayRecapKeeperProvider.overrideWithValue(recaps),
      dayAgentProvider.overrideWithValue(agent),
      if (plan != null)
        currentDraftPlanProvider.overrideWith((ref, date) async => plan),
      dayMissedWorkProvider.overrideWith((ref, date) => missed),
      dayGoalOfferProvider.overrideWith((ref, date) => offer),
      agentChatProjectionProvider(
        perDayAgentIdForDate(_day),
      ).overrideWith((ref) async => thread?.call() ?? chat),
      pendingPlanDiffsProvider(_day).overrideWith((ref) async => diffs),
      planDiffProvider.overrideWith(
        (ref, key) async =>
            diffs.where((diff) => diff.id == key.$2).firstOrNull,
      ),
      settingsDefaultDictationTargetProvider.overrideWithValue(_dictation),
      // Read-aloud on or off; the on-device voice is there to speak with.
      configFlagProvider.overrideWith(
        (ref, flagName) =>
            Stream.value(flagName == enableAiSummaryTtsFlag && readAloud),
      ),
      ttsEngineProvider.overrideWithValue(
        FakeTtsEngine(throwOnSynthesize: voiceFails),
      ),
      ttsAudioPlayerProvider.overrideWithValue(FakeTtsAudioPlayer()),
      ttsModelRepositoryProvider.overrideWithValue(FakeTtsModelRepository()),
      agentResolvedSetupProvider.overrideWith(
        (ref, agentId) async =>
            agentId == dailyOsPlannerAgentId ? plannerSetup : null,
      ),
    ];
  }

  final reply = [
    AgentChatMessage(
      id: 'm1',
      role: AgentChatRole.user,
      text: 'Plan the launch',
      createdAt: DateTime(2026, 6, 8, 8),
    ),
    AgentChatMessage(
      id: 'm2',
      role: AgentChatRole.agent,
      text: 'Drafted your day.',
      createdAt: DateTime(2026, 6, 8, 8, 1),
    ),
  ];

  AgentChatMessage carded(
    String id,
    DateTime at, {
    List<String> made = const [],
    List<String> options = const [],
    String text = 'Filed it. Morning or afternoon?',
  }) => AgentChatMessage(
    id: id,
    role: AgentChatRole.agent,
    text: text,
    createdAt: at,
    surface: AgentReplySurface.compose(
      surfaceId: id,
      text: text,
      madeTaskIds: made,
      quickReplies: options,
    ),
  );

  Future<void> pumpPane(
    WidgetTester tester,
    List<AgentChatMessage> chat,
  ) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: [
          ...overrides(chat: chat),
          // No task loads: each made task's row is there, drawing nothing.
          taskPreviewProvider.overrideWith((ref, id) async => null),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets("a reply draws the tasks the planner's turn made as its rows, "
      'under its words', (tester) async {
    await pumpPane(tester, [
      reply.first,
      carded('m2', DateTime(2026, 6, 8, 8, 1), made: ['t-1', 't-2']),
    ]);

    expect(
      tester
          .widgetList<DayChatTaskRow>(find.byType(DayChatTaskRow))
          .map((row) => row.taskId),
      ['t-1', 't-2'],
    );
    expect(find.text('Filed it. Morning or afternoon?'), findsOneWidget);
  });

  testWidgets('a tapped quick reply is sent as the next turn, in its own '
      'words', (tester) async {
    await pumpPane(tester, [
      reply.first,
      carded('m2', DateTime(2026, 6, 8, 8, 1), options: ['Morning']),
    ]);

    await tester.tap(find.byKey(const ValueKey('agent-quick-reply-Morning')));
    await tester.pump();

    verify(() => service.send(day: _day, text: 'Morning')).called(1);
  });

  testWidgets('quick replies leave the history once the user has answered; '
      'the words stay', (tester) async {
    final asked = carded(
      'm1',
      DateTime(2026, 6, 8, 8),
      options: ['Morning', 'Evening'],
    );
    final answer = AgentChatMessage(
      id: 'm2',
      role: AgentChatRole.user,
      text: 'Morning',
      createdAt: DateTime(2026, 6, 8, 8, 1),
    );
    final next = carded('m3', DateTime(2026, 6, 8, 8, 2), options: ['Later']);
    Iterable<String> offered() => tester
        .widgetList<AgentQuickReplyButton>(find.byType(AgentQuickReplyButton))
        .map((button) => button.label);

    await pumpPane(tester, [asked]);
    expect(offered(), ['Morning', 'Evening']);

    // Answered and still waiting for the planner's next word.
    await tester.pumpWidget(const SizedBox());
    await pumpPane(tester, [asked, answer]);
    expect(offered(), isEmpty);
    expect(find.text('Filed it. Morning or afternoon?'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pumpPane(tester, [asked, answer, next]);
    expect(offered(), ['Later']);
    expect(find.text('Filed it. Morning or afternoon?'), findsNWidgets(2));
  });

  testWidgets('the read-aloud control sits beside the words, above what else '
      'the reply holds', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(
          chat: [
            reply.first,
            reply.last,
            carded('m3', DateTime(2026, 6, 8, 8, 2), options: ['Morning']),
          ],
          readAloud: true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    for (final (id, words) in [
      ('m2', 'Drafted your day.'),
      ('m3', 'Filed it. Morning or afternoon?'),
    ]) {
      final control = tester.getRect(
        find.byKey(ValueKey('day_planner_read_aloud:$id')),
      );
      final text = tester.getRect(find.text(words));
      expect(control.overlaps(text), isFalse, reason: id);
      expect(control.left, greaterThanOrEqualTo(text.right), reason: id);
      expect(control.top, lessThan(text.bottom), reason: id);
    }
    expect(
      tester
          .getRect(find.byKey(const ValueKey('day_planner_read_aloud:m3')))
          .bottom,
      lessThan(tester.getRect(find.byType(AgentQuickReplyButton)).top),
    );
  });

  testWidgets("each of the planner's replies can be read aloud, the user's "
      'own words not', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(chat: reply, readAloud: true),
      ),
    );
    await tester.pump();
    await tester.pump();

    final button = find.byKey(const ValueKey('day_planner_read_aloud:m2'));
    expect(button, findsOneWidget);
    final messages = tester.element(find.byType(DayPlannerChatPane)).messages;
    final readAloud = tester.widget<SummaryReadAloudButton>(button);
    expect(readAloud.text, 'Drafted your day.');
    expect(readAloud.playLabel, messages.dailyOsPlannerChatReadAloud);
    expect(
      find.byKey(const ValueKey('day_planner_read_aloud:m1')),
      findsNothing,
    );
  });

  testWidgets("replies are read in the voice the planner's profile names", (
    tester,
  ) async {
    final mistral = testInferenceProvider(
      id: 'mistral',
      inferenceProviderType: InferenceProviderType.mistral,
    );
    final voxtral = testAiModel(
      id: 'voice-row',
      providerModelId: 'voxtral-mini-tts-3-0',
    );
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(
          chat: reply,
          readAloud: true,
          plannerSetup: ResolvedAgentSetup(
            status: AgentSetupResolutionStatus.resolved,
            profile: ResolvedProfile(
              thinkingModelId: 'thinking',
              thinkingProvider: mistral,
              speechModelId: voxtral.providerModelId,
              speechProvider: mistral,
              speechModel: voxtral,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final route = tester
        .widget<SummaryReadAloudButton>(
          find.byKey(const ValueKey('day_planner_read_aloud:m2')),
        )
        .cloudRoute;
    expect(route?.provider, mistral);
    expect(route?.model, voxtral);
  });

  testWidgets('a reply the voice fails to read says so', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Scaffold(body: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(chat: reply, readAloud: true, voiceFails: true),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('day_planner_read_aloud:m2')));
    await tester.pump();
    await tester.pump();

    final messages = tester.element(find.byType(DayPlannerChatPane)).messages;
    expect(find.text(messages.commonError), findsOneWidget);
  });

  testWidgets('no read-aloud while it is switched off', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(chat: reply),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Drafted your day.'), findsOneWidget);
    expect(find.byType(SummaryReadAloudButton), findsNothing);
  });

  testWidgets("the header opens the day agent's internals", (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('day_planner_chat_internals')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final panel = tester.widget<AgentInternalsPanel>(
      find.byType(AgentInternalsPanel),
    );
    expect(panel.agentId, perDayAgentIdForDate(_day));
  });

  testWidgets('the mic transcribes through the Settings default profile, '
      'not a discovered engine', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(),
      ),
    );
    await tester.pump();

    final chat = tester.widget<AgentChatView>(find.byType(AgentChatView));
    expect(chat.resolveTranscriptionTarget, same(_dictation));
    // The file of what is said goes with the words, for the planner to keep.
    final take = SpokenTake(
      filePath: '/tmp/take.m4a',
      transcript: 'The ice held.',
      startedAt: _day,
      duration: const Duration(seconds: 3),
    );
    chat.onSpokenTake!(take);
    chat.onDraftChanged('');
    verify(() => recaps.discard([take])).called(1);
  });

  testWidgets("both sides of the chat are written in a task's text size", (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(chat: reply),
      ),
    );
    await tester.pump();
    await tester.pump();

    final size = tester
        .element(find.byType(DayPlannerChatPane))
        .designTokens
        .typography
        .styles
        .body
        .bodySmall
        .fontSize;
    expect(
      tester.widget<Text>(find.text('Plan the launch')).style?.fontSize,
      size,
    );
    expect(
      tester
          .widget<AgentMarkdownView>(
            find.byWidgetPredicate(
              (w) => w is AgentMarkdownView && w.text == 'Drafted your day.',
            ),
          )
          .style
          ?.fontSize,
      size,
    );
    // Typed in the size it is shown in once sent.
    expect(
      tester.widget<TextField>(find.byType(TextField)).style?.fontSize,
      size,
    );
  });

  testWidgets("shows the day's conversation under its title, and closes", (
    tester,
  ) async {
    var closed = false;
    await tester.pumpWidget(
      wrapDayPage(
        Material(
          child: DayPlannerChatPane(day: _day, onClose: () => closed = true),
        ),
        size: const Size(480, 900),
        overrides: overrides(
          chat: [
            AgentChatMessage(
              id: 'm1',
              role: AgentChatRole.user,
              text: 'Plan the launch',
              createdAt: DateTime(2026, 6, 8, 8),
            ),
            AgentChatMessage(
              id: 'm2',
              role: AgentChatRole.agent,
              text: 'Drafted your day.',
              createdAt: DateTime(2026, 6, 8, 8, 1),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final messages = tester.element(find.byType(DayPlannerChatPane)).messages;
    expect(find.text(messages.dailyOsPlannerChatTitle), findsWidgets);
    expect(find.text('Plan the launch'), findsOneWidget);
    expect(find.text('Drafted your day.'), findsOneWidget);
    // Nothing proposed: no proposals list.
    expect(find.byKey(const Key('day_planner_chat_proposals')), findsNothing);

    await tester.tap(find.byKey(const Key('day_planner_chat_close')));
    expect(closed, isTrue);
  });

  testWidgets('an empty chat for today opens with the planner asking, and '
      'a past day keeps the plain empty line', (tester) async {
    final due = TestTaskFactory.create(id: 'feed', title: 'Feed the penguins');
    for (final (now, opens) in [
      (DateTime(2026, 6, 8, 8), true),
      (DateTime(2026, 6, 9, 8), false),
    ]) {
      await withClock(Clock.fixed(now), () async {
        await tester.pumpWidget(
          wrapDayPage(
            Material(child: DayPlannerChatPane(day: _day)),
            size: const Size(480, 900),
            overrides: [
              ...overrides(),
              dayOpenDueTasksProvider.overrideWith(
                (ref, date) async => [
                  due.copyWith(data: due.data.copyWith(due: _day)),
                ],
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump();
      });
      final messages = tester.element(find.byType(DayPlannerChatPane)).messages;

      expect(
        find.byKey(const Key('day_planner_opener')),
        opens ? findsOneWidget : findsNothing,
        reason: '$now',
      );
      expect(
        find.text(messages.dailyOsPlannerChatEmpty),
        opens ? findsNothing : findsOneWidget,
      );
      if (opens) {
        await tester.tap(find.byKey(const Key('day_planner_opener_plan_it')));
        await tester.pump();
        verify(
          () => service.send(
            day: _day,
            text: messages.dailyOsPlannerOpenerPlanIt,
          ),
        ).called(1);
      }
    }
  });

  testWidgets('words typed and sent go to the day planner', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(),
      ),
    );
    await tester.pump();

    // Docked without a way to close it from inside.
    expect(find.byKey(const Key('day_planner_chat_close')), findsNothing);

    await tester.enterText(
      find.byKey(DesignSystemChatInputKeys.field),
      'Keep the afternoon light',
    );
    await tester.pump();
    await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
    await tester.pump();

    verify(
      () => service.send(day: _day, text: 'Keep the afternoon light'),
    ).called(1);
  });

  testWidgets('a sent turn leaves the box at once and stands in the thread, '
      "the planner's dots under it, until the reply lands — once, in order", (
    tester,
  ) async {
    const words = 'Keep the afternoon light';
    var chat = <AgentChatMessage>[];
    final answered = Completer<void>();
    late ProviderContainer container;
    void storeAndShow(AgentChatMessage message) {
      chat = [...chat, message];
      container.invalidate(
        agentChatProjectionProvider(perDayAgentIdForDate(_day)),
      );
    }

    // As the service does: the turn is stored and shown, then answered.
    when(() => service.send(day: _day, text: words)).thenAnswer((_) async {
      storeAndShow(
        AgentChatMessage(
          id: 'u1',
          role: AgentChatRole.user,
          text: words,
          createdAt: DateTime(2026, 6, 8, 8),
        ),
      );
      await answered.future;
    });
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(thread: () => chat),
      ),
    );
    await tester.pump();
    container = ProviderScope.containerOf(
      tester.element(find.byType(DayPlannerChatPane)),
    );
    String boxText() => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(DesignSystemChatInputKeys.field),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;

    await tester.enterText(find.byKey(DesignSystemChatInputKeys.field), words);
    await tester.pump();
    await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
    await tester.pump();
    await tester.pump();

    // In flight: the box is empty, the words are the thread's one bubble,
    // and the dots wait under it.
    expect(boxText(), isEmpty);
    expect(find.text(words), findsOneWidget);
    final dots = find.byType(AgentTypingIndicator);
    expect(dots, findsOneWidget);
    expect(
      tester.getTopLeft(dots).dy,
      greaterThan(tester.getBottomLeft(find.text(words)).dy),
    );

    storeAndShow(
      AgentChatMessage(
        id: 'a1',
        role: AgentChatRole.agent,
        text: 'Drafted a light afternoon.',
        createdAt: DateTime(2026, 6, 8, 8, 1),
      ),
    );
    answered.complete();
    await tester.pump();
    await tester.pump();

    expect(boxText(), isEmpty);
    expect(find.text(words), findsOneWidget);
    expect(find.byType(AgentTypingIndicator), findsNothing);
    expect(
      tester.getTopLeft(find.text('Drafted a light afternoon.')).dy,
      greaterThan(tester.getTopLeft(find.text(words)).dy),
    );
  });

  testWidgets('what no reply carries waits under the chat as a card, saved '
      'as one', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(diffs: [_diff()]),
      ),
    );
    await tester.pump();
    await tester.pump();

    final messages = tester.element(find.byType(DayPlannerChatPane)).messages;
    expect(find.text(messages.dailyOsPlannerChatProposed), findsOneWidget);
    expect(find.text('Move sardines later'), findsOneWidget);
    expect(find.text('Feeder after the buffer'), findsOneWidget);

    final save = find.text(messages.dailyOsPlanCardSaveChanges(2));
    await tester.ensureVisible(save);
    await tester.pump();
    await tester.tap(save);
    await tester.pump();
    expect(agent.diffWrites.single.action, 'save');
    expect(agent.diffWrites.single.diffId, 'diff-1');
  });

  testWidgets('a change a reply proposed is decided in that reply, not '
      'under the chat', (tester) async {
    final diff = _diff();
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(
          diffs: [diff],
          chat: [
            reply.first,
            AgentChatMessage(
              id: 'm2',
              role: AgentChatRole.agent,
              text: 'Moved the sardines.',
              createdAt: DateTime(2026, 6, 8, 8, 1),
              surface: AgentReplySurface.compose(
                surfaceId: 'm2',
                text: 'Moved the sardines.',
                proposalIds: [diff.id],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final messages = tester.element(find.byType(DayPlannerChatPane)).messages;
    expect(find.text(messages.dailyOsPlannerChatProposed), findsNothing);
    expect(find.byKey(const Key('day_planner_chat_proposals')), findsNothing);
    final inReply = find.descendant(
      of: find.byType(A2uiSurface),
      matching: find.text('Move sardines later'),
    );
    expect(inReply, findsOneWidget);

    final save = find.descendant(
      of: find.byType(A2uiSurface),
      matching: find.text(messages.dailyOsPlanCardSaveChanges(2)),
    );
    await tester.ensureVisible(save);
    await tester.pump();
    await tester.tap(save);
    await tester.pump();
    expect(agent.diffWrites.single.diffId, diff.id);
  });

  testWidgets('a task a reply proposed waits in that reply for Create task, '
      "then is the task's row there", (tester) async {
    agent = RecordingDayAgent(
      taskProposals: {
        'day_task:legal': const DayTaskProposal(
          id: 'day_task:legal',
          title: 'Ask Legal whether a penguin is a passenger',
          category: DayAgentCategory(
            id: 'cat-ops',
            name: 'Logistics & Supply',
            colorHex: 'F59E0B',
          ),
          decision: PlanDiffChangeDecision.pending,
        ),
      },
    );
    await pumpPane(tester, [
      reply.first,
      AgentChatMessage(
        id: 'm2',
        role: AgentChatRole.agent,
        text: 'Want this as a task?',
        createdAt: DateTime(2026, 6, 8, 8, 1),
        surface: AgentReplySurface.compose(
          surfaceId: 'm2',
          text: 'Want this as a task?',
          proposalIds: const ['day_task:legal'],
        ),
      ),
    ]);

    final create = find.descendant(
      of: find.byType(A2uiSurface),
      matching: find.text('Create task'),
    );
    expect(create, findsOneWidget);
    expect(find.byType(DayChatTaskRow), findsNothing);

    await tester.tap(create);
    await tester.pump();
    await tester.pump();

    expect(agent.taskProposalVerdicts, [(id: 'day_task:legal', create: true)]);
    expect(
      tester.widget<DayChatTaskRow>(find.byType(DayChatTaskRow)).taskId,
      'created-day_task:legal',
    );
  });

  testWidgets('a turn that failed before it was stored is sent again on '
      'Retry', (tester) async {
    var calls = 0;
    when(
      () => service.send(day: _day, text: 'Move lunch'),
    ).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw StateError('offline');
    });
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(),
      ),
    );
    await tester.pump();

    await tester.enterText(
      find.byKey(DesignSystemChatInputKeys.field),
      'Move lunch',
    );
    await tester.pump();
    await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
    await tester.pump();
    await tester.pump();

    final messages = tester.element(find.byType(DayPlannerChatPane)).messages;
    final retry = find.text(messages.aiInferenceErrorRetryButton);
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await tester.pump();
    await tester.pump();

    expect(calls, 2);
    expect(find.text(messages.aiInferenceErrorRetryButton), findsNothing);
  });

  testWidgets('a turn that failed says why, where the user can act on it', (
    tester,
  ) async {
    Object? cause;
    when(
      () => service.send(day: _day, text: 'Move lunch'),
    ).thenAnswer((_) async => throw DayChatTurnException('x', cause: cause));
    await tester.pumpWidget(
      wrapDayPage(
        Material(child: DayPlannerChatPane(day: _day)),
        size: const Size(480, 900),
        overrides: overrides(),
      ),
    );
    await tester.pump();
    final messages = tester.element(find.byType(DayPlannerChatPane)).messages;

    for (final (failure, label) in <(Object?, String)>[
      (
        const MissingChatReplyException(),
        messages.dailyOsPlannerChatFailedNoAnswer,
      ),
      (
        const DayAgentOutputLimitExceededException(
          wakeKind: DayAgentWakeKind.chat,
          maxCompletionTokens: 32768,
        ),
        messages.dailyOsPlannerChatFailedNoAnswer,
      ),
      (
        const DayAgentNoModelException(),
        messages.dailyOsPlannerChatFailedNoModel,
      ),
      (
        const WakeRefusedError(WakeDecisionCause.agentInactive),
        messages.dailyOsPlannerChatFailedInactive,
      ),
      (
        const DayHasNoChatException(),
        messages.dailyOsPlannerChatFailedNoChat,
      ),
      (
        DayAgentInferenceTimedOutException(
          wakeKind: DayAgentWakeKind.chat,
          timeout: const Duration(seconds: 90),
        ),
        messages.frontChatFailedTimeout,
      ),
      (null, messages.goalChatFailed),
    ]) {
      cause = failure;
      await tester.enterText(
        find.byKey(DesignSystemChatInputKeys.field),
        'Move lunch',
      );
      await tester.pump();
      await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
      await tester.pump();
      await tester.pump();
      expect(find.text(label), findsOneWidget, reason: '$failure');
      expect(find.text(messages.aiInferenceErrorRetryButton), findsOneWidget);
    }
  });

  group('the day at the head of the chat', () {
    TimeBlock block(String title, int start, int end) => TimeBlock(
      id: 'b-$title',
      title: title,
      taskId: 't-$title',
      start: _day.add(Duration(hours: start)),
      end: _day.add(Duration(hours: end)),
      type: TimeBlockType.ai,
      state: TimeBlockState.drafted,
      category: _category,
    );
    final plan = DraftPlan(
      dayDate: _day,
      blocks: [block('Feed', 9, 10), block('Walk', 17, 18)],
      bands: const [],
      capacityMinutes: 480,
      scheduledMinutes: 120,
    );
    DayMissedTask missed(int start, int end) =>
        (taskId: 't-Feed', title: 'Feed', block: block('Feed', start, end));

    Future<void> pump(
      WidgetTester tester, {
      List<AgentChatMessage> chat = const [],
      List<DayMissedTask> missed = const [],
      DayGoalOffer? offer,
      DateTime? now,
      Size size = const Size(480, 900),
    }) => withClock(Clock.fixed(now ?? DateTime(2026, 6, 8, 12)), () async {
      await tester.pumpWidget(
        wrapDayPage(
          Material(child: DayPlannerChatPane(day: _day)),
          size: size,
          overrides: overrides(
            chat: chat,
            plan: plan,
            missed: missed,
            offer: offer,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    });

    testWidgets('leads an empty chat, steps back once there are messages, and '
        'is left out of a day gone by', (tester) async {
      bool compact() => tester
          .widget<DayPlannerBriefing>(find.byType(DayPlannerBriefing))
          .compact;
      await pump(tester);
      expect(compact(), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, chat: reply);
      expect(compact(), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, chat: reply, now: DateTime(2026, 6, 9, 9));
      expect(find.byType(DayPlannerBriefing), findsNothing);
    });

    testWidgets('fits a short, wide pane', (tester) async {
      await pump(tester, size: const Size(700, 360));
      expect(tester.takeException(), isNull);
    });

    testWidgets('asks under the thread about work missed since the last '
        'message, and one tap asks to replan', (tester) async {
      // The last message is from 8:01.
      await pump(tester, chat: reply, missed: [missed(9, 10)]);
      final messages = tester.element(find.byType(DayPlannerChatPane)).messages;
      await tester.ensureVisible(find.byKey(const Key('day_planner_replan')));
      await tester.tap(find.byKey(const Key('day_planner_replan')));
      await tester.pump();

      verify(
        () => service.send(
          day: any(named: 'day'),
          text: messages.dailyOsPlannerReplyReplan,
        ),
      ).called(1);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('does not ask about work the chat has spoken after', (
      tester,
    ) async {
      await pump(tester, chat: reply, missed: [missed(6, 7)]);
      expect(find.byKey(const Key('day_planner_replan')), findsNothing);
    });

    group('a goal that is behind', () {
      final DayGoalOffer offer = (
        goal: (
          goalId: 'goal-fit',
          title: 'Fit for the ice',
          count: null,
          item: 'Stretch',
          task: null,
        ),
        spot: (start: DateTime(2026, 6, 8, 18), after: block('Walk', 17, 18)),
      );

      testWidgets('is offered under the thread; yes is kept for the day and '
          "sent as the user's turn", (tester) async {
        await pump(tester, chat: reply, offer: offer);
        await tester.ensureVisible(
          find.byKey(const Key('day_planner_goal_yes')),
        );
        await tester.tap(find.byKey(const Key('day_planner_goal_yes')));
        await tester.pump();

        expect(agent.settledGoals, ['goal-fit']);
        verify(
          () => service.send(day: _day, text: 'Add Stretch after Walk'),
        ).called(1);
      });

      testWidgets('is offered once: by the opener while nothing was said', (
        tester,
      ) async {
        await pump(tester, offer: offer);
        expect(find.byType(DayPlannerGoalOffer), findsOneWidget);
      });

      testWidgets('is offered after a reply that ends in "Anything else?"', (
        tester,
      ) async {
        await pump(
          tester,
          chat: [
            reply.first,
            carded('m2', DateTime(2026, 6, 8, 8, 1), text: 'Anything else?'),
          ],
          offer: offer,
        );
        expect(find.byType(DayPlannerGoalOffer), findsOneWidget);
      });

      testWidgets('waits while a reply has replies to tap, or an answer is '
          'on its way', (tester) async {
        final at = DateTime(2026, 6, 8, 8, 1);
        for (final chat in [
          [
            reply.first,
            carded('m2', at, text: 'Pick a time.', options: ['Morning']),
          ],
          [reply.first],
        ]) {
          await pump(tester, chat: chat, offer: offer);
          expect(find.byType(DayPlannerGoalOffer), findsNothing);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });

      testWidgets('waits for missed work to be dealt with', (tester) async {
        await pump(
          tester,
          chat: reply,
          offer: offer,
          missed: [missed(9, 10)],
        );
        expect(find.byType(DayPlannerMissedWork), findsOneWidget);
        expect(find.byType(DayPlannerGoalOffer), findsNothing);
      });
    });

    testWidgets('"I have to leave at…" waits in the composer for the time', (
      tester,
    ) async {
      await pump(tester);
      await tester.ensureVisible(
        find.byKey(const Key('day_planner_opener_leave')),
      );
      await tester.tap(find.byKey(const Key('day_planner_opener_leave')));
      await tester.pump();

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'I have to leave at ',
      );
      verifyNever(
        () => service.send(
          day: any(named: 'day'),
          text: any(named: 'text'),
        ),
      );
    });
  });

  testWidgets('the full-screen page closes by going back', (tester) async {
    await tester.pumpWidget(
      wrapDayPage(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DayPlannerChatPage(day: _day),
              ),
            ),
            child: const Text('open'),
          ),
        ),
        size: const Size(400, 900),
        overrides: overrides(),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(DayPlannerChatPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('day_planner_chat_close')));
    await tester.pumpAndSettle();
    expect(find.byType(DayPlannerChatPage), findsNothing);
  });
}
