import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/services/transcript_correction_service.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/recording_corrections.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../widget_test_utils.dart';

void main() {
  late MockTranscriptCorrectionService service;
  late List<bool> settled;

  setUp(() {
    service = MockTranscriptCorrectionService();
    settled = [];
  });

  void answer(TranscriptCorrectionOutcome outcome) => when(
    () => service.decide(
      audioId: any(named: 'audioId'),
      correctionId: any(named: 'correctionId'),
      accept: any(named: 'accept'),
    ),
  ).thenAnswer((_) async => outcome);

  Future<void> pump(WidgetTester tester, JournalAudio audio) =>
      tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          RecordingCorrections(
            audio,
            onSettled: ({required summaryComing}) async =>
                settled.add(summaryComing),
          ),
          overrides: [
            transcriptCorrectionServiceProvider.overrideWithValue(service),
          ],
        ),
      );

  Future<void> reject(WidgetTester tester) async {
    await tester.tap(find.byIcon(LottiIcons.close).first);
    await tester.pump();
  }

  testWidgets('decides on the recording it shows, and says nothing while '
      'others wait', (tester) async {
    answer(TranscriptCorrectionOutcome.saved);
    await pump(tester, correctedRecording());
    expect(find.textContaining('summary waits'), findsOneWidget);

    await reject(tester);

    verify(
      () => service.decide(
        audioId: 'audio-1',
        correctionId: 'name',
        accept: false,
      ),
    ).called(1);
    expect(settled, isEmpty);
  });

  for (final (outcome, summaryComing) in [
    (TranscriptCorrectionOutcome.resumedSummary, true),
    (TranscriptCorrectionOutcome.settled, false),
  ]) {
    testWidgets('tells its surface that all are decided — ${outcome.name}', (
      tester,
    ) async {
      answer(outcome);
      await pump(tester, correctedRecording());

      await reject(tester);

      expect(settled, [summaryComing]);
    });
  }

  testWidgets('says when the answer could not be saved, and keeps asking', (
    tester,
  ) async {
    answer(TranscriptCorrectionOutcome.notSaved);
    await pump(tester, correctedRecording());

    await reject(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.text('Vanja → Wanja'), findsOneWidget);
    expect(settled, isEmpty);
  });

  testWidgets('takes no room without a pending correction', (tester) async {
    await pump(tester, correctedRecording(corrections: const []));

    expect(tester.getSize(find.byType(RecordingCorrections)), Size.zero);
  });
}
