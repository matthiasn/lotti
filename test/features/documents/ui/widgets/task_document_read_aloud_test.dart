import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/skill_entity_provider.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_read_aloud.dart';
import 'package:lotti/features/tts/model/tts_model_option.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/widgets/tts_play_button.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../companion/companion_overrides.dart';
import '../../../tts/test_utils.dart';

const _sourceId = 'task-document:doc-1';
const _firstPart = 'This document is long. Reading the first part.';
const _spoken = 'Habitat roll-call\n\nAll 37 penguins answered.';

/// This document, partway through being read.
const _reading = TtsPlaybackState(
  status: TtsPlaybackStatus.playing,
  sourceId: _sourceId,
  duration: Duration(seconds: 10),
  position: Duration(seconds: 4),
);

/// She ticks for as long as she is mounted: pump frames, never settle.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  late RecordingTtsPlayback playback;

  final mistral = testInferenceProvider(
    id: 'mistral',
    inferenceProviderType: InferenceProviderType.mistral,
  );
  final voice = testAiModel(
    id: 'voice',
    providerModelId: 'voxtral-mini-tts-3-0',
  );
  final cloudSetup = ResolvedAgentSetup(
    status: AgentSetupResolutionStatus.resolved,
    profile: ResolvedProfile(
      thinkingModelId: 'thinking',
      thinkingProvider: mistral,
      speechModelId: voice.providerModelId,
      speechProvider: mistral,
      speechModel: voice,
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    String title = 'Habitat roll-call',
    String markdown = '# Habitat roll-call\n\nAll **37** penguins answered.',
    bool readAloud = true,
    bool companion = true,
    bool engineSupported = true,
    bool hasAgent = true,
    ResolvedAgentSetup? setup,
    Future<AgentDomainEntity?>? agentLookup,
    Future<ResolvedAgentSetup?>? setupLookup,
    TtsPlaybackState state = const TtsPlaybackState(),
    bool labelled = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Center(
          child: TaskDocumentReadAloud(
            taskId: 'task-1',
            documentId: 'doc-1',
            title: title,
            markdown: markdown,
            labelled: labelled,
          ),
        ),
        overrides: [
          configFlagProvider.overrideWith(
            (ref, flagName) => Stream.value(switch (flagName) {
              enableAiSummaryTtsFlag => readAloud,
              enableCompanionFlag => companion,
              _ => false,
            }),
          ),
          ttsEngineProvider.overrideWithValue(
            FakeTtsEngine(supported: engineSupported),
          ),
          taskAgentProvider.overrideWith(
            (ref, id) =>
                agentLookup ??
                Future.value(
                  hasAgent ? makeTestIdentity(agentId: 'agent-1') : null,
                ),
          ),
          taskAgentResolvedSetupProvider.overrideWith(
            (ref, agentId) =>
                setupLookup ??
                Future.value(agentId == 'agent-1' ? setup : null),
          ),
          skillEntityProvider('task-1').overrideWithValue(
            testTask.copyWith(
              data: testTask.data.copyWith(languageCode: 'de-AT'),
            ),
          ),
          ttsPlaybackControllerProvider.overrideWith(
            () => playback = RecordingTtsPlayback(state),
          ),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) => Completer<MouthTrack>().future,
          ),
          ...companionLookOverrides(),
        ],
      ),
    );
    await _pumpFrames(tester);
  }

  TtsPlayButton button(WidgetTester tester) =>
      tester.widget<TtsPlayButton>(find.byType(TtsPlayButton));

  group('taskDocumentSpeechSourceId', () {
    test("is the document's own, apart from its task's", () {
      expect(taskDocumentSpeechSourceId('doc-1'), _sourceId);
      expect(taskDocumentSpeechSourceId('doc-1'), isNot('doc-1'));
    });
  });

  group('taskDocumentSpeechText', () {
    test('says the title once, then the text without its markers', () {
      expect(
        taskDocumentSpeechText(
          title: 'Habitat roll-call',
          markdown:
              '# Habitat roll-call\n\n'
              'All **37** penguins [answered](https://example.com).\n\n'
              '## Next steps\n\n'
              '- [x] Recalibrate the `heaters`\n\n'
              '---\n\n'
              '```dart\nprint(37);\n```\n\n'
              'Done.',
        ),
        (
          text:
              'Habitat roll-call\n\n'
              'All 37 penguins answered.\n\n'
              'Next steps\n\n'
              'Recalibrate the heaters\n\n'
              'Done.',
          cut: false,
        ),
      );
    });

    test('a text that opens with another heading keeps it', () {
      expect(
        taskDocumentSpeechText(
          title: 'Roll-call',
          markdown: '# Morning\n\nOk.',
        ).text,
        'Roll-call\n\nMorning\n\nOk.',
      );
    });

    test('a title alone, and a text alone, are said without a gap', () {
      expect(
        taskDocumentSpeechText(title: ' Roll-call ', markdown: '').text,
        'Roll-call',
      );
      expect(
        taskDocumentSpeechText(title: '', markdown: '\nOk.\n').text,
        'Ok.',
      );
    });

    test('nothing to say is empty, and not cut', () {
      expect(
        taskDocumentSpeechText(title: ' ', markdown: ' \n'),
        (text: '', cut: false),
      );
    });

    test('a text of exactly the most one read speaks is read whole', () {
      expect(
        taskDocumentSpeechText(title: '', markdown: 'abcde', maxLength: 5),
        (text: 'abcde', cut: false),
      );
    });

    test('a longer text is cut at the last paragraph that fits', () {
      expect(
        taskDocumentSpeechText(
          title: 'T',
          markdown: 'One two.\n\nThree four.\n\nFive six.',
          maxLength: 26,
        ),
        (text: 'T\n\nOne two.\n\nThree four.', cut: true),
      );
    });

    test('without a paragraph break that fits, at the last line break', () {
      expect(
        taskDocumentSpeechText(
          title: '',
          markdown: 'One two.\nThree four.',
          maxLength: 14,
        ),
        (text: 'One two.', cut: true),
      );
    });

    test('without any line break that fits, at the last space', () {
      expect(
        taskDocumentSpeechText(
          title: '',
          markdown: 'One two three',
          maxLength: 10,
        ),
        (text: 'One two', cut: true),
      );
    });

    test('a break in the first half of what fits does not count: one long '
        'paragraph under the title is not cut back to the title', () {
      expect(
        taskDocumentSpeechText(
          title: 'T',
          markdown: 'One two three four five',
          maxLength: 20,
        ),
        (text: 'T\n\nOne two three', cut: true),
      );
    });

    test('one unbroken run is cut where the read ends', () {
      expect(
        taskDocumentSpeechText(title: '', markdown: 'abcdefgh', maxLength: 5),
        (text: 'abcde', cut: true),
      );
    });

    test('by default a read speaks at most six thousand characters', () {
      final speech = taskDocumentSpeechText(
        title: 'T',
        markdown: List.filled(900, 'penguin').join(' '),
      );

      expect(taskDocumentSpeechMaxLength, 6000);
      expect(speech.cut, isTrue);
      expect(speech.text.length, lessThanOrEqualTo(6000));
      expect(speech.text, endsWith('penguin'));
    });
  });

  group('the control', () {
    testWidgets("reads the document's words under the document's own source, "
        'and says so', (tester) async {
      await pump(tester);

      expect(button(tester).mode, TtsButtonMode.idle);
      expect(button(tester).playLabel, 'Read document aloud');
      await tester.tap(find.byType(TtsPlayButton));
      await _pumpFrames(tester);

      expect(playback.spoken, [
        (
          sourceId: _sourceId,
          text: _spoken,
          cloudRoute: null,
        ),
      ]);
      // All of it fits one read: nothing to warn about.
      expect(find.text(_firstPart), findsNothing);
    });

    testWidgets('speaks with the on-device voice when the task agent names '
        'no cloud voice', (tester) async {
      await pump(tester);

      button(tester).onPlay();
      expect(playback.spoken.single.cloudRoute, isNull);
    });

    testWidgets("speaks with the task agent's cloud voice, in the task's "
        'language, also where the device has no voice of its own', (
      tester,
    ) async {
      await pump(tester, engineSupported: false, setup: cloudSetup);

      button(tester).onPlay();
      final route = playback.spoken.single.cloudRoute!;
      expect(route.provider, mistral);
      expect(route.model, voice);
      expect(route.languageCode, 'de');
    });

    testWidgets('a task without an agent reads with the on-device voice', (
      tester,
    ) async {
      await pump(tester, hasAgent: false, setup: cloudSetup);

      button(tester).onPlay();
      expect(playback.spoken.single.cloudRoute, isNull);
    });

    testWidgets('shows playing, with progress, while its document is read', (
      tester,
    ) async {
      await pump(
        tester,
        state: const TtsPlaybackState(
          status: TtsPlaybackStatus.playing,
          sourceId: _sourceId,
          duration: Duration(seconds: 10),
          position: Duration(seconds: 4),
        ),
      );

      expect(button(tester).mode, TtsButtonMode.playing);
      expect(button(tester).progress, 0.4);
    });

    testWidgets("stays idle while the task's summary is read", (tester) async {
      await pump(
        tester,
        state: const TtsPlaybackState(
          status: TtsPlaybackStatus.playing,
          sourceId: 'task-1',
          duration: Duration(seconds: 10),
          position: Duration(seconds: 4),
        ),
      );

      expect(button(tester).mode, TtsButtonMode.idle);
    });
  });

  group('a long document', () {
    final long = List.filled(900, 'penguin').join(' ');

    testWidgets('is read up to its first part', (tester) async {
      await pump(tester, markdown: long);

      await tester.tap(find.byType(TtsPlayButton));
      await _pumpFrames(tester);

      final spoken = playback.spoken.single.text;
      expect(spoken.length, lessThanOrEqualTo(taskDocumentSpeechMaxLength));
      expect(spoken, startsWith('Habitat roll-call\n\npenguin'));
      // Asked for, not yet heard: nothing is announced for a read that may
      // never start.
      expect(find.text(_firstPart), findsNothing);
    });

    testWidgets('says it reads the first part once the voice is heard', (
      tester,
    ) async {
      await pump(tester, markdown: long);

      playback.show(_reading);
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(_firstPart), findsOneWidget);
    });

    testWidgets("says nothing while another source's voice is heard", (
      tester,
    ) async {
      await pump(tester, markdown: long);

      playback.show(_reading.copyWith(sourceId: 'task-1'));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(_firstPart), findsNothing);
    });

    testWidgets('a document that fits one read announces nothing', (
      tester,
    ) async {
      await pump(tester);

      playback.show(_reading);
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(_firstPart), findsNothing);
    });
  });

  group('the on-device voice model', () {
    testWidgets('is never downloaded unasked: a read hands the voice the '
        'question, with its size', (tester) async {
      await pump(tester);
      button(tester).onPlay();
      final consent = playback.confirmModelDownload!;

      final agreed = consent(ttsModelByIdOrDefault(kDefaultTtsModelId));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Download the voice model?'), findsOneWidget);
      await tester.tap(find.text('Download (398.4 MB)'));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));

      expect(await agreed, isTrue);
    });
  });

  group('nothing shows', () {
    testWidgets('while read aloud is switched off', (tester) async {
      await pump(tester, readAloud: false, setup: cloudSetup);

      expect(find.byType(TtsPlayButton), findsNothing);
      expect(find.byType(CompanionSpeaker), findsNothing);
    });

    testWidgets('where there is no voice to speak with', (tester) async {
      await pump(tester, engineSupported: false);

      expect(find.byType(TtsPlayButton), findsNothing);
      expect(find.byType(CompanionSpeaker), findsNothing);
    });

    testWidgets("until the task's agent has been read: a read started "
        'before would speak with the wrong voice', (tester) async {
      final lookup = Completer<AgentDomainEntity?>();
      await pump(tester, setup: cloudSetup, agentLookup: lookup.future);

      expect(find.byType(TtsPlayButton), findsNothing);
      expect(find.byType(CompanionSpeaker), findsNothing);

      lookup.complete(makeTestIdentity(agentId: 'agent-1'));
      await _pumpFrames(tester);

      button(tester).onPlay();
      expect(playback.spoken.single.cloudRoute?.model, voice);
    });

    testWidgets("until the agent's setup has been read", (tester) async {
      final lookup = Completer<ResolvedAgentSetup?>();
      await pump(tester, setupLookup: lookup.future);

      expect(find.byType(TtsPlayButton), findsNothing);

      lookup.complete(cloudSetup);
      await _pumpFrames(tester);

      button(tester).onPlay();
      expect(playback.spoken.single.cloudRoute?.model, voice);
    });

    testWidgets('while there is nothing to read', (tester) async {
      await pump(tester, title: '', markdown: '');

      expect(find.byType(TtsPlayButton), findsNothing);
      expect(find.byType(CompanionSpeaker), findsNothing);
    });
  });

  group('the companion', () {
    BoxDecoration tile(WidgetTester tester) =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byKey(TaskDocumentReadAloudKeys.companion),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    Color frame(WidgetTester tester) =>
        (tile(tester).border! as Border).top.color;
    DsTokens tokens(WidgetTester tester) =>
        tester.element(find.byType(TaskDocumentReadAloud)).designTokens;

    testWidgets('stands before the control as a small bust, speaking this '
        "document's utterance", (tester) async {
      await pump(tester);

      final speaker = tester.widget<CompanionSpeaker>(
        find.byType(CompanionSpeaker),
      );
      expect(speaker.sourceId, _sourceId);
      expect(speaker.framing, CompanionFraming.bust);
      // A portrait's size, inside a target as large as the control's.
      expect(
        tester.getSize(find.byType(CompanionSpeaker)).width,
        lessThanOrEqualTo(ControlSizes.avatarCompact),
      );
      final target = tester.getRect(
        find.byKey(TaskDocumentReadAloudKeys.companion),
      );
      final control = tester.getRect(find.byType(TtsPlayButton));
      expect(target.size, const Size.square(TapTargets.compact));
      expect(target.right, lessThan(control.left));
      expect(target.center.dy, control.center.dy);
    });

    testWidgets('is absent while her flag is off, and the control stays', (
      tester,
    ) async {
      await pump(tester, companion: false);

      expect(find.byType(CompanionSpeaker), findsNothing);
      expect(find.byType(TtsPlayButton), findsOneWidget);
    });

    testWidgets('while nothing is read, a tap on her starts the read: the '
        'first tap on either makes sound', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(TaskDocumentReadAloudKeys.companion));
      await _pumpFrames(tester);

      expect(playback.spoken.single.sourceId, _sourceId);
      expect(playback.spoken.single.text, _spoken);
      expect(find.byType(CompanionStagePage), findsNothing);
      expect(find.byTooltip('View companion full screen'), findsNothing);
    });

    testWidgets('while the document is read, a tap stands her up full '
        'screen, still reading it', (tester) async {
      await pump(tester, setup: cloudSetup, state: _reading);

      await tester.tap(find.byKey(TaskDocumentReadAloudKeys.companion));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));

      final stage = tester.widget<CompanionStagePage>(
        find.byType(CompanionStagePage),
      );
      expect(stage.sourceId, _sourceId);
      expect(stage.spokenText, _spoken);
      expect(stage.cloudRoute?.model, voice);
      // The stage's control names the document, as the page's does.
      expect(stage.playLabel, 'Read document aloud');
      expect(playback.spoken, isEmpty);
    });

    for (final (state, label, why) in [
      (const TtsPlaybackState(), 'Read document aloud', 'at rest'),
      (_reading, 'View companion full screen', 'while reading'),
    ]) {
      testWidgets('is one button a screen reader can name and press, $why: '
          '"$label"', (tester) async {
        final handle = tester.ensureSemantics();
        await pump(tester, state: state);

        // Hers, apart from the control's own node of the same name.
        final node = find.semantics.byPredicate(
          (node) =>
              node.label == label &&
              node.getSemanticsData().hasAction(SemanticsAction.tap) &&
              node.rect.size == const Size.square(TapTargets.compact) &&
              node.getSemanticsData().tooltip.isEmpty,
        );
        expect(node, findsOne);
        tester.semantics.performAction(node, SemanticsAction.tap);
        await _pumpFrames(tester);
        await tester.pump(const Duration(milliseconds: 400));

        expect(playback.spoken, hasLength(state == _reading ? 0 : 1));
        expect(
          find.byType(CompanionStagePage),
          state == _reading ? findsOneWidget : findsNothing,
        );
        handle.dispose();
      });
    }

    testWidgets("wears the control's quiet surface at rest", (tester) async {
      await pump(tester);

      final ai = tokens(tester).colors.aiCard;
      expect(tile(tester).color, ai.subtleWash);
      expect(frame(tester), ai.subtleBorder);
    });

    testWidgets("wears the agent's accent while the document is heard, as "
        'the control does', (tester) async {
      await pump(tester, state: _reading);

      final ai = tokens(tester).colors.aiCard;
      expect(tile(tester).color, ai.accentSoft);
      expect(frame(tester), ai.accent);
      // Her corner says a tap opens her stage.
      expect(
        find.descendant(
          of: find.byKey(TaskDocumentReadAloudKeys.expandBadge),
          matching: find.byIcon(LottiIcons.expandFull),
        ),
        findsOneWidget,
      );
    });

    testWidgets('at rest her corner carries no mark', (tester) async {
      await pump(tester);

      expect(find.byKey(TaskDocumentReadAloudKeys.expandBadge), findsNothing);
    });

    testWidgets('while the voice is still prepared she keeps her quiet '
        'look and waits: a tap meant to cancel never lands on her stage', (
      tester,
    ) async {
      await pump(
        tester,
        state: const TtsPlaybackState(
          status: TtsPlaybackStatus.synthesizing,
          sourceId: _sourceId,
        ),
      );

      final ai = tokens(tester).colors.aiCard;
      expect(tile(tester).color, ai.subtleWash);
      expect(find.byKey(TaskDocumentReadAloudKeys.expandBadge), findsNothing);
      expect(
        tester
            .widget<Tooltip>(
              find.ancestor(
                of: find.byKey(TaskDocumentReadAloudKeys.companion),
                matching: find.byType(Tooltip),
              ),
            )
            .message,
        'Read document aloud',
      );
      await tester.tap(find.byKey(TaskDocumentReadAloudKeys.companion));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CompanionStagePage), findsNothing);
      // Cancelling is the control's: hers neither stops nor starts.
      expect(playback.stopped, isEmpty);
      expect(playback.spoken, isEmpty);
    });

    testWidgets('firms her hairline under the pointer, keeping the accent '
        'for while she speaks', (tester) async {
      await pump(tester);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.byKey(TaskDocumentReadAloudKeys.companion)),
      );
      await _pumpFrames(tester);

      expect(frame(tester), tokens(tester).colors.aiCard.border);
    });
  });

  group('in words', () {
    testWidgets('unlabelled, the pair carries no words', (tester) async {
      await pump(tester);

      expect(find.byKey(TaskDocumentReadAloudKeys.label), findsNothing);
      expect(find.text('Read document aloud'), findsNothing);
    });

    testWidgets('labelled, the words stand between her and the control they '
        'name, as a quiet button, and start the read', (tester) async {
      await pump(tester, labelled: true);

      final words = tester.getRect(find.text('Read document aloud'));
      expect(
        words.left,
        greaterThan(
          tester.getRect(find.byKey(TaskDocumentReadAloudKeys.companion)).right,
        ),
      );
      expect(
        words.right,
        lessThan(tester.getRect(find.byType(TtsPlayButton)).left),
      );
      final button = tester.widget<DesignSystemButton>(
        find.ancestor(
          of: find.text('Read document aloud'),
          matching: find.byType(DesignSystemButton),
        ),
      );
      expect(button.variant, DesignSystemButtonVariant.quiet);
      await tester.tap(find.text('Read document aloud'));
      await _pumpFrames(tester);

      expect(playback.spoken.single.text, _spoken);
    });

    testWidgets('while reading the words say Stop reading, and a tap on them '
        'stops the read', (tester) async {
      await pump(tester, labelled: true, state: _reading);

      // Kept at its size, out of sight, so the slot does not shrink.
      expect(
        tester
            .widget<Visibility>(
              find.ancestor(
                of: find.text('Read document aloud'),
                matching: find.byType(Visibility),
              ),
            )
            .visible,
        isFalse,
      );
      await tester.tap(find.text('Stop reading'));
      await _pumpFrames(tester);

      expect(playback.stopped, hasLength(1));
      expect(playback.spoken, isEmpty);
    });

    testWidgets('she stays beside the words in both states', (tester) async {
      await pump(tester, labelled: true);
      double gap() =>
          tester.getRect(find.byKey(TaskDocumentReadAloudKeys.label)).left -
          tester.getRect(find.byKey(TaskDocumentReadAloudKeys.companion)).right;
      final atRest = gap();

      playback.show(_reading);
      await _pumpFrames(tester);

      expect(gap(), atRest);
    });

    testWidgets('are not said twice to a screen reader: the control names '
        'the action', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, labelled: true, companion: false);

      expect(find.bySemanticsLabel('Read document aloud'), findsOneWidget);
      expect(find.bySemanticsLabel('Stop reading'), findsNothing);
      handle.dispose();
    });
  });

  group('TaskDocumentReadingStop', () {
    Future<void> pumpStop(
      WidgetTester tester,
      TtsPlaybackState state, {
      bool compact = true,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TaskDocumentReadingStop(documentId: 'doc-1', compact: compact),
                const Text('next'),
              ],
            ),
          ),
          overrides: [
            ttsPlaybackControllerProvider.overrideWith(
              () => playback = RecordingTtsPlayback(state),
            ),
          ],
        ),
      );
      await tester.pump();
    }

    for (final compact in [true, false]) {
      testWidgets('is nothing, and takes no room, while the document is not '
          'read (compact: $compact)', (tester) async {
        await pumpStop(tester, const TtsPlaybackState(), compact: compact);

        expect(find.byKey(TaskDocumentReadAloudKeys.barStop), findsNothing);
        expect(
          tester.getSize(find.byType(TaskDocumentReadingStop)),
          Size.zero,
        );
      });
    }

    testWidgets("is nothing while another document's read plays", (
      tester,
    ) async {
      await pumpStop(tester, _reading.copyWith(sourceId: 'task-document:x'));

      expect(find.byKey(TaskDocumentReadAloudKeys.barStop), findsNothing);
    });

    testWidgets("on a compact bar it is an icon action in the bar's neutral, "
        'set further apart than the actions are, and stops the read', (
      tester,
    ) async {
      await pumpStop(tester, _reading);

      final action = tester.widget<DesignSystemIconAction>(
        find.byKey(TaskDocumentReadAloudKeys.barStop),
      );
      expect(action.icon, LottiIcons.stop);
      expect(action.tooltip, 'Stop reading');
      // The progress stays on the control by the title.
      expect(find.byType(TtsPlayButton), findsNothing);
      final context = tester.element(find.byType(TaskDocumentReadingStop));
      expect(
        tester.getRect(find.text('next')).left -
            tester.getRect(find.byKey(TaskDocumentReadAloudKeys.barStop)).right,
        context.designTokens.spacing.step6,
      );
      await tester.tap(find.byKey(TaskDocumentReadAloudKeys.barStop));
      await tester.pump();

      expect(playback.stopped, [_sourceId]);
    });

    testWidgets("on a wide bar it is a quiet labelled button, as the bar's "
        'other actions are, and stops this read', (tester) async {
      await pumpStop(tester, _reading, compact: false);

      final button = tester.widget<DesignSystemButton>(
        find.byKey(TaskDocumentReadAloudKeys.barStop),
      );
      expect(button.label, 'Stop reading');
      expect(button.leadingIcon, LottiIcons.stop);
      expect(button.variant, DesignSystemButtonVariant.quiet);
      expect(find.byType(TtsPlayButton), findsNothing);
      expect(
        tester.getRect(find.text('next')).left -
            tester.getRect(find.byKey(TaskDocumentReadAloudKeys.barStop)).right,
        tester
            .element(find.byType(TaskDocumentReadingStop))
            .designTokens
            .spacing
            .step6,
      );
      await tester.tap(find.byKey(TaskDocumentReadAloudKeys.barStop));
      await tester.pump();

      expect(playback.stopped, [_sourceId]);
    });
  });

  group('a failed read', () {
    testWidgets('says so in a toast', (tester) async {
      await pump(tester);

      playback.show(
        const TtsPlaybackState(
          status: TtsPlaybackStatus.error,
          sourceId: _sourceId,
        ),
      );
      await _pumpFrames(tester);

      expect(find.text('Error'), findsOneWidget);
    });

    testWidgets("of the task's summary is not this control's to report", (
      tester,
    ) async {
      await pump(tester);

      playback.show(
        const TtsPlaybackState(
          status: TtsPlaybackStatus.error,
          sourceId: 'task-1',
        ),
      );
      await _pumpFrames(tester);

      expect(find.text('Error'), findsNothing);
    });
  });
}
