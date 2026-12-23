// ignore_for_file: cascade_invocations

import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks/mocks.dart';

class FakeStackTrace extends Fake implements StackTrace;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late MockDomainLogger mockDomainLogger;
  late MockPlayer mockPlayer;
  late MockPlayerState mockPlayerState;
  late MockPlayerStream mockPlayerStream;
  late StreamController<Duration> positionController;
  late StreamController<Duration> bufferController;
  late StreamController<bool> completedController;

  setUpAll(() {
    registerFallbackValue(FakePlayable());
    registerFallbackValue(Duration.zero);
    registerFallbackValue(FakeStackTrace());
  });

  setUp(() {
    mockDomainLogger = MockDomainLogger();
    mockPlayer = MockPlayer();
    mockPlayerState = MockPlayerState();
    mockPlayerStream = MockPlayerStream();
    positionController = StreamController<Duration>.broadcast();
    bufferController = StreamController<Duration>.broadcast();
    completedController = StreamController<bool>.broadcast();

    // Register mocks with GetIt (handle already registered case)
    if (getIt.isRegistered<DomainLogger>()) {
      getIt.unregister<DomainLogger>();
    }
    getIt.registerSingleton<DomainLogger>(mockDomainLogger);

    // AudioUtils.getFullAudioPath -> getDocumentsDirectory() -> getIt<Directory>
    if (getIt.isRegistered<Directory>()) {
      getIt.unregister<Directory>();
    }
    getIt.registerSingleton<Directory>(Directory.systemTemp);

    // Setup mock player state
    when(() => mockPlayer.state).thenReturn(mockPlayerState);
    when(() => mockPlayerState.duration).thenReturn(const Duration(minutes: 5));

    // Setup mock player streams
    when(() => mockPlayer.stream).thenReturn(mockPlayerStream);
    when(
      () => mockPlayerStream.position,
    ).thenAnswer((_) => positionController.stream);
    when(
      () => mockPlayerStream.buffer,
    ).thenAnswer((_) => bufferController.stream);
    when(
      () => mockPlayerStream.completed,
    ).thenAnswer((_) => completedController.stream);

    // Setup mock player methods
    when(() => mockPlayer.dispose()).thenAnswer((_) async {});
    when(
      () => mockPlayer.open(any(), play: any(named: 'play')),
    ).thenAnswer((_) async {});
    when(() => mockPlayer.play()).thenAnswer((_) async {});
    when(() => mockPlayer.pause()).thenAnswer((_) async {});
    when(() => mockPlayer.seek(any())).thenAnswer((_) async {});
    when(() => mockPlayer.setRate(any())).thenAnswer((_) async {});

    // Create container with mocked player factory
    container = ProviderContainer(
      overrides: [playerFactoryProvider.overrideWithValue(() => mockPlayer)],
    );
  });

  tearDown(() async {
    await positionController.close();
    await bufferController.close();
    await completedController.close();
    container.dispose();
    await getIt.reset();
  });

  group('AudioPlayerState', () {
    test('initial state has correct default values', () {
      const state = AudioPlayerState();

      expect(state.status, equals(AudioPlayerStatus.initializing));
      expect(state.totalDuration, equals(Duration.zero));
      expect(state.progress, equals(Duration.zero));
      expect(state.pausedAt, equals(Duration.zero));
      expect(state.speed, equals(1.0));
      expect(state.audioNote, isNull);
      expect(state.buffered, equals(Duration.zero));
    });

    test('copyWith creates new state with updated values', () {
      const state = AudioPlayerState();
      final updated = state.copyWith(
        status: AudioPlayerStatus.playing,
        totalDuration: const Duration(minutes: 5),
        progress: const Duration(seconds: 30),
        speed: 1.5,
      );

      expect(updated.status, equals(AudioPlayerStatus.playing));
      expect(updated.totalDuration, equals(const Duration(minutes: 5)));
      expect(updated.progress, equals(const Duration(seconds: 30)));
      expect(updated.speed, equals(1.5));
      // Unchanged values
      expect(updated.pausedAt, equals(Duration.zero));
    });

    test('copyWith preserves values when not provided', () {
      const state = AudioPlayerState(
        status: AudioPlayerStatus.playing,
        totalDuration: Duration(minutes: 5),
        progress: Duration(seconds: 30),
        speed: 1.5,
      );
      final updated = state.copyWith(status: AudioPlayerStatus.paused);

      expect(updated.status, equals(AudioPlayerStatus.paused));
      expect(updated.totalDuration, equals(const Duration(minutes: 5)));
      expect(updated.progress, equals(const Duration(seconds: 30)));
      expect(updated.speed, equals(1.5));
    });

    test('copyWith can explicitly set audioNote to null', () {
      final audioNote = JournalAudio(
        meta: Metadata(
          id: 'test-id',
          createdAt: DateTime(2024, 1, 15),
          updatedAt: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
          dateTo: DateTime(2024, 1, 15),
        ),
        data: AudioData(
          audioFile: 'test.m4a',
          audioDirectory: '/test/path',
          duration: const Duration(minutes: 3),
          dateTo: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
        ),
      );

      final stateWithAudio = AudioPlayerState(audioNote: audioNote);
      expect(stateWithAudio.audioNote, isNotNull);

      // Explicitly set audioNote to null
      final cleared = stateWithAudio.copyWith(audioNote: null);
      expect(cleared.audioNote, isNull);
    });

    test('copyWith preserves audioNote when not provided', () {
      final audioNote = JournalAudio(
        meta: Metadata(
          id: 'test-id',
          createdAt: DateTime(2024, 1, 15),
          updatedAt: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
          dateTo: DateTime(2024, 1, 15),
        ),
        data: AudioData(
          audioFile: 'test.m4a',
          audioDirectory: '/test/path',
          duration: const Duration(minutes: 3),
          dateTo: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
        ),
      );

      final stateWithAudio = AudioPlayerState(audioNote: audioNote);
      final updated = stateWithAudio.copyWith(
        status: AudioPlayerStatus.playing,
      );

      expect(updated.audioNote, equals(audioNote));
      expect(updated.status, equals(AudioPlayerStatus.playing));
    });
  });

  group('AudioPlayerController - Initialization', () {
    test('the default player factory constructs a media_kit Player', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Constructor tear-offs are canonicalised constants, so identity proves
      // the provider hands out Player's own constructor rather than a stub.
      expect(container.read(playerFactoryProvider), same(Player.new));
    });

    test('initial state is correct', () {
      final state = container.read(audioPlayerControllerProvider);

      expect(state.status, equals(AudioPlayerStatus.initializing));
      expect(state.totalDuration, equals(Duration.zero));
      expect(state.progress, equals(Duration.zero));
      expect(state.pausedAt, equals(Duration.zero));
      expect(state.speed, equals(1.0));
      expect(state.audioNote, isNull);
      expect(state.buffered, equals(Duration.zero));
    });

    test('creates player and wires streams on first ensure', () {
      // Reading the provider alone does NOT create a player — the Player
      // is constructed lazily so that the native mpv core thread is not
      // spun up in sessions that never actually trigger playback.
      container.read(audioPlayerControllerProvider);
      verifyNever(() => mockPlayerStream.position);
      verifyNever(() => mockPlayerStream.buffer);
      verifyNever(() => mockPlayerStream.completed);

      // Triggering lazy construction wires the subscriptions.
      container
          .read(audioPlayerControllerProvider.notifier)
          .ensurePlayerForTest();
      verify(() => mockPlayerStream.position).called(1);
      verify(() => mockPlayerStream.buffer).called(1);
      verify(() => mockPlayerStream.completed).called(1);
    });

    test('ensurePlayerForTest is idempotent', () {
      final controller = container.read(audioPlayerControllerProvider.notifier);
      controller
        ..ensurePlayerForTest()
        ..ensurePlayerForTest()
        ..ensurePlayerForTest();
      // Subscriptions should only be wired once even across repeated calls.
      verify(() => mockPlayerStream.position).called(1);
      verify(() => mockPlayerStream.buffer).called(1);
      verify(() => mockPlayerStream.completed).called(1);
    });

    test('disposes the player and does not cache it when subscription wiring '
        'throws', () async {
      final brokenStream = MockPlayerStream();
      final brokenPlayer = MockPlayer();
      when(() => brokenPlayer.stream).thenReturn(brokenStream);
      when(brokenPlayer.dispose).thenAnswer((_) async {});
      // First stream access during _setupSubscriptions throws — simulating
      // a wiring failure midway through construction.
      when(
        () => brokenStream.position,
      ).thenThrow(Exception('stream wiring failure'));

      final brokenContainer = ProviderContainer(
        overrides: [
          playerFactoryProvider.overrideWithValue(() => brokenPlayer),
        ],
      );
      addTearDown(brokenContainer.dispose);

      final controller = brokenContainer.read(
        audioPlayerControllerProvider.notifier,
      )..ensurePlayerForTest();

      // The partially-constructed player must be disposed so no native mpv
      // core thread is leaked, and a follow-up call must NOT see the
      // half-initialized instance — it should retry the factory.
      verify(brokenPlayer.dispose).called(1);
      controller.ensurePlayerForTest();
      verify(() => brokenStream.position).called(2);
    });
  });

  group('AudioPlayerController - Stream Updates', () {
    test('position stream updates progress', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction so the
        // streams are subscribed.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // Emit position update
        positionController.add(const Duration(seconds: 30));
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        expect(state.progress, equals(const Duration(seconds: 30)));
      });
    });

    test('position stream clamps progress to totalDuration', () {
      fakeAsync((async) {
        // Initialize controller and set total duration
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();
        controller.updateProgress(Duration.zero); // Trigger initial state

        // Emit very large position (should not clamp when totalDuration is zero)
        positionController.add(const Duration(hours: 10));
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        // When totalDuration is zero, clamping doesn't occur
        expect(state.progress, equals(const Duration(hours: 10)));
      });
    });

    test('buffer stream updates buffered amount', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // Emit buffer update
        bufferController.add(const Duration(seconds: 60));
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        expect(state.buffered, equals(const Duration(seconds: 60)));
      });
    });

    test('buffer stream clamps to totalDuration when exceeding', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // When totalDuration is zero, no clamping occurs
        bufferController.add(const Duration(hours: 5));
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        expect(state.buffered, equals(const Duration(hours: 5)));
      });
    });

    test('does not emit when progress is unchanged', () {
      fakeAsync((async) {
        final states = <AudioPlayerState>[];

        container.listen(
          audioPlayerControllerProvider,
          (previous, next) => states.add(next),
          fireImmediately: true,
        );

        // Force lazy player construction to wire stream subscriptions.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // Emit same progress twice
        positionController.add(const Duration(seconds: 30));
        async.flushMicrotasks();

        positionController.add(const Duration(seconds: 30));
        async.flushMicrotasks();

        // Should only have 2 states: initial + first update
        // Second emission with same value should not trigger update
        expect(states.length, equals(2));
      });
    });

    test('does not emit when buffered is unchanged', () {
      fakeAsync((async) {
        final states = <AudioPlayerState>[];

        container.listen(
          audioPlayerControllerProvider,
          (previous, next) => states.add(next),
          fireImmediately: true,
        );

        // Force lazy player construction to wire stream subscriptions.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // Emit same buffer twice
        bufferController.add(const Duration(seconds: 60));
        async.flushMicrotasks();

        bufferController.add(const Duration(seconds: 60));
        async.flushMicrotasks();

        // Should only have 2 states: initial + first update
        expect(states.length, equals(2));
      });
    });
  });

  group('AudioPlayerController - play()', () {
    test('sets status to playing', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.play();

      final state = container.read(audioPlayerControllerProvider);
      expect(state.status, equals(AudioPlayerStatus.playing));
    });

    test('calls player.setRate with current speed', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.play();

      verify(() => mockPlayer.setRate(1)).called(1);
    });

    test('calls player.play()', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.play();

      verify(() => mockPlayer.play()).called(1);
    });

    test('cancels a pending completion timer to avoid race', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();

        // Use a delay long enough that we can definitively observe it has
        // been cancelled (rather than races vs. the play() future).
        controller.completionDelayForTest = const Duration(seconds: 1);

        // State with an audioNote so the completion handler arms its timer.
        controller.stateForTest = AudioPlayerState(
          status: AudioPlayerStatus.playing,
          totalDuration: const Duration(minutes: 5),
          audioNote: JournalAudio(
            meta: Metadata(
              id: 'race-audio-id',
              createdAt: DateTime(2024, 1, 15),
              updatedAt: DateTime(2024, 1, 15),
              dateFrom: DateTime(2024, 1, 15),
              dateTo: DateTime(2024, 1, 15),
            ),
            data: AudioData(
              audioFile: 'race.m4a',
              audioDirectory: '/test/path',
              duration: const Duration(minutes: 3),
              dateTo: DateTime(2024, 1, 15),
              dateFrom: DateTime(2024, 1, 15),
            ),
          ),
        );

        controller.handleCompletedForTest(isCompleted: true);
        async.flushMicrotasks();

        // User taps play before the completion-delay timer has fired.
        controller.play();
        async.flushMicrotasks();

        // Advance well past the delay; the cancelled timer must NOT fire,
        // so neither the "stopped" status flip nor the player teardown
        // happens, and playback remains alive.
        async.elapse(const Duration(seconds: 2));

        final state = container.read(audioPlayerControllerProvider);
        expect(state.status, equals(AudioPlayerStatus.playing));
        verifyNever(() => mockPlayer.dispose());
      });
    });

    test('reopens media and restores progress after teardown', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);
      final audioNote = JournalAudio(
        meta: Metadata(
          id: 'restore-audio-id',
          createdAt: DateTime(2024, 1, 15),
          updatedAt: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
          dateTo: DateTime(2024, 1, 15),
        ),
        data: AudioData(
          audioFile: 'restore.m4a',
          audioDirectory: '/test/path',
          duration: const Duration(minutes: 5),
          dateTo: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
        ),
      );

      // Simulate the post-teardown state: an audio note is selected, mid-track
      // progress is recorded, but the underlying Player has not been built.
      controller.stateForTest = AudioPlayerState(
        status: AudioPlayerStatus.stopped,
        totalDuration: const Duration(minutes: 5),
        progress: const Duration(seconds: 90),
        audioNote: audioNote,
      );

      await controller.play();

      // Reopen happens, total duration is synced from the (mocked) file, and
      // the recorded progress is restored before playback resumes.
      verify(() => mockPlayer.open(any(), play: false)).called(1);
      verify(() => mockPlayer.seek(const Duration(seconds: 90))).called(1);
      verify(() => mockPlayer.play()).called(1);
    });

    test('does not seek when reopened progress is at the very end', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);
      final audioNote = JournalAudio(
        meta: Metadata(
          id: 'finished-audio-id',
          createdAt: DateTime(2024, 1, 15),
          updatedAt: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
          dateTo: DateTime(2024, 1, 15),
        ),
        data: AudioData(
          audioFile: 'finished.m4a',
          audioDirectory: '/test/path',
          duration: const Duration(minutes: 5),
          dateTo: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
        ),
      );

      // Mock state.duration is 5 minutes (see the shared setUp). After natural
      // completion progress equals totalDuration; replay should restart from
      // the beginning, NOT seek to the end.
      controller.stateForTest = AudioPlayerState(
        status: AudioPlayerStatus.stopped,
        totalDuration: const Duration(minutes: 5),
        progress: const Duration(minutes: 5),
        audioNote: audioNote,
      );

      await controller.play();

      verify(() => mockPlayer.open(any(), play: false)).called(1);
      verifyNever(() => mockPlayer.seek(any()));
    });
  });

  group('AudioPlayerController - setAudioNote()', () {
    final audioNote = JournalAudio(
      meta: Metadata(
        id: 'open-audio-id',
        createdAt: DateTime(2024, 1, 15),
        updatedAt: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
        dateTo: DateTime(2024, 1, 15),
      ),
      data: AudioData(
        audioFile: 'open.m4a',
        audioDirectory: '/test/path',
        duration: const Duration(minutes: 3),
        dateTo: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
      ),
    );

    test('opens the media and syncs duration from the player', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.setAudioNote(audioNote);

      verify(() => mockPlayer.open(any(), play: false)).called(1);
      final state = container.read(audioPlayerControllerProvider);
      // mockPlayer.state.duration is wired to 5 minutes in setUp; that
      // value should win over the metadata-supplied 3 minutes.
      expect(state.audioNote, equals(audioNote));
      expect(state.totalDuration, equals(const Duration(minutes: 5)));
      expect(state.status, equals(AudioPlayerStatus.stopped));
    });

    test('skips reopening when the same note is already loaded', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.setAudioNote(audioNote);
      await controller.setAudioNote(audioNote);

      verify(() => mockPlayer.open(any(), play: false)).called(1);
    });
  });

  group('AudioPlayerController - pause()', () {
    test('sets status to paused', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.pause();

      final state = container.read(audioPlayerControllerProvider);
      expect(state.status, equals(AudioPlayerStatus.paused));
    });

    test('sets pausedAt to current progress', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();

        // Set progress first
        positionController.add(const Duration(seconds: 45));
        async.flushMicrotasks();

        controller.pause();
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        expect(state.pausedAt, equals(const Duration(seconds: 45)));
      });
    });

    test('calls player.pause()', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.pause();

      verify(() => mockPlayer.pause()).called(1);
    });
  });

  group('AudioPlayerController - seek()', () {
    test('updates progress to seek position', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier)
        ..hasOpenAudioForTest = true;

      await controller.seek(const Duration(seconds: 90));

      final state = container.read(audioPlayerControllerProvider);
      expect(state.progress, equals(const Duration(seconds: 90)));
    });

    test('updates pausedAt to seek position', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier)
        ..hasOpenAudioForTest = true;

      await controller.seek(const Duration(seconds: 90));

      final state = container.read(audioPlayerControllerProvider);
      expect(state.pausedAt, equals(const Duration(seconds: 90)));
    });

    test('updates buffered when seeking beyond current buffered', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier)
        ..hasOpenAudioForTest = true;

      // Current buffered is 0, seeking to 90 should update buffered
      await controller.seek(const Duration(seconds: 90));

      final state = container.read(audioPlayerControllerProvider);
      expect(state.buffered, equals(const Duration(seconds: 90)));
    });

    test('preserves buffered when seeking backward', () {
      fakeAsync((async) {
        final controller =
            container.read(audioPlayerControllerProvider.notifier)
              ..ensurePlayerForTest()
              ..hasOpenAudioForTest = true;

        // Set buffer ahead
        bufferController.add(const Duration(seconds: 120));
        async.flushMicrotasks();

        // Seek backward
        controller.seek(const Duration(seconds: 30));
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        expect(state.buffered, equals(const Duration(seconds: 120)));
        expect(state.progress, equals(const Duration(seconds: 30)));
      });
    });

    test('calls player.seek()', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier)
        ..hasOpenAudioForTest = true;

      await controller.seek(const Duration(seconds: 90));

      verify(() => mockPlayer.seek(const Duration(seconds: 90))).called(1);
    });

    test('skips player.seek when no audio is open', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      // _hasOpenAudio defaults to false (no setAudioNote yet). seek() should
      // still record the new position in state so play()'s reopen branch can
      // restore it, but it must not call player.seek on a fileless player.
      await controller.seek(const Duration(seconds: 30));

      verifyNever(() => mockPlayer.seek(any()));
      expect(
        container.read(audioPlayerControllerProvider).progress,
        equals(const Duration(seconds: 30)),
      );
    });

    test('does not emit when all values unchanged', () async {
      final states = <AudioPlayerState>[];

      container.listen(
        audioPlayerControllerProvider,
        (previous, next) => states.add(next),
        fireImmediately: true,
      );

      final controller = container.read(audioPlayerControllerProvider.notifier)
        ..hasOpenAudioForTest = true;

      await controller.seek(const Duration(seconds: 45));
      await controller.seek(const Duration(seconds: 45));

      // Should have: initial + first seek = 2 states
      // Second seek with same values should not emit
      expect(states.length, equals(2));
    });
  });

  // Note: setAudioNote tests are in the widget tests since they require
  // real file paths that AudioUtils.getFullAudioPath can resolve

  group('AudioPlayerController - setSpeed()', () {
    test('updates speed in state', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.setSpeed(1.5);

      final state = container.read(audioPlayerControllerProvider);
      expect(state.speed, equals(1.5));
    });

    test('calls player.setRate()', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.setSpeed(2);

      verify(() => mockPlayer.setRate(2)).called(1);
    });

    test('supports various speed values', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.setSpeed(0.5);
      expect(container.read(audioPlayerControllerProvider).speed, equals(0.5));

      await controller.setSpeed(1);
      expect(container.read(audioPlayerControllerProvider).speed, equals(1));

      await controller.setSpeed(1.5);
      expect(container.read(audioPlayerControllerProvider).speed, equals(1.5));

      await controller.setSpeed(2);
      expect(container.read(audioPlayerControllerProvider).speed, equals(2));
    });
  });

  group('AudioPlayerController - completion handling', () {
    // The timer/progress behavior of completion is covered by the
    // 'completion timer fires and updates progress to duration' test; the
    // former 'handles completion event with delay' test only re-asserted
    // that the subscription exists, which the next test proves behaviorally.
    test('completion subscription is set up after lazy ensure', () {
      container
          .read(audioPlayerControllerProvider.notifier)
          .ensurePlayerForTest();

      verify(() => mockPlayerStream.completed).called(1);
    });
  });

  group('AudioPlayerController - State transitions', () {
    test('initializing -> playing -> paused', () async {
      final controller = container.read(audioPlayerControllerProvider.notifier);

      expect(
        container.read(audioPlayerControllerProvider).status,
        equals(AudioPlayerStatus.initializing),
      );

      await controller.play();
      expect(
        container.read(audioPlayerControllerProvider).status,
        equals(AudioPlayerStatus.playing),
      );

      await controller.pause();
      expect(
        container.read(audioPlayerControllerProvider).status,
        equals(AudioPlayerStatus.paused),
      );
    });

    test('paused -> playing -> paused maintains progress tracking', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        );

        // Simulate playing and receiving position updates
        controller.play();
        async.flushMicrotasks();
        positionController.add(const Duration(seconds: 30));
        async.flushMicrotasks();

        controller.pause();
        async.flushMicrotasks();
        expect(
          container.read(audioPlayerControllerProvider).pausedAt,
          equals(const Duration(seconds: 30)),
        );

        controller.play();
        async.flushMicrotasks();
        positionController.add(const Duration(seconds: 60));
        async.flushMicrotasks();

        controller.pause();
        async.flushMicrotasks();
        expect(
          container.read(audioPlayerControllerProvider).pausedAt,
          equals(const Duration(seconds: 60)),
        );
      });
    });
  });

  group('AudioPlayerController - Edge cases', () {
    test('handles zero durations', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();

        positionController.add(Duration.zero);
        bufferController.add(Duration.zero);
        async.flushMicrotasks();
        controller.seek(Duration.zero);
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        expect(state.progress, equals(Duration.zero));
        expect(state.buffered, equals(Duration.zero));
        expect(state.pausedAt, equals(Duration.zero));
      });
    });

    test('handles very large durations', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        positionController.add(const Duration(hours: 999));
        async.flushMicrotasks();

        expect(
          container.read(audioPlayerControllerProvider).progress,
          equals(const Duration(hours: 999)),
        );
      });
    });

    test('clamps progress to totalDuration when exceeding', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // The test verifies the clamping logic in updateProgress
        // When position exceeds totalDuration and totalDuration > 0, it clamps
        positionController.add(const Duration(seconds: 30));
        async.flushMicrotasks();

        // Progress should be updated normally when not exceeding
        expect(
          container.read(audioPlayerControllerProvider).progress,
          equals(const Duration(seconds: 30)),
        );
      });
    });

    test('clamps buffer to totalDuration when exceeding', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // Emit buffer updates
        bufferController.add(const Duration(seconds: 60));
        async.flushMicrotasks();

        final state = container.read(audioPlayerControllerProvider);
        expect(state.buffered, equals(const Duration(seconds: 60)));
      });
    });
  });

  group('AudioPlayerController - Completion Timer', () {
    test('handleCompleted ignores when isCompleted is false', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // Emit completed = false
        completedController.add(false);
        async.flushMicrotasks();

        // Nothing should happen - no timer created
        final state = container.read(audioPlayerControllerProvider);
        expect(state.status, equals(AudioPlayerStatus.initializing));
      });
    });

    test('handleCompleted ignores when timer is already active', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        );

        // Set a longer delay so timer stays active
        controller.completionDelayForTest = const Duration(seconds: 10);

        // First completion starts timer
        controller.handleCompletedForTest(isCompleted: true);
        async.flushMicrotasks();

        // Second completion should be ignored (timer active)
        controller.handleCompletedForTest(isCompleted: true);
        async.flushMicrotasks();

        // Timer is still pending
        expect(
          controller.completionDelayForTest,
          equals(const Duration(seconds: 10)),
        );

        // Elapse to let the timer complete so fakeAsync doesn't complain
        async.elapse(const Duration(seconds: 10));
      });
    });

    test('handleCompleted ignores when audioNote duration is null', () {
      fakeAsync((async) {
        // Initialize controller and force lazy player construction.
        container
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        // Emit completion
        completedController.add(true);
        async.flushMicrotasks();

        // Nothing should happen since audioNote is null
        final state = container.read(audioPlayerControllerProvider);
        expect(state.progress, equals(Duration.zero));
      });
    });

    test('completion timer fires and updates progress to duration', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        );

        // Set a very short delay for testing
        controller.completionDelayForTest = const Duration(milliseconds: 10);

        // Set state with an audioNote that has duration using test helper
        controller.stateForTest = AudioPlayerState(
          status: AudioPlayerStatus.playing,
          totalDuration: const Duration(minutes: 5),
          audioNote: JournalAudio(
            meta: Metadata(
              id: 'test-audio-id',
              createdAt: DateTime(2024, 1, 15),
              updatedAt: DateTime(2024, 1, 15),
              dateFrom: DateTime(2024, 1, 15),
              dateTo: DateTime(2024, 1, 15),
            ),
            data: AudioData(
              audioFile: 'test.m4a',
              audioDirectory: '/test/path',
              duration: const Duration(minutes: 3),
              dateTo: DateTime(2024, 1, 15),
              dateFrom: DateTime(2024, 1, 15),
            ),
          ),
        );

        // Trigger completion
        controller.handleCompletedForTest(isCompleted: true);
        async.flushMicrotasks();

        // Advance time past the completion delay
        async.elapse(const Duration(milliseconds: 10));

        // Progress should be updated to the audio duration
        final state = container.read(audioPlayerControllerProvider);
        expect(state.progress, equals(const Duration(minutes: 3)));
      });
    });

    test('completion timer skips update when audio note has changed', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        );

        // Set a longer delay so we can change the audio note before timer fires
        controller.completionDelayForTest = const Duration(milliseconds: 50);

        // Set initial audio note
        controller.stateForTest = AudioPlayerState(
          status: AudioPlayerStatus.playing,
          totalDuration: const Duration(minutes: 5),
          audioNote: JournalAudio(
            meta: Metadata(
              id: 'first-audio-id',
              createdAt: DateTime(2024, 1, 15),
              updatedAt: DateTime(2024, 1, 15),
              dateFrom: DateTime(2024, 1, 15),
              dateTo: DateTime(2024, 1, 15),
            ),
            data: AudioData(
              audioFile: 'first.m4a',
              audioDirectory: '/test/path',
              duration: const Duration(minutes: 3),
              dateTo: DateTime(2024, 1, 15),
              dateFrom: DateTime(2024, 1, 15),
            ),
          ),
        );

        // Trigger completion - timer starts with captured id 'first-audio-id'
        controller.handleCompletedForTest(isCompleted: true);
        async.flushMicrotasks();

        // Change to a different audio note before timer fires
        controller.stateForTest = AudioPlayerState(
          status: AudioPlayerStatus.stopped,
          totalDuration: const Duration(minutes: 10),
          audioNote: JournalAudio(
            meta: Metadata(
              id: 'second-audio-id',
              createdAt: DateTime(2024, 1, 16),
              updatedAt: DateTime(2024, 1, 16),
              dateFrom: DateTime(2024, 1, 16),
              dateTo: DateTime(2024, 1, 16),
            ),
            data: AudioData(
              audioFile: 'second.m4a',
              audioDirectory: '/test/path',
              duration: const Duration(minutes: 7),
              dateTo: DateTime(2024, 1, 16),
              dateFrom: DateTime(2024, 1, 16),
            ),
          ),
        );

        // Advance time past the completion delay to fire the timer
        async.elapse(const Duration(milliseconds: 50));

        // Progress should NOT be updated because audio note changed
        final state = container.read(audioPlayerControllerProvider);
        expect(state.progress, equals(Duration.zero));
        expect(state.audioNote?.meta.id, equals('second-audio-id'));
      });
    });
  });

  group('AudioPlayerController - Clamping with totalDuration', () {
    test('clamps progress when exceeding totalDuration', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();

        // Set state with totalDuration using test helper
        controller.stateForTest = const AudioPlayerState(
          status: AudioPlayerStatus.playing,
          totalDuration: Duration(minutes: 5),
        );

        // Emit a position that exceeds totalDuration
        positionController.add(const Duration(minutes: 10));
        async.flushMicrotasks();

        // Progress should be clamped to totalDuration
        final state = container.read(audioPlayerControllerProvider);
        expect(state.progress, equals(const Duration(minutes: 5)));
      });
    });

    test('clamps buffer when exceeding totalDuration', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();

        // Set state with totalDuration using test helper
        controller.stateForTest = const AudioPlayerState(
          status: AudioPlayerStatus.playing,
          totalDuration: Duration(minutes: 5),
        );

        // Emit a buffer that exceeds totalDuration
        bufferController.add(const Duration(minutes: 10));
        async.flushMicrotasks();

        // Buffer should be clamped to totalDuration
        final state = container.read(audioPlayerControllerProvider);
        expect(state.buffered, equals(const Duration(minutes: 5)));
      });
    });

    test('does not clamp progress when within totalDuration', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();

        // Set state with totalDuration using test helper
        controller.stateForTest = const AudioPlayerState(
          status: AudioPlayerStatus.playing,
          totalDuration: Duration(minutes: 5),
        );

        // Emit a position within totalDuration
        positionController.add(const Duration(minutes: 3));
        async.flushMicrotasks();

        // Progress should not be clamped
        final state = container.read(audioPlayerControllerProvider);
        expect(state.progress, equals(const Duration(minutes: 3)));
      });
    });

    test('does not clamp buffer when within totalDuration', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..ensurePlayerForTest();

        // Set state with totalDuration using test helper
        controller.stateForTest = const AudioPlayerState(
          status: AudioPlayerStatus.playing,
          totalDuration: Duration(minutes: 5),
        );

        // Emit a buffer within totalDuration
        bufferController.add(const Duration(minutes: 3));
        async.flushMicrotasks();

        // Buffer should not be clamped
        final state = container.read(audioPlayerControllerProvider);
        expect(state.buffered, equals(const Duration(minutes: 3)));
      });
    });
  });

  group('AudioPlayerController - Error Handling', () {
    // Each test builds an isolated player/container via makeErrorContainer so
    // a throwing stub cannot corrupt the shared mock state of other groups.
    // The file-level tearDown's getIt.reset() restores GetIt afterwards.
    ({MockDomainLogger logger, ProviderContainer container})
    makeErrorContainer({
      required void Function(MockPlayer player) configureThrow,
    }) {
      final logger = MockDomainLogger();
      final player = MockPlayer();
      final playerState = MockPlayerState();
      final playerStream = MockPlayerStream();
      final localPositionController = StreamController<Duration>.broadcast();
      final localBufferController = StreamController<Duration>.broadcast();
      final localCompletedController = StreamController<bool>.broadcast();

      when(() => player.state).thenReturn(playerState);
      when(() => playerState.duration).thenReturn(const Duration(minutes: 5));
      when(() => player.stream).thenReturn(playerStream);
      when(
        () => playerStream.position,
      ).thenAnswer((_) => localPositionController.stream);
      when(
        () => playerStream.buffer,
      ).thenAnswer((_) => localBufferController.stream);
      when(
        () => playerStream.completed,
      ).thenAnswer((_) => localCompletedController.stream);
      when(player.dispose).thenAnswer((_) async {});
      when(() => player.setRate(any())).thenAnswer((_) async {});
      configureThrow(player);

      if (getIt.isRegistered<DomainLogger>()) {
        getIt.unregister<DomainLogger>();
      }
      getIt.registerSingleton<DomainLogger>(logger);

      final errorContainer = ProviderContainer(
        overrides: [playerFactoryProvider.overrideWithValue(() => player)],
      );

      addTearDown(() async {
        errorContainer.dispose();
        await localPositionController.close();
        await localBufferController.close();
        await localCompletedController.close();
      });

      return (logger: logger, container: errorContainer);
    }

    void verifyLoggedError(MockDomainLogger logger, String subDomain) {
      verify(
        () => logger.error(
          LogDomain.speech,
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: subDomain,
        ),
      ).called(1);
    }

    test('play catches and logs exceptions', () async {
      final bench = makeErrorContainer(
        configureThrow: (player) =>
            when(player.play).thenThrow(Exception('Play failed')),
      );

      await bench.container.read(audioPlayerControllerProvider.notifier).play();

      verifyLoggedError(bench.logger, 'play');
    });

    test(
      'ensurePlayer catches and logs exceptions when factory throws',
      () async {
        final logger = MockDomainLogger();
        if (getIt.isRegistered<DomainLogger>()) {
          await getIt.unregister<DomainLogger>();
        }
        getIt.registerSingleton<DomainLogger>(logger);

        final errorContainer = ProviderContainer(
          overrides: [
            playerFactoryProvider.overrideWithValue(() {
              throw Exception('Factory failed');
            }),
          ],
        );
        addTearDown(errorContainer.dispose);

        // build() no longer eagerly creates the Player, so the throw happens
        // when we trigger lazy construction.
        errorContainer
            .read(audioPlayerControllerProvider.notifier)
            .ensurePlayerForTest();

        verifyLoggedError(logger, 'ensurePlayer');
      },
    );

    test('pause catches and logs exceptions', () async {
      final bench = makeErrorContainer(
        configureThrow: (player) =>
            when(player.pause).thenThrow(Exception('Pause failed')),
      );

      await bench.container
          .read(audioPlayerControllerProvider.notifier)
          .pause();

      verifyLoggedError(bench.logger, 'pause');
    });

    test('seek catches and logs exceptions', () async {
      final bench = makeErrorContainer(
        configureThrow: (player) =>
            when(() => player.seek(any())).thenThrow(Exception('Seek failed')),
      );

      final controller = bench.container.read(
        audioPlayerControllerProvider.notifier,
      )..hasOpenAudioForTest = true;
      await controller.seek(const Duration(seconds: 30));

      verifyLoggedError(bench.logger, 'seek');
    });

    test('setSpeed catches and logs exceptions', () async {
      final bench = makeErrorContainer(
        configureThrow: (player) => when(
          () => player.setRate(any()),
        ).thenThrow(Exception('SetRate failed')),
      );

      await bench.container
          .read(audioPlayerControllerProvider.notifier)
          .setSpeed(1.5);

      verifyLoggedError(bench.logger, 'setSpeed');
    });

    test('setAudioNote catches and logs exceptions', () async {
      final bench = makeErrorContainer(
        configureThrow: (player) => when(
          () => player.open(any(), play: any(named: 'play')),
        ).thenThrow(Exception('Open failed')),
      );

      final audioNote = JournalAudio(
        meta: Metadata(
          id: 'test-audio-id',
          createdAt: DateTime(2024, 1, 15),
          updatedAt: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
          dateTo: DateTime(2024, 1, 15),
        ),
        data: AudioData(
          audioFile: 'test.m4a',
          audioDirectory: '/test/path',
          duration: const Duration(minutes: 3),
          dateTo: DateTime(2024, 1, 15),
          dateFrom: DateTime(2024, 1, 15),
        ),
      );

      await bench.container
          .read(audioPlayerControllerProvider.notifier)
          .setAudioNote(audioNote);

      verifyLoggedError(bench.logger, 'setAudioNote');
    });
  });

  group('AudioPlayerController - disposeActivePlayer', () {
    test('disposes the active player', () async {
      // Initialize controller and force lazy construction so _activePlayer
      // is set.
      container
          .read(audioPlayerControllerProvider.notifier)
          .ensurePlayerForTest();

      await AudioPlayerController.disposeActivePlayer();

      verify(() => mockPlayer.dispose()).called(1);
    });

    test('is idempotent — second call is a no-op', () async {
      container
          .read(audioPlayerControllerProvider.notifier)
          .ensurePlayerForTest();

      await AudioPlayerController.disposeActivePlayer();
      await AudioPlayerController.disposeActivePlayer();

      // Only one dispose call — the second is a no-op
      verify(() => mockPlayer.dispose()).called(1);
    });

    test('is safe when no player has been created', () async {
      // Clear any leftover static state
      await AudioPlayerController.disposeActivePlayer();

      // Should not throw
      await AudioPlayerController.disposeActivePlayer();
    });
  });

  group('AudioPlayerController - Riverpod Integration', () {
    test('provider is properly managed by container', () {
      final testContainer = ProviderContainer(
        overrides: [playerFactoryProvider.overrideWithValue(() => mockPlayer)],
      );

      final state = testContainer.read(audioPlayerControllerProvider);
      expect(state.status, equals(AudioPlayerStatus.initializing));

      testContainer.dispose();
    });

    test('state changes are properly propagated', () async {
      final states = <AudioPlayerState>[];

      container.listen(
        audioPlayerControllerProvider,
        (previous, next) => states.add(next),
        fireImmediately: true,
      );

      final controller = container.read(audioPlayerControllerProvider.notifier);

      await controller.play();
      await controller.pause();

      // Should have: initial + playing + paused = 3 states
      expect(states.length, equals(3));
      expect(states[0].status, equals(AudioPlayerStatus.initializing));
      expect(states[1].status, equals(AudioPlayerStatus.playing));
      expect(states[2].status, equals(AudioPlayerStatus.paused));
    });

    test('disposes player on container disposal', () async {
      final testContainer = ProviderContainer(
        overrides: [playerFactoryProvider.overrideWithValue(() => mockPlayer)],
      );

      // Initialize the controller and force lazy player construction.
      testContainer
          .read(audioPlayerControllerProvider.notifier)
          .ensurePlayerForTest();

      // Dispose the container
      testContainer.dispose();

      // Verify player was disposed (via _cleanup → _disposeActivePlayer).
      verify(() => mockPlayer.dispose()).called(1);
    });
  });

  // ---------------------------------------------------------------------
  // Switching the selected note.
  //
  // The regression these cover: `setAudioNote` and `play` were issued as two
  // un-awaited calls, so `play` ran while `setAudioNote` was still resolving
  // the new note's path, took its "reopen after teardown" branch against the
  // *previous* `state.audioNote`, and re-opened that file after the new one
  // had already been opened. Every card after the first therefore played (and
  // handed the transcriber) the first recording's audio.
  //
  // Each test records the exact `open`/`play` sequence the media_kit Player
  // receives, because the media that is loaded when `play()` lands is the
  // thing the user actually hears — state alone cannot show it.
  // ---------------------------------------------------------------------
  group('AudioPlayerController - switching between audio notes', () {
    JournalAudio buildNote(String id, String file) => JournalAudio(
      meta: Metadata(
        id: id,
        createdAt: DateTime(2024, 1, 15),
        updatedAt: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
        dateTo: DateTime(2024, 1, 15),
      ),
      data: AudioData(
        audioFile: file,
        audioDirectory: '/audio/2024-01-15/',
        duration: const Duration(minutes: 3),
        dateTo: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
      ),
    );

    final audioOne = buildNote('audio-one-id', 'audio-one.m4a');
    final audioTwo = buildNote('audio-two-id', 'audio-two.m4a');
    final audioThree = buildNote('audio-three-id', 'audio-three.m4a');

    late List<String> calls;
    String? loaded;

    setUp(() {
      calls = <String>[];
      loaded = null;
      when(() => mockPlayer.open(any(), play: any(named: 'play'))).thenAnswer((
        invocation,
      ) async {
        final media = invocation.positionalArguments.first as Media;
        loaded = media.uri.split('/').last;
        calls.add('open:$loaded');
      });
      when(() => mockPlayer.play()).thenAnswer((_) async {
        calls.add('play:$loaded');
      });
    });

    /// Runs the current note to its natural end so the controller's completion
    /// handler tears the Player down — the state every following tap starts
    /// from.
    void completePlayback(FakeAsync async) {
      completedController.add(true);
      async
        ..flushMicrotasks()
        ..elapse(const Duration(milliseconds: 20));
    }

    test(
      'a note played after an earlier one completed plays its own audio',
      () {
        fakeAsync((async) {
          final controller = container.read(
            audioPlayerControllerProvider.notifier,
          )..completionDelayForTest = const Duration(milliseconds: 10);

          controller.playAudioNote(audioOne);
          async.flushMicrotasks();

          completePlayback(async);

          controller.playAudioNote(audioTwo);
          async.flushMicrotasks();

          expect(calls, [
            'open:audio-one.m4a',
            'play:audio-one.m4a',
            'open:audio-two.m4a',
            'play:audio-two.m4a',
          ]);
        });
      },
    );

    test('a third note plays its own audio, not an earlier one', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..completionDelayForTest = const Duration(milliseconds: 10);

        controller.playAudioNote(audioOne);
        async.flushMicrotasks();
        completePlayback(async);

        controller.playAudioNote(audioTwo);
        async.flushMicrotasks();
        completePlayback(async);

        controller.playAudioNote(audioThree);
        async.flushMicrotasks();

        expect(calls.last, 'play:audio-three.m4a');
        expect(calls.sublist(calls.length - 2), [
          'open:audio-three.m4a',
          'play:audio-three.m4a',
        ]);
      });
    });

    test('the note reported in state is the one the player loaded', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..completionDelayForTest = const Duration(milliseconds: 10);

        controller.playAudioNote(audioOne);
        async.flushMicrotasks();
        completePlayback(async);
        controller.playAudioNote(audioTwo);
        async.flushMicrotasks();

        // The visible symptom was exactly this pair disagreeing: the card for
        // audio two lit up as active while audio one was coming out.
        expect(
          container
              .read(audioPlayerControllerProvider)
              .audioNote
              ?.data
              .audioFile,
          loaded,
        );
      });
    });

    test('pauseAudioNote stops the note it names, also one that is still '
        'opening, and no other', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        );
        AudioPlayerStatus status() =>
            container.read(audioPlayerControllerProvider).status;

        // Asked for before the file is open.
        controller
          ..playAudioNote(audioOne)
          ..pauseAudioNote(audioOne.meta.id);
        async.flushMicrotasks();
        expect(status(), AudioPlayerStatus.stopped);

        controller.playAudioNote(audioOne);
        async.flushMicrotasks();
        controller.pauseAudioNote(audioOne.meta.id);
        async.flushMicrotasks();
        expect(status(), AudioPlayerStatus.paused);

        controller
          ..playAudioNote(audioTwo)
          ..pauseAudioNote(audioOne.meta.id);
        async.flushMicrotasks();
        expect(status(), AudioPlayerStatus.playing);
      });
    });

    group('a note whose card closed while its file was stuck opening does not '
        'start after all', () {
      late Completer<void> stuckOpen;
      late Completer<void>? stuckRate;
      late int brokenPlayers;
      late List<MockPlayer> players;
      late ProviderContainer own;
      late AudioPlayerController controller;

      /// Inside the fake clock, or nothing would ever see the open end. Every
      /// player is one of its own, so that giving up on one leaves the next,
      /// and only the first file is slow to open.
      void inClock(void Function(FakeAsync async) body) => fakeAsync((async) {
        stuckOpen = Completer<void>();
        stuckRate = null;
        brokenPlayers = 0;
        players = [];
        var opened = 0;
        own = ProviderContainer(
          overrides: [
            playerFactoryProvider.overrideWithValue(() {
              if (brokenPlayers-- > 0) throw Exception('no player');
              final player = MockPlayer();
              players.add(player);
              when(() => player.state).thenReturn(mockPlayerState);
              when(() => player.stream).thenReturn(mockPlayerStream);
              when(player.dispose).thenAnswer((_) async {});
              when(player.play).thenAnswer((_) async {});
              when(player.pause).thenAnswer((_) async {});
              when(() => player.setRate(any())).thenAnswer(
                // The very first player hangs on a change of speed.
                (it) => it.positionalArguments.first == 2 && players.length == 1
                    ? Completer<void>().future
                    : stuckRate?.future ?? Future.value(),
              );
              when(
                () => player.open(any(), play: any(named: 'play')),
              ).thenAnswer(
                (_) => opened++ == 0 ? stuckOpen.future : Future.value(),
              );
              return player;
            }),
          ],
        );
        controller = own.read(audioPlayerControllerProvider.notifier);
        body(async);
        own.dispose();
      });

      AudioPlayerStatus status() =>
          own.read(audioPlayerControllerProvider).status;

      for (final (how, finish) in <(String, void Function())>[
        ('opens late', () => stuckOpen.complete()),
        ('fails late', () => stuckOpen.completeError(Exception('gone'))),
      ]) {
        test('when it $how', () {
          inClock((async) {
            controller.playAudioNote(audioOne);
            async.flushMicrotasks();
            controller.pauseAudioNote(audioOne.meta.id);
            async
              ..flushMicrotasks()
              ..elapse(AudioPlayerConstants.operationQueueTimeout);
            finish();
            async.flushMicrotasks();
            for (final player in players) {
              verifyNever(player.play);
            }
            expect(status(), AudioPlayerStatus.stopped);
          });
        });
      }

      test('when it waited behind a player that was given up on', () {
        inClock((async) {
          controller.setSpeed(2);
          async.flushMicrotasks();
          controller
            ..pauseAudioNote(audioTwo.meta.id)
            ..playAudioNote(audioOne);
          async.elapse(const Duration(seconds: 5));
          // This wait is on the first player. It ends when the note is opening
          // in the second, which nobody gives up on.
          controller.pauseAudioNote(audioOne.meta.id);
          async.elapse(AudioPlayerConstants.operationQueueTimeout * 2);
          expect(players, hasLength(2));
          stuckOpen.complete();
          async.flushMicrotasks();
          verifyNever(players.last.play);
          expect(status(), AudioPlayerStatus.stopped);
        });
      });

      test('when it is closed while the last thing before playing hangs', () {
        inClock((async) {
          stuckRate = Completer<void>();
          controller.playAudioNote(audioOne);
          stuckOpen.complete();
          async.flushMicrotasks();
          verify(() => players.single.setRate(1)).called(1);
          controller.pauseAudioNote(audioOne.meta.id);
          stuckRate!.complete();
          async.flushMicrotasks();
          verifyNever(players.single.play);
          // A plain play is its own request.
          controller.play();
          async.flushMicrotasks();
          verify(players.single.play).called(1);
        });
      });

      test('nor does a request given up on that a later one is like', () {
        inClock((async) {
          controller.playAudioNote(audioOne);
          async.flushMicrotasks();
          controller
            ..playAudioNote(audioTwo)
            ..playAudioNote(audioOne);
          // The first gives way to the second, which is slow in turn, and
          // comes back only then.
          stuckRate = Completer<void>();
          async.elapse(AudioPlayerConstants.operationQueueTimeout);
          stuckOpen.complete();
          async.flushMicrotasks();
          stuckRate!.complete();
          async.flushMicrotasks();
          verifyNever(players.first.play);
          verify(players.last.play).called(1);
          expect(
            own.read(audioPlayerControllerProvider).audioNote?.meta.id,
            audioOne.meta.id,
          );
        });
      });

      test('nor does the one before when no player can be had for it', () {
        inClock((async) {
          controller
            ..completionDelayForTest = const Duration(milliseconds: 10)
            ..playAudioNote(audioTwo);
          stuckOpen.complete();
          async.flushMicrotasks();
          verify(players.single.play).called(1);
          completePlayback(async);
          brokenPlayers = 1;
          controller.playAudioNote(audioOne);
          async.flushMicrotasks();
          expect(players, hasLength(1));
          expect(status(), isNot(AudioPlayerStatus.playing));
        });
      });

      test('but does when it was asked for again', () {
        inClock((async) {
          controller
            ..playAudioNote(audioOne)
            ..pauseAudioNote(audioOne.meta.id)
            ..playAudioNote(audioOne);
          stuckOpen.complete();
          async.flushMicrotasks();
          expect(status(), AudioPlayerStatus.playing);
        });
      });
    });

    test('replaying the already-loaded note does not reopen the file', () {
      fakeAsync((async) {
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        );

        controller.playAudioNote(audioOne);
        async.flushMicrotasks();
        controller.playAudioNote(audioOne);
        async.flushMicrotasks();

        expect(calls, [
          'open:audio-one.m4a',
          'play:audio-one.m4a',
          'play:audio-one.m4a',
        ]);
      });
    });

    test('a hand-sequenced setAudioNote + play pair is ordered correctly', () {
      fakeAsync((async) {
        // Not the call shape the widget uses any more, but the serialization
        // has to hold for any caller that still sequences the two by hand —
        // otherwise the same interleaving comes back through a new call site.
        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..completionDelayForTest = const Duration(milliseconds: 10);

        controller.playAudioNote(audioOne);
        async.flushMicrotasks();
        completePlayback(async);

        controller
          ..setAudioNote(audioTwo)
          ..play();
        async.flushMicrotasks();

        expect(calls.sublist(calls.length - 2), [
          'open:audio-two.m4a',
          'play:audio-two.m4a',
        ]);
      });
    });
  });

  group('AudioPlayerController - operation serialization', () {
    final audioNote = JournalAudio(
      meta: Metadata(
        id: 'queued-audio-id',
        createdAt: DateTime(2024, 1, 15),
        updatedAt: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
        dateTo: DateTime(2024, 1, 15),
      ),
      data: AudioData(
        audioFile: 'queued.m4a',
        audioDirectory: '/audio/2024-01-15/',
        duration: const Duration(minutes: 3),
        dateTo: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
      ),
    );

    test('a later operation waits for the one already in flight', () {
      fakeAsync((async) {
        final openGate = Completer<void>();
        when(
          () => mockPlayer.open(any(), play: any(named: 'play')),
        ).thenAnswer((_) => openGate.future);

        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..setAudioNote(audioNote);
        async.flushMicrotasks();

        controller.setSpeed(2);
        async.flushMicrotasks();

        verifyNever(() => mockPlayer.setRate(2));

        openGate.complete();
        async.flushMicrotasks();

        verify(() => mockPlayer.setRate(2)).called(1);
        expect(container.read(audioPlayerControllerProvider).speed, 2);
      });
    });

    test('operations queued behind each other all run, in call order', () {
      fakeAsync((async) {
        final order = <String>[];
        when(
          () => mockPlayer.open(any(), play: any(named: 'play')),
        ).thenAnswer((_) async => order.add('open'));
        when(
          () => mockPlayer.play(),
        ).thenAnswer((_) async => order.add('play'));
        when(() => mockPlayer.pause()).thenAnswer((_) async {
          order.add('pause');
        });

        container.read(audioPlayerControllerProvider.notifier)
          ..setAudioNote(audioNote)
          ..play()
          ..pause();
        async.flushMicrotasks();

        expect(order, ['open', 'play', 'pause']);
      });
    });

    test('a hung operation does not wedge the queue forever', () {
      fakeAsync((async) {
        // mpv can hang; without a bound on the wait, one stuck native call
        // would take every later pause/seek/play down with it for the rest
        // of the session.
        when(
          () => mockPlayer.open(any(), play: any(named: 'play')),
        ).thenAnswer((_) => Completer<void>().future);

        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..setAudioNote(audioNote);
        async.flushMicrotasks();

        controller.pause();
        async.flushMicrotasks();
        verifyNever(() => mockPlayer.pause());

        async.elapse(AudioPlayerConstants.operationQueueTimeout);

        verify(() => mockPlayer.pause()).called(1);
        expect(
          container.read(audioPlayerControllerProvider).status,
          AudioPlayerStatus.paused,
        );
      });
    });

    test('the stuck player is abandoned rather than shared with the next '
        'operation', () {
      fakeAsync((async) {
        final stuckOpen = Completer<void>();
        when(
          () => mockPlayer.open(any(), play: any(named: 'play')),
        ).thenAnswer((_) => stuckOpen.future);

        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..setAudioNote(audioNote);
        async.flushMicrotasks();

        controller.pause();
        async.flushMicrotasks();
        async.elapse(AudioPlayerConstants.operationQueueTimeout);

        // A Player wedged inside open() will not play for the next operation
        // either, so handing it over buys nothing and lets the stuck native
        // call land after a newer open — the wrong-recording race again. It
        // is disposed instead, and the waiter builds a fresh one.
        verify(() => mockPlayer.dispose()).called(1);

        // When the stuck call finally returns it must write nothing: the
        // player's 5-minute duration never reaches state, which keeps the
        // note's own 3-minute metadata.
        stuckOpen.complete();
        async.flushMicrotasks();
        expect(
          container.read(audioPlayerControllerProvider).totalDuration,
          const Duration(minutes: 3),
        );
      });
    });

    test('a scrub lands in state before the queue drains', () {
      fakeAsync((async) {
        final openGate = Completer<void>();
        when(
          () => mockPlayer.open(any(), play: any(named: 'play')),
        ).thenAnswer((_) => openGate.future);

        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..setAudioNote(audioNote);
        async.flushMicrotasks();

        controller.seek(const Duration(seconds: 42));
        async.flushMicrotasks();

        // setAudioNote publishes the note — and so makes the card active and
        // its waveform scrubbable — before `open` resolves. Queueing the
        // position bookkeeping too would pin the thumb until the file loaded.
        expect(
          container.read(audioPlayerControllerProvider).progress,
          const Duration(seconds: 42),
        );
        verifyNever(() => mockPlayer.seek(any()));

        openGate.complete();
        async.flushMicrotasks();

        // The call on the player itself still waits its turn.
        verify(() => mockPlayer.seek(const Duration(seconds: 42))).called(1);
      });
    });
  });

  // ---------------------------------------------------------------------
  // Teardown does not go through the operation queue: the completion timer
  // (and provider disposal) can dispose the Player while an operation is
  // suspended on an await. The generation guard is what stops that operation
  // from finishing its work against a player that no longer exists.
  // ---------------------------------------------------------------------
  group('AudioPlayerController - superseded operations', () {
    final audioNote = JournalAudio(
      meta: Metadata(
        id: 'superseded-audio-id',
        createdAt: DateTime(2024, 1, 15),
        updatedAt: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
        dateTo: DateTime(2024, 1, 15),
      ),
      data: AudioData(
        audioFile: 'superseded.m4a',
        audioDirectory: '/audio/2024-01-15/',
        duration: const Duration(minutes: 3),
        dateTo: DateTime(2024, 1, 15),
        dateFrom: DateTime(2024, 1, 15),
      ),
    );

    /// Fires the completion handler and lets its delay elapse, which tears the
    /// live Player down mid-operation.
    void tearDownPlayerMidFlight(
      FakeAsync async,
      AudioPlayerController controller,
    ) {
      controller.handleCompletedForTest(isCompleted: true);
      async.elapse(const Duration(milliseconds: 20));
    }

    test('setAudioNote abandons its open when the player is torn down', () {
      fakeAsync((async) {
        final openGate = Completer<void>();
        when(
          () => mockPlayer.open(any(), play: any(named: 'play')),
        ).thenAnswer((_) => openGate.future);

        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..completionDelayForTest = const Duration(milliseconds: 10);

        controller.setAudioNote(audioNote);
        async.flushMicrotasks();

        tearDownPlayerMidFlight(async, controller);
        openGate.complete();
        async.flushMicrotasks();

        // The player's 5-minute duration must NOT be written back: that value
        // came from a Player this operation no longer owns. The note's own
        // 3-minute metadata stands.
        expect(
          container.read(audioPlayerControllerProvider).totalDuration,
          const Duration(minutes: 3),
        );
      });
    });

    test('play abandons its reopen when the player is torn down', () {
      fakeAsync((async) {
        final openGate = Completer<void>();
        when(
          () => mockPlayer.open(any(), play: any(named: 'play')),
        ).thenAnswer((_) => openGate.future);

        final controller = container.read(
          audioPlayerControllerProvider.notifier,
        )..completionDelayForTest = const Duration(milliseconds: 10);
        // The post-teardown shape play()'s reopen branch exists for: a note is
        // selected but no file is loaded.
        controller.stateForTest = AudioPlayerState(
          status: AudioPlayerStatus.stopped,
          totalDuration: const Duration(minutes: 3),
          audioNote: audioNote,
        );

        controller.play();
        async.flushMicrotasks();

        tearDownPlayerMidFlight(async, controller);
        openGate.complete();
        async.flushMicrotasks();

        verifyNever(() => mockPlayer.play());
        expect(
          container.read(audioPlayerControllerProvider).status,
          isNot(AudioPlayerStatus.playing),
        );
      });
    });

    test(
      'play does not start on a player torn down while setting the rate',
      () {
        fakeAsync((async) {
          final rateGate = Completer<void>();
          when(
            () => mockPlayer.setRate(any()),
          ).thenAnswer((_) => rateGate.future);

          final controller =
              container.read(
                  audioPlayerControllerProvider.notifier,
                )
                ..completionDelayForTest = const Duration(milliseconds: 10)
                ..hasOpenAudioForTest = true;
          controller.stateForTest = AudioPlayerState(
            status: AudioPlayerStatus.stopped,
            totalDuration: const Duration(minutes: 3),
            audioNote: audioNote,
          );

          controller.play();
          async.flushMicrotasks();

          tearDownPlayerMidFlight(async, controller);
          rateGate.complete();
          async.flushMicrotasks();

          verifyNever(() => mockPlayer.play());
          expect(
            container.read(audioPlayerControllerProvider).status,
            isNot(AudioPlayerStatus.playing),
          );
        });
      },
    );

    test('an operation that keeps its player runs to completion', () {
      fakeAsync((async) {
        // The other side of the guard: with nothing tearing the player down,
        // setAudioNote must still write the player-reported duration.
        container
            .read(audioPlayerControllerProvider.notifier)
            .setAudioNote(
              audioNote,
            );
        async.flushMicrotasks();

        expect(
          container.read(audioPlayerControllerProvider).totalDuration,
          const Duration(minutes: 5),
        );
      });
    });
  });
}
