# Test Guidelines

## Running tests locally

- Use `fvm` for every Flutter command — `.fvmrc` pins the version CI uses. Running with a different local SDK can make a test pass locally and fail in CI (or vice versa).
- Iterate on a single file with `fvm flutter test test/path/foo_test.dart` (optionally `--plain-name '<test name>'`). Run targeted files, not the whole suite — the full run is slow.
- **Never pass `--coverage` to an ad-hoc `flutter test <file>` run.** It rewrites the shared `coverage/lcov.info` with only that file's data, clobbering a full-suite report someone else may be relying on. Generate coverage only through the `make` targets (`make test` / `make coverage` / `make coverage_standard`), which manage `coverage/` as a unit. To check one source file's coverage from its own suite without touching that report, write the data elsewhere — `--coverage --coverage-path=<scratch>/lcov.info` — then `lcov --extract <scratch>/lcov.info '*<file>.dart'` and list it (`lcov --list`), or print the `DA:` lines with zero hits.
- Prefer `tester.pump(duration)` over `tester.pumpAndSettle()` (10s default timeout → hangs if an animation never settles). Never pass `pumpAndSettle` a duration > 1s.
- The shared recorder (`RecordingStage`, in every `InlineRecorder`) has no orb and runs no ticker of its own: its level line repaints only when the recorder reports a sample, and neither does the recording strip, so a test hosting either settles — though a check-in sheet it sits in may still be mid-transition, the strip's layer cross-fades its content in and out over `RecordingStripLayer.motion` (pump past it before asserting the strip or the place it holds while a take saves is there, or gone), and a `GlassRecordButton` the strip just brought the user back to runs its arrival pulse for `GlassRecordButton.arrivalDuration`.
- The companion never settles either: `CompanionView` ticks for as long as she is mounted, so a test of any surface showing her (`CompanionSpeaker` on the AI summary card, behind `enable_companion`) pumps a fixed number of frames by hand. Test benches keep her flag off unless the test is about her.
- Pumping a second tree with different `overrides` into the same `ProviderScope` position reuses the first scope: a family override such as `configFlagProvider` keeps answering from the first. To compare two flag states in one test, pump `const SizedBox.shrink()` in between, so the second tree gets a fresh scope.

When scoping `dart-mcp.analyze_files`, pass **absolute file paths** in
`roots[].paths`. The SDK MCP server can return "No errors" for relative paths
without reporting their diagnostics; CI's `flutter analyze` still finds them.

Run desktop integration tests and VM unit tests sequentially in the same
checkout. Both materialize native libraries under `build/native_assets/`;
overlapping builds can remove a library while another test process is loading
it. Use separate checkouts for concurrent desktop and VM runs. The same goes
for two `flutter test` runs started together in one checkout: both compile the
shaders under `build/unit_test_assets/shaders/`, and the race can leave
`ink_sparkle.frag` with only its Vulkan stage, after which every test that taps
a Material ripple fails with "does not contain appropriate runtime stage data
for current backend (SkSL)" until `build/unit_test_assets/` is deleted and the
tests run again, one process at a time.

The provenance tests sign with libsodium, which the `sodium` package's build
hook compiles from bundled source on the first `flutter test` in a checkout —
no system library needed, but a C toolchain and `make` are (Xcode command-line
tools on a Mac). Later runs reuse the build.

## Standalone Material UI

Widget tests use `package:material_ui/material_ui.dart` and the shared app
hosts install `LegacyMaterialBridge` for unmigrated dependencies. A finder or
widget cast inspecting a Quill-owned button must use `legacy.IconButton`
from an explicitly prefixed `package:flutter/material.dart` import; app-owned
buttons use the modern type. The same distinction applies when inspecting
GPT Markdown's checkbox theme. Use `findMaterialTooltip` from
`test/test_utils/material_ui_finders.dart` for tooltips: Flutter's built-in
finder still checks the old Tooltip type when semantics are excluded. The
shared finder handles both libraries and keeps RawTooltip matching. Keep
assertions on the actual rendered package widget rather than weakening them
to a generic tree-build check.

Theme and localization wiring is documented in
[design tokens and theming](../knowledge/features/design_system/tokens-and-theming.md#standalone-material-and-legacy-dependencies).

## Shared widget hosts and large suites

Import `widget_test_utils.dart` for the stable shared API. Its implementations
live in `helpers/test_app.dart` (app hosts and themes), `test_get_it.dart`
(services), `test_view.dart` (surface size), `paint_position_recorder.dart`
(paint offsets), and `widget_assertions.dart` (style assertions).

App hosts derive MediaQuery from the actual rendered constraints by default,
including the binding’s legacy `setSurfaceSize` override. Prefer
`setTestSurfaceSize` or an explicit device fixture; do not combine conflicting
viewport overrides. To exercise
phone layout, pass `phoneMediaQueryData` or an explicit device fixture:
`mediaQueryData` with a nonzero size configures both logical MediaQuery size and
physical render dimensions, including device pixel ratio. View overrides reset
in teardown. Flags-only fixtures such as reduced motion inherit the current
viewport. Scaffold hosts bound nested pages and lists by the available viewport, without
an additional 800-pixel cap.
Caller-supplied theme extensions survive automatic design-token installation.
The harness contracts live in `widget_test_utils_test.dart`.

Large suites can keep one discoverable `_test.dart` entry point while moving
scenario registration into named Dart `part` files. The journal controller
suite demonstrates this under `features/journal/state/journal_page_controller_cases/`:
the entry point owns imports, shared fixtures, setup and group boundaries; each
part registers a related set of scenarios. Parts are not independently
executable and must not use the `_test.dart` suffix. Compare discovered test
names before and after a move to catch omissions or duplicate registration.

The skill inference runner follows the same pattern in
`features/ai/services/skill_inference_runner_cases/`. Its entry point preserves
registration order, `test_setup.dart` owns the shared fixture lifecycle, and
private extensions register each scenario against that fixture. Prompt property
generators and their isolated bench live in `prompt_generation_scenarios.dart`.
Run `features/ai/services/skill_inference_runner_test.dart` to execute the suite;
the scenario parts are not separate test targets.

The sync queue coordinator uses
`features/sync/queue/queue_pipeline_coordinator_cases/` for lifecycle, ingress,
history, recovery, and integration scenarios. Its shared fixture owns the stream
and database lifecycle; all scenarios run through
`features/sync/queue/queue_pipeline_coordinator_test.dart`.

## Shared process state

The optimized CI runner executes many test files in one isolate.
`test/flutter_test_config.dart` therefore restores the shared baseline after
every test for Mocktail matchers, DevLogger output and captured logs, Google
Fonts runtime fetching, Drift's multiple-database warning policy, and GetIt's
reassignment policy. Tests still own every GetIt registration, stream,
database, timer, and platform-channel handler they create; clean those up in
the suite's teardown. Two more things nobody restores for you: the
`lib/utils/platform.dart` flags (`isMacOS`, `isDesktop`, …) are plain
globals, so a test that assigns one restores it in `addTearDown` — a
generated-scenario test that forgets leaves the *last* scenario's value for
every file after it — and the painting binding's `imageCache` carries
whatever earlier files decoded, so assert a *delta* on its size, never an
absolute.

## Asserting logging

App code logs through `DomainLogger`; `DevLogger` remains only in
`lib/database/` and the logging service beneath it, so
`DevLogger.capturedLogs` observes nothing else. Inject the shared
`MockDomainLogger` (`test/mocks/mocks.dart`), keep it in a field rather than
an inline `MockDomainLogger()` you cannot verify, and assert the call: a
caught failure with
`verify(() => logger.error(domain, any(), stackTrace: any(named: 'stackTrace', that: isNotNull), subDomain: ..., message: ...))`,
a progress or warning line with `verify(() => logger.log(domain, message, ...))`.
A bare `any(named: 'stackTrace')` also matches `null`, so it cannot catch a
catch block that dropped its trace.

## Settings routing and panels

The settings route registry, the desktop panel host, `LeafPanel` and
`SettingsDetailPane` all take a `SettingsRouteTable`; tests hand them
`testRouteTable()` from `features/settings/routing/test_route_table.dart`, a
small registry shaped like the real one whose pages and panels are labelled
`Text`s and a stateful `TestCounter`. That exercises resolution, pop targets and
panel swaps without the provider graph behind a real settings page. The real
registry's coverage and its every-URL back-navigation property are tested in
`features/settings/routing/settings_routes_test.dart`.

## Model assessment

LottiGym's offline orchestration checks run with
`python3 -m unittest tool.lotti_gym_test tool.lotti_gym_results_test
tool.lotti_gym_billing_test tool.lotti_gym_history_test`.
Its Dart catalog is checked by `test/tool/lotti_gym_catalog_test.dart`.
The spoken-note tools in `tool/small_model/` have a `*_test.py` beside each
module; run one with `python3 -m unittest tool.small_model.score_test`. Their
model is a local fake (`fake_model.py`).
These checks make no model calls. A live eval harness (`*_eval_live_test.dart`)
takes its provider, address and key from `liveEvalProvider(prefix)` in
`helpers/live_eval_provider.dart` and never parses those variables itself, so
Gym and a direct run configure it the same way. Live assessment, resume and
artifact interpretation are documented in
[LottiGym and model evaluation](../knowledge/features/ai/model-evaluation.md).

A new goal agent tool is also named in the goal eval support under
`features/agents/eval/goal/`: in `_allGoalToolNames`
(`support/goal_agent_eval_scenarios.dart`), and in the offered-tool filters of
`support/goal_agent_eval_runner.dart` and
`compaction/support/goal_compaction_eval.dart` when the runtime offers it only
with a FACTS section the scenarios do not carry. A goal wake's FACTS are JSON
inside a fenced `json` block: decode the fence, as `renderedJson` in
`goal_facts_renderer_test.dart` does, not the text from the first brace.

## Aged-history cost gates

Daily OS cost regressions live under
`test/features/daily_os_next/benchmark/`. Run the always-on gates directly:

```sh
fvm flutter test \
  test/features/daily_os_next/benchmark/day_planner_corpus_benchmark_test.dart \
  test/features/daily_os_next/benchmark/day_agent_wake_benchmark_test.dart
```

Run the opt-in diagnostic reports with:

```sh
fvm flutter test --dart-define=LOTTI_BENCHMARK=1 \
  test/features/daily_os_next/benchmark/
```

The authoritative metric contract, thresholds, corpus design, and diagnostic
interpretation are documented in
[Daily OS evaluation](../knowledge/features/daily_os_next/evaluation.md).

## Sync backlog benchmark

`test/features/sync/benchmark/` times the receive path on a generated backlog:

```sh
fvm flutter test --dart-define=LOTTI_BENCHMARK=1 test/features/sync/benchmark/
```

`BACKLOG_COUNT`, `BACKLOG_RUNS`, `BACKLOG_SHAPE` (`singles` or `bundles`),
`BACKLOG_LATENCY_MS` (what each attachment download waits) and `BACKLOG_PROFILE=1`
(every SQL statement, counted and timed) are environment variables. The clock
starts with the queue full and stops when the last row is settled: Matrix sync,
decryption and the user-activity gate are outside it. Runs print a digest of the
final state, so two versions of the code can be compared for the same result as
well as for speed. The time is mostly fsyncs, so alternate old and new code on the
same machine rather than comparing with a number from another day.

It waits in real time on purpose, against the usual rule for tests (a download's latency, a ticker that finds stalls): it measures the wall clock, so
fake time would measure nothing. It is skipped without the define, and nothing in
CI depends on it. What must not regress is asserted by count instead, in
`sync_sequence_receiver_test.dart`.

## An animation ends strictly *after* its duration

`AnimationController` reports `completed` only once the elapsed time is
*greater than* the duration, and the first tick after `forward()` lands on the
next pumped frame with zero elapsed. So `pump(duration)` right after the trigger
leaves the value at its end but the status still `forward`: `onEnd`-style
callbacks, `whenComplete` futures and status listeners have not fired, and a
`SizeFadeCollapse(onCollapsed:)` owner has not dropped its subtree. Pump the
start frame, then the duration, then a little past it — or sample in small steps
until the state you are waiting for appears, and assert you saw it.

## A focus change lands a frame late; a pulsing placeholder never settles

`FocusNode.requestFocus()` applies in a microtask, and the listeners that
rebuild on it (`ListenableBuilder(listenable: focusNode)`) mark their element
dirty only then — so after `requestFocus()` the first `pump()` shows the old
frame and the second shows the focused one. Pump twice before asserting on
anything focus-driven (the check-in composer's field border, its keyboard bar).

A widget that breathes for as long as a state lasts — the transcript skeleton,
the running briefing's spinner, a `DesignSystemButton` wearing `isLoading` —
keeps an `AnimationController` repeating, so `pumpAndSettle()` times out on
it. Pump by hand through such a phase (`pump(const Duration(milliseconds:
100))` a few times) and settle only once it has ended.

## Layout tests must not depend on the test font

A layout test that hard-codes "this width is too narrow for both buttons"
holds for one font only. Run alone, text is measured in the default test
font, whose glyphs are wide. Under the test optimizer many files share an
isolate, and a file that loaded real fonts leaves them loaded, so the same
labels come out narrower and the row that was meant to wrap fits. The
failure then shows on one CI shard and never locally.

Measure first, then derive the width: pump with room to spare, read the
natural sizes of the children, and pump again with a width worked out from
them (for a wrap: the wider child plus half the other). See
`test/features/speech/ui/widgets/recording_playback_test.dart`.

## Image decoding never completes inside `testWidgets`

`testWidgets` runs the body under FakeAsync, and the engine's completions —
`instantiateImageCodec`, `ImmutableBuffer.fromUint8List`, `Picture.toImage`,
which is what `createTestImage` uses — are delivered by the real event loop,
so a widget test that `await`s one of them hangs until the per-test timeout.
Three consequences:

- Make test images in `setUpAll` (real async) and hand them to the widget —
  `createTestImage()` inside a `testWidgets` body never returns. Flutter's own
  image tests do the same.
- A provider that decodes through the engine (`ThumbHashImage`) resolves only
  in a plain `test()`; in a widget test its frame arrives *after the test has
  ended*, so the stream must tolerate a frame for a disposed completer
  (`ThumbHashStreamCompleter` does; `OneFrameImageStreamCompleter` throws
  "Stream has been disposed", reported as a failure of the test that already
  passed). To drive a picture's frame deterministically, use a controllable
  `ImageProvider` whose future the test completes (see
  `test/widgets/media/thumb_hash_backed_image_test.dart`).
- `tester.runAsync` is the escape hatch when real decoding is the point.
- To assert how a *loaded* picture is laid out or painted, hand the widget
  `ReadyImageProvider` from `test/test_utils/ready_image_provider.dart` with
  a `createTestImage` made in `setUpAll`: key and frame resolve
  synchronously, so the picture is there on the first pump, and it still
  works wrapped in a `ResizeImage` (`event_timeline_test.dart`).
- To exercise an image's `errorBuilder`, hand it `BrokenImageProvider` from
  `test/test_utils/broken_image_provider.dart`: its load fails as a plain
  rejected future, so the fallback renders inside `testWidgets`. An
  `Image.file` of a missing file fails only on the real event loop — give it
  a real IO round-trip with `tester.runAsync` and pump until the fallback
  shows (`entry_detail_header_test.dart`).

The same fake clock stalls `dart:io`: a harness that creates a temp directory,
opens in-memory databases and seeds them — the full-shell recipe in
`integration_test/manual_screenshots_test.dart` — never gets past
`Directory.systemTemp.createTemp` inside a `testWidgets` body. Build it in
`setUp` and dispose it in `tearDown`, both of which run on the real event
loop, and keep only the pumping inside the test.

## Screenshot capture tests

Use `ScreenshotHost` to control OS commands, portal responses and window calls
in `test/utils/screenshots_test.dart`. Registering a `WindowManager` in GetIt
cannot intercept capture's global `windowManager`, and filesystem overrides do
not replace `Process.start` or `Process.run`. Keep the output future open when
testing process timeouts: an already-drained stream misses hangs before exit.
Assert that both subscriptions are cancelled while pipes remain open, and that
a subsequent capture completes; killing a parent need not close a child’s pipes.
Entry-creation tests inject `createScreenshot(capture: ...)` and assert the saved
image, link, category and geolocation request using the real journal database.

### A 3D surface

The test engine has Flutter GPU off, so `flutter_scene` throws *No GPU backend is
installed* and the year in space shows its fallback line. To capture or drive the
real world, call `FlutterScene.ensureInitialized()` in `setUpAll`, let real time
pass with `runAsync` between pumps, and run the scratch test with
`--enable-impeller --enable-flutter-gpu`. It draws in software: right for what is
where, wrong for speed.

## Simulating a platform without a directory watch

`FileWatcherMixin` polls where `FileSystemEntity.isWatchSupported` is false
(iOS) and where `Directory.watch` throws or errors. Play the OS with
`IOOverrides.runZoned(body, fsWatchIsSupported: () => false)` or
`fsWatch: (_, _, _) => throw const FileSystemException(...)` — no seam in
production code, and timers created inside the zone still run on the test's
fake clock (`test/widgets/media/file_watcher_mixin_test.dart`).

## Pages that dock an action bar boot the audio recorder

`TaskActionBar` and `EntryActionBar` watch `audioRecorderControllerProvider`
so their mic can show a recording in progress. The real controller subscribes
to the `record` plugin's amplitude stream, which starts a periodic timer and
calls a platform channel no widget test hosts — the failure reads as pending
timers or a `MissingPluginException` from `_AmplitudeMixin`, after the test
body passed. Every host that renders `TaskDetailsPage`, `EntryDetailsPage` or
`EventDetailPage` (which docks the entry bar too), directly or through a pane
that embeds it (the journal split, the query chat pane, the screenshot
harnesses), therefore overrides the provider with
`StubAudioRecorderController` from `test/helpers/stub_audio_recorder_controller.dart`
on every pump — through the pump helper's `overrides`, or on the
`ProviderContainer` when the page is hosted under an `UncontrolledProviderScope`.

## Platform-channel calls in widgets (e.g. HapticFeedback)

A widget action that `await`s a `SystemChannels.platform` call — `HapticFeedback.lightImpact()`, clipboard, etc. — never resolves under the test binding unless a mock handler is installed, so any follow-up work after the await (a DB write, a `setState`, a navigation) silently never runs and the test fails in a confusing way. Install a handler in `setUp` **and reset it in `tearDown`**, or it leaks into every later test in the same isolate under the optimized runner:

```dart
setUp(() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
});
tearDown(() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, null);
});
```

(Example: `test/features/habits/ui/widgets/habit_completion_card_test.dart`, whose swipe / one-tap-complete paths await a haptic before persisting.)

## `thenThrow` on a `Future`-returning mock does not reject the future

Stubbing a Future-returning method with `thenThrow` throws synchronously at
invocation; it does not return a rejected future. A surrounding `try` can catch
that exception even when production accidentally omits the `await`, so such a
test can miss broken asynchronous error handling. Stub async failures with
`thenAnswer((_) async => throw StateError('x'))`, which rejects the returned
future the way an async implementation does
(`test/features/system_health/state/system_health_controller_test.dart`).

## A whole page does not fit `makeTestableWidget`

`makeTestableWidget` puts its child in a scroll view, so the child gets an
unbounded height. A page with a `Scaffold` then fails layout ("was given an
infinite size") before any expectation runs. Host a full page with
`makeTestableWidget2`, which gives it the surface's bounds
(`test/features/daily_os_next/ui/pages/evening_plan_page_test.dart`).

## `DsSegmentedToggle` lays each label out twice

Each segment holds its label in both weights so the selected one does not
change the segment's width. `find.text(label)` therefore finds two widgets, and
the first is the hidden sizing copy: a tap on it lands on the segment but logs
a hit-test warning. Tap `find.text(label).last`
(`test/features/daily_os_next/ui/widgets/evening_plan_settings_section_test.dart`).

## A one-shot model call is stubbed at `generate`

`generateToolCalls` and its siblings in `one_shot_text_generation.dart` are
extension methods on `CloudInferenceRepository`, which a mock cannot
intercept. Stub `inference.generate(...)` with a stream that carries the tool
call chunk, and verify the arguments there
(`test/features/daily_os_next/state/evening_plan_providers_test.dart`).

## A failing provider reads as loading until its retries run out

Riverpod retries a provider that throws, and reports it as loading while a
retry is pending. A widget test that overrides a provider with
`Future.error(...)` and pumps with `makeTestableWidgetWithScaffold` therefore
never reaches the widget's `error:` branch — and when that branch looks like
the loading one, the test passes against the wrong state. Build such a test
with `makeTestableWidgetWithContainer(..., retry: (_, _) => null)` (dispose
the container in `addTearDown`), and assert something that tells the error
state from the loading one
(`test/features/agents/ui/evolution/widgets/evolution_history_dashboard_test.dart`).

## Semantics handles in widget tests

Dispose a handle from `tester.ensureSemantics()` in a `try/finally` inside the
test body. Flutter verifies that handles are released before `addTearDown`
callbacks run, so registering only `addTearDown(handle.dispose)` is too late.

## Streams & async teardown

`Stream.periodic` cancellation can return an SDK-owned future whose completion
is not driven by a local `FakeAsync.flushMicrotasks()`. Create timers with
`FakeAsync.run` and advance them with `elapse`, but await an explicit stop outside
that zone. For replacement, start inside the fake zone, allow a microtask turn
outside it, then flush the fake continuation and assert completion before
advancing time. See
`test/services/time_service_test.dart`; no wall-clock delay is needed.

The same SDK-owned future swallows two more things inside `fakeAsync`:
`Stream.timeout(...)` never delivers its done event (no timers, no microtasks
left, and still not done), and `await subscription.cancel()` on a controller
without an `onCancel` never resumes. Time a stream out with `StreamIterator`
and `moveNext().timeout(...)` instead, cancel only a stream that did not end on
its own, and give a test's open controller an
`onCancel: () => Future<void>.value()` so the cancel completes in the fake
zone — see `test/features/front_agent/workflow/front_inference_stall_guard_test.dart`.

A broadcast controller's `onCancel` returns void. To test a retry that must
wait for subscription cleanup, stub the stream with `Stream.multi` and return
a test-owned completer's future from each subscription's `onCancel`. Pump
before and after completing it to check when the retry starts. See
`test/features/agents/ui/query/query_audio_controls_test.dart`.

Holding a `StreamController` open across `tester.runAsync(...)` and widget teardown causes a hard-to-debug hang that surfaces as:

```
Bad state: Cannot close sink while adding stream.
Bad state: Cannot add event while adding stream.
```

It happens when the widget's `await for` is still attached to the controller's stream while the test ends and `addTearDown(controller.close)` fires mid-delivery. Avoid it:

- Drive widget streams with a **finite** stream (`Stream.fromIterable([...])`) so the `await for` completes on its own, instead of an open `StreamController` you feed one event at a time.
- If you must use a controller, `await controller.close()` **inside** the test body (before it returns) so the consumer drains before teardown — don't defer the close to `addTearDown`.
- A test that asserts a transient mid-stream UI state ("…while an event is in flight") is inherently racy; assert the settled state after a finite stream completes instead.
- The inverse also hangs: `close()` on a single-subscription controller that was **never listened to** returns a future that never completes, so `addTearDown(controller.close)` stalls the teardown until the test times out. If a shared pump helper creates a controller the widget under test may not consume (e.g. an `items:`-mode variant of a stream widget), discard the future — `addTearDown(() => unawaited(controller.close()))`.

## An autoDispose provider that awaits a stream provider

`dailyOsActualTimeBlocksProvider` awaits `configFlagProvider(...).future`
before it projects. In a test, a bare
`container.read(provider.future)` closes its own subscription the moment
`read` returns; the autoDispose family member is then scheduled for disposal,
and the stream provider it depends on is torn down before its first value
arrives — the failure reads "was disposed during loading state, yet no value
could be emitted". Production never hits this (every surface `ref.watch`es
the lane), so the fix is in the test: hold a live subscription across the
read, the way `readActualBlocks` in
`test/features/daily_os_next/state/actual_time_blocks_provider_test_helpers.dart`
does (`container.listen(...)` + `addTearDown(subscription.close)`, then
`read(.future)`). A `MockJournalDb` with no `watchConfigFlag` stub answers
`false` through its `watchConfigFlags` fallback, so a test that needs the
flag on stubs `watchConfigFlag(enableEventsFlag)` with `Stream.value(true)`.

Such a fallback in `test/mocks/mocks.dart` must answer a constant and never
call another member of the mock: `when` and `verify` record the last mock
call their closure makes, so a fallback that delegates (say,
`journalEntityByIdIncludingDeleted` answering whatever `journalEntityById` is
stubbed to) records the wrong call and breaks every stub of the method — and
it swallows a `thenThrow`, so stub a failure as
`thenAnswer((_) => Future.error(...))`. Code that now reads the stored row
with its deletion (`journalEntityByIdIncludingDeleted`, ADR 0083) is stubbed
on that method directly. A journal enqueue or send reads the stored row, never
a JSON file, so stage its payload as a row: `OutboxServiceTestHarness.stageRow`
for the outbox, a `journalEntityMapForIdsIncludingDeleted` stub for the sender.

For broader test conventions — centralized mocks/fallbacks (`test/mocks/mocks.dart`, `test/helpers/fallbacks.dart`), `setUpTestGetIt()` / `makeTestableWidget()`, the "every test must assert something meaningful" rule, and one-test-file-per-source-file — see the **Testing Guidelines** section of `AGENTS.md`.

## Hover-divider tests: `test_utils/hover_divider_harness.dart`

The settings lists that mix in `HoverDividerIndex` fade the hairlines
bracketing the hovered row. Testing that always needs the same two moves —
drive a real mouse pointer onto a row, then read the divider state back — so
both live in `test/test_utils/hover_divider_harness.dart` rather than being
restated per list.

**Hover needs a real mouse pointer.** `tester.tap` will not fire the row's
`InkWell.onHover`; use `hoverListRow(tester, finder)`, which creates a
`PointerDeviceKind.mouse` gesture and removes it on teardown. `hoverRowAt(tester,
index)` is the same thing addressing the row by render position, for lists whose
rows carry no distinctive text. Both return the gesture so a test can retarget it
onto another row or move it off the list — the enter/leave pairing of a
row-to-row move is exactly what the mixin has to stay robust against, and a fresh
gesture per row would not reproduce it.

For a page on the `DefinitionsListPage` shell, the page's whole obligation is
that its row forwards the `ListRowDivider` it is handed, so one call covers it:
`expectRowFadesDividerOnHover(tester, find.text('Alpha'))`, against a two-row
list. The fade logic itself belongs to the mixin and the shell, each covered by
its own test — don't restate it per page.

For lists that own the index directly (Flags, Maintenance, Matrix sync), assert
against the rows: `listRows(tester)` + `expectFadedRows(rows, {1, 2},
dividerless: {last})`. `expectFadedRows` also asserts `showDivider` never moved,
which is the point of fading via colour: hiding the hairline with `showDivider`
instead would jump the rows below by 1&nbsp;px on hover. `listRowDividerColors(tester)`
is the lower-level read the shell's own tests use — the `Divider` colours inside
the grouped-list card, in render order.

Pass `dividerless` for rows that legitimately draw no hairline (normally the
last one). The mixin still reports a colour for such a row — it is simply
unobservable, so the harness skips asserting on it rather than pinning down
dead state.

**Where the hairlines are siblings of the rows**, not drawn by them — the "Add"
sheet stands standalone `DesignSystemDivider`s between its rows — there is no
`showDivider` to assert on and no `Divider` to read. Use
`designSystemDividerColors(tester)` instead: the `DesignSystemDivider.color`
values in render order, where `null` is an un-faded rule that kept its
decorative token. The layout-stability half that `expectFadedRows` covers for
row-drawn hairlines has to be asserted directly there (the divider count and the
rows' rects must not change across hover).

**Only tappable rows hover at all.** `DesignSystemListItem` fires
`onHoverChanged` only when it has an `onTap`, so a list of non-tappable rows
(the Logging settings switches) has no hover state to test.

## Settings header surface: `test_utils/settings_header_harness.dart`

`settingsHeaderSurface(tester)` reads back the `BoxDecoration` the sliver
`SettingsPageHeader` paints — its background and bottom hairline, the one
theme-dependent value the header paints itself, so the first place a stale
theme shows. Use it in the header's own tests and in any page that hosts the
header and asserts the chrome followed a theme change, rather than hunting for
the `DecoratedBox` by hand: only the helper knows the surface is one.

When such a page drives `MaterialApp.themeMode` from `ThemingController`, pin
`tester.platformDispatcher.platformBrightnessTestValue` to the stored mode
first (and clear it in a teardown). The controller's first frame is always
`ThemeMode.system`, so without the pin the page silently switches theme once
on load — the header goes stale *there*, and a "dark → light" regression test
then passes against the broken code because both sides are light again by the
time it looks.

## Database test layout

`lib/database/database.dart` and `lib/database/sync_db.dart` are shells (constructor + migration ladder) whose query surfaces live in `part` files holding private mixins (`database_task_queries.dart`, `sync_db_outbox.dart`, …). The tests mirror that layout one test file per part file:

- `test/database/database_*_test.dart` mirror `lib/database/database_*.dart`; shared setup (GetIt registrations, mock stubs, fallback values) and entity builders live in `test/database/test_utils.dart`. `database_test.dart` itself only covers the shell's migration path.
- `test/database/sync_db_*_test.dart` mirror `lib/database/sync_db_*.dart`; the shared outbox-row builder and generated-status model live in `test/database/sync_db_test_utils.dart`. Migration coverage (with `_createXxx` DDL seed helpers) lives in `sync_db_migration_test.dart`.
- Watermark behavior (`sync_db_watermarks.dart`) is exercised through the public sequence-log API in `sync_db_sequence_test.dart` rather than a dedicated file — the watermark members are library-private.

When adding a query to one of the mixins, put its tests in the matching mirror file; don't grow a new monolith or split one source file's tests across files.

### Documented exception: `AgentRepository` satellite suites

`test/features/agents/database/` deliberately splits `AgentRepository`'s tests
by sub-domain — `agent_repository_test.dart` (core) plus the
`_change_set_test.dart` / `_evolution_test.dart` / `_soul_test.dart`
satellites. The repository is a single ~1.7k-line class whose consolidated
mirror would exceed 10k lines; the split is a conscious size-management
decision, not an accident. Rules for the satellites:

- a sub-domain's tests live in exactly **one** satellite (never two);
- Glados generator scaffolding lives in the sibling `*_generators.dart`
  helper libraries (no `main()`, so they are not extra test files);
- new sub-domains get a satellite only when the core file would otherwise
  grow past ~8k lines — default to the core file.

### Documented exception: `SyncSequenceLogService` facade suites

`SyncSequenceLogService` is a thin integration facade over the sequence
receiver, sender, backfill, population, and cache collaborators. Its tests keep
the end-to-end facade coverage, but split the former 6k+ line mirror into
responsibility-owned satellites:

- `sync_sequence_log_service_test.dart` — facade wiring, send path, cache, and
  missing-work notification behavior;
- `sync_sequence_log_service_receive_test.dart` — receive-path gap detection
  and generated sequence models;
- `sync_sequence_log_service_backfill_test.dart` — backfill response,
  verification, reset, and retirement behavior;
- `sync_sequence_log_service_population_test.dart` — journal, link, and agent
  population plus read/query behavior;
- `sync_sequence_log_service_covered_clock_test.dart` — covered-vector-clock
  semantics.

Shared generators, deterministic entities, and mock wiring live in
`sync_sequence_log_service_test_helpers.dart`, which has no `main()`. A behavior
belongs in exactly one of the five listed facade suites; collaborator-level
unit coverage continues to live in the collaborator's own mirrored test file.

### Documented exception: `TaskAgentWorkflow` facade suites

`TaskAgentWorkflow` coordinates wake execution across model routing,
persistence, prompt/context assembly, tool dispatch, and task-memory capture.
Its facade coverage is split into responsibility-owned suites:

- `task_agent_workflow_test.dart` — wake execution and the workflow shell;
- `task_agent_workflow_persistence_test.dart` — persisted state,
  conversations, model routing, and turn-finalization behavior;
- `task_agent_workflow_context_test.dart` — prompt and task-context assembly;
- `task_agent_workflow_tools_test.dart` — tool exposure, validation, dispatch,
  and deferred proposals;
- `task_agent_workflow_memory_test.dart` — captured task input and memory
  frontier behavior.

Shared deterministic fixtures and mock wiring live in
`task_agent_workflow_test_helpers.dart`, which has no `main()`. `WakeResult`
keeps its own mirrored coverage in `wake_result_test.dart`. A workflow behavior
belongs in exactly one facade suite; collaborator-level unit coverage remains
in the collaborator's mirrored test file.

### Documented exception: `UnifiedAiInferenceRepository` facade suites

`UnifiedAiInferenceRepository` coordinates prompt selection, multimodal model
execution, streamed tool calls, response persistence, and post-processing. Its
facade coverage is split into responsibility-owned suites:

- `unified_ai_inference_repository_test.dart` — prompt selection, constructor
  and compatibility guards, and JSON extraction;
- `unified_ai_inference_repository_execution_test.dart` — text, image, audio,
  reasoning, usage-attribution, and failure-path execution;
- `unified_ai_inference_repository_post_processing_test.dart` — response-entry
  creation and journal post-processing;
- `unified_ai_inference_repository_concurrency_test.dart` — concurrent entity
  changes and streamed tool-call accumulation;
- `unified_ai_inference_repository_tools_test.dart` — normal tool dispatch,
  checklist batching, and auto-completion;
- `unified_ai_inference_repository_tool_edges_test.dart` — language reruns,
  invalid tool payloads, and recovery paths.

Shared deterministic fixtures, mock wiring, stream builders, and lifecycle
cleanup live in `unified_ai_inference_repository_test_helpers.dart`, which has
no `main()`. A repository behavior belongs in exactly one facade suite;
collaborator-level unit coverage remains in the collaborator's mirrored test
file.

### Documented exception: `MatrixOutboxService` facade suites

`MatrixOutboxService` coordinates enqueue persistence and payload preparation
with the send runner, retry gates, maintenance timers, and subscription-driven
nudges. Its end-to-end facade coverage is split into mutually exclusive suites:

- `outbox_service_test.dart` — constructor requirements, sender delegation,
  disposal, database/login subscription wiring, and facade invariants;
- `outbox_service_enqueue_test.dart` — enqueue dispatch, pending-row merge and
  persistence behavior, notifications, attachments, and inline message types;
- `outbox_service_payload_test.dart` — linked payload preparation, sequence-log
  recording, covered-vector-clock enrichment, and agent payload behavior;
- `outbox_service_send_test.dart` — the mirrored `_OutboxSend` runner, login
  and activity gates, drain/backoff behavior, watchdog, and sent-row pruning.

Shared deterministic collaborators and lifecycle cleanup live in
`outbox_service_test_harness.dart`, which has no `main()`. A facade behavior
belongs in exactly one of these four suites; direct `OutboxEnqueueWriter` and
`OutboxProcessor` unit coverage stays in their own mirrored test files.

### Documented exception: `DayAgentWorkflow` facade suites

`DayAgentWorkflow` coordinates wake resolution, prompt and context assembly,
coordinator behavior, tool dispatch, and durable wake-state persistence across
the focused collaborators in `agents/workflow/`. Its facade coverage is split
into mutually exclusive suites:

- `day_agent_workflow_test.dart` — preconditions, inference setup, and the
  workflow shell;
- `day_agent_workflow_memory_test.dart` — lazy memory recall and durable
  knowledge proposals;
- `day_agent_workflow_coordination_test.dart` — day entries, attention context,
  directives, and coordinator digest behavior;
- `day_agent_workflow_context_test.dart` — chat context, prompt ordering,
  and planning-window behavior;
- `day_agent_workflow_tools_test.dart` — tool exposure, validation, and
  collaborator delegation;
- `day_agent_workflow_persistence_test.dart` — persisted observations,
  scheduled-wake cleanup, and failure accounting; and
- `day_agent_workflow_week_context_test.dart` — week context, summaries, and
  dependency-aware planning context.

Shared deterministic identities, mock wiring, prompt parsing, and conversation
capture live in `day_agent_workflow_test_harness.dart`, which has no `main()`.
A test that needs a chat wake passes `chatContextService: echoPlanChat()` with a
`dayAgentChatMessageToken`: the helper answers one pending message, hands back
the plan the workflow loaded, and scripts the `reply_to_user` a chat turn must
end with.
A facade behavior belongs in exactly one of these seven suites; direct coverage
for `DayAgentContextBuilder`, `DayAgentPersistence`, `DayAgentPromptBuilder`,
`DayAgentStrategy`, and the service collaborators remains in their own mirrored
test files.

### Documented exception: `WakeOrchestrator` facade suites

`WakeOrchestrator` coordinates notification routing, queued drain execution,
manual wakes, persisted throttle state, stale-drain recovery, and content gates
across the focused wake collaborators. Its facade coverage is split into
mutually exclusive suites:

- `wake_orchestrator_test.dart` — subscription registration and routing,
  notification matching, self-notification suppression, and stream lifecycle;
- `wake_orchestrator_drain_test.dart` — drain execution, concurrency, run
  completion events, and pre-wake hooks;
- `wake_orchestrator_manual_wake_test.dart` — manual enqueue behavior, run-key
  counters, and queued-wake cleanup;
- `wake_orchestrator_throttle_test.dart` — persisted throttles, deferred and
  safety-net drains, awaiting-content cache state, and propagated deferral;
- `wake_orchestrator_recovery_test.dart` — stale-drain force resets and
  generation-based bail-out; and
- `wake_orchestrator_content_test.dart` — domain logging, content gates,
  execution-zone state, aborts, and timeouts.

Shared lifecycle wiring and generated property-test models live in
`wake_orchestrator_test_harness.dart`, which has no `main()`. Concise subscription
and job builders plus capture helpers remain in
`wake_orchestrator_test_helpers.dart`, which also has no `main()`. A facade
behavior belongs in exactly one of these six suites; direct coverage for
`WakeQueue`, `WakeRunner`, `WakeThrottleCoordinator`, `WakeSuppressionTracker`,
and `ScheduledWakeManager` remains in each collaborator's mirrored test file.

## Drift routes a query by the zone it is issued in

`db.transaction(() async { ... })` runs its body in a zone, and drift sends any
query issued from that zone — or from a Timer, stream callback or un-awaited
future created inside it — to that transaction's executor. Once the closure
returns and the transaction commits, such a query fails with `Bad state: This
database or transaction runner has already been closed`. No mock reproduces
this, so a regression test for it needs a real in-memory database: open
`AgentDatabase(inMemoryDatabase: true, background: false)`, have the mocked
repository methods issue genuine selects against it, and trigger the code under
test from inside `db.transaction(...)`. The pattern is
`test/features/agents/wake/scheduled_wake_manager_test.dart` ("requestCheck
from inside an agent-database transaction zone").

## Mocktail global-state hygiene

Mocktail stores argument matchers (`any`, `captureAny`) in **process-global**
state between `when`/`verify` registration and the mock invocation that
consumes them. A matcher that is registered but never consumed silently
corrupts the next mock interaction — anywhere in the same isolate. Under
plain `flutter test` every file gets its own isolate, so the damage stays
local; under the repository's test optimizer (CI and `make test` run one isolate
per shard) it can break an unrelated test in a different file, and the victim
depends on the platform-specific bundle order — which is why such failures
appear on one machine/shard and not another.

`test/flutter_test_config.dart` therefore registers a global
`tearDown(resetMocktailState)` that clears this state after every test,
confining any leak to the test that caused it. Registered fallback values
survive the reset by design, and stubs live on mock instances, so
`setUpAll`-created stubs keep working. If you see a stub or `verify` that
matches in isolation but fails in a bundled run, suspect a matcher leak in a
test that ran earlier in the bundle — or the mixin-default pitfall below.

Mocktail's own defaults already satisfy `any()` for every typed collection:
`<Never>[]`, `<Never, Never>{}` and `<Never>{}` are subtypes of any `List<T>`,
`Map<K, V>` and `Set<T>`, so a parameter typed `List<(ChangeSetEntity, int)>`
needs no `registerFallbackValue`. Register one only for a class of its own.

Two shared mocks carry default stubs in their constructors, because the
production code reads them on every path: `MockKeyVerification` answers
`canceled` and `state` (what `keyVerificationOutcome` branches on), and
`MockKeyVerificationRunner` answers `cancelVerification`, because the hosts of
both verification sheets cancel a still-pending ceremony once the sheet
closes. A test asserting on the cancel still `verify`s it — the default stub
counts calls — and a test that taps Cancel models the SDK by flipping
`canceled` to `true` as the stub's side effect, so the host finds nothing
left to cancel.

## GetIt and view state leak across files in a bundle too

`getIt` and the test view (`physicalSize`, `devicePixelRatio`) are shared by
every file the optimizer bundles into a shard, so a `setUp` that registers a
service must clear it again in `tearDown` (`await getIt.reset()` or the
matching `unregister`). `ensureThemingServicesRegistered()` clears its own:
each fallback it adds (`UpdateNotifications`, `SettingsDb`, the loggers) is
unregistered when the calling test, or from `setUpAll` its group, ends —
before that, a fallback left behind by `config_flag_labels_test.dart` broke
`speech_dictionary_repository_test.dart` whenever the two shared a shard. A
view resized in
`setUp` goes back with `view.reset()`, never by writing a size you believe
is the default. The symptom of a leak is a file that passes alone and fails
in CI with `Type X is already registered inside GetIt` or a pixel-shifted
layout, with the victim named and the culprit not.

`imageCache` is shared the same way: an earlier file can leave an image in it
that never loads. Wait for your own image (`precacheImage`, or a listener on
its stream), never for `imageCache.pendingImageCount` to reach zero, which can
hang a whole CI shard. Create a `Completer` you await in `tester.runAsync`
inside that callback, or its future completes on the paused test clock.

The other half of the defence is the victim's: a test whose assertion
depends on layout width — a `DsTieredText` picking a tier, a `Wrap`
folding, a `LayoutBuilder` branch — pins the view itself in its pump helper
(`tester.view..physicalSize = Size(width, h)..devicePixelRatio = 1` with
`addTearDown(tester.view.reset)`), rather than trusting the default it
inherited from whatever ran before. A `MediaQueryData(size:)` override does
not do this: layout measures the view, not the media query.

To find the culprit, reproduce CI's order locally — the shard, the same
`--test-randomize-ordering-seed` the job log prints, and the FVM SDK:

```bash
fvm dart run tool/ci/run_tests.dart --exclude-tags 'glados || performance || eval-live' \
  --total-shards=10 --shard-index=7 --test-randomize-ordering-seed=0 --no-pub
```

Then bisect the files that ran before the victim with a hand-made bundle —
a throwaway `test/.leak_bisect_test.dart` that imports a prefix of them as
`c0…cN` plus the victim and calls each `main` inside a `group`, exactly as
the optimizer does — halving the prefix until one file leaks against the
victim on its own.

## Sync UI tests never import the Matrix SDK

Everything above `lib/features/sync` talks to sync through `SyncService` in
plain types (ADR 0142), so a widget or provider test for a sync page stubs
`outgoingVerifications`, `incomingVerification`, `ownUserId`,
`loginStateChanges` and friends on `MockMatrixService` — never `client`,
`keyVerificationRunner` or a `DeviceKeys`. Build the values with
`test/features/sync/sync_verification_fixtures.dart` (`verificationState`,
`emojiStep`, `doneStep`, `cancelledStep`, `unverifiedPeerDevice`) and assert
on the ceremony id the widget acts with (`cancelVerification('sas-7')`).
Only the runner, gateway and `MatrixService` suites still build SDK
`KeyVerification`s.

## `MockEvent` is also a `SyncEnvelope`

The apply path reads a Room-free `SyncEnvelope` (ADR 0142, step 3) whose
members are named as on the SDK `Event`, so `MockEvent` implements both and the
`prepare(envelope: event)` / `process(envelope: event)` calls across the
processor suites keep their one mock. The one consequence: the combined
`roomId` is a non-nullable `String`, so stub it with a room id or `''`, never
`null` — the SDK's nullable `roomId` cannot be faked through `MockEvent`.

## Attachment downloads in tests: `RecordedAttachmentStack`

The apply path downloads by `AttachmentDescriptor` through a
`SyncAttachmentFetcher`, never through the SDK event it was recorded from.
`test/features/sync/matrix/recorded_attachment_stack.dart` is the attachment
stack as production wires it — an `AttachmentIndex` plus the real
`MatrixAttachmentFetcher` — over the mock events a test records with
`stack.record(event)`, so `downloadAndDecryptAttachment` stubs and
`room.client.database` purge chains keep working on the mock the test built.
Give the processor or loader `stack.index` and `stack.fetcher`. A test whose
processor *recovers* a descriptor through a mocked room passes that room's
`MatrixDescriptorFetcher` as the stack's `fallback`, or wires the production
fetchers directly.

## Stubbing mixin-declared methods: mirror the production call shape

`JournalDb` and `SyncDatabase` get their query members from private mixins in
`part` files (see "Database test layout"). Mocktail mocks of these classes
(`MockJournalDb`, `MockSyncDatabase`) dispatch through compiler-generated
noSuchMethod forwarders, and the forwarders' handling of *omitted optional
parameters with default values* is **not stable for mixin-declared members**:
in a plain `flutter test` run the forwarder fills in the declared default
(`catalogId: 'session'`), but in the repository's optimizer bundle (CI) the same
forwarder can fill `null` instead, because the default values of
mixin-cloned members get lost in modular compilation. Which library is
affected depends on compile order, so the failures are
machine/shard-specific: a stub that "works on my machine" can fail only in
CI, and vice versa.

Consequence: a `when`/`verify` on a mixin-declared method matches reliably
**only if it passes exactly the parameters the production call site passes
and omits exactly what production omits**. Example: the sequence-log service
calls `getMissingEntries(limit:, maxRequestCount:, offset:, minAge:)` and
omits `now`, so the stub must supply matchers for all four passed parameters
and must *not* stub `now`:

```dart
when(
  () => mockDb.getMissingEntries(
    limit: any(named: 'limit'),
    maxRequestCount: any(named: 'maxRequestCount'),
    offset: any(named: 'offset'),
    minAge: any(named: 'minAge'),
  ),
).thenAnswer((_) async => []);
```

A lazy `when(() => mockDb.getMissingEntries(limit: any(named: 'limit')))`
matches under plain `flutter test` (both sides get the same forwarder-filled
defaults) but mismatches in the CI bundle (stub records `offset: null`, the
real call passes `offset: 0`) — the mock then returns `null` and the test
dies with `type 'Null' is not a subtype of type 'Future<…>'`. The same
failure surfaced for `getRatingForTimeEntry(targetId)` stubs that omitted
`catalogId` while `RatingRepository` passes it explicitly.

This only bites for *mixin-declared* members mocked via mocktail; methods
declared directly on a class keep their defaults in all compile modes.
Prefer testing the DB mixins against a real in-memory database
(`test/database/*_test.dart` do this); when a service test must mock the DB,
mirror the call shape exactly.

## Property-Based Tests with Glados

We use [`package:glados`](https://pub.dev/packages/glados) for property-based ("generative") testing of pure logic. Going forward, **any new code with non-trivial pure logic should reach for Glados first** — it explores far more inputs than hand-rolled examples and shrinks failing cases automatically. Reach for Glados when you have:

- Pure functions with structured input (parsers, comparators, encoders, math)
- Algebraic invariants (idempotence, commutativity, associativity, round-trips)
- State machines or queues whose invariants must hold across any input sequence

Glados is a poor fit for UI/widget tests, code that touches real I/O, or anything whose correctness depends on a single concrete fixture.

### Replaying an async property failure

Glados 1.1.7 awaits the property during exploration and shrinking, but calls
it synchronously for the final replay. A reproducible async failure can then
report that the property behaved "undeterministically" with output
`Instance of 'Future<void>'`. For work driven by microtasks or fake timers,
use a synchronous property body with `fakeAsync` and assert after flushing
the result. See the duplicate-pair property in
[`correction_capture_service_test.dart`](features/checklist/services/correction_capture_service_test.dart).

### Tagging is mandatory

Every Glados test **must** carry the `glados` tag so CI can run it on a separate runner from the standard suite:

```dart
import 'package:glados/glados.dart';

Glados(any.myInput, ExploreConfig(numRuns: 120))
    .test('round-trip preserves value', (input) {
  expect(decode(encode(input)), equals(input));
}, tags: 'glados'); //  ← required
```

The `tags` argument is a passthrough to `package:test`'s `test()`. It works the same for `Glados.testWithRandom`, `Glados2`, `Glados3`. The tag is declared in `dart_test.yaml` at the repo root.

### Model-conformance traces

A trace that drives real code through the interleavings of a TLA+ model in
`specs/tla/` is a `part` of the suite of the code it drives, and reuses the
multi-device benches rather than building its own:

- `features/agents/agent_test_device.dart` (`AgentTestDevice`) — one device's
  real in-memory agent database, repository and `AgentSyncService`. Its
  entity receive is the sync processor's own, `resolveReceivedAgentEntity`,
  so reverting a receive fix fails a trace built on it. Pass
  `background: false` under `fakeAsync`; `reboot()` is a process restart over
  the same database. `attachProcessor` wires a real `SyncEventProcessor` to
  the device and `receiveEnvelope` applies a sync message through its
  `process`, so a test of the receive path asserts on the rows the device
  stores, not on which repository method was called
  (`features/sync/matrix/sync_event_processor_agent_handlers_test.dart`).
  Three hooks place a local write inside a receive: `holdNextStoredReadOf`
  parks the read a receive resolves against, `afterNextReadOf` and
  `afterNextEntityWrite` run a write between two of its steps.
  `storedRows()` is everything the device stores, and
  `entitiesWrittenSince(before)` what a receive changed.
- `features/agents/sync/agent_replica_bench.dart` — a network of
  `AgentTestDevice`s that delivers every committed write as its own message,
  in whatever order the trace chooses. A lost delivery is an index marked
  received without being applied; `causallyBefore` is the models' causal
  order, independent of `VectorClock.compare`. `join(host, reads:)` is the
  serialization boundary for a trace whose devices sit in different zones:
  a local stamp is re-read as the writer's components in the receiver's
  zone (a `TZDateTime` in its location), a UTC stamp as it is.
- `features/agents/wake/wake_device_bench.dart` — adds a process per device: a
  real `WakeOrchestrator`, `WakeIntentStore` and `ScheduledWakeManager`, with
  the lease's host lookup and the intent write held until the trace releases
  them, crash as the next process over the same stores.

`MockAgentRepository` answers `getEntityIncludingDeleted` — the read sync
orders versions by — with whatever `getEntity` is stubbed to answer, so a
test about a live row stubs one read; a test about a tombstone stubs
`getEntityIncludingDeleted` itself, and the later stub wins.

Run them under `fakeAsync` with an explicit `settle()` (microtasks plus
`elapse(Duration.zero)`), close the databases in a `finally`, and never order
anything by a random id — Glados replays a failing input and expects the same
result. `specs/tla/README.md` ("From the model to the code") lists each trace
and the mutants it catches.

### Why the tag matters for CI

CI runs two parallel test lanes — a ten-shard standard matrix plus a two-shard Glados matrix — followed by a final Codecov status job gated on both:
- **Unit & Widget Tests** — ten deterministic shards, excluding `glados`, `performance`, and opt-in `eval-live` suites.
- **Glados Property Tests** — two deterministic shards of tagged property tests, with separate coverage.
- **Performance Budgets** — tagged stopwatch tests, scheduled weekly and available through workflow dispatch. Deterministic query-count gates stay in the standard lane.

All lanes use `tool/ci/run_tests.dart`. Shard flags are consumed by this runner
before Flutter starts. It assigns whole files greedily by source size, largest
first, with path tie-breaks, then generates imports only for that shard. The
assignment is deterministic for a checkout and every eligible file belongs to
exactly one shard. Flutter receives no shard flags, avoiding double filtering.
Source size is a balancing heuristic, not a prediction of test duration.
The Glados lane shards the same way, over the suites that can hold a property
test (below): property tests are tagged per test inside mixed suites, so each
shard compiles its part and Flutter's `--tags glados` keeps only the property
tests. The two shards' Glados work is balanced only as far as the source sizes
are.

The runner generates sorted optimized bundles
plus `test/.test_targets.json`. `--bundles=N` (the runner's own flag, never
passed to Flutter) splits a shard's bundled suites over N bundles, balanced by
source size like the shards, and Flutter runs them side by side up to its
`--concurrency`. With one bundle every test of a shard runs in a single isolate,
one after another; on one shard of the standard lane, three bundles took a local
run from 118 to 72 seconds with the same tests passing. CI runs three bundles at
`--concurrency=3`, and the full-suite `make` targets run `TEST_BUNDLES` (six) at
Flutter's default concurrency. Each bundle is a separate isolate, so state a
test leaks reaches fewer neighbours, but a leak's victim can still be in the
same bundle. A suite with library metadata (`@Tags`,
`@Timeout`, `@TestOn`, `@Skip`, and other annotations) runs as a standalone file
so the test runner receives the original metadata. Opting out of optimization
never opts out of execution. The generated files are ignored by Git.
For a shared timeout that does not require isolation, pass a common
`Timeout` to each test (as in `database/labels_performance_test.dart`).
Test-level timeouts survive both standalone and bundled execution without
forcing another compilation.

Before compilation, the runner omits suites whose literal library `@Tags`
match a positive `--exclude-tags` disjunction (for example,
`glados || performance || eval-live`). Other expressions and unknown metadata
are left to Flutter.

A positive `--tags` disjunction prunes the other way: a suite is compiled only
when it, or a file it reaches through relative imports, exports and parts under
`test/`, mentions one of the tags as text. A property test written in a shared
model-conformance bench is reached through the suite that imports or includes
it. The text match is deliberately loose — a mention in a comment keeps a suite
in — because a suite pruned wrongly would silently drop its tests, and it is what
keeps the Glados lane from compiling about 2,400 suites with no property test.
Mixed suites keep running, including the label query-count checks and the
celebration rendering assertions. CI excludes live
model evaluations in every lane; run those explicitly using their env gates.

Codecov merges all ten standard shards and both Glados shards; the final status
job runs after all twelve uploads succeed. The performance lane does not upload
coverage. Every unit/property/performance job uploads its JSON event report and
ordering seed even on failure, and summarizes failures, skips, incomplete tests,
and durations measured from each test's start to completion. The timing tool is
`test/tool/analyze_test_timings.dart`; concurrent completion gaps are not test
durations. The runner logs target-preparation time; the first standard shard
also enables Dart and Flutter verbose timings to distinguish build hooks,
compilation, execution, and coverage collection from suite-loading time.
Native hook outputs are cached, keyed by runner OS/architecture, `.fvmrc`, and both pubspec manifests.
The hooks still validate dependencies and build inputs before reusing outputs.

The weekly run shuffles test order using its recorded workflow run number as the
seed. Workflow dispatch accepts a `seed` to reproduce the order; `0` keeps
declaration order. This changes test ordering, not Glados's generated inputs.

A failure only the weekly run shows is a test that depends on another one
having run first, inside its file or before it in the shard. A file alone
reproduces the first kind: `fvm flutter test <file>
--test-randomize-ordering-seed <seed>`; the second needs the shard command
below. What it came down to each time:

- **A file-level mock whose recorded calls are never cleared.** A mock
  created once in `main` or `setUpAll` collects every test's calls, so a
  `verify(...).called(1)`, a `verifyNever` or `captured.single` sees another
  test's. Clear it in `setUp`: `clearInteractions` keeps the `setUpAll`
  stubs, while `reset` drops them, so use `reset` only for a mock stubbed
  per test, or restub after it. A group that resets a shared mock in its own
  `setUp` drops the file-wide stubs for every test that happens to run after
  it; restore them in the main `setUp` instead (`stubJournalDefaults` in
  `entry_controller_test.dart`).
- **A global a test sets and only `setUp` resets.** The file's last test
  leaves it set for the next file. A rendering debug variable left on
  (`debugRepaintRainbowEnabled`) fails every `testWidgets` after it on the
  framework's end-of-test check; reset such globals in `tearDown` too.
- **The image cache.** An image decoded by an earlier test, or still decoding
  under its fake time, stands in for the next test's. Clear `imageCache` (and
  its live images) in `setUp` and `tearDown`, and decode what a test needs in
  that test: `precacheImage` inside `tester.runAsync`, as
  `pull_request_image_test.dart` does.
- **A counter that is 0 for the first caller.** Assert on what is fixed, not
  on what only the second call makes positive.

### Local commands

Use targeted files during development. These broader targets are for explicitly
requested suite runs. These Make targets exclude opt-in live-model evaluations:

```bash
make test_standard      # excludes glados and performance; resets coverage/
make test_glados        # property tests; resets coverage/
make test_performance   # stopwatch budgets, no coverage
make test_policy_check  # static check for untagged Glados invocations
make coverage_standard  # test_standard + HTML report
make coverage_glados    # test_glados + HTML report
make test               # unit, widget and property tests; excludes performance
```

To reproduce one standard CI shard without replacing an existing coverage report:

```bash
fvm dart run tool/ci/run_tests.dart --exclude-tags 'glados || performance || eval-live' \
  --total-shards=10 --shard-index=0 --bundles=3 --concurrency=3 \
  --test-randomize-ordering-seed=0 --no-pub
```

Replace the shard index and seed with the values from the failing job. No global
Very Good CLI installation is required.

### Picking `numRuns`

`ExploreConfig(numRuns: N)` controls how many random inputs are explored per property. Existing tests range from 24 to 180, most commonly 120, 160, or 180. Pick the smallest number that still surfaces regressions in your domain — every run is CPU time on every CI build. If you find yourself going above 200, ask whether the property is actually generative or whether a few targeted examples would do better.

### Custom generators

Define generators as private extensions on `Any` in the test file:

```dart
extension _AnyMyType on Any {
  Generator<MyType> get myType =>
      AnyUtils(this).choose(MyType.values);
}
```

Combine via `combine2`/`combine3` for tuples, and prefer using existing generators (`any.int`, `any.dateTime`, etc.) over hand-rolled ones.

### Conventions

These conventions are followed across the existing Glados tests. New tests should follow them too unless there's a good reason not to.

**Per-file vs. shared generators.** Default to a per-file private extension (`_AnyMyType on Any`). Lift a generator into `test/test_utils/glados_generators.dart` only when the same shape appears verbatim in three or more files — see the existing `daysInMonth` / `twoDigits` / `fourDigits` helpers there, which are shared across four test files. A shared generator should be small, focused, and orthogonal to any one feature; if it has to grow new parameters every time a caller migrates, it isn't the right abstraction.

**Value-class naming.** A generated value class is named `_GeneratedX` (e.g., `_GeneratedFollowUpScenario`, `_GeneratedAttachmentObservation`). Shape enums use `_GeneratedXShape` or `_GeneratedXKind`. Keep them private (`_`-prefixed) — they exist to feed one file's properties, not to be reused across files.

**Combinator depth.** Glados ships `combine2` through `combine9`. Prefer a single flat `combineN` over nesting two smaller combinators: shrinking works best when each input dimension is its own primitive that the shrinker can reduce independently. If you find yourself packing several flags into one integer to fit a smaller combinator, expand to the larger one instead — the per-flag shrink behavior is worth the extra parameter.

**`toString()` for shrunken-input legibility.** Every generated value class needs a `toString()` that names each input dimension. Glados prints this exact string when a property fails, so the failure message either reads like a debug record or like `Instance of '_GeneratedFooScenario'`. Pair this with `reason: '$scenario'` (or `reason: 'foo for $scenario'`) on the `expect` so shrunk failures land in the test output already labeled.

**`tags: 'glados'` is checked in CI.** `tool/ci/check_test_tags.dart` parses
property-test call sites, including prefixed/generic constructors and
`testWithRandom`, and requires a literal `tags: 'glados'` or a tag list containing
it. Strings in fixtures or assertion bodies do not satisfy the check. Run
`make test_policy_check` before submitting property tests.

**Static vs. generated tests.** A handful of static `test('...', () { ... })` cases per file are useful as worked examples — they make a failure during local hacking land on a one-line concrete assertion rather than inside a 160-input Glados loop. Avoid keeping a static case for every variant the generator already covers; once the property exists, the static version is bloat that grows with the input space.

**Mocks come from `test/mocks/mocks.dart`.** Do not declare `class _MockX extends Mock implements X {}` in a Glados test file when a `MockX` already exists there. The centralized mocks carry sensible default stubs (e.g., `MockEvent.originServerTs` returns a fixed `DateTime`) that one-off inline mocks lose. If a new mock is needed, add it to `test/mocks/mocks.dart` first.

## Mutation testing with `dart_mutant`

When and why to run it is in
[knowledge/conventions/testing.md](../knowledge/conventions/testing.md#mutation-testing);
this is how.

`dart_mutant` cannot be a dev dependency of this package: it needs `analyzer`
14, and `objectbox_generator` and `freezed` pin this package below it. Run it
from a scratch package of its own, pointed at this one with `--dir`. Nothing in
this repository changes, and nothing is installed globally.

```bash
mkdir -p /tmp/dm_tool && cd /tmp/dm_tool
cat > pubspec.yaml <<'EOF'
name: dm_tool
publish_to: none
environment:
  sdk: ^3.8.0
dev_dependencies:
  dart_mutant: any
EOF
# fvm resolves no SDK outside a project: call the pinned SDK's dart directly.
DART=~/fvm/versions/$(jq -r .flutter ~/github/lotti/.fvmrc)/bin/dart
$DART pub get
```

One source file, its mirrored test file found by convention:

```bash
$DART run dart_mutant run --dir ~/github/lotti \
  --report /tmp/dm_reports/foo.json lib/features/foo/foo.dart \
  -- fvm flutter test --no-pub
```

The run prints each survivor as `file:line:column / mutator / original →
replacement`, and the report is mutation-testing-elements JSON (`--html` adds a
page). For a source whose behaviour is tested in another file, or several
sources at once, pass a plan instead of the file:

```json
{"version": 1, "targets": [
  {"file": "lib/features/sync/matrix/sync_event_processor_agent_reconciliation.dart",
   "tests": ["test/features/sync/matrix/sync_event_processor_agent_handlers_test.dart"]}
]}
```

- Mutants are built into copies under `.dart_tool/dart_mutant/work`; your files
  are not written. Delete that directory afterwards.
- A result is reused while the file, its tests and the command are unchanged;
  `--force` runs every mutant again.
- `--jobs` defaults to a quarter of the processors, at most four. Do not start a
  second `flutter test` in the same checkout meanwhile (the shader race above).

**Showing each test of a suite can fail.** Run with `--one-by-one` and a test
command of your own: `dart_mutant` appends `--fail-fast --timeout 10s` and the
test files to it. A wrapper that drops `--fail-fast`, runs
`fvm flutter test --no-pub --reporter json` on the rest, and appends the names of
the failing tests to a log gives, per mutant, every test it broke. A test that
appears under no mutant of the code it covers cannot fail; widen the plan to the
sources it does exercise before concluding so.

## Fake Time Policy

All tests in this codebase must use **deterministic time control** instead of real waits. This ensures:
- Fast test execution
- Deterministic behavior
- No flakiness from timing issues

### Rules

1. **Unit/Service Tests**: Use `fakeAsync` from `package:fake_async/fake_async.dart`
2. **Widget Tests**: Use `tester.pump(duration)` and `tester.pumpAndSettle()`
3. **Never use**:
   - `await Future.delayed(duration)` in tests
   - `sleep()` in tests
   - Real `Timer` instances in tests
4. **Exception**: Tests validating real I/O (network, file system, OS integration) may use real time when necessary
5. **Exception**: `integration_test/tutorial/` is a video driver, not a CI verification suite — it paces the real app at human speed for screen recording (see `tools/tutorial_videos/README.md`) and intentionally uses wall-clock `Stopwatch` + live pumps. These files are tagged `tutorial-video` (see `dart_test.yaml`) and `make integration_test` runs with `--exclude-tags tutorial-video`, so they never run under plain `flutter test` (no window, and they require `LOTTI_TUTORIAL_MANIFEST`/`LOTTI_TUTORIAL_TIMELINE` env vars). They run only via `fvm flutter drive`, driven by the `tools/tutorial_videos` workbench or the `tutorial-videos` skill.
6. **Exception**: tests tagged `eval-live` (`test/features/ai/eval/`, `test/features/daily_os_next/eval/`, `test/features/agents/eval/`, and the live checks that sit beside the service they drive — `test/features/agents/memory/observation_digest_eval_live_test.dart`, `test/features/agents/service/agent_log_summarizer_eval_live_test.dart`) call a real inference provider and are skipped unless explicitly enabled via their `LOTTI_*_LIVE=1` env gate. They use the real clock deliberately — e.g. `day_planning_eval_live_test.dart` runs its same-day scenarios under a clock anchored to their start hour so the same-day "blocks must not start before current time" persist guard interacts with a real model's proposed times, which is the behavior under eval (see item 7 for why that clock moves rather than being frozen).

7. **Exception**: the day-planning eval matrix runner
   (`test/features/daily_os_next/eval/framework/eval_runner.dart`) anchors
   same-day scenarios with `withClock` and a **moving** clock
   (`Clock(() => anchoredAt.add(stopwatch.elapsed))`), not `Clock.fixed`. The
   plan date has to be the clock's local day or the advertised start and
   the clock-bounded budget are inert and the scenario silently stops testing
   a late start — but the pipeline's job-await soft cap is itself a `clock.now()`
   deadline, so a frozen clock would turn a hung run into an infinite wait
   instead of a diagnostic. Wall-clock `Stopwatch` is also what measures run
   latency there, which is the thing under observation.

### `fakeAsync` does not fake real file I/O

`fakeAsync` only intercepts `Timer` and the synchronous microtask queue — it
does **not** fake `dart:io` callbacks (file reads/writes go through the real
event loop). A test that drives cancellation/timeout timers via
`async.elapse()`/`async.flushMicrotasks()` while depending on a real
file-backed repository (e.g. `DayProcessingOutboxRepository` constructed with
a real `rootDirectory`) will hang or silently never observe the file I/O's
result, because the real I/O never gets a chance to complete inside the fake
clock's synchronous world. If a class under test needs both fakeAsync-driven
timers *and* a normally file-backed collaborator, mock the collaborator (its
methods resolve via plain `Future`s/microtasks, which fakeAsync handles fine)
instead of wiring the real implementation — see
`test/features/daily_os_next/logic/real_day_agent_test.dart`'s
`_FakeOutboxState` (a `MockDayProcessingOutboxRepository` backed by an
in-memory map) for the pattern. Real-repository integration behavior (enqueue
coalescing, claim/lease, retry backoff) still belongs in that repository's own
test file, exercised with plain `async`/`await`, not fakeAsync.

### Build what fakeAsync drives inside the fake zone

A future keeps the zone it was created in. An object built in `setUp` — outside
`fakeAsync` — that holds a future and chains work onto it (a send queue started
as `Future<void>.value()` and extended with `.then`) schedules those callbacks
in the real zone, and `async.flushMicrotasks()` never runs them: the test sees
nothing sent, though the same code works in the app, where there is one zone.
Construct such objects inside the `fakeAsync` body, behind a small helper when
several tests share the setup — see the `coordinated` helper in
`test/features/agents/wake/wake_orchestrator_drain_test.dart`.

## Retry & Timeout Testing

### Helpers

Two helper utilities simplify testing retry/timeout scenarios:

#### For Unit/Service Tests: `retry_fake_time.dart`

```dart
import 'package:fake_async/fake_async.dart';
import '../test_utils/retry_fake_time.dart';

test('handles timeout with retries', () {
  fakeAsync((async) {
    // Build a plan: 3 attempts, 10s timeout each, 2s exponential backoff
    final plan = buildRetryBackoffPlan(
      maxRetries: 3,
      timeout: const Duration(seconds: 10),
      baseDelay: const Duration(seconds: 2),
      epsilon: const Duration(seconds: 1),
    );

    // Start operation that will timeout and retry
    sut.startWithRetries();
    async.flushMicrotasks();

    // Elapse all retry attempts deterministically
    async.elapseRetryPlan(plan);

    // Assert final state after all retries exhausted
    expect(sut.didExhaustRetries, isTrue);
  });
});
```

#### For Widget Tests: `pump_retry_time.dart`

```dart
import '../test_utils/pump_retry_time.dart';

testWidgets('handles timeout with retries', (tester) async {
  // Build a plan: 3 attempts, 10s timeout each, 2s exponential backoff
  final plan = buildRetryBackoffPumpPlan(
    maxRetries: 3,
    timeout: const Duration(seconds: 10),
    baseDelay: const Duration(seconds: 2),
    epsilon: const Duration(seconds: 1),
  );

  await pumpWidgetUnderTest(tester);

  // Advance virtual time through all retry attempts
  await tester.pumpRetryPlan(plan);

  expect(find.text('Failed after retries'), findsOneWidget);
});
```

### How Retry Plans Work

A retry plan calculates the total time needed to trigger all retry attempts:

**For each attempt** (1 to maxRetries):
1. Elapse `timeout + epsilon` to trigger timeout
2. If not the last attempt and `baseDelay > 0`: elapse `baseDelay * 2^(attempt-1)` for exponential backoff

**Example**: 3 retries, 10s timeout, 2s base delay
- Attempt 1: 11s (timeout + epsilon)
- Backoff 1: 2s (2 * 2^0)
- Attempt 2: 11s
- Backoff 2: 4s (2 * 2^1)
- Attempt 3: 11s
- **Total: 39s of virtual time**

The `epsilon` (default 1ms) ensures the timeout boundary is crossed deterministically.
In some cases (e.g., coarse timeouts or to simplify mental math), using a larger
epsilon such as `Duration(seconds: 1)` is fine, but the helper defaults to
`Duration(milliseconds: 1)`.

### When to Use Retry Helpers

**Use retry helpers when**:
- Testing code that implements timeout + retry logic
- Multiple sequential timeouts need to fire
- Exponential backoff is involved
- You want to make retry behavior explicit in tests

**Don't use retry helpers when**:
- Testing a single timeout (just use `async.elapse(timeout + epsilon)`)
- No retry logic exists
- Testing debounce/throttle (use simple elapse instead)

## Common Patterns

### Single Timeout

```dart
test('times out after 5 seconds', () {
  fakeAsync((async) {
    sut.start();
    async.flushMicrotasks();

    // Elapse slightly past timeout
    async.elapse(const Duration(seconds: 5, milliseconds: 1));
    async.flushMicrotasks();

    expect(sut.timedOut, isTrue);
  });
});
```

### Debounce/Throttle

```dart
test('debounces events with 120ms window', () {
  fakeAsync((async) {
    sut.addEvent('a');
    sut.addEvent('b');
    sut.addEvent('c');
    async.flushMicrotasks();

    // Elapse past debounce window
    async.elapse(const Duration(milliseconds: 121));
    async.flushMicrotasks();

    expect(sut.processedEvents, ['c']); // Only last event
  });
});
```

### Replacing Duration.zero Yields

```dart
// Before
await Future.delayed(Duration.zero);

// After (unit tests)
async.flushMicrotasks();

// After (widget tests)
await tester.pump();
```

### Periodic Timers

```dart
test('periodic timer fires 3 times', () {
  fakeAsync((async) {
    sut.startPeriodicTask(interval: const Duration(seconds: 10));
    async.flushMicrotasks();

    // Advance through 3 periods
    for (var i = 0; i < 3; i++) {
      async.elapse(const Duration(seconds: 10));
      async.flushMicrotasks();
    }

    expect(sut.taskExecutionCount, 3);
  });
});
```

## Debugging Fake Time Tests

### Test Hangs

If a test hangs under `fakeAsync`:
- Check for infinite loops that don't involve timers
- Ensure all async operations eventually complete
- Add bounded retries/timeouts in the code under test

### Assertions Fail Too Early

If assertions fire before expected:
- Add `async.flushMicrotasks()` after starting operations
- Ensure you've elapsed enough time
- Check timer/microtask scheduling order

### Timing-Sensitive Assertion Failures

If tests work with real time but fail with fake time:
- Code may schedule work in unexpected order
- Add strategic `flushMicrotasks()` calls
- Use state-based assertions instead of counting intermediate events

## Design-Review Screenshots from Widget Tests

Two ways to turn a widget test into a real-looking PNG, depending on whether
the capture is a one-off or a permanent fixture.

### On-demand "show me X in the app" — `app-screenshots` skill + harness

For quick previews (a modal on phone vs desktop, a UI change before review),
use the reusable harness `test/test_utils/screenshot_harness.dart` via the
`app-screenshots` skill. You write a **throwaway** `test/_scratch_capture_test.dart`
that calls `captureInApp(...)`, run it with `flutter test --update-goldens`,
view/share the PNGs (written to the gitignored `test/screenshots/`), then
delete the throwaway test. The harness:

- `loadAppFonts()` loads every bundled font (app families + Material/Cupertino
  icon fonts + icon-font packages) from `FontManifest.json` via `rootBundle` —
  no hardcoded SDK paths, no tofu icons. This works under
  `flutter test --update-goldens`.
- `screenshotTheme()` is the production `withOverrides` theme with `Inter`
  applied to the Material text themes.
- `captureInApp()` sizes `tester.view`, pumps the surface in the app shell,
  runs an optional `interaction`, and captures `find.byType(MaterialApp)` (so
  overlays/modals are included) via `matchesGoldenFile`.

Because the capture test is ephemeral and run standalone, the process-wide
`FontLoader` caveat below does not affect the committed suite — but **never
commit a capture test or `test/screenshots/`** (both are gitignored anyway).

### Committed per-feature harnesses

When a feature wants a reproducible, checked-in capture harness — see
`test/features/insights/ui/time_analysis_screenshots_test.dart` for the
canonical example — **it must be opt-in** (env-gated, e.g.
`LOTTI_SCREENSHOT_DIR`): `FontLoader` registers fonts process-wide with no
unload, and under the repository's single-isolate optimizer that silently
changes text metrics — and therefore intrinsic widths — for every test
that runs afterwards. The three ingredients:

A handful of non-capture tests load the real fonts too, and legitimately:
`modal_title_fit_test.dart`, `linked_tasks_widget_test.dart` and the
`AddDeviceModal viewport fit` group all assert geometry, and the test font is
far wider than Inter — measured against it they describe a layout that does not
ship. Because that loading is process-wide and permanent, the rule for everyone
else follows: **a test that asserts width-driven layout pins the fonts itself**
(`setUpAll(loadAppFonts)`), so it reads the same whether or not one of those
files ran first. Tuning a break point against whichever font the bundle order
happened to leave behind is how `daily_os_next`'s header tests came to pass
locally and fail in the release lane.

1. **Real fonts.** Tests render the blocky FlutterTest font by default.
   Load the bundled families with `FontLoader` in `setUpAll`, reading the
   bytes straight from the repo files (`assets/fonts/...`) — `rootBundle`
   cannot load them in unit tests. MaterialIcons comes from the Flutter
   SDK (`$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/`, falling back
   to `.fvm/flutter_sdk`), otherwise icons render as tofu boxes.
2. **Desktop surface.** `tester.view.physicalSize`/`devicePixelRatio` set
   the real render surface; `MediaQueryData` alone does NOT resize the
   viewport (lazy lists won't build below the 800×600 default fold).
3. **Capture.** Wrap the tree in a keyed `RepaintBoundary`, then inside
   `tester.runAsync`: `boundary.toImage` → `toByteData(png)` → write to
   `screenshots/` (gitignored).

Charts gotcha: fl_chart animates data swaps implicitly (~150ms). Pump past
the animation (`tester.pump(const Duration(milliseconds: 600))`) after any
tap that changes chart data, or captures show mid-lerp frames.

### Automated manual screenshot catalog

Permanent manual media is a stricter use of the committed per-feature
harnesses. The source test stays in `lotti`; every generated image is staged
under the gitignored `build/manual_capture/` and `build/manual_media/`
directories and published from CI to the Cloudflare R2 bucket. Never add
generated manual PNGs or WebPs to this application repository.

Run the current catalog from the repository root:

```bash
make manual_screenshots                          # every registered locale
make manual_screenshots_shard MANUAL_LOCALE=de   # just one, as CI does
```

Prefer the single-locale form while iterating: the full catalog is eleven
locales at roughly twelve minutes each, which is why CI fans the locales out
across parallel jobs rather than looping — and why it does so nightly rather
than per push.

**Do not assume a green English run means the capture is healthy.** English is
the fallback every other locale degrades to, so a rendering that only breaks
once a translation is involved passes there — locale-specific quotation marks
have already slipped through exactly this way. No pull request lane runs the
capture, so before merging a change to a captured surface, run **German**
locally (`make manual_screenshots_shard MANUAL_LOCALE=de`); otherwise the
next release tag is the first to notice.

The case contract lives in `docs-site/metadata/screenshot-cases.json`. Each
case must name a deterministic source test and provide all four inputs:
mobile-light, mobile-dark, desktop-light, and desktop-dark. The build converts
those PNGs to canonical WebP paths under
`build/manual_media/<version>/<case-id>/` and writes a manifest with
dimensions, byte sizes, SHA-256 checksums, source test, and Lotti commit.

The Flutter source test must still make meaningful UI assertions before it
captures. The media manifest validates the artifact contract; it does not
replace behavior assertions or visual review.

Fragment-shader captures have two additional requirements, enforced by the
shared `test/features/daily_os_next/screenshot_harness.dart` helper:

- Runtime fragment programs must be awaited inside the active `testWidgets`
  render context before rasterization. Until its program has loaded, the
  thinking line draws nothing, so capturing the first `FutureBuilder` frame
  records an empty strip instead of the production imagery.
- `AiStateShaderProgramCache` scopes memoized programs to the active
  `testWidgets` zone. A `FragmentProgram` belongs to one `flutter_tester`
  render context; sharing one across test cases can hang
  `RenderRepaintBoundary.toImage`.

`captureScreenshot` rejects any tree with an `AiThinkingLineShader` whose
program has not loaded. Manual media must show the same bundled runtime
effects as the app.

`loadScreenshotFonts` also registers the Linux runner's Noto Color Emoji face.
Without that explicit registration, device-verification SAS rows render
literal `NO GLYPH` boxes even though production devices resolve the same emoji
through their platform font fallback.

## Migration Status

This codebase is in the process of migrating all tests to fake time. See:
- `docs/implementation_plans/2025-11-01_tests_fake_async_migration.md` - Full migration plan
- The historical plan is not a current completion checklist; inspect the tests you touch for remaining real waits.
- In Progress: Additional service/controller tests

## Further Reading

- [fake_async package](https://pub.dev/packages/fake_async)
- [Flutter testing guide](https://docs.flutter.dev/cookbook/testing)
- Migration plan: `docs/implementation_plans/2025-11-01_tests_fake_async_migration.md`

## Rows inside a `ReorderableListView` merge their semantics

`ReorderableListView` wraps every item in `MergeSemantics` (that is how its
"move up / move down" custom actions work), so a `Semantics(label:)` on a
drag handle or a per-row button is folded into one node whose label is not
what you wrote — `find.bySemanticsLabel` will not find it. Give the handle a
`Tooltip` and assert with `find.byTooltip` instead (that is also the hover
text a pointer user gets). Example: `measurable_choices_editor.dart` and its
test.

## Re-pumping the same host widget keeps its `State`

A test helper that pumps `_Host(initial: …)` twice with different data gets
the *first* list both times: the same widget type in the same slot reuses its
`State`, and a `late` field seeded from `widget.initial` is not re-run. Give
the host a fresh `key: UniqueKey()` per pump (see
`measurable_choices_editor_test.dart`), or drive the change through the
host's own state.

## Persistence integration checks

`integration_test/home_integration_test.dart` boots the shared real-service app
harness with an empty temporary file-backed journal. It creates a note through
the UI, saves text, reads it through a second SQLite connection, and reopens the
editor to check the persisted content. It never opens a personal profile.

The Matrix workflow runs `integration_test/run_resilience_tests.sh` weekly and
on workflow dispatch, using disposable accounts in the Docker homeserver and
Toxiproxy. Account provisioning failures stop the script. Its JSON report is
retained even if a resilience scenario fails.
