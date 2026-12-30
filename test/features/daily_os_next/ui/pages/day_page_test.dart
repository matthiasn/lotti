import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    as agent_providers;
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    show dayPlannerChatServiceProvider;
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/services/day_activity_repository.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/ui/pages/day_page.dart';
import 'package:lotti/features/daily_os_next/ui/pages/day_page_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/agenda_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_summary.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_event_picker.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_task_picker.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_strip.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_chat_pane.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_week_strip.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/plan_view_toggle.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../categories/test_utils.dart';
import '../../day_log_fixtures.dart';
import '../../test_utils.dart';
import 'day_page_test_helpers.dart';

// The fixtures live in day_page_test_helpers.dart, shared with the
// header-layout suite; these aliases keep this file's call sites unchanged.
const DayAgentCategory _category = dayPageCategory;
const DraftPlan Function({String title}) _drafted = draftedPlan;
const Widget Function(
  Widget, {
  List<TimeBlock> actualBlocks,
  List<DayActivityEntry> activityEntries,
  MediaQueryData? mediaQueryData,
  List<Override> overrides,
  DailyOsSetupStatus? setupStatus,
  Size size,
  ThemeData? theme,
})
_wrap = wrapDayPage;

DraftPlan _draftedWithReasons() => DraftPlan(
  dayDate: DateTime(2026, 5, 26),
  blocks: [
    TimeBlock(
      id: 'blk_reason_1',
      title: 'Deep work',
      start: DateTime(2026, 5, 26, 9),
      end: DateTime(2026, 5, 26, 10),
      type: TimeBlockType.ai,
      state: TimeBlockState.drafted,
      category: _category,
      taskId: 'task_1',
      reason: 'Morning is the strongest focus window.',
    ),
    TimeBlock(
      id: 'blk_reason_2',
      title: 'Admin',
      start: DateTime(2026, 5, 26, 11),
      end: DateTime(2026, 5, 26, 12),
      type: TimeBlockType.ai,
      state: TimeBlockState.drafted,
      category: _category,
      taskId: 'task_2',
      reason: 'Keeps shallow work away from deep work.',
    ),
  ],
  bands: const [],
  capacityMinutes: 240,
  scheduledMinutes: 120,
  agendaItems: const [
    AgendaItem(
      id: 'item_1',
      title: 'Deep work',
      category: _category,
      linkedBlockIds: ['blk_reason_1'],
    ),
  ],
);

void _setSurface(WidgetTester tester) {
  setTestSurfaceSize(tester, const Size(1400, 1200));
}

/// Sets the standard surface, pumps a [DayPage] for [draft] with [agent]
/// wired through `dayAgentProvider`, and runs one frame so the page
/// settles. Covers the common "RecordingDayAgent override + initial pump"
/// boilerplate shared by the menu / footer / refine tests.
Future<void> _pumpDayPage(
  WidgetTester tester, {
  required DraftPlan draft,
  required RecordingDayAgent agent,
}) async {
  _setSurface(tester);
  await tester.pumpWidget(
    _wrap(
      DayPage(draft: draft),
      overrides: [dayAgentProvider.overrideWithValue(agent)],
    ),
  );
  await tester.pump();
}

/// What opening the day's planning chat needs: a chat service that answers
/// at once, the banners it updates, and an empty history for the pane.
({MockDayPlannerChatService service, List<Override> overrides}) _chatWorld(
  DateTime day,
) {
  final service = MockDayPlannerChatService();
  when(
    () => service.send(
      day: any(named: 'day'),
      text: any(named: 'text'),
    ),
  ).thenAnswer((_) async {});
  final prompts = MockEveningPlanPrompts();
  when(() => prompts.onDayPlanned(any())).thenAnswer((_) async {});
  return (
    service: service,
    overrides: [
      dayRecapKeeperProvider.overrideWithValue(MockDayRecapKeeper()),
      dayPlannerChatServiceProvider.overrideWithValue(service),
      eveningPlanPromptsProvider.overrideWithValue(prompts),
      agentChatProjectionProvider(
        perDayAgentIdForDate(day),
      ).overrideWith((ref) async => const []),
    ],
  );
}

void main() {
  tearDown(() {
    nav_service.beamToNamedOverride = null;
  });

  group('DayPage', () {
    testWidgets('lands on the Day timeline by default, under its date, '
        'with Agenda a tap away', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
      await tester.pump();

      expect(find.text('May 26'), findsOneWidget);
      expect(find.byType(DayTimeline), findsOneWidget);
      expect(find.byType(AgendaView), findsNothing);
      expect(find.byType(DayActivityView), findsNothing);
      expect(
        tester.widget<PlanViewToggle>(find.byType(PlanViewToggle)).selected,
        PlanView.day,
      );

      tester
          .widget<PlanViewToggle>(find.byType(PlanViewToggle))
          .onChanged(PlanView.agenda);
      await tester.pump();

      expect(find.byType(AgendaView), findsOneWidget);
      expect(find.byType(DayTimeline), findsNothing);
    });

    testWidgets(
      'empty mode (no plan) lands on the Day timeline with the check-in CTA '
      'instead of Refine/Commit, and hides the delete-plan menu entry',
      (tester) async {
        _setSurface(tester);
        final tracked = TimeBlock(
          id: 'tr1',
          title: 'Recorded session',
          start: DateTime(2026, 5, 26, 9),
          end: DateTime(2026, 5, 26, 10),
          type: TimeBlockType.manual,
          state: TimeBlockState.completed,
          category: _category,
        );
        await tester.pumpWidget(
          _wrap(
            DayPage(
              draft: DraftPlan.emptyForDay(DateTime(2026, 5, 26)),
              hasPlan: false,
            ),
            actualBlocks: [tracked],
            overrides: [closedPlannerChat],
          ),
        );
        await tester.pump();
        await tester.pump();

        // Already-tracked time is visible on the timeline without a plan;
        // failed or pending recordings — the no-plan recovery path — stay one
        // tap away on Activity.
        expect(find.byType(DayTimeline), findsOneWidget);
        expect(find.byType(DayActivityView), findsNothing);
        expect(find.byType(AgendaView), findsNothing);
        expect(find.text('Recorded session'), findsOneWidget);
        tester
            .widget<PlanViewToggle>(find.byType(PlanViewToggle))
            .onChanged(PlanView.activity);
        await tester.pump();
        await tester.pump();
        expect(find.byType(DayActivityView), findsOneWidget);
        expect(find.byType(DayTimeline), findsNothing);
        expect(find.text('Recorded session'), findsOneWidget);

        // The footer is the way into the planner chat — its one filled
        // button, since planning is the day's next step — and no stage
        // action without a plan.
        final messages = tester.element(find.byType(DayPage)).messages;
        final ask = tester.widget<DesignSystemButton>(
          find.byKey(const Key('daily_os_day_open_planner_chat')),
        );
        expect(ask.label, messages.dailyOsPlannerChatOpen);
        expect(ask.variant, DesignSystemButtonVariant.primary);
        expect(
          find.byKey(const Key('daily_os_day_stage_action')),
          findsNothing,
        );

        // The overflow menu offers no delete-plan entry without a plan.
        await tester.tap(find.byIcon(LottiIcons.moreVertical));
        await tester.pump();
        expect(
          find.text(messages.dailyOsNextDayMenuDeletePlan),
          findsNothing,
        );
        expect(find.text(messages.aiInternalsTitle), findsOneWidget);
      },
    );

    testWidgets(
      'missing inference replaces check-in with a discoverable setup action',
      (tester) async {
        _setSurface(tester);
        final routes = <String>[];
        nav_service.beamToNamedOverride = routes.add;
        await tester.pumpWidget(
          _wrap(
            DayPage(
              draft: DraftPlan.emptyForDay(DateTime(2026, 5, 26)),
              hasPlan: false,
            ),
            setupStatus: const DailyOsSetupStatus(
              hasInferenceRoute: false,
              hasPreferredName: false,
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        final messages = tester.element(find.byType(DayPage)).messages;
        expect(
          find.text(messages.dailyOsSettingsSetupRequiredTitle),
          findsOneWidget,
        );
        expect(
          find.textContaining(messages.dailyOsSettingsNameNudgeBody),
          findsOneWidget,
        );
        expect(
          find.text(messages.dailyOsSettingsSetupAction),
          findsNWidgets(2),
        );
        expect(
          find.byKey(const Key('daily_os_day_open_planner_chat')),
          findsNothing,
        );

        // The footer's setup action is the design-system primary button.
        final setup = tester.widget<DesignSystemButton>(
          find.byKey(const Key('daily_os_day_setup_action')),
        );
        expect(setup.variant, DesignSystemButtonVariant.primary);
        expect(setup.leadingIcon, LottiIcons.settings);
        expect(setup.label, messages.dailyOsSettingsSetupAction);

        // A plain row in warning ink, not a card of its own.
        final tokens = tester.element(find.byType(DayPage)).designTokens;
        final nudge = find.byKey(const Key('daily_os_setup_nudge'));
        expect(
          tester
              .widget<Icon>(
                find.descendant(
                  of: nudge,
                  matching: find.byIcon(LottiIcons.warning),
                ),
              )
              .color,
          tokens.colors.alert.warning.ink,
        );
        expect(
          tester
              .widget<Text>(
                find.text(messages.dailyOsSettingsSetupRequiredTitle),
              )
              .style
              ?.color,
          tokens.colors.alert.warning.ink,
        );
        expect(
          find.descendant(of: nudge, matching: find.byType(DecoratedBox)),
          findsNothing,
        );

        await tester.tap(find.byIcon(LottiIcons.moreVertical));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text(messages.dailyOsNextDayMenuSettings));
        await tester.pump();
        final setupActions = find.text(messages.dailyOsSettingsSetupAction);
        await tester.tap(setupActions.at(0));
        await tester.pump();
        await tester.tap(setupActions.at(1));
        await tester.pump();

        expect(routes, [
          '/settings/daily-os',
          '/settings/daily-os',
          '/settings/daily-os',
        ]);
      },
    );

    testWidgets(
      "using a retained recording says its words in the selected day's "
      'planning chat, opened beside the day',
      (tester) async {
        _setSurface(tester);
        final sourceCapturedAt = DateTime(2026, 7, 18, 8, 15);
        final selectedDay = DateTime(2026, 5, 26);
        final job = DayProcessingJob(
          id: 'job-retained',
          status: DayProcessingJobStatus.succeeded,
          dayId: 'dayplan-2026-05-26',
          payload: const TranscribeAudioPayload(
            activityEntryId: 'activity-retained',
            recordingSessionId: 'session-retained',
            audioId: 'audio-retained',
            audioPath: '/tmp/audio-retained.wav',
          ),
          createdAt: sourceCapturedAt,
          updatedAt: sourceCapturedAt,
          requestedAt: sourceCapturedAt,
          nextAttemptAt: sourceCapturedAt,
          attempts: 1,
          generation: 1,
          resultTranscript: 'Use this check-in for the selected day.',
          completedAt: sourceCapturedAt,
        );
        final chat = _chatWorld(selectedDay);
        final entry = DayActivityEntry(
          id: 'activity-retained',
          kind: DayActivityEntryKind.recording,
          createdAt: sourceCapturedAt,
          processingJob: job,
        );

        await tester.pumpWidget(
          _wrap(
            DayPage(
              draft: DraftPlan.emptyForDay(selectedDay),
              hasPlan: false,
            ),
            activityEntries: [entry],
            overrides: chat.overrides,
          ),
        );
        await tester.pump();
        // The surface opens on the Day timeline; the recovery row lives on
        // Activity.
        tester
            .widget<PlanViewToggle>(find.byType(PlanViewToggle))
            .onChanged(PlanView.activity);
        await tester.pump();
        await tester.pump();

        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.dailyOsNextActivityUseToPlan));
        await tester.pump();

        verify(
          () => chat.service.send(
            day: selectedDay,
            text: 'Use this check-in for the selected day.',
          ),
        ).called(1);
        // Wide enough: the chat docks beside the day instead of covering it.
        expect(find.byType(DayPlannerChatPane), findsOneWidget);
        expect(find.byType(DayPage), findsOneWidget);
        expect(
          find.byKey(const Key('daily_os_day_open_planner_chat')),
          findsNothing,
        );
      },
    );

    testWidgets('missing name stays discoverable without blocking the '
        'planner', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _wrap(
          DayPage(
            draft: DraftPlan.emptyForDay(DateTime(2026, 5, 26)),
            hasPlan: false,
          ),
          setupStatus: const DailyOsSetupStatus(
            hasInferenceRoute: true,
            hasPreferredName: false,
          ),
          overrides: [closedPlannerChat],
        ),
      );
      await tester.pump();
      await tester.pump();

      final messages = tester.element(find.byType(DayPage)).messages;
      expect(
        find.text(messages.dailyOsSettingsNameNudgeTitle),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily_os_day_open_planner_chat')),
        findsOneWidget,
      );
    });

    testWidgets('a wide day opens with its chat beside it; closing puts the '
        'way in back, and Plan opens it again', (tester) async {
      _setSurface(tester);
      final day = DateTime(2026, 5, 26);
      await tester.pumpWidget(
        _wrap(
          DayPage(draft: _drafted()),
          overrides: _chatWorld(day).overrides,
        ),
      );
      await tester.pump();
      await tester.pump();

      // Ready without a button: the chat is there from the first frame.
      expect(find.byType(DayPlannerChatPane), findsOneWidget);
      expect(
        find.byKey(const Key('daily_os_day_open_planner_chat')),
        findsNothing,
      );

      final timeline = tester.element(find.byType(DayTimeline));
      await tester.tap(find.byKey(const Key('day_planner_chat_close')));
      await tester.pump();
      expect(find.byType(DayPlannerChatPane), findsNothing);
      // Closing the chat beside the day leaves the day itself in place.
      expect(tester.element(find.byType(DayTimeline)), same(timeline));

      await tester.tap(find.byKey(const Key('daily_os_day_open_planner_chat')));
      await tester.pump();
      await tester.pump();

      expect(find.byType(DayPlannerChatPane), findsOneWidget);
      // The day stays on screen next to its chat.
      expect(find.byType(DayTimeline), findsOneWidget);
      expect(
        find.byKey(const Key('daily_os_day_open_planner_chat')),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('day_planner_chat_close')));
      await tester.pump();

      expect(find.byType(DayPlannerChatPane), findsNothing);
      expect(
        find.byKey(const Key('daily_os_day_open_planner_chat')),
        findsOneWidget,
      );
    });

    testWidgets('a wide day waits for Daily OS to confirm a model before it '
        'opens the chat by itself', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _wrap(
          DayPage(draft: _drafted()),
          overrides: _chatWorld(DateTime(2026, 5, 26)).overrides,
          // The setup check never answers.
          setupStatus: null,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(DayPlannerChatPane), findsNothing);
      expect(
        find.byKey(const Key('daily_os_day_open_planner_chat')),
        findsOneWidget,
      );
    });

    testWidgets('a draft waiting in the chat is outlined on the day and '
        'announced above it until its chat is open', (tester) async {
      _setSurface(tester);
      final day = DateTime(2026, 5, 26);
      PlanDiffChange add(String title, int hour, {bool removed = false}) =>
          PlanDiffChange(
            id: title,
            itemIndex: hour,
            kind: PlanDiffChangeKind.added,
            title: title,
            category: const DayAgentCategory(
              id: 'c',
              name: 'Work',
              colorHex: '3366CC',
            ),
            reason: '',
            toStart: day.copyWith(hour: hour),
            toEnd: day.copyWith(hour: hour + 1),
            removed: removed,
          );
      final draft = PlanDiff(
        id: 'plan_draft:1',
        isDraft: true,
        currentPlan: DraftPlan.emptyForDay(day),
        changes: [
          add('Count penguins', 14),
          add('Polish the igloo', 16, removed: true),
          PlanDiffChange(
            id: 'move',
            itemIndex: 2,
            kind: PlanDiffChangeKind.moved,
            title: 'Moved already on the day',
            category: const DayAgentCategory(
              id: 'c',
              name: 'Work',
              colorHex: '3366CC',
            ),
            reason: '',
            toStart: day.copyWith(hour: 18),
            toEnd: day.copyWith(hour: 19),
          ),
        ],
      );
      await tester.pumpWidget(
        _wrap(
          DayPage(draft: _drafted()),
          overrides: [
            ..._chatWorld(day).overrides,
            pendingPlanDiffsProvider(day).overrideWith((ref) async => [draft]),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      TimeBlock? shown(String title) => tester
          .widget<DayTimeline>(find.byType(DayTimeline))
          .draft
          .blocks
          .where((block) => block.title == title)
          .firstOrNull;
      expect(shown('Count penguins')?.unsaved, isTrue);
      // Taken off its card, it is no longer proposed.
      expect(shown('Polish the igloo'), isNull);
      // A move is on the card alone: its saved block still stands.
      expect(shown('Moved already on the day'), isNull);

      // The chat beside a wide day shows the draft itself.
      final row = find.byKey(const Key('daily_os_draft_waiting'));
      expect(find.byType(DayPlannerChatPane), findsOneWidget);
      expect(row, findsNothing);

      await tester.tap(find.byKey(const Key('day_planner_chat_close')));
      await tester.pump();
      expect(row, findsOneWidget);
      // Above what scrolls, so a phone's timeline cannot open past it.
      expect(
        find.descendant(of: find.byType(DayTimeline), matching: row),
        findsNothing,
      );
      final messages = tester.element(find.byType(DayPage)).messages;
      await tester.tap(
        find.descendant(
          of: row,
          matching: find.text(messages.dailyOsPlanCardReview),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(DayPlannerChatPane), findsOneWidget);
      expect(row, findsNothing);
    });

    testWidgets('on a phone the chat opens as its own page over the day and '
        'the navigation, past the tab navigator', (tester) async {
      setTestSurfaceSize(tester, phoneMediaQueryData.size);
      final day = DateTime(2026, 5, 26);
      const tabNavigator = Key('tab_navigator');
      await tester.pumpWidget(
        _wrap(
          // The tab's nested navigator, as the shell's beamer gives it.
          Navigator(
            key: tabNavigator,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => DayPage(draft: _drafted()),
            ),
          ),
          overrides: _chatWorld(day).overrides,
          mediaQueryData: phoneMediaQueryData,
        ),
      );
      await tester.pump();

      // The launcher's dock action only flips the provider.
      ProviderScope.containerOf(tester.element(find.byType(DayPage)))
          .read(dayPlannerChatOpenProvider.notifier)
          .open();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(DayPlannerChatPage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(tabNavigator),
          matching: find.byType(DayPlannerChatPage),
        ),
        findsNothing,
      );
    });

    testWidgets(
      'a failing inline rename surfaces the error toast instead of an '
      'unhandled exception',
      (tester) async {
        final agent = RecordingDayAgent(renameError: StateError('db down'));
        // One standalone agenda item (no taskId) -> editable title.
        final draft = DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: const [],
          bands: const [],
          capacityMinutes: 240,
          scheduledMinutes: 120,
          agendaItems: const [
            AgendaItem(
              id: 'item_1',
              title: 'Standalone block',
              category: _category,
              linkedBlockIds: ['blk_1'],
            ),
          ],
        );
        await _pumpDayPage(tester, draft: draft, agent: agent);
        // Agenda rows are the inline-rename surface; the page opens on Day.
        tester
            .widget<PlanViewToggle>(find.byType(PlanViewToggle))
            .onChanged(PlanView.agenda);
        await tester.pump();

        await tester.tap(find.text('Standalone block'));
        await tester.pump();
        await tester.enterText(
          find.byKey(const Key('daily_os_editable_title_field')),
          'Renamed',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        await tester.pump();

        final messages = tester.element(find.byType(DayPage)).messages;
        expect(find.text(messages.dailyOsNextRenameFailed), findsOneWidget);
      },
    );

    testWidgets(
      'inline block rename on the Day view persists via the agent; a '
      'failure surfaces the toast',
      (tester) async {
        _setSurface(tester);
        DraftPlan draftWithStandaloneBlock() => DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: [
            TimeBlock(
              id: 'blk_1',
              title: 'Standalone block',
              start: DateTime(2026, 5, 26, 9),
              end: DateTime(2026, 5, 26, 10, 30),
              type: TimeBlockType.manual,
              state: TimeBlockState.drafted,
              category: _category,
            ),
          ],
          bands: const [],
          capacityMinutes: 240,
          scheduledMinutes: 90,
        );

        Future<void> renameOnDayView(RecordingDayAgent agent) async {
          await tester.pumpWidget(
            _wrap(
              DayPage(draft: draftWithStandaloneBlock()),
              overrides: [dayAgentProvider.overrideWithValue(agent)],
            ),
          );
          await tester.pump();

          // Switch to the Day projection. `.last` skips the toggle's
          // invisible width-reserving ghost label.
          final messages = tester.element(find.byType(DayPage)).messages;
          await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
          await tester.pump();
          await tester.pump();

          await tester.tap(find.text('Standalone block'));
          await tester.pump();
          await tester.enterText(
            find.byKey(const Key('daily_os_editable_title_field')),
            'Renamed block',
          );
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pump();
          await tester.pump();
        }

        // Success path: the agent receives the rename, no toast.
        final agent = RecordingDayAgent();
        await renameOnDayView(agent);
        expect(agent.renamedBlocks, [('blk_1', 'Renamed block')]);
        final messages = tester.element(find.byType(DayPage)).messages;
        expect(find.text(messages.dailyOsNextRenameFailed), findsNothing);

        // Failure path: the error toast appears.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        final failingAgent = RecordingDayAgent(
          renameError: StateError('db down'),
        );
        await renameOnDayView(failingAgent);
        expect(find.text(messages.dailyOsNextRenameFailed), findsOneWidget);
      },
    );

    testWidgets(
      'block editor persists one atomic edit and offers a working undo',
      (tester) async {
        final block = TimeBlock(
          id: 'blk_modal',
          title: 'Brief the emergency penguin council',
          start: DateTime(2026, 5, 26, 9),
          end: DateTime(2026, 5, 26, 10, 30),
          type: TimeBlockType.manual,
          state: TimeBlockState.drafted,
          category: _category,
          reason: 'They vote before the fish market opens.',
        );
        final draft = DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: [block],
          bands: const [],
          capacityMinutes: 240,
          scheduledMinutes: 90,
        );
        final agent = RecordingDayAgent();
        await _pumpDayPage(tester, draft: draft, agent: agent);

        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
        await tester.pump();
        await tester.pump();
        await tester.tap(
          find.byKey(const Key('daily_os_edit_block_blk_modal')),
        );
        await tester.pumpAndSettle();

        expect(find.text(messages.dailyOsNextBlockEditTitle), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, block.title),
          'Move penguin diplomacy forward',
        );
        await tester.pump();
        final saveButton = tester.widget<DesignSystemButton>(
          find.widgetWithText(
            DesignSystemButton,
            messages.dailyOsNextBlockEditSave,
          ),
        );
        expect(saveButton.onPressed, isNotNull);
        saveButton.onPressed!();
        await tester.pumpAndSettle();

        expect(agent.editedBlocks, hasLength(1));
        expect(agent.editedBlocks.single.blockId, block.id);
        expect(
          agent.editedBlocks.single.title,
          'Move penguin diplomacy forward',
        );
        expect(agent.editedBlocks.single.category, _category);
        expect(agent.editedBlocks.single.start, block.start);
        expect(agent.editedBlocks.single.end, block.end);
        expect(find.text(messages.dailyOsNextBlockEditSaved), findsOneWidget);

        final toast = tester.widget<DesignSystemToast>(
          find.byType(DesignSystemToast),
        );
        expect(toast.action?.label, messages.designSystemUndoLabel);
        toast.action!.onPressed();
        await tester.pump();
        await tester.pump();

        expect(agent.editedBlocks, hasLength(2));
        expect(agent.editedBlocks.last.title, block.title);
        expect(agent.editedBlocks.last.category, block.category);
        expect(agent.editedBlocks.last.start, block.start);
        expect(agent.editedBlocks.last.end, block.end);
      },
    );

    group('block actions', () {
      TimeBlock blockFor({String? taskId, String? eventId}) => TimeBlock(
        id: 'blk_act',
        title: 'Sort the sardine shipment',
        start: DateTime(2026, 5, 26, 9),
        end: DateTime(2026, 5, 26, 10),
        type: TimeBlockType.manual,
        state: TimeBlockState.drafted,
        category: _category,
        taskId: taskId,
        eventId: eventId,
      );

      Future<AppLocalizations> openEditor(
        WidgetTester tester, {
        required RecordingDayAgent agent,
        TimeBlock? block,
        Task? picked,
        JournalEvent? pickedEvent,
        Error? pickError,
        bool events = true,
      }) async {
        final shown = block ?? blockFor();
        _setSurface(tester);
        await tester.pumpWidget(
          _wrap(
            DayPage(
              draft: DraftPlan(
                dayDate: DateTime(2026, 5, 26),
                blocks: [shown],
                bands: const [],
                capacityMinutes: 240,
                scheduledMinutes: 60,
              ),
            ),
            overrides: [
              dayAgentProvider.overrideWithValue(agent),
              dayBlockTaskPickerProvider.overrideWithValue(
                (_) async => picked,
              ),
              dayBlockEventPickerProvider.overrideWithValue(
                (_, _) async =>
                    pickError == null ? pickedEvent : throw pickError,
              ),
              configFlagProvider(
                enableEventsFlag,
              ).overrideWith((ref) => Stream.value(events)),
            ],
          ),
        );
        await tester.pump();
        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
        await tester.pump();
        await tester.pump();
        await tester.tap(find.byKey(Key('daily_os_edit_block_${shown.id}')));
        await tester.pumpAndSettle();
        return messages;
      }

      Future<void> tapText(WidgetTester tester, String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }

      DesignSystemToast toast(WidgetTester tester) =>
          tester.widget<DesignSystemToast>(find.byType(DesignSystemToast));

      testWidgets('remove takes the block off, and Undo puts it back', (
        tester,
      ) async {
        final agent = RecordingDayAgent();
        final messages = await openEditor(tester, agent: agent);

        await tapText(tester, messages.dailyOsNextBlockRemove);

        expect(agent.blockActions.single.action, 'remove');
        expect(agent.blockActions.single.blockId, 'blk_act');
        expect(find.text(messages.dailyOsNextBlockRemoved), findsOneWidget);
        expect(toast(tester).action?.label, messages.designSystemUndoLabel);

        toast(tester).action!.onPressed();
        await tester.pump();
        await tester.pump();

        expect(agent.blockActions.map((call) => call.action), [
          'remove',
          'restore',
        ]);
      });

      testWidgets('link picks a task and ties the block to it', (
        tester,
      ) async {
        final agent = RecordingDayAgent();
        final messages = await openEditor(
          tester,
          agent: agent,
          picked: testTask,
        );

        await tapText(tester, messages.dailyOsNextBlockLinkTask);

        expect(agent.blockActions.single.action, 'link');
        expect(agent.blockActions.single.taskId, testTask.meta.id);
        expect(find.text(messages.dailyOsNextBlockLinked), findsOneWidget);
      });

      testWidgets('closing the picker links nothing', (tester) async {
        final agent = RecordingDayAgent();
        final messages = await openEditor(tester, agent: agent);

        await tapText(tester, messages.dailyOsNextBlockLinkTask);

        expect(agent.blockActions, isEmpty);
        expect(find.byType(DesignSystemToast), findsNothing);
      });

      testWidgets('create makes a task and offers to open it', (tester) async {
        final routes = <String>[];
        nav_service.beamToNamedOverride = routes.add;
        final agent = RecordingDayAgent();
        final messages = await openEditor(tester, agent: agent);

        await tapText(tester, messages.dailyOsNextBlockCreateTask);

        expect(agent.blockActions.single.action, 'create');
        expect(
          find.text(messages.dailyOsNextBlockTaskCreated),
          findsOneWidget,
        );
        expect(
          toast(tester).action?.label,
          messages.dailyOsNextBlockEditOpenTask,
        );
        toast(tester).action!.onPressed();
        expect(routes, ['/tasks/task-for-blk_act']);
      });

      testWidgets('a task made but not linked says so and still opens', (
        tester,
      ) async {
        final routes = <String>[];
        nav_service.beamToNamedOverride = routes.add;
        final agent = RecordingDayAgent(createdTaskNotLinked: true);
        final messages = await openEditor(tester, agent: agent);

        await tapText(tester, messages.dailyOsNextBlockCreateTask);

        expect(
          find.text(messages.dailyOsNextBlockTaskCreatedNotLinked),
          findsOneWidget,
        );
        expect(find.text(messages.dailyOsNextBlockEditFailed), findsNothing);
        expect(toast(tester).tone, DesignSystemToastTone.warning);
        toast(tester).action!.onPressed();
        expect(routes, ['/tasks/task-for-blk_act']);
      });

      testWidgets('a task-linked block unlinks from its task', (tester) async {
        final agent = RecordingDayAgent();
        final messages = await openEditor(
          tester,
          agent: agent,
          block: blockFor(taskId: 'task-1'),
        );

        await tapText(tester, messages.dailyOsNextBlockUnlinkTask);

        expect(agent.blockActions.single.action, 'unlink');
        expect(find.text(messages.dailyOsNextBlockUnlinked), findsOneWidget);
      });

      testWidgets('link to an event picks one and ties the block to it', (
        tester,
      ) async {
        final agent = RecordingDayAgent();
        final messages = await openEditor(
          tester,
          agent: agent,
          pickedEvent: testRehearsalEvent,
        );

        await tapText(tester, messages.dailyOsNextBlockLinkEvent);

        expect(agent.blockActions.single, (
          action: 'linkEvent',
          blockId: 'blk_act',
          taskId: testRehearsalEvent.meta.id,
        ));
        expect(find.text(messages.dailyOsNextBlockEventLinked), findsOneWidget);
      });

      testWidgets('says so when the events cannot be read, and nothing when '
          'none is picked', (tester) async {
        final agent = RecordingDayAgent();
        var messages = await openEditor(tester, agent: agent);
        await tapText(tester, messages.dailyOsNextBlockLinkEvent);
        expect(find.byType(DesignSystemToast), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        messages = await openEditor(
          tester,
          agent: agent,
          pickError: StateError('db down'),
        );
        await tapText(tester, messages.dailyOsNextBlockLinkEvent);
        expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
        expect(agent.blockActions, isEmpty);
      });

      for (final (notLinked, tone) in [
        (false, DesignSystemToastTone.success),
        (true, DesignSystemToastTone.warning),
      ]) {
        testWidgets('create makes an event and offers to open it — '
            '${tone.name}', (tester) async {
          final routes = <String>[];
          nav_service.beamToNamedOverride = routes.add;
          final agent = RecordingDayAgent(createdTaskNotLinked: notLinked);
          final messages = await openEditor(tester, agent: agent);

          await tapText(tester, messages.dailyOsNextBlockCreateEvent);

          expect(agent.blockActions.single.action, 'createEvent');
          expect(toast(tester).tone, tone);
          expect(
            find.text(
              notLinked
                  ? messages.dailyOsNextBlockEventCreatedNotLinked
                  : messages.dailyOsNextBlockEventCreated,
            ),
            findsOneWidget,
          );
          toast(tester).action!.onPressed();
          expect(routes, ['/events/event-for-blk_act']);
        });
      }

      testWidgets("an event's block opens it and unlinks from it", (
        tester,
      ) async {
        final routes = <String>[];
        nav_service.beamToNamedOverride = routes.add;
        final agent = RecordingDayAgent();
        final messages = await openEditor(
          tester,
          agent: agent,
          block: blockFor(eventId: 'event-1'),
        );

        await tapText(tester, messages.dailyOsNextBlockEditOpenEvent);
        expect(routes, ['/events/event-1']);

        await tester.tap(find.byKey(const Key('daily_os_edit_block_blk_act')));
        await tester.pumpAndSettle();
        await tapText(tester, messages.dailyOsNextBlockUnlinkEvent);
        expect(agent.blockActions.single.action, 'unlink');
        expect(
          find.text(messages.dailyOsNextBlockEventUnlinked),
          findsOneWidget,
        );
      });

      testWidgets('offers no event while Events is off', (tester) async {
        final messages = await openEditor(
          tester,
          agent: RecordingDayAgent(),
          events: false,
        );

        expect(find.text(messages.dailyOsNextBlockLinkTask), findsOneWidget);
        expect(find.text(messages.dailyOsNextBlockLinkEvent), findsNothing);
        expect(find.text(messages.dailyOsNextBlockCreateEvent), findsNothing);
      });

      testWidgets('a failing action says so', (tester) async {
        final agent = RecordingDayAgent(
          blockActionError: StateError('offline'),
        );
        final messages = await openEditor(tester, agent: agent);

        await tapText(tester, messages.dailyOsNextBlockRemove);

        expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
        expect(find.text(messages.dailyOsNextBlockRemoved), findsNothing);
      });
    });

    testWidgets(
      'block editor failure keeps the page stable and shows a toast',
      (
        tester,
      ) async {
        final block = TimeBlock(
          id: 'blk_failure',
          title: 'Count backup sardines',
          start: DateTime(2026, 5, 26, 9),
          end: DateTime(2026, 5, 26, 10, 30),
          type: TimeBlockType.manual,
          state: TimeBlockState.drafted,
          category: _category,
        );
        final draft = DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: [block],
          bands: const [],
          capacityMinutes: 240,
          scheduledMinutes: 90,
        );
        final agent = RecordingDayAgent(editError: StateError('db down'));
        await _pumpDayPage(tester, draft: draft, agent: agent);

        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
        await tester.pump();
        await tester.pump();
        await tester.tap(
          find.byKey(const Key('daily_os_edit_block_blk_failure')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, block.title),
          'Count all sardines',
        );
        await tester.pump();
        tester
            .widget<DesignSystemButton>(
              find.widgetWithText(
                DesignSystemButton,
                messages.dailyOsNextBlockEditSave,
              ),
            )
            .onPressed!();
        await tester.pumpAndSettle();

        expect(agent.editedBlocks, hasLength(1));
        expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
        expect(find.byType(DayPage), findsOneWidget);
      },
    );

    testWidgets('timeline rescheduling uses the same atomic persistence path', (
      tester,
    ) async {
      final block = TimeBlock(
        id: 'blk_drag',
        title: 'Schedule orbital sardine transfer',
        start: DateTime(2026, 5, 26, 9),
        end: DateTime(2026, 5, 26, 10),
        type: TimeBlockType.manual,
        state: TimeBlockState.drafted,
        category: _category,
      );
      final draft = DraftPlan(
        dayDate: DateTime(2026, 5, 26),
        blocks: [block],
        bands: const [],
        capacityMinutes: 240,
        scheduledMinutes: 60,
      );
      final agent = RecordingDayAgent();
      await _pumpDayPage(tester, draft: draft, agent: agent);

      final messages = tester.element(find.byType(DayPage)).messages;
      await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
      await tester.pump();
      await tester.pump();
      final timeline = tester.widget<DayTimeline>(find.byType(DayTimeline));

      final saved = await timeline.onRescheduleBlock!(
        block,
        DateTime(2026, 5, 26, 10, 15),
        DateTime(2026, 5, 26, 11, 45),
      );
      await tester.pump();

      expect(saved, isTrue);
      expect(agent.editedBlocks, hasLength(1));
      expect(agent.editedBlocks.single.title, block.title);
      expect(agent.editedBlocks.single.category, block.category);
      expect(agent.editedBlocks.single.start, DateTime(2026, 5, 26, 10, 15));
      expect(agent.editedBlocks.single.end, DateTime(2026, 5, 26, 11, 45));
      expect(
        agent.lastEditedPlan?.scheduledMinutes,
        90,
      );
      expect(find.text(messages.dailyOsNextBlockEditSaved), findsOneWidget);
    });

    testWidgets(
      'task-linked time edits never write projected task identity fields',
      (tester) async {
        final block = TimeBlock(
          id: 'blk_linked_drag',
          title: 'Persisted title snapshot',
          start: DateTime(2026, 5, 26, 9),
          end: DateTime(2026, 5, 26, 10),
          type: TimeBlockType.ai,
          state: TimeBlockState.drafted,
          category: _category,
          taskId: 'task-penguins',
        );
        const liveCategory = DayAgentCategory(
          id: 'cat_live',
          name: 'Live Penguin Operations',
          colorHex: '8B5CF6',
        );
        final projectedBlock = block.copyWith(
          title: 'Renamed on the linked task',
          category: liveCategory,
        );
        final draft = DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: [block],
          bands: const [],
          capacityMinutes: 240,
          scheduledMinutes: 60,
        );
        final agent = RecordingDayAgent();
        await _pumpDayPage(tester, draft: draft, agent: agent);

        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
        await tester.pump();
        await tester.pump();
        final timeline = tester.widget<DayTimeline>(find.byType(DayTimeline));

        final saved = await timeline.onRescheduleBlock!(
          projectedBlock,
          DateTime(2026, 5, 26, 10, 15),
          DateTime(2026, 5, 26, 11, 15),
        );
        await tester.pump();

        expect(saved, isTrue);
        expect(agent.editedBlocks, hasLength(1));
        expect(agent.editedBlocks.single.title, isNull);
        expect(agent.editedBlocks.single.category, isNull);
        expect(agent.editedBlocks.single.start, DateTime(2026, 5, 26, 10, 15));
        expect(agent.editedBlocks.single.end, DateTime(2026, 5, 26, 11, 15));

        final toast = tester.widget<DesignSystemToast>(
          find.byType(DesignSystemToast),
        );
        expect(toast.action?.label, messages.designSystemUndoLabel);
        toast.action!.onPressed();
        await tester.pump();
        await tester.pump();

        expect(agent.editedBlocks, hasLength(2));
        expect(agent.editedBlocks.last.title, isNull);
        expect(agent.editedBlocks.last.category, isNull);
        expect(agent.editedBlocks.last.start, block.start);
        expect(agent.editedBlocks.last.end, block.end);
      },
    );

    testWidgets('undo failure reports the error without losing the page', (
      tester,
    ) async {
      final block = TimeBlock(
        id: 'blk_undo_failure',
        title: 'Inventory diplomatic herring',
        start: DateTime(2026, 5, 26, 9),
        end: DateTime(2026, 5, 26, 10),
        type: TimeBlockType.manual,
        state: TimeBlockState.drafted,
        category: _category,
      );
      final draft = DraftPlan(
        dayDate: DateTime(2026, 5, 26),
        blocks: [block],
        bands: const [],
        capacityMinutes: 240,
        scheduledMinutes: 60,
      );
      final agent = RecordingDayAgent(
        editError: StateError('undo persistence failed'),
        editErrorOnCall: 2,
      );
      await _pumpDayPage(tester, draft: draft, agent: agent);

      final messages = tester.element(find.byType(DayPage)).messages;
      await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
      await tester.pump();
      await tester.pump();
      await tester.tap(
        find.byKey(const Key('daily_os_edit_block_blk_undo_failure')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, block.title),
        'Count every herring',
      );
      await tester.pump();
      tester
          .widget<DesignSystemButton>(
            find.widgetWithText(
              DesignSystemButton,
              messages.dailyOsNextBlockEditSave,
            ),
          )
          .onPressed!();
      await tester.pumpAndSettle();
      await tester.tap(find.text(messages.designSystemUndoLabel));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(agent.editCalls, 2);
      expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
      expect(find.byType(DayPage), findsOneWidget);
    });

    testWidgets('task-linked editor can leave for the task without saving', (
      tester,
    ) async {
      final routes = <String>[];
      nav_service.beamToNamedOverride = routes.add;
      final block = TimeBlock(
        id: 'blk_task',
        title: 'Brief the penguin task force',
        start: DateTime(2026, 5, 26, 9),
        end: DateTime(2026, 5, 26, 10, 30),
        type: TimeBlockType.ai,
        state: TimeBlockState.drafted,
        category: _category,
        taskId: 'task-penguins',
      );
      final draft = DraftPlan(
        dayDate: DateTime(2026, 5, 26),
        blocks: [block],
        bands: const [],
        capacityMinutes: 240,
        scheduledMinutes: 90,
      );
      final agent = RecordingDayAgent();
      await _pumpDayPage(tester, draft: draft, agent: agent);

      final messages = tester.element(find.byType(DayPage)).messages;
      await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('daily_os_edit_block_blk_task')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(messages.dailyOsNextBlockEditOpenTask));
      await tester.pumpAndSettle();

      expect(routes, ['/tasks/task-penguins']);
      expect(agent.editedBlocks, isEmpty);
      expect(find.text(messages.dailyOsNextBlockEditTitle), findsNothing);
    });

    testWidgets(
      'block editor offers only categories enabled for day planning',
      (
        tester,
      ) async {
        final available = CategoryTestUtils.createTestCategory(
          id: 'cat-available',
          name: 'Penguin Operations',
          isAvailableForDayPlan: true,
        );
        final excluded = CategoryTestUtils.createTestCategory(
          id: 'cat-excluded',
          name: 'Secret Walrus Committee',
          isAvailableForDayPlan: false,
        );
        final cache = MockEntitiesCacheService();
        when(
          () => cache.sortedCategories,
        ).thenReturn([available, excluded]);
        await setUpTestGetIt(
          additionalSetup: () {
            getIt.registerSingleton<EntitiesCacheService>(cache);
          },
        );
        addTearDown(tearDownTestGetIt);

        final block = TimeBlock(
          id: 'blk_category_filter',
          title: 'Schedule the penguin committee',
          start: DateTime(2026, 5, 26, 9),
          end: DateTime(2026, 5, 26, 10),
          type: TimeBlockType.manual,
          state: TimeBlockState.drafted,
          category: _category,
        );
        final draft = DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: [block],
          bands: const [],
          capacityMinutes: 240,
          scheduledMinutes: 60,
        );
        await _pumpDayPage(
          tester,
          draft: draft,
          agent: RecordingDayAgent(),
        );

        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.dailyOsNextPlanViewDay).last);
        await tester.pump();
        await tester.pump();
        await tester.tap(
          find.byKey(const Key('daily_os_edit_block_blk_category_filter')),
        );
        await tester.pumpAndSettle();
        // The editor's category field, not the briefing legend's entry.
        await tester.tap(find.text(_category.name).last);
        await tester.pumpAndSettle();

        final picker = tester.widget<CategoryPickerSheet>(
          find.byType(CategoryPickerSheet),
        );
        expect(picker.options, [available]);
        expect(picker.allowCreate, isFalse);
      },
    );

    testWidgets(
      'the Agent details menu row opens the day agent in the side panel, '
      'leaving the day page where it is',
      (tester) async {
        _setSurface(tester);
        final routes = <String>[];
        nav_service.beamToNamedOverride = routes.add;

        await tester.pumpWidget(
          _wrap(
            DayPage(draft: _drafted()),
            overrides: [
              agent_providers.dayAgentProvider.overrideWith(
                (ref, date) async => makeTestIdentity(
                  id: 'day-agent-001',
                  agentId: 'day-agent-001',
                ),
              ),
            ],
          ),
        );
        await tester.pump();

        await tester.tap(find.byIcon(LottiIcons.moreVertical));
        await tester.pump();
        // Let the popup menu's open animation finish before tapping.
        await tester.pump(const Duration(milliseconds: 200));
        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.aiInternalsTitle));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final panel = tester.widget<AgentInternalsPanel>(
          find.byType(AgentInternalsPanel),
        );
        expect(panel.agentId, 'day-agent-001');
        // A panel beside the day, as on a goal or a person — not a trip
        // into Settings.
        expect(find.byType(DayPage), findsOneWidget);
        expect(routes, isEmpty);
      },
    );

    testWidgets('Map has what was recorded that day', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _wrap(
          DayPage(draft: _drafted()),
          overrides: [
            dayLogProvider.overrideWith(
              (ref, date) => [
                DayLogEntry(logNote('ramp', date, 'Ask about the ramp.')),
              ],
            ),
          ],
        ),
      );
      await tester.pump();
      tester
          .widget<PlanViewToggle>(find.byType(PlanViewToggle))
          .onChanged(PlanView.map);
      await tester.pump();
      await tester.pump();
      expect(tester.widget<DayLogView>(find.byType(DayLogView)).header, isNull);
      expect(find.text('Ask about the ramp.'), findsOneWidget);
      expect(find.byType(DayTimeline), findsNothing);
    });

    for (final view in PlanView.values) {
      testWidgets('the summary sits under the header on '
          '${view.name}', (tester) async {
        _setSurface(tester);
        await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
        await tester.pump();
        tester
            .widget<PlanViewToggle>(find.byType(PlanViewToggle))
            .onChanged(view);
        await tester.pump();
        await tester.pump();

        // The Agenda's own summary stands in the strip's place.
        final summary = view == PlanView.agenda
            ? find.byType(DayAgendaSummary)
            : find.byType(DayBriefingStrip);
        expect(summary, findsOneWidget);
        expect(
          tester.getTopLeft(summary).dy,
          greaterThanOrEqualTo(
            tester.getBottomLeft(find.byType(PlanViewToggle)).dy,
          ),
        );
      });
    }

    testWidgets(
      "the timeline's controls sit in its own toolbar, never in the briefing",
      (tester) async {
        _setSurface(tester);
        await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
        await tester.pump();

        final toggle = find.byKey(const Key('daily_os_timeline_mode_toggle'));
        expect(toggle, findsOneWidget);
        expect(
          find.descendant(of: find.byType(DayTimeline), matching: toggle),
          findsOneWidget,
        );
        expect(
          find.descendant(of: find.byType(DayBriefingStrip), matching: toggle),
          findsNothing,
        );
      },
    );

    testWidgets(
      'day navigation brings the week strip and drops the back chevron',
      (tester) async {
        _setSurface(tester);
        await tester.pumpWidget(
          _wrap(
            DayPage(
              draft: _drafted(),
              navigation: DayNavigation(
                today: DateTime(2026, 5, 26),
                onSelect: (_) {},
                onPick: () {},
                onToday: () {},
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(DayWeekStrip), findsOneWidget);
        expect(find.byIcon(LottiIcons.back), findsNothing);
        expect(find.text('Today · Tuesday'), findsOneWidget);
      },
    );

    testWidgets('toggling the plan view switches DayTimeline → Agenda → '
        'DayTimeline', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
      await tester.pump();

      expect(find.byType(DayTimeline), findsOneWidget);
      expect(find.byType(AgendaView), findsNothing);

      // Drive the toggle directly; chip tap behavior is covered by
      // PlanViewToggle's focused widget tests.
      final toggle = tester.widget<PlanViewToggle>(find.byType(PlanViewToggle));
      toggle.onChanged(PlanView.agenda);
      await tester.pump();

      expect(find.byType(AgendaView), findsOneWidget);
      expect(find.byType(DayTimeline), findsNothing);

      tester
          .widget<PlanViewToggle>(find.byType(PlanViewToggle))
          .onChanged(PlanView.day);
      await tester.pump();

      expect(find.byType(AgendaView), findsNothing);
      expect(find.byType(DayTimeline), findsOneWidget);
    });

    testWidgets('the footer holds only the way into the chat, as the '
        "page's filled primary — no sign-off, no Wrap up", (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _wrap(
          DayPage(draft: _draftedWithReasons()),
          overrides: [closedPlannerChat],
        ),
      );
      await tester.pump();

      final chat = find.byKey(const Key('daily_os_day_open_planner_chat'));
      expect(
        find.descendant(
          of: find.byType(DesignSystemGlassStrip),
          matching: chat,
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(DayHeader), matching: chat),
        findsNothing,
      );
      final button = tester.widget<DesignSystemButton>(chat);
      expect(button.variant, DesignSystemButtonVariant.primary);
      expect(button.size, DesignSystemButtonSize.large);
      expect(find.byKey(const Key('daily_os_day_stage_action')), findsNothing);
      // The block reasons stay on the blocks, not repeated in the footer.
      expect(
        find.descendant(
          of: find.byType(DesignSystemGlassStrip),
          matching: find.text('Morning is the strongest focus window.'),
        ),
        findsNothing,
      );
    });

    for (final (name, size, scale) in [
      ('an iPhone SE viewport', const Size(320, 568), 1.0),
      ('an iPhone SE viewport at large text', const Size(320, 568), 2.0),
    ]) {
      testWidgets('the header and the day fit $name', (tester) async {
        final mediaQueryData = phoneMediaQueryData.copyWith(
          size: size,
          textScaler: TextScaler.linear(scale),
        );
        setTestSurfaceSize(tester, size);
        await tester.pumpWidget(
          _wrap(
            DayPage(draft: _draftedWithReasons()),
            mediaQueryData: mediaQueryData,
          ),
        );
        await tester.pump();

        expect(find.byType(DayTimeline), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'on a phone the briefing scrolls away with the timeline, so the day '
      'keeps the whole screen below the header',
      (tester) async {
        const size = Size(320, 568);
        setTestSurfaceSize(tester, size);
        await tester.pumpWidget(
          _wrap(
            DayPage(draft: _draftedWithReasons()),
            mediaQueryData: phoneMediaQueryData.copyWith(
              size: size,
              textScaler: const TextScaler.linear(2),
            ),
          ),
        );
        await tester.pump();

        expect(
          find.descendant(
            of: find.byKey(const Key('daily_os_timeline_scroll')),
            matching: find.byType(DayBriefingStrip),
          ),
          findsOneWidget,
        );
        final header = tester.getRect(find.byType(DayHeader));
        final day = tester.getRect(find.byType(DayTimeline));
        expect(day.top, lessThanOrEqualTo(header.bottom + 1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('syncs displayed agenda when the draft prop changes', (
      tester,
    ) async {
      _setSurface(tester);
      await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
      await tester.pump();
      tester
          .widget<PlanViewToggle>(find.byType(PlanViewToggle))
          .onChanged(PlanView.agenda);
      await tester.pump();

      expect(find.text('Deep work'), findsOneWidget);
      expect(find.text('Evening meeting'), findsNothing);

      await tester.pumpWidget(
        _wrap(DayPage(draft: _drafted(title: 'Evening meeting'))),
      );
      await tester.pump();

      expect(find.text('Deep work'), findsNothing);
      expect(find.text('Evening meeting'), findsOneWidget);
    });

    testWidgets('on a wide pane the briefing stays pinned above the '
        'timeline, outside its scroll', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
      await tester.pump();

      expect(find.byType(DayBriefingStrip), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('daily_os_timeline_scroll')),
          matching: find.byType(DayBriefingStrip),
        ),
        findsNothing,
      );
    });

    testWidgets("on a wide pane too the Agenda's summary scrolls away with "
        'it', (tester) async {
      _setSurface(tester);
      await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
      await tester.pump();
      tester
          .widget<PlanViewToggle>(find.byType(PlanViewToggle))
          .onChanged(PlanView.agenda);
      await tester.pump();

      expect(find.byType(DayBriefingStrip), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AgendaView),
          matching: find.byType(DayAgendaSummary),
        ),
        findsOneWidget,
      );
    });

    testWidgets('on a phone the page floats no footer: the launcher row '
        'carries the way into the chat', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DayPage(draft: _drafted()),
          mediaQueryData: phoneMediaQueryData,
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('daily_os_day_open_planner_chat')),
        findsNothing,
      );
      expect(find.byType(DesignSystemGlassStrip), findsNothing);
    });

    testWidgets('popup menu lists the agent rows in the shared order: '
        'Agent details last among them, Delete plan at the bottom', (
      tester,
    ) async {
      _setSurface(tester);
      await tester.pumpWidget(_wrap(DayPage(draft: _drafted())));
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.moreVertical));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final messages = tester.element(find.byType(DayPage)).messages;
      double rowTop(String label) => tester.getTopLeft(find.text(label)).dy;
      expect(
        rowTop(messages.aiInternalsTitle),
        greaterThan(rowTop(messages.agentKnowledgeTitle)),
      );
      expect(
        rowTop(messages.dailyOsNextDayMenuDeletePlan),
        greaterThan(rowTop(messages.aiInternalsTitle)),
      );
      // The same glyph as on a goal or a person.
      expect(find.byIcon(LottiIcons.tune), findsOneWidget);
    });

    testWidgets('Agent details opens nothing for a day without an agent', (
      tester,
    ) async {
      _setSurface(tester);
      await tester.pumpWidget(
        _wrap(
          DayPage(draft: _drafted()),
          overrides: [
            agent_providers.dayAgentProvider.overrideWith(
              (ref, date) async => null,
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.moreVertical));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final messages = tester.element(find.byType(DayPage)).messages;
      await tester.tap(find.text(messages.aiInternalsTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AgentInternalsPanel), findsNothing);
      expect(find.byType(DayPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Delete plan flow: confirm dialog → confirm calls agent with day date',
      (tester) async {
        final agent = RecordingDayAgent();
        final draft = _drafted();
        await _pumpDayPage(tester, draft: draft, agent: agent);

        await tester.tap(find.byIcon(LottiIcons.moreVertical));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final messages = tester.element(find.byType(DayPage)).messages;
        await tester.tap(find.text(messages.dailyOsNextDayMenuDeletePlan));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          find.text(messages.dailyOsNextDayDeleteDialogTitle),
          findsOneWidget,
        );
        await tester.tap(
          find.text(messages.dailyOsNextDayDeleteDialogConfirm),
        );
        await tester.pump();
        await tester.pump();

        expect(agent.deleteCount, 1);
        expect(agent.deletedFor, draft.dayDate);
      },
    );

    testWidgets(
      'header back IconButton pops the navigator (no day navigation)',
      (tester) async {
        _setSurface(tester);
        final agent = RecordingDayAgent();
        var popped = false;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => DayPage(draft: _drafted()),
                      ),
                    );
                    popped = true;
                  },
                  child: const Text('open'),
                ),
              ),
            ),
            overrides: [dayAgentProvider.overrideWithValue(agent)],
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 200));

        // The header shows a back button only without day navigation;
        // the popup-menu's more_vert icon stays in place.
        await tester.tap(find.byIcon(LottiIcons.back));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        expect(popped, isTrue);
        expect(find.byType(DayPage), findsNothing);
      },
    );

    testWidgets('Delete plan dialog Cancel does not call the agent', (
      tester,
    ) async {
      final agent = RecordingDayAgent();
      await _pumpDayPage(tester, draft: _drafted(), agent: agent);

      await tester.tap(find.byIcon(LottiIcons.moreVertical));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final messages = tester.element(find.byType(DayPage)).messages;
      await tester.tap(find.text(messages.dailyOsNextDayMenuDeletePlan));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text(messages.dailyOsNextDayDeleteDialogCancel));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      expect(agent.deleteCount, 0);
      expect(
        find.text(messages.dailyOsNextDayDeleteDialogTitle),
        findsNothing,
      );
    });
  });
}
