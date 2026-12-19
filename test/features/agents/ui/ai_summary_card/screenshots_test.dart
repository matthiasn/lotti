/// Deterministic design-review captures for the task-agent summary card.
///
/// The same interaction states are rendered at desktop and phone widths
/// in dark and light mode. This matrix is intentionally reused for baseline,
/// iteration, and final captures so expert-panel comparisons judge the same
/// content, viewport, and state every time.
///
/// Beyond the core matrix it also renders the states that stress the card's
/// lower half: the narrowest supported phone, German at large text scale, and
/// the header hover — driven with a real mouse pointer, because `tester.tap`
/// never fires `InkWell.onHover` — and the card with the companion beside the
/// summary (`enable_companion`).
///
/// A social clip names its story in `LOTTI_CLIP_STORY` (see
/// `tools/social_clips`): the summary and the agent's name are then shown in
/// the clip's words, and one more capture shows the stage her bust opens.
/// With `LOTTI_CLIP_SPEECH` naming what the clip has her read there (the
/// tool writes that file), she is drawn reading it, picture by picture.
///
/// PNGs are written to `LOTTI_SCREENSHOT_DIR`. When only
/// `LOTTI_CAPTURE_SCREENSHOTS=true` is set, they are written to
/// `screenshots/task_agent_card`. Point `LOTTI_SCREENSHOT_DIR` at a fresh
/// directory per review round so a panel agent cannot read stale pixels. Run
/// with:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-task-agent-card-screenshots/round1 \
///   fvm flutter test \
///   test/features/agents/ui/ai_summary_card/screenshots_test.dart
/// ```
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/animation/text_lip_sync.dart';
import 'package:lotti/features/companion/model/mouth_shape.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/model/read_along_passage.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/clip_story.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../test_data/entity_factories.dart';
import 'test_bench.dart';

const _subdir = 'task_agent_card';

/// The agent's name, in a clip's own words when a clip tells its story.
final String _agentName = clipStoryText('Task Laura');
final _now = DateTime(2026, 7, 16, 21);

// Production centers task content in a 760px column with 15px horizontal
// insets (`TaskDetailsPage`), leaving a 730px card. Keep desktop captures at
// that real rendered width instead of stretching the card across the whole
// screenshot device and creating layout artifacts users never see.
const _desktopCardWidth = 730.0;

/// The narrowest phone the card still has to work on. Below `mini` (375) this
/// is where the freshness word and its trigger genuinely run out of room.
///
/// Width is the only layout-relevant dimension; the viewport is deliberately
/// taller than any real 320px handset because a capture clipped mid-footer
/// gives a review panel nothing to judge. Real phones scroll — reviewers
/// cannot.
const _narrowDevice = ScreenshotDevice('narrow', Size(320, 1120), 2);

const _summary =
    'New task created from audio dictation about making task agent auto-wake '
    'optional to reduce token consumption. Eight checklist items cover the '
    'redesign workflow from implementation to PR merge. Active phase: '
    'Planning and design.';

/// The live setup: a realistically long model/publisher/provider identity, so
/// the footer's identity row is measured against the strings users actually
/// see rather than a short test stub.
final _thinkingProvider = AiConfigInferenceProvider(
  id: 'provider-melious',
  baseUrl: 'https://example.invalid',
  apiKey: 'test-key',
  name: 'Melious.ai',
  createdAt: _now,
  inferenceProviderType: InferenceProviderType.melious,
);

final _thinkingModel = AiConfigModel(
  id: 'model-qwen-35-plus',
  name: 'Qwen 3.5 Plus',
  providerModelId: 'qwen3.5-plus',
  inferenceProviderId: _thinkingProvider.id,
  createdAt: _now,
  inputModalities: const [Modality.text],
  outputModalities: const [Modality.text],
  isReasoningModel: true,
  publisher: 'Alibaba',
);

final _resolvedSetup = ResolvedAgentSetup(
  status: AgentSetupResolutionStatus.resolved,
  profile: ResolvedProfile(
    thinkingModelId: _thinkingModel.providerModelId,
    thinkingProvider: _thinkingProvider,
    thinkingModel: _thinkingModel,
  ),
  source: AgentSetupResolutionSource.baseProfile,
);

/// Which interaction state the capture renders.
enum _Mode { manual, scheduled, running, proposals }

/// Which element the mouse rests on, if any.
enum _Hover { none, header }

AgentTemplateEntity _template() => AgentDomainEntity.agentTemplate(
  id: 'template-laura',
  agentId: 'template-laura',
  displayName: _agentName,
  kind: AgentTemplateKind.taskAgent,
  modelId: 'qwen-3.5-397b-a17b',
  categoryIds: const {},
  createdAt: _now,
  updatedAt: _now,
  vectorClock: null,
) as AgentTemplateEntity;

AgentReportEntity _report({String summary = _summary}) => makeTestReport(
  createdAt: _now.subtract(const Duration(minutes: 4)),
  tldr: summary,
  content:
      '$summary\n\n## Current focus\n\n'
      'The agent is coordinating implementation, documentation, review, and '
      'release preparation.',
  provenance: ReportInferenceProvenance(
    runKey: 'run-baseline',
    threadId: 'thread-baseline',
    executor: InferenceRouteSnapshot.fromResolvedProfile(
      _resolvedSetup.profile!,
    ),
    finalContentAuthor: ReportContentAuthor.executor,
  ).toReportMap(),
);

UnifiedSuggestionList _suggestions({bool withOpen = false}) =>
    UnifiedSuggestionList(
      open: withOpen
          ? [
              makePending(
                id: 'p-timer',
                toolName: 'set_running_timer_text',
                humanSummary:
                    'running timer text: "Continuing card polish — focusing '
                    'on proposal rows after the footer restructure."',
              ),
              makePending(
                id: 'p-check',
                toolName: 'add_checklist_item',
                humanSummary:
                    'Add: "Re-rate the card with the expert panel after the '
                    'proposal-row polish."',
              ),
            ]
          : const [],
      activity: [
        for (var index = 0; index < 11; index++)
          makeLedgerEntry(
            id: 'history-$index',
            status: index.isEven
                ? ChangeItemStatus.confirmed
                : ChangeItemStatus.rejected,
          ),
      ],
      agentName: _agentName,
    );

/// What a clip has her read on her stage, from the file `tools/social_clips`
/// writes beside its screens: how many pictures to draw and how fast, when
/// she speaks, and the mouth shapes of the clip's own voice.
class _ClipSpeech implements MouthTrack {
  new({
    required this.frames,
    required this.fps,
    required this.count,
    required this.speaking,
    required this.shapes,
  });

  /// Null when no clip asks for her to speak.
  static _ClipSpeech? fromEnvironment() {
    final path = Platform.environment['LOTTI_CLIP_SPEECH'];
    if (path == null) return null;
    final json = jsonDecode(File(path).readAsStringSync()) as Map;
    Duration seconds(Object? value) =>
        Duration(microseconds: ((value! as num) * 1000000).round());
    return _ClipSpeech(
      frames: json['frames'] as String,
      fps: json['fps'] as int,
      count: json['count'] as int,
      speaking: [
        for (final span in json['speaking'] as List)
          (
            from: seconds((span as List)[0]),
            until: seconds(span[1]),
          ),
      ],
      shapes: [
        for (final viseme in json['visemes'] as List)
          (
            at: seconds((viseme as Map)['t']),
            shape: Viseme.values
                .byName((viseme['shape'] as String).toLowerCase())
                .shape,
          ),
      ],
    );
  }

  /// The folder the pictures go to.
  final String frames;
  final int fps;
  final int count;
  final List<({Duration from, Duration until})> speaking;
  final List<({Duration at, MouthShape shape})> shapes;

  /// How long one shape takes to become the next.
  static const _blend = Duration(milliseconds: 60);

  /// When the speech [now] falls in began, or null between speeches.
  Duration? speakingFrom(Duration now) {
    for (final span in speaking) {
      if (now >= span.from && now < span.until) return span.from;
    }
    return null;
  }

  @override
  Duration get length => Duration(microseconds: count * 1000000 ~/ fps);

  @override
  MouthShape mouthAt(Duration position) {
    var index = -1;
    while (index + 1 < shapes.length && shapes[index + 1].at <= position) {
      index++;
    }
    if (index < 0) return Viseme.x.shape;
    final before = index == 0 ? Viseme.x.shape : shapes[index - 1].shape;
    final into =
        (position - shapes[index].at).inMicroseconds / _blend.inMicroseconds;
    return before.blend(shapes[index].shape, into.clamp(0, 1));
  }

  @override
  double loudnessAt(Duration position) =>
      speakingFrom(position) == null ? 0 : 0.6;

  @override
  Duration? timeOf(int offset) => null;
}

/// The player as a clip drives it: speaking what it is told to, at the
/// moment it is told, with no voice and no file.
class _ClipPlayback extends TtsPlaybackController {
  @override
  TtsPlaybackState build() => const TtsPlaybackState();

  /// Speaks [text] for [sourceId], the playhead [at] the clip's own time of
  /// a take [length] long, so the play button's ring fills as the clip runs.
  void say(
    String sourceId,
    String text, {
    required Duration at,
    required Duration length,
  }) {
    state = TtsPlaybackState(
      status: TtsPlaybackStatus.playing,
      sourceId: sourceId,
      position: at,
      duration: length,
      clip: (path: 'clip.wav', text: text),
    );
  }

  /// Says nothing.
  void rest() {
    if (state.status != TtsPlaybackStatus.idle) {
      state = const TtsPlaybackState();
    }
  }

  @override
  Future<void> prepare({
    required String sourceId,
    required String text,
    required Future<bool> Function() canPrepare,
    String language = kDefaultTtsLanguage,
    TtsCloudRoute? cloudRoute,
  }) async {}

  @override
  void discardPrepared({String? sourceId}) {}

  @override
  Future<void> stop({String? sourceId}) async => rest();
}

/// Rests a real mouse pointer on [target] and lets the ink overlay settle.
/// A synthetic tap does not produce a hover state — only a
/// [PointerDeviceKind.mouse] gesture does.
Future<void> _hoverOver(WidgetTester tester, Finder target) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(target));
  await settleFrames(tester, 6);
}

Future<void> _capture(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
  required _Mode mode,
  _Hover hover = _Hover.none,
  Locale? locale,
  TextScaler textScaler = TextScaler.noScaling,
  bool companion = false,
  bool expanded = false,
  bool stage = false,
  bool playing = false,
  bool unmetRequest = false,
  String summary = _summary,
  String? nameSuffix,
  _ClipSpeech? speech,
}) async {
  // A clip's story rewords the summary, as it does the agent's name.
  final shown = clipStoryText(summary);
  // The toggle and entrance widgets are stateful. Explicitly unmount the
  // previous fixture before applying the next viewport so sequential matrix
  // captures cannot retain a prior visual state in the shared test binding.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  applyScreenshotDevice(tester, device);
  final isDesktop = !device.isPhone;
  final padding = isDesktop
      ? const EdgeInsets.all(40)
      : const EdgeInsets.fromLTRB(12, 16, 12, 12);
  final automaticUpdates = mode == _Mode.scheduled || mode == _Mode.running;
  final identity = makeTestIdentity(
    displayName: _agentName,
    config: AgentConfig(automaticUpdatesEnabled: automaticUpdates),
  );
  final state =
      makeTestState(
        updatedAt: _now,
        lastWakeAt: _now.subtract(const Duration(minutes: 4)),
        nextWakeAt: automaticUpdates
            ? _now.add(const Duration(minutes: 1, seconds: 30))
            : null,
      ).copyWith(
        reportStaleAt: automaticUpdates
            ? null
            : _now.subtract(const Duration(minutes: 1)),
        reportFreshAt: automaticUpdates
            ? _now.subtract(const Duration(minutes: 4))
            : _now.subtract(const Duration(minutes: 5)),
        // The agent's "I couldn't do what you asked", standing uncleared.
        slots: unmetRequest
            ? AgentSlots(
                unmetRequestAt: _now.subtract(const Duration(minutes: 4)),
                unmetRequestReason:
                    'I could log only one of the five time blocks you '
                    'dictated.',
              )
            : const AgentSlots(),
      );

  await withClock(Clock.fixed(_now), () async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: screenshotBoundaryKey,
        child: AgentTestBench(
          report: _report(summary: shown),
          suggestions: _suggestions(withOpen: mode == _Mode.proposals),
          state: state,
          identity: identity,
          template: _template(),
          resolvedSetup: _resolvedSetup,
          enableSummaryTts: true,
          enableCompanion: companion,
          playback: speech == null && !playing ? null : _ClipPlayback.new,
          extraOverrides: [
            if (clipStoryActive) ...clipCompanionOverrides(),
            if (speech != null)
              spokenTrackLoaderProvider.overrideWithValue(
                (path, text) async => speech,
              )
            else if (playing)
              spokenTrackLoaderProvider.overrideWithValue(
                (path, text) async => TextLipSync(text),
              ),
          ],
          isRunning: mode == _Mode.running,
          mediaQueryData: MediaQueryData(
            size: device.size,
            textScaler: textScaler,
          ),
          locale: locale,
          theme: brightness == Brightness.dark
              ? DesignSystemTheme.dark()
              : DesignSystemTheme.light(),
          surfaceConstraints: BoxConstraints.tight(device.size),
          padding: padding,
          width: isDesktop ? _desktopCardWidth : device.size.width - 24,
        ).build(),
      ),
    );
    await settleFrames(tester);

    switch (hover) {
      case _Hover.none:
        break;
      case _Hover.header:
        await _hoverOver(tester, find.byIcon(LottiIcons.aiSpark));
    }
    if (expanded) {
      await tester.tap(find.text('Read more'));
      await settleFrames(tester, 6);
    }
    if (stage) {
      await tester.tap(findMaterialTooltip('View companion full screen'));
      await settleFrames(tester, 10);
    }
    if (playing) {
      // A third of the way through the whole report, as the voice reads it.
      final transport = find.byType(SummaryReadAloudTransport).last;
      final words = tester.widget<SummaryReadAloudTransport>(transport);
      final text = ReadAlongPassage.fromMarkdown(words.text).text;
      final length = estimatedSpeechLength(text);
      (ProviderScope.containerOf(
        tester.element(transport),
      ).read(ttsPlaybackControllerProvider.notifier) as _ClipPlayback).say(
        words.sourceId,
        text,
        at: length * 0.3,
        length: length,
      );
      await settleFrames(tester, 10);
    }
    if (speech != null) {
      final page = tester.widget<CompanionStagePage>(
        find.byType(CompanionStagePage),
      );
      final playback = ProviderScope.containerOf(
        tester.element(find.byType(CompanionStagePage)),
      ).read(ttsPlaybackControllerProvider.notifier) as _ClipPlayback;
      final step = Duration(microseconds: 1000000 ~/ speech.fps);
      for (var frame = 0; frame < speech.count; frame++) {
        final now = step * frame;
        final from = speech.speakingFrom(now);
        if (from == null) {
          playback.rest();
        } else {
          playback.say(
            page.sourceId,
            page.spokenText,
            at: now,
            length: speech.length,
          );
        }
        await tester.pump(step);
        await captureScreenshot(
          tester,
          '${speech.frames}/${'${frame + 1}'.padLeft(4, '0')}',
          subdir: _subdir,
        );
      }
    }
  });

  // The pictures are the capture.
  if (speech != null) return;

  // Guard the fixture itself: a capture of the wrong content is worse than no
  // capture, because a review panel scores it as if it were real. The chrome
  // strings are only asserted in the default locale.
  if (stage) {
    // The card is offstage under her full-screen route, or under her
    // dialog's barrier on a wide window.
    expect(find.byType(CompanionStagePage), findsOneWidget);
  } else {
    // Expanded, the full report opens with the summary again.
    expect(find.text(shown), expanded ? findsNWidgets(2) : findsOneWidget);
  }
  if (unmetRequest) {
    expect(find.text("I couldn't do what you asked"), findsOneWidget);
  }
  if (locale == null && !stage) {
    expect(find.text('AI summary'), findsOneWidget);
    expect(find.text(_agentName), findsOneWidget);
  }

  final theme = brightness == Brightness.dark ? 'dark' : 'light';
  final suffix = nameSuffix == null ? '' : '_$nameSuffix';
  await captureScreenshot(
    tester,
    '${device.name}_${mode.name}${suffix}_$theme',
    subdir: _subdir,
  );
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'task-agent-card screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);

  // Core matrix: every interaction state at every width, both themes.
  for (final device in [desktopDevice, proDevice, miniDevice]) {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      for (final mode in _Mode.values) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('${device.name} ${mode.name} $theme', (tester) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            mode: mode,
          );
        });
      }
    }
  }

  // The agent's unmet-request flag leading the card, at both widths and in
  // both themes: the warning callout is the one hue on the card.
  group('unmet request', () {
    for (final device in [desktopDevice, proDevice]) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('${device.name} manual unmet request $theme', (
          tester,
        ) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            mode: _Mode.manual,
            unmetRequest: true,
            nameSuffix: 'unmet_request',
          );
        });
      }
    }
  });

  // The states that stress the card's lower half specifically. Dark only
  // (the theme axis is already covered above) except where contrast is part
  // of what is being judged.
  group('freshness strip stress states', () {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      final theme = brightness == Brightness.dark ? 'dark' : 'light';

      // 320px: the freshness word and its trigger have the least room here.
      for (final mode in [_Mode.manual, _Mode.scheduled]) {
        testWidgets('narrow ${mode.name} $theme', (tester) async {
          await _capture(
            tester,
            device: _narrowDevice,
            brightness: brightness,
            mode: mode,
          );
        });
      }

      // German at 1.3x, on the out-of-date state: both labels roughly double
      // in length while the row height grows — the worst realistic pressure
      // on the one row the card still carries.
      for (final device in [proDevice, _narrowDevice]) {
        testWidgets('${device.name} manual german $theme', (tester) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            mode: _Mode.manual,
            locale: const Locale('de'),
            textScaler: const TextScaler.linear(1.3),
            nameSuffix: 'german',
          );
        });
      }
    }

    // Hover: dark only — the state layer's extent, not its hue, is the
    // subject. The model identity it used to include moved to the agent
    // internals panel with the rest of the maintenance band.
    testWidgets('desktop manual hover header dark', (tester) async {
      await _capture(
        tester,
        device: desktopDevice,
        brightness: Brightness.dark,
        mode: _Mode.manual,
        hover: _Hover.header,
        nameSuffix: 'hover-header',
      );
    });
  });

  // The companion beside the summary, on the out-of-date state the core
  // matrix leads with, so each capture pairs with its `manual` twin.
  group('companion', () {
    for (final device in [desktopDevice, proDevice, miniDevice]) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('${device.name} manual companion $theme', (tester) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            mode: _Mode.manual,
            companion: true,
            nameSuffix: 'companion',
          );
        });
      }
    }

    // The two bodies that stress her fixed height beside the column: a
    // one-line summary (does she leave a band under it?) and the report read
    // in full (does the rail under her read as intended?).
    testWidgets('desktop manual companion short dark', (tester) async {
      await _capture(
        tester,
        device: desktopDevice,
        brightness: Brightness.dark,
        mode: _Mode.manual,
        companion: true,
        summary: 'Two checklist items left: the review and the release notes.',
        nameSuffix: 'companion-short',
      );
    });
    // Large text: the column beside her and the header tile must hold
    // together when the type grows.
    for (final device in [desktopDevice, proDevice]) {
      testWidgets('${device.name} manual companion large text dark', (
        tester,
      ) async {
        await _capture(
          tester,
          device: device,
          brightness: Brightness.dark,
          mode: _Mode.manual,
          companion: true,
          textScaler: const TextScaler.linear(1.3),
          nameSuffix: 'companion-large',
        );
      });
    }
    // Her bust tapped on a phone: the full-screen stage it opens; her figure
    // clicked on desktop: the stage dialog, the summary beside her.
    for (final device in [proDevice, desktopDevice]) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('${device.name} manual companion stage $theme', (
          tester,
        ) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            mode: _Mode.manual,
            companion: true,
            stage: true,
            nameSuffix: 'companion-stage',
          );
        });
      }
    }
    // A clip has her read the summary on her stage: one picture for every
    // frame of the clip, her mouth on the shapes of the clip's own voice.
    final speech = _ClipSpeech.fromEnvironment();
    if (clipStoryActive && speech != null) {
      testWidgets('pro clip companion speaking dark', (tester) async {
        await _capture(
          tester,
          device: proDevice,
          brightness: Brightness.dark,
          mode: _Mode.manual,
          companion: true,
          stage: true,
          speech: speech,
        );
      });
    }
    // A clip shows the stage her bust opens, where she reads the summary.
    if (clipStoryActive) {
      testWidgets('pro clip companion stage dark', (tester) async {
        await _capture(
          tester,
          device: proDevice,
          brightness: Brightness.dark,
          mode: _Mode.manual,
          companion: true,
          stage: true,
          nameSuffix: 'clip-stage',
        );
      });
    }
    // Listening: the transport under the card's header, and the stage's
    // read-along with its dock — the dialog on desktop, the page on a phone.
    for (final device in [desktopDevice, proDevice, miniDevice]) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('${device.name} manual companion playing $theme', (
          tester,
        ) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            mode: _Mode.manual,
            companion: true,
            playing: true,
            nameSuffix: 'companion-playing',
          );
        });
      }
    }
    for (final device in [desktopDevice, proDevice]) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('${device.name} manual companion stage playing $theme', (
          tester,
        ) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            mode: _Mode.manual,
            companion: true,
            stage: true,
            playing: true,
            nameSuffix: 'companion-stage-playing',
          );
        });
      }
    }
    testWidgets('desktop manual companion expanded dark', (tester) async {
      await _capture(
        tester,
        device: desktopDevice,
        brightness: Brightness.dark,
        mode: _Mode.manual,
        companion: true,
        expanded: true,
        nameSuffix: 'companion-expanded',
      );
    });
  });
}
