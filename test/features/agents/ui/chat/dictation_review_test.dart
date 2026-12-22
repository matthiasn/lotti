import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/ui/chat/dictation_review.dart';
import 'package:lotti/features/agents/ui/transcript_correction_rows.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech_dictionary/repository/speech_dictionary_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../widget_test_utils.dart';

void main() {
  final corrections = correctedRecording().pendingCorrections;
  final [name, version] = corrections;
  late TextEditingController field;
  late DictationReview review;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    field = TextEditingController();
    review = DictationReview(field);
    addTearDown(() {
      review.dispose();
      field.dispose();
    });
  });

  /// One dictated take, after anything already in the field.
  void dictate() {
    field.text = '${field.text} $correctedRecordingWords'.trim();
    review.add(correctedRecordingWords, corrections);
  }

  List<String> pending() => [
    for (final (:correction, transcript: _) in review.pending) correction.id,
  ];

  test('accepting puts the term into the field, and nothing else', () {
    dictate();
    expect(pending(), ['name', 'version']);

    review.decide(version, accept: true);

    expect(field.text, 'Vanja wants Opus 4.5 for the review bot.');
    expect(pending(), ['name']);
  });

  test('rejecting leaves the field as heard', () {
    dictate();

    review.decide(version, accept: false);

    expect(field.text, correctedRecordingWords);
    expect(pending(), ['name']);
  });

  test('words typed around the take are kept', () {
    field.text = 'First:';
    dictate();
    field.text = '${field.text} Thanks.';

    review
      ..decide(name, accept: true)
      ..decide(version, accept: true);

    expect(
      field.text,
      'First: Wanja wants Opus 4.5 for the review bot. Thanks.',
    );
    expect(pending(), isEmpty);
  });

  test('asks no more once the words are sent or edited away', () {
    dictate();
    field.text = 'Vanja wants something else.';
    expect(pending(), ['name']);

    field.clear();
    expect(pending(), isEmpty);
  });

  test('a sent message asks nothing about the next one', () {
    dictate();
    field
      ..clear()
      ..text = 'Opus 5.6 again, typed this time.';

    expect(pending(), isEmpty);
  });

  test('a take with nothing to ask about is not kept', () {
    var notified = 0;
    review
      ..addListener(() => notified++)
      ..add('Hello.', const []);

    expect(notified, 0);
  });

  testWidgets('the rows follow the field, and a verdict teaches the '
      'dictionary', (tester) async {
    final dictionary = MockSpeechDictionaryRepository();
    when(
      () => dictionary.forgetMisheardForm(any()),
    ).thenAnswer((_) async {});
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        DictationReviewRows(review: review),
        overrides: [
          speechDictionaryRepositoryProvider.overrideWithValue(dictionary),
        ],
      ),
    );
    expect(find.byType(TranscriptCorrectionRows), findsNothing);

    dictate();
    await tester.pump();
    expect(find.text('Opus 5.6 → Opus 4.5'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('transcript-correction-version')),
        matching: find.byIcon(LottiIcons.close),
      ),
    );
    await tester.pump();

    expect(find.text('Opus 5.6 → Opus 4.5'), findsNothing);
    expect(field.text, correctedRecordingWords);
    verify(
      () => dictionary.forgetMisheardForm((from: 'Opus 5.6', to: 'Opus 4.5')),
    ).called(1);
  });
}
