import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/ui/widgets/tts_transport.dart';

import '../../../../test_utils/material_ui_finders.dart';
import '../../../tts/test_utils.dart';
import '../../test_data/entity_factories.dart';
import 'test_bench.dart';

const _tldr = 'Two items left: the review and the release notes.';

/// What the card reads: the TL;DR, then the test report's default content.
const _fullReport = '$_tldr\n\n# Test Report\n\nEverything is fine.';

/// A phone's card.
const _narrowCard = 360.0;

/// Her ticker runs for as long as she is on screen, so these tests pump a
/// fixed number of frames instead of settling.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _pumpCard(
  WidgetTester tester, {
  bool enableCompanion = true,
  bool enableSummaryTts = true,
  bool engineSupported = true,
  String? content,
  double? width,
  List<({String clip, String text})>? loads,
  Future<File>? pendingSynthesis,
}) async {
  final bench = AgentTestBench(
    enableCompanion: enableCompanion,
    enableSummaryTts: enableSummaryTts,
    ttsEngine: FakeTtsEngine(
      supported: engineSupported,
      pendingSynthesis: pendingSynthesis,
    ),
    report: content == null
        ? makeTestReport(tldr: _tldr)
        : makeTestReport(tldr: _tldr, content: content),
    width: width,
    extraOverrides: [
      spokenTrackLoaderProvider.overrideWithValue((clip, text) {
        loads?.add((clip: clip, text: text));
        return Completer<MouthTrack>().future;
      }),
    ],
  );
  await tester.pumpWidget(bench.build());
  await _pumpFrames(tester);
}

CompanionSpeaker _speaker(WidgetTester tester) =>
    tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker));

void main() {
  group('the companion on the AI summary card', () {
    testWidgets('is not shown while her flag is off', (tester) async {
      await _pumpCard(tester, enableCompanion: false);

      expect(find.byType(TtsTransport), findsOneWidget);
      expect(find.byType(CompanionSpeaker), findsNothing);
    });

    testWidgets('is not shown while summary playback is off', (tester) async {
      await _pumpCard(tester, enableSummaryTts: false);

      expect(find.byType(TtsTransport), findsNothing);
      expect(find.byType(CompanionSpeaker), findsNothing);
    });

    testWidgets("stands on the card for this task's utterance, as a bust, at "
        'every width', (tester) async {
      for (final width in [null, _narrowCard]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpCard(tester, width: width);

        final speaker = _speaker(tester);
        expect(speaker.sourceId, AgentTestBench.taskId);
        expect(speaker.framing, CompanionFraming.bust);
        expect(
          tester.getSize(find.byType(CompanionSpeaker)).height,
          ControlSizes.companionEdge,
        );
        // Above the summary, which keeps the card's own edge.
        final her = tester.getRect(find.byType(CompanionSpeaker));
        final summary = tester.getRect(find.byType(TldrBody));
        expect(summary.left, lessThan(her.right));
        expect(summary.top, greaterThanOrEqualTo(her.bottom));
      }
    });

    testWidgets('mouths the full report without its Markdown, collapsed', (
      tester,
    ) async {
      final loads = <({String clip, String text})>[];
      await _pumpCard(
        tester,
        content: '## Goal\nShip the card.\n',
        loads: loads,
      );

      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      await _pumpFrames(tester);

      expect(loads, [
        (
          clip: '/tmp/fake_tts_output.wav',
          text: '$_tldr\n\nGoal\nShip the card.',
        ),
      ]);
    });

    testWidgets('mouths the whole report tapped, though the card expands '
        'meanwhile', (
      tester,
    ) async {
      final loads = <({String clip, String text})>[];
      final synthesis = Completer<File>();
      await _pumpCard(
        tester,
        content: '## Goal\nShip the card.\n',
        loads: loads,
        pendingSynthesis: synthesis.future,
      );

      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      await _pumpFrames(tester);
      await tester.tap(find.byKey(const ValueKey('taskAgentReportDisclosure')));
      await _pumpFrames(tester);
      synthesis.complete(File('/tmp/fake_tts_output.wav'));
      await _pumpFrames(tester);

      expect(loads, [
        (
          clip: '/tmp/fake_tts_output.wav',
          text: '$_tldr\n\nGoal\nShip the card.',
        ),
      ]);
    });

    testWidgets('on a narrow card her bust opens her full screen, head to toe, '
        'reading this summary', (tester) async {
      await _pumpCard(tester, width: _narrowCard);

      await tester.tap(findMaterialTooltip('View companion full screen'));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));

      final stage = tester.widget<CompanionStagePage>(
        find.byType(CompanionStagePage),
      );
      expect(stage.sourceId, AgentTestBench.taskId);
      expect(stage.spokenText, _fullReport);
    });

    testWidgets('on a wide window a click on her opens her stage in a '
        'dialog, reading this summary beside her', (tester) async {
      await _pumpCard(tester);

      await tester.tap(findMaterialTooltip('View companion full screen'));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));

      final stage = tester.widget<CompanionStagePage>(
        find.byType(CompanionStagePage),
      );
      expect(stage.sourceId, AgentTestBench.taskId);
      expect(stage.spokenText, _fullReport);
      expect(stage.withSummary, isTrue);
    });

    testWidgets('mouths the clip the read-aloud control plays', (
      tester,
    ) async {
      final loads = <({String clip, String text})>[];
      await _pumpCard(tester, loads: loads);

      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      await _pumpFrames(tester);

      expect(loads, [
        (
          clip: '/tmp/fake_tts_output.wav',
          text: '$_tldr\n\nTest Report\n\nEverything is fine.',
        ),
      ]);
    });
  });
}
