import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/model/mouth_shape.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/read_along_view.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/model/read_along_passage.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';
import '../../tts/test_utils.dart';

/// Words spoken one character every 100 ms.
class _Track implements MouthTrack {
  @override
  Duration get length => const Duration(minutes: 10);

  @override
  MouthShape mouthAt(Duration position) => const MouthShape();

  @override
  double loudnessAt(Duration position) => 0;

  @override
  Duration? timeOf(int offset) => Duration(milliseconds: offset * 100);
}

void main() {
  final passage = ReadAlongPassage.fromMarkdown(
    '## Plan\n\nOne. Two. Three.\n- An item.\n\n'
    '${List.generate(40, (i) => 'Filler line $i.').join('\n')}\n\nLast words.',
  );

  late FixedTtsPlayback playback;

  TtsPlaybackState at(Duration position, {String? text}) => TtsPlaybackState(
    status: TtsPlaybackStatus.playing,
    sourceId: 'task-1',
    position: position,
    duration: const Duration(minutes: 10),
    clip: (path: '/tmp/clip.wav', text: text ?? passage.text),
  );

  Future<void> pump(
    WidgetTester tester,
    TtsPlaybackState state, {
    ReadAlongPassage? shown,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: ReadAlongView(sourceId: 'task-1', passage: shown ?? passage),
        ),
        overrides: [
          ttsPlaybackControllerProvider.overrideWith(
            () => playback = FixedTtsPlayback(state),
          ),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) async => _Track(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The style each sentence is drawn in, by its words.
  Map<String, TextStyle?> styles(WidgetTester tester) {
    final drawn = <String, TextStyle?>{};
    for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
      rich.text.visitChildren((span) {
        if (span is TextSpan && (span.text?.trim().isNotEmpty ?? false)) {
          drawn[span.text!] = span.style;
        }
        return true;
      });
    }
    return drawn;
  }

  int offsetOf(String sentence) => passage.text.indexOf(sentence);

  testWidgets('lights the sentence being spoken and steps back the ones '
      'already said', (tester) async {
    await pump(
      tester,
      at(Duration(milliseconds: offsetOf('Two.') * 100 + 50)),
    );

    final accent = tester
        .element(find.byType(ReadAlongView))
        .designTokens
        .colors
        .aiCard
        .accentSoft;
    final drawn = styles(tester);
    expect(drawn['Two.']?.backgroundColor, accent);
    expect(drawn['One.']?.color, isNotNull);
    expect(drawn['One.']?.backgroundColor, isNull);
    expect(drawn['Three.'], isNull);
    // The Markdown is gone, an item has its bullet.
    expect(find.text('Plan', findRichText: true), findsOneWidget);
    expect(find.text('•'), findsOneWidget);
  });

  testWidgets('a paused reading keeps its sentence lit', (tester) async {
    await pump(
      tester,
      at(
        Duration(milliseconds: offsetOf('Two.') * 100 + 50),
      ).copyWith(status: TtsPlaybackStatus.paused),
    );

    expect(styles(tester)['Two.']?.backgroundColor, isNotNull);
  });

  testWidgets('a passage swapped in under the same source is followed '
      'afresh', (tester) async {
    final next = ReadAlongPassage.fromMarkdown('Fresh words. More of them.');
    final state = at(
      Duration(milliseconds: next.text.indexOf('More') * 100 + 50),
      text: next.text,
    );
    await pump(tester, state);
    expect(styles(tester)['More of them.'], isNull);

    await pump(tester, state, shown: next);

    expect(
      find.textContaining('Filler line', findRichText: true),
      findsNothing,
    );
    expect(styles(tester)['More of them.']?.backgroundColor, isNotNull);
    expect(styles(tester)['Fresh words. ']?.backgroundColor, isNull);
  });

  testWidgets('lights nothing for another reading of the same source', (
    tester,
  ) async {
    await pump(tester, at(const Duration(seconds: 1), text: 'Other words.'));

    expect(
      styles(tester).values.where((s) => s?.backgroundColor != null),
      isEmpty,
    );
  });

  testWidgets('follows the reading down the passage', (tester) async {
    await pump(tester, at(Duration.zero));
    expect(
      tester
          .getRect(find.textContaining('Last words.', findRichText: true))
          .top,
      greaterThan(400),
    );

    playback.next = at(Duration(milliseconds: offsetOf('Last words.') * 100));
    await tester.pumpAndSettle();

    final last = tester.getRect(
      find.textContaining('Last words.', findRichText: true),
    );
    expect(last.top, inInclusiveRange(0, 400));
  });

  testWidgets('follows the sentence within a block taller than the pane', (
    tester,
  ) async {
    final long = ReadAlongPassage.fromMarkdown(
      '${List.generate(60, (i) => 'Sentence $i runs on a while.').join(' ')}'
      ' The end.',
    );
    expect(long.blocks, hasLength(1));
    TtsPlaybackState reading(String sentence) => at(
      Duration(milliseconds: long.text.indexOf(sentence) * 100 + 50),
      text: long.text,
    );
    await pump(tester, reading('Sentence 0 '), shown: long);
    expect(styles(tester)['The end.']?.backgroundColor, isNull);

    playback.next = reading('The end.');
    await tester.pumpAndSettle();

    expect(styles(tester)['The end.']?.backgroundColor, isNotNull);
    final scrolled = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(scrolled.pixels, scrolled.maxScrollExtent);
    expect(scrolled.pixels, greaterThan(0));
  });

  testWidgets('stops following once the reader scrolls away, and offers to '
      'follow along again', (tester) async {
    await pump(tester, at(Duration(milliseconds: offsetOf('Two.') * 100)));
    expect(find.text('Follow along'), findsNothing);

    await tester.drag(find.byType(ReadAlongView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Follow along'), findsOneWidget);
    final two = find.textContaining('Two.', findRichText: true);
    expect(tester.getRect(two).bottom, lessThan(0));

    // The reading moves on; the view stays where the reader put it.
    playback.next = at(Duration(milliseconds: offsetOf('Three.') * 100));
    await tester.pumpAndSettle();
    expect(tester.getRect(two).bottom, lessThan(0));

    await tester.tap(find.text('Follow along'));
    await tester.pumpAndSettle();
    expect(find.text('Follow along'), findsNothing);
    expect(tester.getRect(two).top, inInclusiveRange(0, 400));
  });
}
