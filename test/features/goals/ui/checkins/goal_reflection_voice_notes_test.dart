import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_reflection_voice_notes.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/features/speech/ui/widgets/recording/inline_recorder.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../relationships/helpers/check_in_speech_fakes.dart';

void main() {
  final today = DateTime(2026, 8, 18, 9);
  final yesterday = today.subtract(const Duration(days: 1));

  Metadata meta(String id, DateTime at, {DateTime? deletedAt}) => Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at,
    deletedAt: deletedAt,
  );

  JournalAudio audio(String id, DateTime at, {DateTime? deletedAt}) =>
      JournalAudio(
        meta: meta(id, at, deletedAt: deletedAt),
        data: AudioData(
          dateFrom: at,
          dateTo: at.add(const Duration(seconds: 20)),
          audioFile: '$id.m4a',
          audioDirectory: '/audio/',
          duration: const Duration(seconds: 20),
        ),
      );

  late FakeAudioRecorderController recorder;

  setUp(() => recorder = FakeAudioRecorderController());

  Future<void> pump(
    WidgetTester tester, {
    required DateTime day,
    List<JournalEntity> entries = const [],
    String? captureTarget = 'goal-1',
    String? goalCategoryId,
    bool enabled = true,
    GoalJournal? journal,
  }) => withClock(
    Clock.fixed(today.add(const Duration(hours: 2))),
    // The settle pump belongs INSIDE the fixed clock, not after it. The
    // capture target resolves a frame late, and that rebuild is the one that
    // asks `clock.now()` whether the reflected day is today — so leaving it
    // outside read the wall clock and hid the capture row for every run that
    // happened on a later calendar day than the fixture.
    () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          GoalReflectionVoiceNotes(
            agentId: 'agent-1',
            day: day,
            enabled: enabled,
          ),
          overrides: [
            goalCheckInEntriesProvider('agent-1').overrideWithValue(entries),
            goalCaptureTargetProvider(
              'agent-1',
            ).overrideWith((ref) async => captureTarget),
            goalCategoryIdProvider(
              'agent-1',
            ).overrideWith((ref) async => goalCategoryId),
            goalJournalProvider('agent-1').overrideWithValue(journal),
            audioRecorderControllerProvider.overrideWith(() => recorder),
          ],
        ),
      );
      await tester.pump();
    },
  );

  testWidgets("shows the reflected day's recordings, not today's", (
    tester,
  ) async {
    await pump(
      tester,
      day: yesterday,
      entries: [
        audio('today-a', today),
        audio('today-b', today),
        audio('yesterday-note', yesterday),
      ],
    );
    await tester.pump();

    // Exactly one player: yesterday's. Reopening yesterday's sheet used to
    // hide its own voice note and show two unrelated recordings from today.
    expect(find.byType(AudioPlayerWidget), findsOneWidget);
  });

  testWidgets('a recording filed under the reflected day plays there, and '
      'no longer under the day it was made', (tester) async {
    final toldLate = audio('told-late', today);
    final filed = toldLate.copyWith(
      data: toldLate.data.copyWith(
        referencedDay: DateTime.utc(
          yesterday.year,
          yesterday.month,
          yesterday.day,
        ),
      ),
    );

    await pump(tester, day: yesterday, entries: [filed]);
    await tester.pump();
    expect(find.byType(AudioPlayerWidget), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, day: today, entries: [filed]);
    await tester.pump();
    expect(find.byType(AudioPlayerWidget), findsNothing);
  });

  testWidgets('a deleted recording is not offered for playback', (
    tester,
  ) async {
    await pump(
      tester,
      day: today,
      entries: [
        audio('kept', today),
        audio('gone', today, deletedAt: today),
      ],
    );
    await tester.pump();

    expect(find.byType(AudioPlayerWidget), findsOneWidget);
  });

  testWidgets('offers capture only on today', (tester) async {
    await pump(tester, day: today);
    await tester.pump();
    expect(find.text('Add a voice note'), findsOneWidget);

    await pump(tester, day: yesterday);
    await tester.pump();
    // A recording always lands on the moment it happens, so offering capture
    // under a past day would file today's words as yesterday's.
    expect(find.text('Add a voice note'), findsNothing);
  });

  testWidgets('withholds capture until the goal row exists', (tester) async {
    await pump(tester, day: today, captureTarget: null);
    await tester.pump();

    // Linking to a goal row that has not been written yet saves the recording
    // and silently drops the link.
    expect(find.text('Add a voice note'), findsNothing);
  });

  /// Starts a voice note from the sheet, on the reflected morning.
  Future<void> record(WidgetTester tester) => withClock(
    Clock.fixed(today.add(const Duration(hours: 2))),
    () async {
      await tester.tap(
        find.byKey(const ValueKey('goal-reflection-add-voice-note')),
      );
      await tester.pump();
      await tester.pump();
    },
  );

  testWidgets('a voice note records in the sheet, linked to the goal and in '
      "the goal's category, until it is stopped", (tester) async {
    await pump(tester, day: today, goalCategoryId: 'cat-fitness');
    await tester.pump();
    await record(tester);

    expect(recorder.recordCalls.single.linkedId, 'goal-1');
    // The app writes the words down, as for every check-in.
    expect(recorder.recordCalls.single.handledByCaller, isFalse);
    expect(recorder.categoryIds, ['cat-fitness']);
    // It used to run in the strip under the sheet, where nothing showed it.
    expect(find.byType(InlineRecorder), findsOneWidget);
    expect(find.text('Recording'), findsOneWidget);
    expect(find.text('Add a voice note'), findsNothing);

    await withClock(Clock.fixed(today.add(const Duration(hours: 2))), () async {
      await tester.tap(find.byIcon(LottiIconsFilled.square));
      await tester.pump();
      await tester.pump();
    });
    expect(recorder.stopCalls, 1);
    expect(find.text('Add a voice note'), findsOneWidget);
  });

  testWidgets('a take that could not start is told and leaves the sheet '
      'ready for another', (tester) async {
    recorder.recordFailure = AudioRecordingFailure.permissionDenied;
    await pump(tester, day: today);
    await tester.pump();
    await record(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(InlineRecorder), findsNothing);
    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('a goal with the check-in panel records there, not '
      'here', (tester) async {
    await pump(tester, day: today, journal: (habitId: 'habit-1'));
    await tester.pump();
    expect(find.text('Add a voice note'), findsNothing);
  });

  testWidgets('a disabled sheet offers no capture', (tester) async {
    await pump(tester, day: today, enabled: false);
    await tester.pump();
    expect(find.text('Add a voice note'), findsNothing);
  });

  testWidgets('the capture row is a quiet link: no hover fill, its own ink '
      'lifts', (tester) async {
    await pump(tester, day: today);
    await tester.pump();

    final row = find.byKey(const ValueKey('goal-reflection-add-voice-note'));
    final ink = tester.widget<InkWell>(
      find.descendant(of: row, matching: find.byType(InkWell)),
    );
    expect(ink.hoverColor, Colors.transparent);
    expect(
      ink.overlayColor?.resolve({WidgetState.hovered}),
      Colors.transparent,
    );

    final tokens = tester.element(row).designTokens;
    Text label() => tester.widget<Text>(find.text('Add a voice note'));
    expect(label().style?.color, tokens.colors.interactive.enabled);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer();
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(row));
    await tester.pump();
    expect(label().style?.color, tokens.colors.interactive.hover);
    await gesture.moveTo(Offset.zero);
    await tester.pump();
  });

  testWidgets('a take that runs past midnight keeps its controls', (
    tester,
  ) async {
    await pump(tester, day: today);
    await tester.tap(
      find.byKey(const ValueKey('goal-reflection-add-voice-note')),
    );
    await tester.pump();
    expect(find.byType(InlineRecorder), findsOneWidget);

    await withClock(Clock.fixed(today.add(const Duration(days: 1))), () async {
      tester.element(find.byType(GoalReflectionVoiceNotes)).markNeedsBuild();
      await tester.pump();
    });
    expect(find.byType(InlineRecorder), findsOneWidget);
    expect(recorder.stopCalls, 0);
  });
}
