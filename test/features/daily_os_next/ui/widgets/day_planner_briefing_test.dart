import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_tally_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_briefing.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../pages/day_page_test_helpers.dart';

final _day = DateTime(2026, 6, 8);
const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '3366CC');

TimeBlock _block(
  String title,
  double start,
  double end, {
  TimeBlockType type = TimeBlockType.ai,
}) => TimeBlock(
  id: 'b-$title',
  title: title,
  start: _day.add(Duration(minutes: (start * 60).round())),
  end: _day.add(Duration(minutes: (end * 60).round())),
  type: type,
  state: TimeBlockState.drafted,
  category: _category,
);

DraftPlan _plan(List<TimeBlock> blocks) => DraftPlan(
  dayDate: _day,
  blocks: blocks,
  bands: const [],
  capacityMinutes: 480,
  scheduledMinutes: 0,
);

/// Playback whose source a test sets.
class _Playback extends TtsPlaybackController {
  @override
  TtsPlaybackState build() => const TtsPlaybackState();

  void play(String id) => state = TtsPlaybackState(sourceId: id);
}

void main() {
  late DateTime now;
  setUp(() => now = DateTime(2026, 6, 8, 10));

  Future<void> pump(
    WidgetTester tester,
    FutureOr<DraftPlan?> plan, {
    bool compact = false,
    bool companion = false,
    double textScale = 1,
    Size size = const Size(400, 800),
    DayTally? tally,
    List<TimeBlock> recorded = const [],
    List<PlanDiff> waiting = const [],
  }) => withClock(Clock(() => now), () async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(
          child: Align(
            alignment: Alignment.topCenter,
            child: DayPlannerBriefing(day: _day, compact: compact),
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        actualBlocks: recorded,
        overrides: [
          currentDraftPlanProvider.overrideWith((ref, date) => plan),
          ttsPlaybackControllerProvider.overrideWith(_Playback.new),
          configFlagProvider.overrideWith(
            (ref, name) =>
                Stream.value(name == enableCompanionFlag && companion),
          ),
          pendingPlanDiffsProvider.overrideWith((ref, date) => waiting),
          if (tally != null)
            dayTallyProvider.overrideWith((ref, date) => tally),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
  });

  String text(WidgetTester tester, String part) => tester
      .widget<Text>(find.byKey(Key('day_planner_briefing_$part')))
      .data!
      .replaceAll('\u00A0', ' ');
  String headline(WidgetTester tester) => text(tester, 'headline');

  testWidgets('says what is planned now and next, and rewrites itself when '
      'that ends', (tester) async {
    await pump(
      tester,
      _plan([_block('Feed', 9, 10.5), _block('Order ice?', 11, 12)]),
    );
    expect(
      headline(tester),
      'Now: Feed, until 10:30 AM. Next up at 11:00 AM: Order ice?',
    );

    await withClock(Clock(() => now), () async {
      now = DateTime(2026, 6, 8, 10, 30);
      await tester.pump(const Duration(minutes: 30));
    });
    expect(headline(tester), 'Next up at 11:00 AM: Order ice?');
  });

  testWidgets('before the first block, that comes first; after the last, '
      'nothing is left', (tester) async {
    now = DateTime(2026, 6, 8, 7);
    final plan = _plan([_block('Feed', 9, 10)]);
    await pump(tester, plan);
    expect(headline(tester), 'First at 9:00 AM: Feed.');

    now = DateTime(2026, 6, 8, 20);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, plan);
    expect(headline(tester), 'Nothing else is planned for today.');
  });

  testWidgets('without a plan it invites one, and while the plan is read it '
      'shows nothing', (tester) async {
    await pump(tester, null);
    expect(headline(tester), isNotEmpty);
    expect(find.byKey(const Key('day_planner_briefing_counts')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, Completer<DraftPlan?>().future);
    expect(find.byKey(const Key('day_planner_briefing')), findsNothing);
  });

  testWidgets('a draft waiting to be saved is not called no plan, until every '
      'row is taken off', (tester) async {
    PlanDiff draft({required bool removed}) => PlanDiff(
      id: 'plan_draft:1',
      isDraft: true,
      currentPlan: DraftPlan.emptyForDay(_day),
      changes: [
        PlanDiffChange(
          id: 'c1',
          kind: PlanDiffChangeKind.added,
          title: 'Feed',
          category: _category,
          reason: '',
          removed: removed,
        ),
      ],
    );
    await pump(tester, null, waiting: [draft(removed: false)]);
    expect(headline(tester), 'Draft not saved');

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, null, waiting: [draft(removed: true)]);
    expect(headline(tester), startsWith("There's no plan"));
  });

  testWidgets('a plan with nothing on it says so', (tester) async {
    await pump(tester, _plan(const []));
    expect(headline(tester), 'Nothing is planned yet.');
  });

  testWidgets("her mouth follows the planner's reply being read aloud, and "
      'nothing else', (tester) async {
    String speaker() =>
        tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker)).sourceId;
    final plan = _plan([_block('Feed', 9, 11)]);
    await pump(tester, plan, companion: true);
    final silent = speaker();
    final playback =
        ProviderScope.containerOf(
            tester.element(find.byType(DayPlannerBriefing)),
          ).read(ttsPlaybackControllerProvider.notifier) as _Playback
          ..play('someone-else');
    await tester.pump();
    expect(speaker(), silent);

    playback.play(dayPlannerReplySourceId('m2'));
    await tester.pump();
    expect(speaker(), dayPlannerReplySourceId('m2'));
  });

  testWidgets('counts the leaving time, due work, recorded time and goals; '
      'leaving is not named as work', (tester) async {
    await pump(
      tester,
      _plan([
        _block('Feed', 9, 11),
        _block('Leaving', 18, 24, type: TimeBlockType.buffer),
      ]),
      recorded: [_block('Feed', 9, 10)],
      tally: (
        focusTitle: null,
        focusTaskId: null,
        focusDone: false,
        dueDone: 1,
        dueTotal: 3,
        goalsDone: 2,
        goalsTotal: 4,
      ),
    );

    expect(headline(tester), isNot(contains('Leaving')));
    expect(
      text(tester, 'counts'),
      'Leaving at 6:00 PM · 1 of 3 due done · 1h tracked · 2 goals met',
    );
  });

  testWidgets('the companion stands beside the words, shrinks to a bust once '
      'the chat is under way, and gives way to large text', (tester) async {
    CompanionFraming? framing() => tester
        .widgetList<CompanionSpeaker>(find.byType(CompanionSpeaker))
        .firstOrNull
        ?.framing;
    final plan = _plan([_block('Feed', 9, 11)]);

    await pump(tester, plan, companion: true);
    expect(framing(), CompanionFraming.full);
    await pump(tester, plan, companion: true, compact: true);
    expect(framing(), CompanionFraming.bust);
    await pump(tester, plan, companion: true, textScale: 2);
    expect(framing(), isNull);
    // On a desktop the day beside the chat already shows her.
    await pump(
      tester,
      plan,
      companion: true,
      compact: true,
      size: const Size(1400, 900),
    );
    expect(framing(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, plan);
    expect(framing(), isNull);
  });
}
