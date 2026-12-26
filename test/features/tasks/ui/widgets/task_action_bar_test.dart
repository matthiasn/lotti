import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/features/tasks/ui/widgets/task_action_bar.dart';
import 'package:lotti/features/tasks/ui/widgets/task_action_bar_buttons.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/stub_audio_recorder_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';

/// In-memory [TimeService] stand-in: lets the test push values onto the
/// stream and assert against `getCurrent()` / `linkedFrom`. We can't use
/// `MockTimeService` from mocks.dart because the bar reads
/// `timeService.linkedFrom` directly (a field, not a method) and
/// mocktail can't stub field reads.
class _FakeTimeService implements TimeService {
  final StreamController<JournalEntity?> _controller =
      StreamController<JournalEntity?>.broadcast();
  JournalEntity? _current;
  int stopCount = 0;

  @override
  JournalEntity? linkedFrom;

  @override
  Stream<JournalEntity?> getStream() => _controller.stream;

  @override
  JournalEntity? getCurrent() => _current;

  @override
  Future<void> start(JournalEntity entity, JournalEntity? linked) async {
    _current = entity;
    linkedFrom = linked;
    _controller.add(entity);
  }

  @override
  Future<bool> startIfIdle(JournalEntity entity, JournalEntity? linked) async {
    if (_current != null) return false;
    await start(entity, linked);
    return true;
  }

  @override
  Future<void> stop({bool persistEnd = true}) async {
    stopCount++;
    _current = null;
    linkedFrom = null;
    _controller.add(null);
  }

  @override
  void updateCurrent(JournalEntity? current) {
    _current = current;
  }

  /// Pushes a value through the stream as if a tick had just fired.
  void emit(JournalEntity? entity) {
    _current = entity;
    _controller.add(entity);
  }

  Future<void> close() => _controller.close();
}

AudioRecorderState _idleRecorderState() => AudioRecorderState(
  status: AudioRecorderStatus.stopped,
  progress: Duration.zero,
  dBFS: -160,
  inlineHostVisible: false,
);

AudioRecorderState _recordingRecorderState({required String linkedId}) =>
    AudioRecorderState(
      status: AudioRecorderStatus.recording,
      progress: const Duration(seconds: 5),
      dBFS: -100,
      inlineHostVisible: false,
      linkedId: linkedId,
    );

/// Fallback shell so mocktail's `any<BuildContext>()` matcher has a
/// valid prototype value for null safety. The instance is never
/// interacted with — it only needs to exist.
class _FakeBuildContext extends Fake implements BuildContext;

/// Builds a timer entry whose dateTo - dateFrom == [elapsed]. Used to
/// drive the live-elapsed-time readout the bar shows while tracking.
JournalEntry _runningTimerEntry({
  required String id,
  required Duration elapsed,
}) {
  final start = DateTime(2026, 5, 5, 9);
  return JournalEntry(
    meta: Metadata(
      id: id,
      createdAt: start,
      updatedAt: start.add(elapsed),
      dateFrom: start,
      dateTo: start.add(elapsed),
    ),
    entryText: const EntryText(plainText: ''),
  );
}

/// Drains the broadcast stream listener (one async hop) and pumps a
/// frame. Replaces the previous "two bare pumps" pattern.
Future<void> _settleStream(WidgetTester tester) async {
  await tester.pump(Duration.zero);
  await tester.pump();
}

void main() {
  late _FakeTimeService fakeTimeService;
  late MockEntryCreationService mockCreationService;
  late MockNavService navService;

  setUpAll(() {
    registerFallbackValue(testTask);
    registerFallbackValue(_FakeBuildContext());
  });

  setUp(() async {
    fakeTimeService = _FakeTimeService();
    mockCreationService = MockEntryCreationService();
    navService = MockNavService();
    final route = ValueNotifier<String>('/tasks/${testTask.meta.id}');
    addTearDown(route.dispose);
    when(() => navService.activeRoute).thenAnswer((_) => route.value);
    when(() => navService.activeRouteChanges).thenReturn(route);

    await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<TimeService>(fakeTimeService)
          // EntryController's field initializer reads
          // `getIt<EditorStateService>()`, so we need this registered
          // even when overriding the controller with a fake — the parent
          // class's initializers still run.
          ..registerSingleton<EditorStateService>(MockEditorStateService());
      },
    );

    // Default stubs so taps on each affordance complete cleanly even
    // when the test isn't asserting on that specific call.
    when(
      () => mockCreationService.createTimerEntry(linked: any(named: 'linked')),
    ).thenAnswer((_) async => null);
    when(
      () => mockCreationService.createChecklist(task: any(named: 'task')),
    ).thenAnswer((_) async => null);
    when(
      () => mockCreationService.importImage(
        any(),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
        analysisTrigger: any(named: 'analysisTrigger'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => mockCreationService.showCreateEntryModal(
        any(),
        linkedFromId: any(named: 'linkedFromId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => mockCreationService.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => null);
  });

  tearDown(() async {
    await fakeTimeService.close();
    await tearDownTestGetIt();
  });

  Future<void> pumpBar(
    WidgetTester tester, {
    AudioRecorderState? recorderState,
    Widget? topSlot,
    Widget? bottomSlot,
    MediaQueryData? mediaQueryData,
    List<Override> extraOverrides = const [],
  }) async {
    await tester.pumpWidget(
      makeTestableWidget(
        Material(
          child: TaskActionBar(
            task: testTask,
            topSlot: topSlot,
            bottomSlot: bottomSlot,
          ),
        ),
        mediaQueryData: mediaQueryData,
        overrides: [
          ...extraOverrides,
          entryCreationServiceProvider.overrideWithValue(mockCreationService),
          // The take's row asks which page is on screen: the task's own.
          navServiceProvider.overrideWithValue(navService),
          audioRecorderControllerProvider.overrideWith(
            () => StubAudioRecorderController(
              recorderState ?? _idleRecorderState(),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'large text wraps task actions without clipping their hit targets',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpBar(
        tester,
        mediaQueryData: const MediaQueryData(
          size: Size(320, 844),
          textScaler: TextScaler.linear(1.5),
        ),
      );
      final bounds = tester.getRect(find.byType(TaskActionBar));
      for (final key in [
        TaskActionBar.trackTimeKey,
        TaskActionBar.audioKey,
        TaskActionBar.moreKey,
      ]) {
        final control = tester.getRect(find.byKey(key));
        expect(control.left, greaterThanOrEqualTo(bounds.left));
        expect(control.right, lessThanOrEqualTo(bounds.right));
        expect(control.bottom, lessThanOrEqualTo(bounds.bottom));
      }
      expect(tester.takeException(), isNull);
    },
  );

  test('dark glass footer palette shields controls from bright content', () {
    final colors = DesignSystemGlassStrip.overlayColors(dsTokensDark);

    expect(
      colors.first.computeLuminance(),
      lessThan(0.05),
    );
    expect(
      colors.last.computeLuminance(),
      lessThan(0.05),
    );
    expect(colors.first.a, greaterThanOrEqualTo(0.65));
    expect(colors.last.a, greaterThanOrEqualTo(0.85));
    expect(
      colors.last.a,
      greaterThan(colors.first.a),
    );
  });

  testWidgets('renders Track time pill plus all four icon affordances', (
    tester,
  ) async {
    await pumpBar(tester);

    expect(find.byKey(TaskActionBar.trackTimeKey), findsOneWidget);
    expect(find.byKey(TaskActionBar.checklistKey), findsOneWidget);
    expect(find.byKey(TaskActionBar.imageKey), findsOneWidget);
    expect(find.byKey(TaskActionBar.audioKey), findsOneWidget);
    expect(find.byKey(TaskActionBar.moreKey), findsOneWidget);

    // Idle state: localized "Track time" label + stopwatch icon, no
    // inset stop button.
    expect(find.text('Track time'), findsOneWidget);
    expect(find.byIcon(LottiIcons.timer), findsOneWidget);
    expect(find.byKey(TaskActionBar.trackTimeStopKey), findsNothing);
  });

  testWidgets('renders an optional activity slot above the action row', (
    tester,
  ) async {
    await pumpBar(
      tester,
      topSlot: const SizedBox(
        key: ValueKey('test-top-slot-content'),
        height: 24,
      ),
    );

    expect(find.byKey(TaskActionBar.topSlotKey), findsOneWidget);
    expect(find.byKey(const ValueKey('test-top-slot-content')), findsOneWidget);
    expect(
      tester.getRect(find.byKey(TaskActionBar.topSlotKey)).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(TaskActionBar.trackTimeKey)).top,
      ),
    );
  });

  testWidgets('renders an optional line under the action row, inside the '
      'strip — where the running activity is named, clear of the bars above', (
    tester,
  ) async {
    await pumpBar(
      tester,
      topSlot: const SizedBox(key: ValueKey('bars'), height: 24),
      bottomSlot: const SizedBox(key: ValueKey('label'), height: 16),
    );

    final label = tester.getRect(find.byKey(const ValueKey('label')));
    expect(
      label.top,
      greaterThanOrEqualTo(
        tester.getRect(find.byKey(TaskActionBar.trackTimeKey)).bottom,
      ),
    );
    expect(
      label.top,
      greaterThan(tester.getRect(find.byKey(const ValueKey('bars'))).bottom),
    );
    expect(
      label.bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(TaskActionBar)).bottom),
    );
  });

  testWidgets(
    'idle Track time tap calls createTimerEntry(linked: this task)',
    (tester) async {
      await pumpBar(tester);

      await tester.tap(find.byKey(TaskActionBar.trackTimeKey));
      await tester.pump();

      verify(
        () => mockCreationService.createTimerEntry(linked: testTask),
      ).called(1);
    },
  );

  testWidgets(
    'while a timer is running on this task: shows live elapsed and inset stop button',
    (tester) async {
      await pumpBar(tester);

      const elapsed = Duration(minutes: 1, seconds: 30);
      fakeTimeService
        ..linkedFrom = testTask
        ..emit(_runningTimerEntry(id: 'timer-1', elapsed: elapsed));
      await _settleStream(tester);

      // Under one hour the pill drops the hour field for compactness:
      // 1m30s → "01:30".
      expect(find.text('01:30'), findsOneWidget);
      expect(find.byKey(TaskActionBar.trackTimeStopKey), findsOneWidget);
      expect(find.byIcon(LottiIcons.timer), findsNothing);
      expect(find.text('Track time'), findsNothing);
    },
  );

  testWidgets(
    'at one hour or more the pill falls back to hh:mm:ss',
    (tester) async {
      await pumpBar(tester);

      const elapsed = Duration(hours: 1, minutes: 2, seconds: 3);
      fakeTimeService
        ..linkedFrom = testTask
        ..emit(_runningTimerEntry(id: 'timer-1', elapsed: elapsed));
      await _settleStream(tester);

      // Shared formatDuration prepends a leading zero when the hour is
      // a single digit, so 1h02m03s → "01:02:03".
      expect(find.text('01:02:03'), findsOneWidget);
    },
  );

  testWidgets(
    'duration text uses tabular figures + cv02/03/04 + slashed zero',
    (tester) async {
      await pumpBar(tester);

      fakeTimeService
        ..linkedFrom = testTask
        ..emit(
          _runningTimerEntry(
            id: 'timer-1',
            elapsed: const Duration(seconds: 5),
          ),
        );
      await _settleStream(tester);

      final durationText = tester.widget<Text>(find.text('00:05'));
      final features =
          durationText.style?.fontFeatures ?? const <FontFeature>[];
      expect(features, contains(const FontFeature.tabularFigures()));
      expect(features, contains(const FontFeature('cv02')));
      expect(features, contains(const FontFeature('cv03')));
      expect(features, contains(const FontFeature('cv04')));
      expect(features, contains(const FontFeature.slashedZero()));
    },
  );

  testWidgets(
    'a stop tapped after the timer already ended elsewhere only clears the '
    'time service and saves nothing',
    (tester) async {
      final timerEntry = _runningTimerEntry(
        id: 'timer-gone',
        elapsed: const Duration(seconds: 5),
      );
      final (override, tracker) = createEntryControllerOverrideWithTracker(
        timerEntry,
      );

      await pumpBar(tester, extraOverrides: [override]);

      fakeTimeService
        ..linkedFrom = testTask
        ..emit(timerEntry);
      await _settleStream(tester);
      expect(find.byKey(TaskActionBar.trackTimeStopKey), findsOneWidget);

      // The timer ends elsewhere: the stream delivers null to the bar's
      // state, but the frame that would remove the stop button has not
      // been drawn yet when the user's tap lands on it.
      fakeTimeService.emit(null);
      await tester.idle();
      await tester.tap(find.byKey(TaskActionBar.trackTimeStopKey));
      await tester.pump();

      expect(fakeTimeService.stopCount, 1);
      expect(tracker.saveCalls, isEmpty);
    },
  );

  testWidgets(
    'tapping the inset stop button persists dateTo via the running '
    'timer entry controller and routes through save(stopRecording: true)',
    (tester) async {
      // Override the running timer entry's controller with a tracked
      // fake. The fake's `save()` records the call instead of writing
      // through to PersistenceLogic. Asserting on this proves the
      // action-bar stop path no longer just calls `_timeService.stop()`
      // (which would leave the DB row's stale dateTo intact); it goes
      // through the same controller path the entry-editor stop button
      // uses, where `dateTo: DateTime.now()` is persisted before the
      // timer service is cleared.
      final timerEntry = _runningTimerEntry(
        id: 'timer-1',
        elapsed: const Duration(seconds: 5),
      );
      final (override, tracker) = createEntryControllerOverrideWithTracker(
        timerEntry,
      );

      await pumpBar(tester, extraOverrides: [override]);

      fakeTimeService
        ..linkedFrom = testTask
        ..emit(timerEntry);
      await _settleStream(tester);

      await tester.tap(find.byKey(TaskActionBar.trackTimeStopKey));
      await tester.pump();

      expect(tracker.saveCalls, hasLength(1));
      expect(tracker.saveCalls.single['stopRecording'], isTrue);
      verifyNever(
        () =>
            mockCreationService.createTimerEntry(linked: any(named: 'linked')),
      );
    },
  );

  testWidgets(
    'tapping the pill body while tracking navigates to the running '
    'task and does NOT stop the timer',
    (tester) async {
      String? navigatedPath;
      beamToNamedOverride = (path) => navigatedPath = path;
      addTearDown(() => beamToNamedOverride = null);

      await pumpBar(tester);

      fakeTimeService
        ..linkedFrom = testTask
        ..emit(
          _runningTimerEntry(
            id: 'timer-1',
            elapsed: const Duration(seconds: 5),
          ),
        );
      await _settleStream(tester);

      // The duration text is the visible centre of the pill body, well
      // away from the inset stop circle on the leading edge — so a
      // direct tap on it can only hit the navigate handler.
      await tester.tap(find.text('00:05'));
      await tester.pump();

      expect(navigatedPath, '/tasks/${testTask.meta.id}');
      expect(fakeTimeService.stopCount, 0);
      verifyNever(
        () =>
            mockCreationService.createTimerEntry(linked: any(named: 'linked')),
      );
    },
  );

  testWidgets(
    'a timer running for a different task leaves this bar in the idle state',
    (tester) async {
      await pumpBar(tester);

      final otherTask = testTask.copyWith(
        meta: testTask.meta.copyWith(id: 'some-other-task-id'),
      );
      fakeTimeService
        ..linkedFrom = otherTask
        ..emit(
          _runningTimerEntry(
            id: 'timer-1',
            elapsed: const Duration(seconds: 5),
          ),
        );
      await _settleStream(tester);

      expect(find.text('Track time'), findsOneWidget);
      expect(find.byIcon(LottiIcons.timer), findsOneWidget);
      expect(find.byIcon(LottiIconsFilled.square), findsNothing);
    },
  );

  testWidgets(
    "the tracking pill's stop circle carries the filled square, not the "
    'outline that read as an empty checkbox',
    (tester) async {
      await pumpBar(tester);

      fakeTimeService
        ..linkedFrom = testTask
        ..emit(
          _runningTimerEntry(
            id: 'timer-1',
            elapsed: const Duration(seconds: 5),
          ),
        );
      await _settleStream(tester);

      final icon = tester.widget<Icon>(
        find.descendant(
          of: find.byKey(TaskActionBar.trackTimeStopKey),
          matching: find.byType(Icon),
        ),
      );
      expect(icon.icon, LottiIconsFilled.square);
      expect(icon.icon!.fontFamily, 'LottiFilled');
      expect(icon.size, IconSizes.m);
      expect(icon.color, Colors.white);
      expect(find.byIcon(LottiIcons.stop), findsNothing);
    },
  );

  testWidgets('checklist tap calls createChecklist(task: this task)', (
    tester,
  ) async {
    await pumpBar(tester);

    await tester.tap(find.byKey(TaskActionBar.checklistKey));
    await tester.pump();

    verify(
      () => mockCreationService.createChecklist(task: testTask),
    ).called(1);
  });

  testWidgets('image tap calls importImage with task ids', (tester) async {
    await pumpBar(tester);

    await tester.tap(find.byKey(TaskActionBar.imageKey));
    await tester.pump();

    verify(
      () => mockCreationService.importImage(
        any(),
        linkedId: testTask.meta.id,
        categoryId: testTask.meta.categoryId,
        analysisTrigger: any(named: 'analysisTrigger'),
      ),
    ).called(1);
  });

  testWidgets('audio button starts a recording with task ids', (
    tester,
  ) async {
    await pumpBar(tester);

    await tester.tap(find.byKey(TaskActionBar.audioKey));
    await tester.pump();

    verify(
      () => mockCreationService.startRecording(
        linkedId: testTask.meta.id,
        categoryId: testTask.meta.categoryId,
      ),
    ).called(1);
  });

  /// Reads the round audio button's background color off the [Ink] widget
  /// (the fill lives there, not the inner Container, so the InkWell splash
  /// renders above it) to compare against the design tokens' alert/error red
  /// and the default surface-hover color.
  Color audioButtonFill(WidgetTester tester) {
    final ink = tester.widget<Ink>(
      find.descendant(
        of: find.byKey(TaskActionBar.audioKey),
        matching: find.byType(Ink),
      ),
    );
    return (ink.decoration! as BoxDecoration).color!;
  }

  testWidgets(
    'the idle mic is a peer of Track time — an accent ring and accent glyph, '
    'not a second filled shape',
    (tester) async {
      await pumpBar(tester);

      final tokens = tester
          .element(find.byKey(TaskActionBar.audioKey))
          .designTokens;
      final button = tester.widget<DsGlassRoundButton>(
        find.descendant(
          of: find.byKey(TaskActionBar.audioKey),
          matching: find.byType(DsGlassRoundButton),
        ),
      );

      // Tracked time and captured thoughts are equally load-bearing for a
      // task, so audio is not one of the bar's quiet utilities. It stays
      // outlined rather than filled so the strip still has one filled shape.
      expect(button.outlineColor, tokens.colors.interactive.enabled);
      expect(button.iconColor, tokens.colors.interactive.enabled);
      expect(button.backgroundColor, isNull);
      expect(audioButtonFill(tester), dsGlassChipFill(tokens));

      // The Add trigger beside it is the labeled tonal pill on a bar this
      // wide — its word matches the sheet it opens, and it carries neutral
      // ink so the strip still has one accent-filled shape.
      expect(
        tester.widget(find.byKey(TaskActionBar.moreKey)),
        isA<AddMenuPill>(),
      );
      expect(find.text('Add'), findsOneWidget);
    },
  );

  testWidgets(
    'the Add trigger is the labeled pill wherever the row has width, and '
    'falls back to the bare circle below the labeled threshold',
    (tester) async {
      // Wide row: the trigger says the same word as the sheet it opens.
      await pumpBar(tester);
      expect(
        tester.widget(find.byKey(TaskActionBar.moreKey)),
        isA<AddMenuPill>(),
      );

      // Outer 360 → inner ~328, below the labeled threshold on a full bar:
      // the bare circle returns so the mic and pill keep their slots; the
      // circle's semantics still name the sheet's contents.
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpBar(tester);
      expect(
        tester.widget(find.byKey(TaskActionBar.moreKey)),
        isA<DsGlassRoundButton>(),
      );
    },
  );

  group('a take for this task', () {
    testWidgets(
      'the mic leaves the actions: it is the round Stop at the end of the '
      'recording row, under them on a phone, the time beside it',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await pumpBar(
          tester,
          recorderState: _recordingRecorderState(linkedId: testTask.meta.id),
        );

        expect(find.byKey(TaskActionBar.audioKey), findsNothing);
        final band = find.byKey(ActionBarRecording.bandKey);
        expect(band, findsOneWidget);
        expect(
          find.descendant(
            of: band,
            matching: find.byKey(ActionBarRecording.stopKey),
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(find.byKey(ActionBarRecording.timeKey)).data,
          '00:05',
        );
        expect(
          tester.getRect(band).top,
          greaterThanOrEqualTo(
            tester.getRect(find.byKey(TaskActionBar.trackTimeKey)).bottom,
          ),
        );
      },
    );

    testWidgets('on a desktop bar the recording row is the second row, under '
        'Track time and Add, as on a phone', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpBar(
        tester,
        recorderState: _recordingRecorderState(linkedId: testTask.meta.id),
      );

      final band = tester.getRect(find.byKey(ActionBarRecording.bandKey));
      final more = tester.getRect(find.byKey(TaskActionBar.moreKey));
      final track = tester.getRect(find.byKey(TaskActionBar.trackTimeKey));
      expect(band.top, greaterThanOrEqualTo(track.bottom));
      expect(band.top, greaterThanOrEqualTo(more.bottom));
    });

    testWidgets("another subject's take leaves the mic in place and shows "
        'no row', (tester) async {
      await pumpBar(
        tester,
        recorderState: _recordingRecorderState(linkedId: 'another-task'),
      );
      expect(find.byKey(TaskActionBar.audioKey), findsOneWidget);
      expect(find.byKey(ActionBarRecording.bandKey), findsNothing);
    });

    testWidgets('on a phone the bottom slot sits between the actions and '
        'the row', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const slot = Key('bottom-slot');
      await pumpBar(
        tester,
        bottomSlot: const SizedBox(key: slot, height: 10),
        recorderState: _recordingRecorderState(linkedId: testTask.meta.id),
      );
      final row = tester.getRect(find.byKey(ActionBarRecording.bandKey));
      final under = tester.getRect(find.byKey(slot));
      expect(
        under.top,
        greaterThanOrEqualTo(
          tester.getRect(find.byKey(TaskActionBar.trackTimeKey)).bottom,
        ),
      );
      expect(row.top, greaterThanOrEqualTo(under.bottom));
    });
  });

  testWidgets(
    'the bar has exactly one primary: Track time carries the solid '
    'interactive accent while every round affordance stays on the glass chip',
    (tester) async {
      await pumpBar(tester);

      final tokens = tester
          .element(find.byKey(TaskActionBar.audioKey))
          .designTokens;

      // Idle Track time: solid accent, on-accent label — not the same
      // translucent chip as its neighbours. Sharing one fill made all five
      // controls equal-weight, which left the bar with no lead action and
      // (in light theme) made the chrome the heaviest ink on the page.
      final pill = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(TaskActionBar.trackTimeKey),
              matching: find.byType(Container),
            )
            .first,
      );
      final pillFill = (pill.decoration! as BoxDecoration).color;
      expect(pillFill, tokens.colors.interactive.enabled);
      expect(pillFill, isNot(dsGlassChipFill(tokens)));

      final label = tester.widget<Text>(
        find.descendant(
          of: find.byKey(TaskActionBar.trackTimeKey),
          matching: find.byType(Text),
        ),
      );
      expect(label.style?.color, tokens.colors.text.onInteractiveAlert);

      // The secondaries stay quiet, and demonstrably quieter than the pill.
      expect(audioButtonFill(tester), dsGlassChipFill(tokens));
    },
  );

  testWidgets(
    'the glass chip fill is a surface colour, not an overridden overlay '
    'token — the light-theme "grey blob" regression',
    (tester) async {
      await pumpBar(tester);

      final tokens = tester
          .element(find.byKey(TaskActionBar.audioKey))
          .designTokens;

      // `surface.focusPressed` is a ~16%-alpha black (light) / white (dark)
      // wash meant to sit ON a surface. Forcing its alpha to 0.55 did not
      // make "more of the same wash" — it made a near-black slab on a
      // near-white bar. The fill has to come from a real background level.
      expect(
        dsGlassChipFill(tokens),
        tokens.colors.background.level03.withValues(alpha: kDsGlassFillAlpha),
      );
      expect(
        dsGlassChipFill(tokens),
        isNot(tokens.colors.surface.focusPressed.withValues(alpha: 0.55)),
      );
    },
  );

  testWidgets(
    'audio button stays neutral while recording is active for ANOTHER task',
    (tester) async {
      await pumpBar(
        tester,
        recorderState: _recordingRecorderState(linkedId: 'some-other-task-id'),
      );

      final tokens = tester
          .element(find.byKey(TaskActionBar.audioKey))
          .designTokens;
      expect(
        audioButtonFill(tester),
        dsGlassChipFill(tokens),
      );
      expect(
        audioButtonFill(tester),
        isNot(tokens.colors.alert.error.defaultColor),
      );
    },
  );

  testWidgets(
    'audio button stays neutral when recorder is idle',
    (tester) async {
      await pumpBar(tester);

      final tokens = tester
          .element(find.byKey(TaskActionBar.audioKey))
          .designTokens;
      expect(
        audioButtonFill(tester),
        dsGlassChipFill(tokens),
      );
    },
  );

  testWidgets(
    'time-recording state keeps the action row geometry stable',
    (tester) async {
      // Outer 515 → inner ~483: Track time, audio, checklist and the Add
      // pill visible; image hidden (below the 528 threshold).
      await tester.binding.setSurfaceSize(const Size(515, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpBar(tester);

      const stableKeys = [
        TaskActionBar.trackTimeKey,
        TaskActionBar.audioKey,
        TaskActionBar.checklistKey,
        TaskActionBar.moreKey,
      ];
      final idleRects = {
        for (final key in stableKeys) key: tester.getRect(find.byKey(key)),
      };

      fakeTimeService
        ..linkedFrom = testTask
        ..emit(
          _runningTimerEntry(
            id: 'timer-1',
            elapsed: const Duration(seconds: 5),
          ),
        );
      await _settleStream(tester);

      expect(find.text('00:05'), findsOneWidget);
      for (final key in stableKeys) {
        expect(
          tester.getRect(find.byKey(key)),
          idleRects[key],
          reason: '$key shifted when time recording became active',
        );
      }
    },
  );

  testWidgets(
    'audio-recording state keeps the action row geometry stable',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(515, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpBar(tester);

      const stableKeys = [
        TaskActionBar.trackTimeKey,
        TaskActionBar.audioKey,
        TaskActionBar.checklistKey,
        TaskActionBar.moreKey,
      ];
      final idleRects = {
        for (final key in stableKeys) key: tester.getRect(find.byKey(key)),
      };

      await pumpBar(
        tester,
        recorderState: _recordingRecorderState(linkedId: testTask.meta.id),
      );

      for (final key in stableKeys) {
        expect(
          tester.getRect(find.byKey(key)),
          idleRects[key],
          reason: '$key shifted when audio recording became active',
        );
      }
    },
  );

  testWidgets('action bar foregrounds do not paint glyph shadows', (
    tester,
  ) async {
    await pumpBar(tester);

    final trackIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(TaskActionBar.trackTimeKey),
        matching: find.byIcon(LottiIcons.timer),
      ),
    );
    expect(trackIcon.shadows, isNull);

    final trackLabel = tester.widget<Text>(find.text('Track time'));
    expect(trackLabel.style?.shadows, isNull);

    for (final key in const [
      TaskActionBar.audioKey,
      TaskActionBar.checklistKey,
      TaskActionBar.imageKey,
      TaskActionBar.moreKey,
    ]) {
      // `widgetList`, not `.single`: the Add trigger renders two glyphs
      // (leading plus, trailing opens-caret) — every glyph in the slot must
      // be shadow-free.
      final icons = tester.widgetList<Icon>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(Icon),
        ),
      );
      expect(icons, isNotEmpty);
      for (final icon in icons) {
        expect(icon.shadows, isNull, reason: '$key paints a glyph shadow');
      }
    }
  });

  testWidgets('more tap opens the create-entry modal with task ids', (
    tester,
  ) async {
    await pumpBar(tester);

    await tester.tap(find.byKey(TaskActionBar.moreKey));
    await tester.pump();

    verify(
      () => mockCreationService.showCreateEntryModal(
        any(),
        linkedFromId: testTask.meta.id,
        categoryId: testTask.meta.categoryId,
      ),
    ).called(1);
  });

  testWidgets(
    'each round button only fires its own handler — wiring is not crossed',
    (tester) async {
      await pumpBar(tester);

      await tester.tap(find.byKey(TaskActionBar.checklistKey));
      await tester.pump();

      // After a checklist tap, none of the other handlers should fire.
      verifyNever(
        () => mockCreationService.importImage(
          any(),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
          analysisTrigger: any(named: 'analysisTrigger'),
        ),
      );
      verifyNever(
        () => mockCreationService.startRecording(
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
        ),
      );
      verifyNever(
        () => mockCreationService.showCreateEntryModal(
          any(),
          linkedFromId: any(named: 'linkedFromId'),
          categoryId: any(named: 'categoryId'),
        ),
      );
      verifyNever(
        () =>
            mockCreationService.createTimerEntry(linked: any(named: 'linked')),
      );
    },
  );

  testWidgets(
    'paints an edge-to-edge glass strip via DesignSystemGlassStrip',
    (tester) async {
      await pumpBar(tester);

      // Per the Figma: no rounded outer card — instead a hairline
      // divider on top and a BackdropFilter behind the row, both
      // bundled inside [DesignSystemGlassStrip].
      expect(find.byType(DesignSystemGlassStrip), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);

      // Hairline: a 1-px-tall Container that lives inside the strip.
      // Match by predicate so the assertion isn't tied to tree position.
      final hairline = find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints?.maxHeight == 1,
        description: '1-px-tall hairline divider',
      );
      expect(hairline, findsOneWidget);
    },
  );

  /// Asserts that every key in [keys] is on the same horizontal row
  /// (vertical centres aligned within 1 px) and stays within the
  /// viewport's horizontal bounds.
  void expectSingleRowWithin(WidgetTester tester, List<Key> keys) {
    final centres = keys
        .map((k) => tester.getRect(find.byKey(k)).center.dy)
        .toList();
    for (final dy in centres.skip(1)) {
      expect(
        (dy - centres.first).abs(),
        lessThan(1),
        reason: 'Children must stay on a single row',
      );
    }
    final viewportRight =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    for (final key in keys) {
      expect(
        tester.getRect(find.byKey(key)).right,
        lessThanOrEqualTo(viewportRight),
        reason: '$key extends past the ${viewportRight}px right edge',
      );
    }
  }

  testWidgets(
    'when inner width is below the checklist threshold, both image and '
    'checklist are hidden so the remaining three affordances fit on a row',
    (tester) async {
      // Outer 360 → inner ~328, below the checklist threshold (444) and the
      // labeled-Add threshold (410): the mic keeps its slot — it is one of
      // the bar's two lead actions — and the Add trigger falls back to the
      // bare circle whose semantics still name the sheet's contents.
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpBar(tester);

      expect(find.byKey(TaskActionBar.imageKey), findsNothing);
      expect(find.byKey(TaskActionBar.checklistKey), findsNothing);
      expect(find.byKey(TaskActionBar.audioKey), findsOneWidget);

      expectSingleRowWithin(tester, const [
        TaskActionBar.trackTimeKey,
        TaskActionBar.audioKey,
        TaskActionBar.moreKey,
      ]);
    },
  );

  testWidgets(
    'when inner width is between the checklist and image thresholds, only '
    'image is hidden — checklist stays on the row',
    (tester) async {
      // Outer 515 → inner ~483, which is at-or-above
      // [TaskActionBar.minWidthForChecklistButton] (468) and below
      // [TaskActionBar.minWidthForImageButton] (528).
      await tester.binding.setSurfaceSize(const Size(515, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpBar(tester);

      expect(find.byKey(TaskActionBar.imageKey), findsNothing);
      expect(find.byKey(TaskActionBar.checklistKey), findsOneWidget);

      expectSingleRowWithin(tester, const [
        TaskActionBar.trackTimeKey,
        TaskActionBar.audioKey,
        TaskActionBar.checklistKey,
        TaskActionBar.moreKey,
      ]);
    },
  );

  testWidgets(
    'on a wide viewport (>= minWidthForImageButton) every affordance is '
    'rendered',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpBar(tester);

      expect(find.byKey(TaskActionBar.imageKey), findsOneWidget);
      expect(find.byKey(TaskActionBar.checklistKey), findsOneWidget);
    },
  );

  testWidgets(
    'uses the compact affordance set before French Track time text overflows',
    (tester) async {
      // Outer 440 → inner ~408. The localized "Suivre le temps" pill is
      // wider than English, so this must stay below the image threshold.
      tester.binding.platformDispatcher.localeTestValue = const Locale('fr');
      addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
      await tester.binding.setSurfaceSize(const Size(535, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpBar(tester);

      expect(find.byKey(TaskActionBar.imageKey), findsNothing);
      expect(find.byKey(TaskActionBar.checklistKey), findsOneWidget);
      expectSingleRowWithin(tester, const [
        TaskActionBar.trackTimeKey,
        TaskActionBar.audioKey,
        TaskActionBar.checklistKey,
        TaskActionBar.moreKey,
      ]);
    },
  );

  testWidgets(
    'hides the checklist before Portuguese Track time text can overflow',
    (tester) async {
      // Outer 400 → inner ~370, below the Portuguese checklist threshold.
      tester.binding.platformDispatcher.localeTestValue = const Locale('pt');
      addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
      await tester.binding.setSurfaceSize(const Size(420, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpBar(tester);

      expect(find.byKey(TaskActionBar.imageKey), findsNothing);
      expect(find.byKey(TaskActionBar.checklistKey), findsNothing);
      expectSingleRowWithin(tester, const [
        TaskActionBar.trackTimeKey,
        TaskActionBar.audioKey,
        TaskActionBar.moreKey,
      ]);
    },
  );
}
