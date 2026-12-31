import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_panel.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../tts/test_utils.dart';

final _day = DateTime(2026, 6, 8);
DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);

DayBriefingEntity _briefing({
  required DateTime writtenAt,
  bool mayNamePrivate = false,
  String lead = 'The feeder comes first.',
}) => makeTestDayBriefing(
  dayId: 'dayplan-2026-06-08',
  updatedAt: writtenAt,
  data: DayBriefingData(
    lead: lead,
    mayNamePrivate: mayNamePrivate,
  ),
);

void main() {
  late DayBriefingEntity? stored;
  late Completer<void>? holding;
  late bool unreadable;
  late _Controller controller;
  late AppLocalizations messages;

  setUp(() {
    stored = _briefing(writtenAt: _at(9));
    holding = null;
    unreadable = false;
    controller = _Controller();
  });
  tearDown(() => beamToNamedOverride = null);

  Future<void> pump(
    WidgetTester tester, {
    DateTime? now,
    Set<String> flags = const {},
    bool speaks = false,
    Widget? child,
    String? focusTaskId,
  }) => withClock(Clock.fixed(now ?? _at(9, 30)), () async {
    // A notifier serves one container only.
    controller = _Controller(
      writing: controller.writing,
      error: controller.error,
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            child:
                child ?? DayBriefingPanel(draft: DraftPlan.emptyForDay(_day)),
          ),
        ),
        overrides: [
          dayBriefingProvider.overrideWith((ref, day) async {
            await holding?.future;
            if (unreadable) throw StateError('disk gone');
            return stored;
          }),
          dayBriefingControllerProvider.overrideWith2((_) => controller),
          dayFocusProvider.overrideWith(
            (ref, day) async => focusTaskId == null
                ? null
                : (
                    item: EveningPlanItem(
                      id: 'i',
                      title: 'Focus',
                      taskId: focusTaskId,
                    ),
                    task: null,
                  ),
          ),
          agentResolvedSetupProvider.overrideWith((ref, id) async => null),
          configFlagProvider.overrideWith(
            (ref, name) => Stream.value(
              flags.contains(name) ||
                  (speaks && name == enableAiSummaryTtsFlag),
            ),
          ),
          if (speaks) ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
        ],
        mediaQueryData: const MediaQueryData(size: Size(900, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    messages = tester.element(find.byType(Scaffold)).messages;
  });

  final lead = find.byKey(const ValueKey('day_briefing_lead'));
  final writing = find.byKey(const ValueKey('day_briefing_writing'));
  final hint = find.byKey(const ValueKey('day_briefing_hint'));
  final outdated = find.byKey(const ValueKey('day_briefing_outdated'));
  final update = find.byKey(const ValueKey('day_briefing_update'));
  double Function(Finder) topIn(WidgetTester tester) =>
      (finder) => tester.getTopLeft(finder).dy;

  testWidgets('shows the words and what can be done with them, and lists '
      'nothing the Agenda lists', (tester) async {
    await pump(tester);

    expect(tester.widget<Text>(lead).data, 'The feeder comes first.');
    expect(update, findsOneWidget);
    // The words are the only text that is not a button's.
    expect(
      tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(DayBriefingPanel),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data),
      ['The feeder comes first.', messages.agentCardUpdate],
    );
  });

  group('the first briefing', () {
    testWidgets('holds its place while it is written', (tester) async {
      stored = null;
      controller = _Controller(writing: true);
      await pump(tester);
      expect(writing, findsOneWidget);
      expect(
        find.bySemanticsLabel(messages.dailyOsBriefingWriting),
        findsOneWidget,
      );
      expect(hint, findsNothing);
    });

    testWidgets('tried again after a failure, the reason makes room', (
      tester,
    ) async {
      stored = null;
      controller = _Controller(error: 'quota exceeded');
      await pump(tester);
      expect(find.textContaining('quota exceeded'), findsOneWidget);

      controller.startWriting();
      await tester.pump();
      expect(writing, findsOneWidget);
      expect(find.textContaining('quota exceeded'), findsNothing);
    });

    testWidgets('one that cannot be read says so and offers Update', (
      tester,
    ) async {
      unreadable = true;
      await pump(tester);
      expect(writing, findsNothing);
      expect(find.textContaining('disk gone'), findsOneWidget);
      await tester.tap(update);
      expect(controller.writes, 1);
    });

    testWidgets('a day with nothing to brief says so and offers Update', (
      tester,
    ) async {
      stored = null;
      await pump(tester);
      expect(tester.widget<Text>(hint).data, messages.dailyOsBriefingEmpty);
      await tester.tap(update);
      expect(controller.writes, 1);
    });

    for (final (name, error, words)
        in <
          (
            String,
            Object,
            String Function(AppLocalizations),
          )
        >[
          (
            'no model',
            const DayBriefingNoModelException(),
            (m) => m.dailyOsBriefingNoModel,
          ),
          (
            'an answer without one',
            const DayBriefingException('no lead'),
            (m) => m.dailyOsBriefingUnreadable,
          ),
          (
            "the provider's own words",
            'quota exceeded',
            (m) => m.dailyOsBriefingFailed('quota exceeded'),
          ),
        ]) {
      testWidgets('failed, it says why: $name', (
        tester,
      ) async {
        stored = null;
        controller = _Controller(error: error);
        await pump(tester);
        expect(find.text(words(messages)), findsOneWidget);
        expect(hint, findsNothing);
      });
    }
  });

  testWidgets('an update keeps the words shown until the new ones are '
      'there, and after a failure', (tester) async {
    controller = _Controller(writing: true);
    await pump(tester);
    expect(lead, findsOneWidget);
    expect(writing, findsNothing);
    expect(tester.widget<DesignSystemButton>(update).isLoading, isTrue);

    // Read again: the old words stay mounted while that loads.
    final element = tester.element(lead);
    holding = Completer();
    stored = _briefing(writtenAt: _at(9, 20), lead: 'All done.');
    ProviderScope.containerOf(element).invalidate(dayBriefingProvider(_day));
    await tester.pump();
    expect(tester.element(lead), same(element));
    holding!.complete();
    await tester.pump();
    await tester.pump();
    expect(tester.widget<Text>(lead).data, 'All done.');

    controller.fail('quota exceeded');
    await tester.pump();
    expect(lead, findsOneWidget);
    expect(find.textContaining('quota exceeded'), findsOneWidget);
  });

  group('written a while ago', () {
    testWidgets('it is current for an hour, then says when it was written '
        'over the words', (tester) async {
      final top = topIn(tester);
      await pump(tester, now: _at(9, 59));
      expect(outdated, findsNothing);
      expect(top(update), greaterThan(top(lead)));

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, now: _at(10));
      expect(
        tester.widget<Text>(outdated).data,
        messages.dailyOsBriefingOutdated('9:00 AM'),
      );
      expect(update, findsOneWidget);
      expect(top(outdated), lessThan(top(lead)));
      expect(top(update), greaterThan(top(lead)));
      await tester.tap(update);
      expect(controller.writes, 1);
    });

    testWidgets('one of the evening before names its date, but only once the '
        'day has begun', (tester) async {
      stored = _briefing(writtenAt: DateTime(2026, 6, 7, 20));
      await pump(tester, now: DateTime(2026, 6, 7, 23));
      expect(outdated, findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, now: _at(7));
      expect(tester.widget<Text>(outdated).data, contains('6/7/2026'));
    });

    testWidgets('one of late in the evening stays the last word on a day that '
        'is over', (tester) async {
      stored = _briefing(writtenAt: _at(23, 10));
      await pump(tester, now: DateTime(2026, 6, 12, 9));
      expect(outdated, findsNothing);
      expect(lead, findsOneWidget);
    });
  });

  testWidgets('written while private entries showed, it is hidden with them', (
    tester,
  ) async {
    stored = _briefing(writtenAt: _at(9), mayNamePrivate: true);
    await pump(tester);
    expect(lead, findsNothing);
    expect(tester.widget<Text>(hint).data, messages.dailyOsBriefingIntro);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, flags: {privateFlag});
    expect(lead, findsOneWidget);
  });

  testWidgets('what depends on the hour follows it while the briefing is '
      'open', (tester) async {
    await pump(tester, now: _at(9, 59));
    expect(outdated, findsNothing);
    await withClock(
      Clock.fixed(_at(10)),
      () => tester.pump(const Duration(minutes: 1)),
    );
    expect(outdated, findsOneWidget);
  });

  testWidgets('reads the words aloud, where a voice can', (tester) async {
    await pump(tester, speaks: true);
    final voice = tester.widget<SummaryReadAloudButton>(
      find.byType(SummaryReadAloudButton),
    );
    expect(voice.sourceId, 'day-briefing-report:2026-06-08');
    expect(voice.text, 'The feeder comes first.');

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    expect(find.byType(SummaryReadAloudButton), findsNothing);
  });

  testWidgets('the button unfolds the briefing for the day, focus and '
      'language at hand, and says whether it is open', (tester) async {
    await pump(
      tester,
      child: DayBriefingButton(draft: DraftPlan.emptyForDay(_day)),
      focusTaskId: 'feeder',
    );
    final semantics = tester.ensureSemantics();
    final button = find.text(messages.dailyOsBriefingOpen);
    expect(find.byIcon(LottiIcons.chevronDown), findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(controller.toggles.single, ('en', 'feeder'));
    expect(find.byIcon(LottiIcons.chevronUp), findsOneWidget);
    expect(
      tester.getSemantics(button),
      isSemantics(isButton: true, isExpanded: true),
    );
    semantics.dispose();
  });
}

/// Records what is asked of it, in place of writing.
class _Controller extends DayBriefingController {
  new({this.writing = false, this.error}) : super(_day);

  final bool writing;
  final Object? error;
  int writes = 0;
  final List<(String, String?)> toggles = [];

  @override
  DayBriefingState build() => (open: false, writing: writing, error: error);

  void startWriting() => state = (open: true, writing: true, error: null);

  void fail(Object error) => state = (open: true, writing: false, error: error);

  @override
  Future<void> toggle({
    required DraftPlan draft,
    required String languageCode,
    String? focusTaskId,
  }) async {
    toggles.add((languageCode, focusTaskId));
    state = (open: !state.open, writing: false, error: null);
  }

  @override
  Future<void> write({
    required DraftPlan draft,
    required String languageCode,
    String? focusTaskId,
    bool onlyIfMissing = false,
  }) async => writes++;
}
