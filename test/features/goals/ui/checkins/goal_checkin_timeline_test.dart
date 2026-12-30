import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/model/goal_assessment.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_duration.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_timeline.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:lotti/widgets/transcript/transcript_status.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../widget_test_utils.dart';

void main() {
  // Fixed, never the wall clock: the widget derives TODAY/YESTERDAY from the
  // clock itself, so a run that crossed local midnight between building the
  // fixture and pumping the widget would fail intermittently.
  final today = DateTime(2026, 8, 18, 9);

  Metadata meta(String id, DateTime at) => Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at,
  );

  JournalAudio audio(String id, DateTime at, {String? transcript}) =>
      JournalAudio(
        meta: meta(id, at),
        data: AudioData(
          dateFrom: at,
          dateTo: at.add(const Duration(seconds: 38)),
          audioFile: '$id.m4a',
          audioDirectory: '/audio/',
          duration: const Duration(seconds: 38),
        ),
        entryText: transcript == null ? null : EntryText(plainText: transcript),
      );

  Future<void> pump(
    WidgetTester tester,
    List<GoalTimelineItem> items, {
    ValueChanged<DateTime>? onOpenReflection,
    int? maxBeats,
    String? failedAudioId,
    String? durableFailedAudioId,
    ValueChanged<TriggerSkillParams>? onTrigger,
    GoalCheckInsLoad load = GoalCheckInsLoad.settled,
    String? goalRowId,
    bool fromTimeline = false,
  }) => withClock(
    Clock.fixed(today.add(const Duration(hours: 3))),
    // The settle pump belongs INSIDE the fixed clock. The transcription-failure
    // lookup resolves a frame late, and that rebuild is the one that asks
    // `clock.now()` how long a recording has been waiting — outside, it would
    // read the wall clock and call every fixture stalled.
    () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: SingleChildScrollView(
              child: GoalCheckInTimeline(
                agentId: 'goal-1',
                maxBeats: maxBeats,
                onOpenReflection: onOpenReflection,
                fromTimeline: fromTimeline,
              ),
            ),
          ),
          overrides: [
            goalTimelineItemsProvider('goal-1').overrideWithValue(items),
            goalCheckInsLoadProvider('goal-1').overrideWithValue(load),
            goalEntryIdProvider('goal-1').overrideWithValue(goalRowId),
            for (final item in items.whereType<GoalAudioCheckIn>())
              goalAudioTranscriptionFailedProvider(item.id).overrideWith(
                (ref) async => item.id == durableFailedAudioId,
              ),
            if (failedAudioId != null)
              inferenceStatusControllerProvider((
                id: failedAudioId,
                aiResponseType: AiResponseType.audioTranscription,
              )).overrideWith(
                () => FixedInferenceStatusController(InferenceStatus.error),
              ),
            if (onTrigger != null)
              triggerSkillProvider.overrideWith((ref, params) async {
                onTrigger(params);
              }),
          ],
        ),
      );
      await tester.pump();
    },
  );

  testWidgets('a voice check-in asks about the words it may have '
      'misheard', (tester) async {
    await pump(tester, [GoalAudioCheckIn(correctedRecording())]);

    expect(find.text('Opus 5.6 → Opus 4.5'), findsOneWidget);
    expect(find.textContaining('Opus 5.6 for the review'), findsWidgets);
  });

  testWidgets('a check-in beat carries the time it counts for', (
    tester,
  ) async {
    final spoken = audio('a1', today, transcript: 'Walked after lunch.');
    final timed = spoken.copyWith(
      meta: spoken.meta.copyWith(
        dateTo: today.add(const Duration(minutes: 3, seconds: 10)),
      ),
    );
    await pump(tester, [GoalAudioCheckIn(timed)]);

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('goal-checkin-time-a1')),
        matching: find.text('3 min'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a recording filed under an earlier day sits under that day '
      'and says when it was recorded; one on its own day shows its time '
      'alone', (tester) async {
    final handle = tester.ensureSemantics();
    final late = audio('late', today, transcript: 'I walked on Sunday.');
    final filed = late.copyWith(
      data: late.data.copyWith(referencedDay: DateTime.utc(2026, 8, 16)),
    );
    final plain = audio(
      'plain',
      today.add(const Duration(hours: 1)),
      transcript: 'Walked this morning.',
    );
    await pump(tester, [GoalAudioCheckIn(plain), GoalAudioCheckIn(filed)]);

    // Its own day's card, by date, below today's.
    final lateRow = find.byKey(const ValueKey('goal-checkin-row-late'));
    final plainRow = find.byKey(const ValueKey('goal-checkin-row-plain'));
    expect(
      tester.getTopLeft(find.text('Sunday, August 16')).dy,
      allOf(
        greaterThan(tester.getTopLeft(plainRow).dy),
        lessThan(tester.getTopLeft(lateRow).dy),
      ),
    );
    expect(
      find.descendant(
        of: lateRow,
        matching: find.textContaining('Recorded Aug 18, 09:00'),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('Recorded Aug 18, 09:00.*walked on Sunday')),
      findsWidgets,
    );
    expect(
      find.descendant(of: plainRow, matching: find.textContaining('Recorded')),
      findsNothing,
    );
    // Either can be filed under another day from its row.
    expect(find.byKey(const ValueKey('goal-checkin-day-late')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('goal-checkin-day-plain')),
      findsOneWidget,
    );
    // On the play line, under the time the check-in counts for: beside
    // that chip it took its width from every line of the words.
    final dayControl = tester.getRect(
      find.byKey(const ValueKey('goal-checkin-day-plain')),
    );
    final play = tester.getRect(
      find.byKey(const ValueKey('recording-playback-play-plain')),
    );
    final chip = tester.getRect(
      find.descendant(
        of: plainRow,
        matching: find.byType(GoalCheckInTimeChip),
      ),
    );
    expect(dayControl.center.dy, moreOrLessEquals(play.center.dy, epsilon: 1));
    expect(dayControl.top, greaterThanOrEqualTo(chip.bottom));
    handle.dispose();
  });

  testWidgets('a row speaks as one sentence with its words, as a person row '
      'does', (tester) async {
    final handle = tester.ensureSemantics();
    final written = JournalEntry(
      meta: meta('n1', today),
      entryText: const EntryText(plainText: 'Packed the gym bag.'),
    );
    await pump(tester, [GoalTextCheckIn(written)]);

    expect(
      find.bySemanticsLabel(RegExp(r'Packed the gym bag\.$')),
      findsWidgets,
    );
    handle.dispose();
  });

  testWidgets('the day heading turns over at midnight with no write', (
    tester,
  ) async {
    final written = JournalEntry(
      meta: meta('n1', today),
      entryText: const EntryText(plainText: 'Packed the gym bag.'),
    );
    var now = today.add(const Duration(hours: 3));
    await withClock(Clock(() => now), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const Scaffold(
            body: SingleChildScrollView(
              child: GoalCheckInTimeline(agentId: 'goal-1'),
            ),
          ),
          overrides: [
            goalTimelineItemsProvider(
              'goal-1',
            ).overrideWithValue([GoalTextCheckIn(written)]),
            goalCheckInsLoadProvider(
              'goal-1',
            ).overrideWithValue(GoalCheckInsLoad.settled),
          ],
        ),
      );
      await tester.pump();
      expect(find.text('Today'), findsOneWidget);

      // Midnight passes: only the day provider re-emits.
      now = today.add(const Duration(days: 1, hours: 1));
      ProviderScope.containerOf(
        tester.element(find.byType(GoalCheckInTimeline)),
      ).invalidate(taskDueDayProvider);
      await tester.pump();
    });

    expect(find.text('Today'), findsNothing);
    expect(find.text('Yesterday'), findsOneWidget);
  });

  testWidgets('a check-in with no time on it offers to add some', (
    tester,
  ) async {
    final written = JournalEntry(
      meta: meta('n1', today),
      entryText: const EntryText(plainText: 'Packed the gym bag.'),
    );
    await pump(tester, [GoalTextCheckIn(written)]);

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('goal-checkin-time-n1')),
        matching: find.text('Add time'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an empty rail still loading shows a quiet spinner, never the '
      'invitation to record', (tester) async {
    await pump(tester, const [], load: GoalCheckInsLoad.loading);

    expect(find.byKey(const ValueKey('goal-checkin-loading')), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-checkin-empty')), findsNothing);
  });

  testWidgets('an empty rail whose read failed says so and offers Try again, '
      'never the invitation to record', (tester) async {
    await pump(
      tester,
      const [],
      load: GoalCheckInsLoad.failed,
      goalRowId: 'goal-row-1',
    );

    expect(find.text("Your check-ins didn't load."), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-checkin-empty')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('goal-checkin-retry')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty rail invites rather than apologises', (tester) async {
    await pump(tester, const []);

    expect(
      find.textContaining('Tell your coach what is actually going on'),
      findsOneWidget,
    );
    // The design system's empty state, as the person timeline's is.
    expect(find.byType(DesignSystemEmptyState), findsOneWidget);
    expect(find.byType(DesignSystemTimelineRow), findsNothing);
  });

  testWidgets('a recording without a transcript still plays, and says why', (
    tester,
  ) async {
    // Just recorded: the entry exists before its transcript, deliberately.
    await pump(tester, [
      GoalAudioCheckIn(
        audio('a1', today.add(const Duration(hours: 2, minutes: 59))),
      ),
    ]);

    // The recording is saved before it is transcribed; withholding the beat
    // would hide what the user just made.
    // The person timeline's row: a tile, then time and kind on one caption
    // line — sentence case, never the old upper-case eyebrow.
    final row = find.byKey(const ValueKey('goal-checkin-row-a1'));
    expect(
      tester.widget<DesignSystemTimelineRow>(row).leading,
      isA<DesignSystemTimelineTile>().having(
        (t) => t.icon,
        'icon',
        LottiIcons.mic,
      ),
    );
    expect(
      find.descendant(of: row, matching: find.text('11:59 · Voice check-in')),
      findsOneWidget,
    );
    // Played lightly in place, not under a full player card.
    expect(
      find.descendant(of: row, matching: find.byType(RecordingPlayback)),
      findsOneWidget,
    );
    expect(find.text('Transcribing…'), findsOneWidget);
  });

  testWidgets('a transcribed recording shows its words, not a pending marker', (
    tester,
  ) async {
    await pump(tester, [
      GoalAudioCheckIn(audio('a1', today, transcript: 'Skipped the walk.')),
    ]);

    expect(find.text('Skipped the walk.'), findsOneWidget);
    expect(find.text('Transcribing…'), findsNothing);
  });

  testWidgets('a failed transcription is visible and retryable', (
    tester,
  ) async {
    TriggerSkillParams? triggered;
    await pump(
      tester,
      [GoalAudioCheckIn(audio('a1', today))],
      failedAudioId: 'a1',
      onTrigger: (params) => triggered = params,
    );

    expect(find.text('Transcription failed'), findsOneWidget);
    expect(find.text('Transcribing…'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(triggered?.entityId, 'a1');
    expect(triggered?.skillId, skillTranscribeContextId);
  });

  testWidgets('a recording still inside the grace window reads as pending', (
    tester,
  ) async {
    // The normal case for the first minutes after recording: the entry exists
    // before the transcript, deliberately, so the rail must not accuse a
    // provider that is simply still working.
    await pump(tester, [
      GoalAudioCheckIn(
        audio('fresh', today.add(const Duration(hours: 2, minutes: 55))),
      ),
    ]);

    expect(find.text('Transcribing…'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('the rail wakes itself when the grace window closes', (
    tester,
  ) async {
    // Recorded five minutes before "now", so it starts inside the window.
    final recordedAt = today.add(const Duration(hours: 2, minutes: 55));
    await pump(tester, [GoalAudioCheckIn(audio('waiting', recordedAt))]);

    expect(find.text('Transcribing…'), findsOneWidget);

    // Nothing else will rebuild this beat: no transcript is coming, no
    // inference status will change, no database notification will fire. If the
    // rail does not wake itself, the one case the stalled state exists to
    // catch is the one case nobody ever sees.
    await withClock(
      Clock.fixed(recordedAt.add(kTranscriptGrace)),
      () async {
        await tester.pump(kTranscriptGrace);
        await tester.pump();
      },
    );

    expect(find.text('Not transcribed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Transcribing…'), findsNothing);
  });

  testWidgets('the rail takes its pending timer with it when it goes', (
    tester,
  ) async {
    // Arms a timer for a recording five minutes short of its deadline.
    await pump(tester, [
      GoalAudioCheckIn(
        audio('waiting', today.add(const Duration(hours: 2, minutes: 55))),
      ),
    ]);
    expect(find.text('Transcribing…'), findsOneWidget);

    // Navigating away mid-window is ordinary — the rail is a card on a page
    // the user leaves — and the timer has to go with it.
    await tester.pumpWidget(const SizedBox.shrink());
    // Deliberately NOT past the deadline: a timer that is allowed to fire is
    // caught by the `mounted` guard and leaves nothing pending, so advancing
    // past it would prove the guard rather than the cancel. Stopping short
    // leaves the timer live unless `dispose` cancelled it, and the binding's
    // pending-timer check at teardown is then the assertion.
    await tester.pump(const Duration(minutes: 1));

    expect(find.byType(GoalCheckInTimeline), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the rail wakes for the soonest beat, not the newest', (
    tester,
  ) async {
    // Two recordings waiting, four minutes apart. The rail may only hold one
    // timer, so it has to be the one that expires first — arming for the later
    // one would leave the other beat claiming progress past its own window.
    //
    // Ordering is the caller's throughout this component, so the soonest
    // deadline is found by comparing rather than by trusting the list to be
    // sorted: these are deliberately supplied oldest-first.
    final older = today.add(const Duration(hours: 2, minutes: 51));
    final newer = today.add(const Duration(hours: 2, minutes: 55));
    await pump(tester, [
      GoalAudioCheckIn(audio('older', older)),
      GoalAudioCheckIn(audio('newer', newer)),
    ]);

    expect(find.text('Transcribing…'), findsNWidgets(2));

    await withClock(
      Clock.fixed(older.add(kTranscriptGrace)),
      () async {
        await tester.pump(const Duration(minutes: 1));
        await tester.pump();
      },
    );

    // The older one has crossed; the newer one has four minutes left.
    expect(find.text('Not transcribed'), findsOneWidget);
    expect(find.text('Transcribing…'), findsOneWidget);
  });

  testWidgets('a recording nothing ever picked up becomes retryable', (
    tester,
  ) async {
    // Past the grace window the same picture means the opposite: nobody picked
    // the recording up. Every check-in recorded before transcription was wired
    // is permanently in this state, and the retry only ever appeared on a
    // *failed* run — so there was no way back to the words.
    TriggerSkillParams? triggered;
    await pump(
      tester,
      [GoalAudioCheckIn(audio('stale', today))],
      onTrigger: (params) => triggered = params,
    );

    expect(find.text('Not transcribed'), findsOneWidget);
    // Not "failed": nothing ran, and claiming an attempt that never happened
    // would send the user looking for a provider error that does not exist.
    expect(find.text('Transcription failed'), findsNothing);
    expect(find.text('Transcribing…'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(triggered?.entityId, 'stale');
    expect(triggered?.skillId, skillTranscribeContextId);
  });

  testWidgets('a persisted transcription failure survives transient state', (
    tester,
  ) async {
    await pump(
      tester,
      [GoalAudioCheckIn(audio('a1', today))],
      durableFailedAudioId: 'a1',
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Transcription failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Transcribing…'), findsNothing);
  });

  testWidgets('a reflection beat carries its verdict and reopens that day', (
    tester,
  ) async {
    final day = DateTime.utc(2026, 8, 17);
    DateTime? reopened;
    await pump(
      tester,
      [
        GoalReflectionItem(
          GoalAssessmentRecord(
            id: 'r1',
            day: day,
            specVersionId: 'spec-1',
            rating: DayVerdict.mixed,
            createdAt: today,
            note: 'Cutoff held, but the evening was scattered.',
            dimensionRatings: const {
              'a': DayVerdict.met,
              'b': DayVerdict.missed,
            },
            provenance: DayVerdictProvenance.ratedByUser,
          ),
        ),
      ],
      onOpenReflection: (d) => reopened = d,
    );

    expect(find.text('Mixed'), findsOneWidget);
    expect(
      find.text('Cutoff held, but the evening was scattered.'),
      findsOneWidget,
    );
    // The verdict rides the row's trailing slot, level with the meta line
    // and to its right; the per-dimension count is the row's footer.
    final row = tester.widget<DesignSystemTimelineRow>(
      find.byKey(const ValueKey('goal-checkin-row-r1')),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('goal-checkin-row-r1')),
        matching: find.textContaining('Daily reflection'),
      ),
      findsOneWidget,
    );
    expect((row.footer! as Text).data, '2 dimensions rated');
    final kind = tester.getRect(find.textContaining('Daily reflection'));
    final pill = tester.getRect(find.text('Mixed'));
    expect(pill.center.dy, closeTo(kind.center.dy, 4));
    expect(pill.left, greaterThan(kind.right));

    await tester.tap(find.text('Mixed'));
    // Tapping a reflection reopens the same sheet the day strip does, rather
    // than a second surface that could disagree with it.
    expect(reopened, day);
  });

  testWidgets('the inline preview caps the rail without hiding the rest', (
    tester,
  ) async {
    await pump(
      tester,
      [
        for (var i = 0; i < 6; i++)
          GoalAudioCheckIn(
            audio(
              'a$i',
              today.subtract(Duration(minutes: i)),
              transcript: 'n$i',
            ),
          ),
      ],
      maxBeats: 3,
    );

    expect(find.text('n0'), findsOneWidget);
    expect(find.text('n2'), findsOneWidget);
    expect(find.text('n3'), findsNothing);
  });

  testWidgets('the full timeline pages older beats twenty at a time', (
    tester,
  ) async {
    await pump(tester, [
      for (var i = 0; i < 21; i++)
        GoalAudioCheckIn(
          audio(
            'a$i',
            today.subtract(Duration(minutes: i)),
            transcript: 'note $i',
          ),
        ),
    ]);

    expect(find.text('note 19'), findsOneWidget);
    expect(find.text('note 20'), findsNothing);
    final loadOlder = find.text('Load older');
    expect(loadOlder, findsOneWidget);

    await tester.ensureVisible(loadOlder);
    await tester.tap(loadOlder);
    await tester.pump();

    expect(find.text('note 20'), findsOneWidget);
    expect(find.text('Load older'), findsNothing);
  });

  testWidgets('switching goals resets full-timeline paging', (tester) async {
    final firstItems = [
      for (var i = 0; i < 21; i++)
        GoalAudioCheckIn(
          audio(
            'first-$i',
            today.subtract(Duration(minutes: i)),
            transcript: 'first note $i',
          ),
        ),
    ];
    final secondItems = [
      for (var i = 0; i < 21; i++)
        GoalAudioCheckIn(
          audio(
            'second-$i',
            today.subtract(Duration(minutes: i)),
            transcript: 'second note $i',
          ),
        ),
    ];
    var agentId = 'goal-1';
    late StateSetter updateHost;

    await withClock(
      Clock.fixed(today.add(const Duration(hours: 3))),
      () => tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) {
                  updateHost = setState;
                  return GoalCheckInTimeline(agentId: agentId);
                },
              ),
            ),
          ),
          overrides: [
            goalTimelineItemsProvider(
              'goal-1',
            ).overrideWithValue(firstItems),
            goalTimelineItemsProvider(
              'goal-2',
            ).overrideWithValue(secondItems),
          ],
        ),
      ),
    );

    await tester.ensureVisible(find.text('Load older'));
    await tester.tap(find.text('Load older'));
    await tester.pump();
    expect(find.text('first note 20'), findsOneWidget);

    updateHost(() => agentId = 'goal-2');
    await tester.pump();

    expect(find.text('first note 20'), findsNothing);
    expect(find.text('second note 19'), findsOneWidget);
    expect(find.text('second note 20'), findsNothing);
    expect(find.text('Load older'), findsOneWidget);
  });

  testWidgets('a written check-in shows its words under a Note label, in '
      'the fold spoken words use', (
    tester,
  ) async {
    await pump(tester, [
      GoalTextCheckIn(
        JournalEntry(
          meta: meta('n1', today),
          entryText: const EntryText(plainText: 'Gym bag is packed.'),
        ),
      ),
    ]);

    expect(find.textContaining('Note'), findsOneWidget);
    expect(
      tester.widget<FoldedWords>(find.byType(FoldedWords)).words,
      'Gym bag is packed.',
    );
    // A written check-in is not a recording: no player, no pending marker.
    expect(find.text('Transcribing…'), findsNothing);
  });

  testWidgets('check-ins open their journal entry, reflections do not', (
    tester,
  ) async {
    await pump(tester, [
      GoalAudioCheckIn(audio('a1', today, transcript: 'Ran 5k.')),
      GoalTextCheckIn(
        JournalEntry(
          meta: meta('n1', today),
          entryText: const EntryText(plainText: 'Gym bag is packed.'),
        ),
      ),
      GoalReflectionItem(
        GoalAssessmentRecord(
          id: 'r1',
          day: DateTime.utc(today.year, today.month, today.day),
          specVersionId: 'spec-1',
          rating: DayVerdict.met,
          createdAt: today,
          // ignore: avoid_redundant_argument_values
          dimensionRatings: const {},
          provenance: DayVerdictProvenance.ratedByUser,
        ),
      ),
    ]);

    // The rail shows folded words and a play glyph; the entry itself is
    // where the words can be read whole. Every check-in row opens its entry;
    // the reflection, which is no journal entry, opens nothing here.
    Finder rowOf(String id) => find.byKey(ValueKey('goal-checkin-row-$id'));
    expect(
      tester.widget<DesignSystemTimelineRow>(rowOf('a1')).onTap,
      isNotNull,
    );
    expect(
      tester.widget<DesignSystemTimelineRow>(rowOf('n1')).onTap,
      isNotNull,
    );
    expect(tester.widget<DesignSystemTimelineRow>(rowOf('r1')).onTap, isNull);

    final routes = <String>[];
    beamToNamedOverride = routes.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.tap(find.text('Gym bag is packed.'));
    await tester.pump();
    await tester.tap(find.text('Ran 5k.'));
    await tester.pump();

    // The entry's own page — not a goal-local surface that would then have
    // to reimplement editing and deletion — but inside the Goals tab, over
    // the goal, so back returns to the goal instead of the Logbook. A note's
    // and a recording's alike.
    expect(routes, [
      '/goals/details/goal-1/entries/n1',
      '/goals/details/goal-1/entries/a1',
    ]);
  });

  testWidgets('on the history page a check-in opens over the history, so '
      'back returns to the history', (tester) async {
    await pump(
      tester,
      [
        GoalTextCheckIn(
          JournalEntry(
            meta: meta('n1', today),
            entryText: const EntryText(plainText: 'Gym bag is packed.'),
          ),
        ),
        GoalAudioCheckIn(
          audio('a1', today.add(const Duration(hours: 1)), transcript: 'Ran.'),
        ),
      ],
      fromTimeline: true,
    );

    final routes = <String>[];
    beamToNamedOverride = routes.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.tap(find.text('Gym bag is packed.'));
    await tester.pump();
    await tester.tap(find.text('Ran.'));
    await tester.pump();

    expect(routes, [
      '/goals/details/goal-1/timeline/entries/n1',
      '/goals/details/goal-1/timeline/entries/a1',
    ]);
  });

  testWidgets('an older day carries its date, not a relative word', (
    tester,
  ) async {
    await pump(tester, [
      GoalAudioCheckIn(
        audio(
          'old',
          today.subtract(const Duration(days: 3)),
          transcript: 'older note',
        ),
      ),
    ]);

    // Today/Yesterday stop being useful past two days; a rail spanning months
    // has to stay navigable. Sentence case, never upper case.
    expect(find.text('Today'), findsNothing);
    expect(find.text('Yesterday'), findsNothing);
    expect(find.text('Saturday, August 15'), findsOneWidget);
  });

  testWidgets('each day is a card of its own: the day, how many check-ins '
      "it holds, and the person timeline's rows", (tester) async {
    await pump(tester, [
      GoalAudioCheckIn(audio('today', today, transcript: 'today note')),
      GoalAudioCheckIn(
        audio(
          'yesterday',
          today.subtract(const Duration(days: 1)),
          transcript: 'yesterday note',
        ),
      ),
      GoalAudioCheckIn(
        audio(
          'yesterday-2',
          today.subtract(const Duration(days: 1, hours: 1)),
          transcript: 'another yesterday note',
        ),
      ),
    ]);

    final cards = find.byType(DesignSystemSectionCard);
    expect(cards, findsNWidgets(2));
    // Keyed by the calendar day, not its label: Today turns into Yesterday
    // at midnight, and the card must survive that as the same card.
    final day = DateTime(today.year, today.month, today.day);
    expect(
      find.byKey(ValueKey('goal-checkin-day-${day.toIso8601String()}')),
      findsOneWidget,
    );
    Finder inCard(int index, Finder finder) =>
        find.descendant(of: cards.at(index), matching: finder);
    expect(inCard(0, find.text('Today')), findsOneWidget);
    expect(inCard(0, find.text('1 check-in')), findsOneWidget);
    expect(
      inCard(0, find.byKey(const ValueKey('goal-checkin-row-today'))),
      findsOneWidget,
    );
    expect(inCard(1, find.text('Yesterday')), findsOneWidget);
    expect(inCard(1, find.text('2 check-ins')), findsOneWidget);
    expect(
      inCard(1, find.byKey(const ValueKey('goal-checkin-row-yesterday'))),
      findsOneWidget,
    );
    // The last row of a day ends its rail there; an earlier one runs on.
    bool last(String id) => tester
        .widget<DesignSystemTimelineRow>(
          find.byKey(ValueKey('goal-checkin-row-$id')),
        )
        .last;
    expect(last('today'), isTrue);
    expect(last('yesterday'), isFalse);
    expect(last('yesterday-2'), isTrue);
  });

  group('photos', () {
    // The thumbnails resolve their files under the documents directory.
    late Directory documents;
    setUp(() {
      documents = Directory.systemTemp.createTempSync('goal_timeline_');
      getIt.registerSingleton<Directory>(documents);
    });
    tearDown(() async {
      await getIt.unregister<Directory>();
      documents.deleteSync(recursive: true);
    });

    GoalPhotosItem photos(int n) => GoalPhotosItem([
      for (var i = 0; i < n; i++)
        testImageEntry.copyWith(
          meta: meta('p$i', today.subtract(Duration(minutes: i))),
        ),
    ]);
    Finder thumbnail(int i) => find.byKey(ValueKey('timeline-photo-p$i'));

    testWidgets("a day's photos are one row, counted apart from its "
        'check-ins, each opening its own photo', (tester) async {
      await pump(tester, [
        GoalAudioCheckIn(audio('a1', today, transcript: 'Ran 5k.')),
        photos(2),
      ]);
      final routes = <String>[];
      beamToNamedOverride = routes.add;
      addTearDown(() => beamToNamedOverride = null);

      expect(find.text('1 check-in · 2 photos'), findsOneWidget);
      expect(find.text('09:00 · 2 photos'), findsOneWidget);

      await tester.tap(thumbnail(1));
      await tester.tap(find.text('09:00 · 2 photos'));
      expect(routes, [
        '/goals/details/goal-1/entries/p1',
        '/goals/details/goal-1/entries/p0',
      ]);
    });

    testWidgets('a day with photos alone claims no check-in', (tester) async {
      await pump(tester, [photos(3)]);

      expect(find.text('3 photos'), findsOneWidget);
      expect(find.textContaining('check-in'), findsNothing);
    });

    testWidgets('the preview shows four, the full history all of them', (
      tester,
    ) async {
      await pump(tester, [photos(6)], maxBeats: 3);
      expect(find.text('+2'), findsOneWidget);
      expect(thumbnail(3), findsOneWidget);
      expect(thumbnail(4), findsNothing);

      await pump(tester, [photos(6)]);
      expect(find.text('+2'), findsNothing);
      expect(thumbnail(5), findsOneWidget);
    });
  });
}
