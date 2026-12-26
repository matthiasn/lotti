import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recording_homes.dart';
import 'package:lotti/features/speech/state/recording_origin.dart';
import 'package:lotti/features/speech/state/recording_return.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/speech/state/recording_tray_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../relationships/helpers/check_in_speech_fakes.dart';

/// A session wired to a scriptable recorder, a mocked navigation service and
/// journal, and the real tray and scroll state.
class _Bench {
  new({
    FakeAudioRecorderController? recorder,
    bool withNav = true,
  }) : recorder = recorder ?? FakeAudioRecorderController() {
    when(() => nav.activeRoute).thenReturn('/tasks/${testTask.meta.id}');
    when(() => nav.canBeamTo(any())).thenReturn(true);
    when(
      () => db.journalEntityById(testTask.meta.id),
    ).thenAnswer((_) async => testTask);
    container = ProviderContainer(
      overrides: [
        audioRecorderControllerProvider.overrideWith(() => this.recorder),
        journalDbProvider.overrideWithValue(db),
        if (withNav) navServiceProvider.overrideWithValue(nav),
      ],
    );
  }

  final FakeAudioRecorderController recorder;

  final nav = MockNavService();
  final db = MockJournalDb();
  late final ProviderContainer container;

  RecordingSession get session => container.read(recordingSessionProvider);
  RecordingTrayState get tray =>
      container.read(recordingTrayControllerProvider);
  RecordingOriginScroll get scroll =>
      container.read(recordingOriginScrollProvider);

  /// Starts a take for the task, without waiting for it to be saved.
  Future<String?> startTaskTake({
    bool transcriptionHandledByCaller = false,
  }) {
    final done = session.start(
      linkedId: testTask.meta.id,
      categoryId: 'category-7',
      transcriptionHandledByCaller: transcriptionHandledByCaller,
    );
    return done;
  }
}

void main() {
  late _Bench bench;

  setUp(() => bench = _Bench());
  tearDown(() => bench.container.dispose());

  group('start', () {
    test('starts the take at once for its subject and category, with the '
        'route on screen and its scroll offset as the origin', () async {
      bench.scroll.report('/tasks/${testTask.meta.id}', 320);
      bench.startTaskTake().ignore();
      await pumpEventQueue();

      expect(bench.recorder.recordCalls, [
        (linkedId: testTask.meta.id, handledByCaller: false),
      ]);
      expect(bench.recorder.categoryIds, ['category-7']);
      expect(bench.recorder.recordOrigins, [
        RecordingOrigin(
          route: '/tasks/${testTask.meta.id}',
          subjectId: testTask.meta.id,
          scrollOffset: 320,
        ),
      ]);
      expect(bench.tray.open, isFalse);
    });

    test('an origin the caller names wins over the route on screen', () async {
      const origin = RecordingOrigin(route: '/calendar');
      bench.session.start(origin: origin).ignore();
      await pumpEventQueue();

      expect(bench.recorder.recordOrigins, [origin]);
    });

    test('with no navigation wired up the take has no origin', () async {
      bench.container.dispose();
      bench = _Bench(withNav: false);
      bench.startTaskTake().ignore();
      await pumpEventQueue();

      expect(bench.recorder.recordOrigins, [null]);
    });

    test(
      'passes the caller transcribing the take on to the recorder',
      () async {
        bench.startTaskTake(transcriptionHandledByCaller: true).ignore();
        await pumpEventQueue();

        expect(bench.recorder.recordCalls.single.handledByCaller, isTrue);
      },
    );

    test("another subject's take is left alone: the tray opens on Stop that "
        'recording, and the start answers null', () async {
      bench.container.dispose();
      bench = _Bench(
        recorder: FakeAudioRecorderController(runningFor: 'other-task'),
      );

      expect(await bench.startTaskTake(), isNull);
      expect(bench.recorder.recordCalls, isEmpty);
      expect(bench.tray, (
        open: true,
        failure: InlineRecordingFailure.recorderBusy,
      ));
    });

    test("this subject's running take is not started again and opens nothing "
        'over the page: the start answers with that take', () async {
      final first = bench.startTaskTake();
      await pumpEventQueue();
      final again = bench.startTaskTake();
      await pumpEventQueue();

      expect(bench.recorder.recordCalls, hasLength(1));
      expect(bench.tray, (open: false, failure: null));

      await bench.session.stop();
      expect(await first, 'audio-1');
      expect(await again, 'audio-1');
    });

    test('attaching to a take started elsewhere answers null', () async {
      bench.container.dispose();
      bench = _Bench(
        recorder: FakeAudioRecorderController(runningFor: testTask.meta.id),
      );

      expect(await bench.startTaskTake(), isNull);
      expect(bench.tray.open, isFalse);
    });

    for (final (refusal, failure) in [
      (
        AudioRecordingFailure.permissionDenied,
        InlineRecordingFailure.microphoneDenied,
      ),
      (
        AudioRecordingFailure.startFailed,
        InlineRecordingFailure.startFailed,
      ),
    ]) {
      test('a ${refusal.name} start opens the tray on ${failure.name}, and '
          'answers null', () async {
        bench.recorder.recordFailure = refusal;

        expect(await bench.startTaskTake(), isNull);
        expect(bench.tray, (open: true, failure: failure));
      });
    }
  });

  group('stop', () {
    test('a second Stop while the first saves does nothing — no second '
        'stop, no "not saved" over a saved take', () async {
      bench.startTaskTake().ignore();
      await pumpEventQueue();
      bench.recorder.stopGate = Completer<void>();

      final first = bench.session.stop();
      final second = bench.session.stop();
      bench.recorder.stopGate!.complete();
      await Future.wait([first, second]);

      expect(bench.recorder.stopCalls, 1);
      expect(bench.tray.failure, isNull);
    });

    test(
      "holds the strip's place from the Stop tap until the take is saved",
      () async {
        bench.startTaskTake().ignore();
        await pumpEventQueue();
        bench.recorder.stopGate = Completer<void>();

        final stopping = bench.session.stop();
        await pumpEventQueue();
        expect(bench.container.read(recordingSavingProvider), isTrue);
        expect(
          bench.container.read(recordingSavingProvider.notifier).saving,
          isTrue,
        );

        bench.recorder.stopGate!.complete();
        await stopping;
        expect(bench.container.read(recordingSavingProvider), isFalse);
      },
    );

    test(
      'holds no place for a take drawn at its home: there is no strip to '
      'hold, and holding one would push the page up for the save',
      () async {
        bench.container
            .read(recordingHomesProvider.notifier)
            .enter(testTask.meta.id);
        bench.startTaskTake().ignore();
        await pumpEventQueue();
        bench.recorder.stopGate = Completer<void>();

        final stopping = bench.session.stop();
        await pumpEventQueue();
        expect(bench.container.read(recordingSavingProvider), isFalse);

        bench.recorder.stopGate!.complete();
        await stopping;
      },
    );

    test(
      'a take that could not be saved releases the held place too',
      () async {
        bench.recorder.stopResult = null;
        bench.startTaskTake().ignore();
        await pumpEventQueue();
        await bench.session.stop();
        expect(bench.container.read(recordingSavingProvider), isFalse);
      },
    );

    test('with nothing recording does nothing', () async {
      await bench.session.stop();

      expect(bench.recorder.stopCalls, 0);
    });

    test(
      'saves the take, folds the tray and answers with its id at once',
      () async {
        final done = bench.startTaskTake();
        await pumpEventQueue();
        bench.container.read(recordingTrayControllerProvider.notifier).open();

        await bench.session.stop();

        expect(bench.recorder.stopCalls, 1);
        expect(bench.tray.open, isFalse);
        expect(await done, 'audio-1');
      },
    );

    test('a take that could not be saved answers null and opens the tray on '
        'not saved', () async {
      bench.recorder.stopResult = null;
      final done = bench.startTaskTake();
      await pumpEventQueue();
      await bench.session.stop();

      expect(await done, isNull);
      expect(bench.tray, (
        open: true,
        failure: InlineRecordingFailure.notSaved,
      ));
    });

    test('a take started elsewhere is still saved', () async {
      bench.container.dispose();
      bench = _Bench(
        recorder: FakeAudioRecorderController(runningFor: testTask.meta.id),
      );
      await bench.session.stop();

      expect(bench.recorder.stopCalls, 1);
      expect(bench.tray.failure, isNull);
    });
  });

  test('a voice note is saved where the user is: nothing navigates', () async {
    final done = bench.session.start();
    await pumpEventQueue();
    await bench.session.stop();

    expect(await done, 'audio-1');
    verifyNever(() => bench.nav.beamToNamed(any()));
  });

  group('a take another host ends', () {
    test('a stop elsewhere answers the take with the saved id', () async {
      final done = bench.startTaskTake();
      await pumpEventQueue();

      await bench.recorder.stop();

      expect(await done, 'audio-1');
    });

    test('a discard elsewhere answers the take with null', () async {
      final done = bench.startTaskTake();
      await pumpEventQueue();

      await bench.recorder.cancel();

      expect(await done, isNull);
    });

    test("the session's own stop is not answered twice", () async {
      final answers = <String?>[];
      bench.startTaskTake().then(answers.add).ignore();
      await pumpEventQueue();

      await bench.session.stop();
      await pumpEventQueue();

      expect(answers, ['audio-1']);
    });
  });

  group('two presses while the first start is on its way', () {
    test(
      'the second attaches to the first take instead of replacing it',
      () async {
        bench.recorder.recordGate = Completer<void>();
        final first = bench.startTaskTake();
        await pumpEventQueue();
        final second = bench.startTaskTake();
        bench.recorder.recordGate!.complete();
        await pumpEventQueue();

        expect(bench.recorder.recordCalls, hasLength(1));
        await bench.session.stop();
        expect(await first, 'audio-1');
        expect(await second, 'audio-1');
      },
    );
  });

  group('discard', () {
    test('throws the take away, folds the tray and answers null', () async {
      final done = bench.startTaskTake();
      await pumpEventQueue();
      bench.container.read(recordingTrayControllerProvider.notifier).open();

      await bench.session.discard();

      expect(await done, isNull);
      expect(bench.recorder.cancelCalls, 1);
      expect(bench.tray.open, isFalse);
    });

    test('a take started elsewhere is still thrown away', () async {
      bench.container.dispose();
      bench = _Bench(
        recorder: FakeAudioRecorderController(runningFor: testTask.meta.id),
      );
      await bench.session.discard();

      expect(bench.recorder.cancelCalls, 1);
    });
  });

  group('returnToOrigin', () {
    final origin = RecordingOrigin(
      route: '/tasks/${testTask.meta.id}',
      subjectId: testTask.meta.id,
      scrollOffset: 320,
    );

    test('goes to the origin route, owes its page the scroll offset, and '
        'marks the arrival at the subject', () async {
      expect(await bench.session.returnToOrigin(origin), isTrue);

      verify(
        () => bench.nav.beamToNamed('/tasks/${testTask.meta.id}'),
      ).called(1);
      expect(bench.scroll.takeRestore('/tasks/${testTask.meta.id}'), 320);
      expect(
        bench.container.read(recordingArrivalProvider)?.subjectId,
        testTask.meta.id,
      );
    });

    test('owes no scroll where the page reported none', () async {
      await bench.session.returnToOrigin(
        origin.copyWith(scrollOffset: null),
      );

      expect(bench.scroll.takeRestore('/tasks/${testTask.meta.id}'), isNull);
    });

    test("falls back to the subject's own page when the route no longer "
        'resolves', () async {
      const goneRoute = '/calendar/time';
      when(() => bench.nav.canBeamTo(goneRoute)).thenReturn(false);

      expect(
        await bench.session.returnToOrigin(origin.copyWith(route: goneRoute)),
        isTrue,
      );
      verify(
        () => bench.nav.beamToNamed('/tasks/${testTask.meta.id}'),
      ).called(1);
      expect(bench.scroll.takeRestore(goneRoute), isNull);
    });

    test('goes nowhere when neither the route nor the subject page '
        'resolves', () async {
      when(() => bench.nav.canBeamTo(any())).thenReturn(false);

      expect(await bench.session.returnToOrigin(origin), isFalse);
      verifyNever(() => bench.nav.beamToNamed(any()));
      expect(bench.container.read(recordingArrivalProvider), isNull);
    });

    test('goes back to a month, which is no entry', () async {
      final monthId = tunnelMonthNotesId(DateTime(2026, 11));
      const route = '/tunnel?months=2026-11';
      when(() => bench.nav.canBeamTo(route)).thenReturn(true);
      when(
        () => bench.db.journalEntityById(monthId),
      ).thenAnswer((_) async => null);

      expect(
        await bench.session.returnToOrigin(
          RecordingOrigin(route: route, subjectId: monthId),
        ),
        isTrue,
      );
      verify(() => bench.nav.beamToNamed(route)).called(1);
    });

    test('goes nowhere once the subject is deleted', () async {
      when(
        () => bench.db.journalEntityById(testTask.meta.id),
      ).thenAnswer((_) async => null);

      expect(await bench.session.returnToOrigin(origin), isFalse);
      verifyNever(() => bench.nav.beamToNamed(any()));
    });

    test(
      'a take with no subject goes back to its route, with no arrival',
      () async {
        expect(
          await bench.session.returnToOrigin(
            const RecordingOrigin(route: '/calendar'),
          ),
          isTrue,
        );
        verify(() => bench.nav.beamToNamed('/calendar')).called(1);
        expect(bench.container.read(recordingArrivalProvider), isNull);
      },
    );

    test('a take with no subject whose route is gone goes nowhere', () async {
      when(() => bench.nav.canBeamTo('/calendar')).thenReturn(false);

      expect(
        await bench.session.returnToOrigin(
          const RecordingOrigin(route: '/calendar'),
        ),
        isFalse,
      );
    });
  });
}
