import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_check_in_words.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_quote_player.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

const _words =
    'Choir went late again. We finally got the third verse, and nobody '
    'wanted to leave the hall. I should go to bed earlier though.';
const _quote =
    'We finally got the third verse, and nobody wanted to leave the hall.';

class _Year extends TunnelYearController {
  @override
  Future<TunnelYear> build() async => penguinTunnelYear();
}

const _summary = 'The choir got the third verse and stayed on.';

void main() {
  final at = DateTime(2026, 12, 19, 21);
  final choose = find.byKey(const ValueKey('timeTunnelChooseQuote'));
  final remove = find.byKey(const ValueKey('timeTunnelRemoveQuote'));
  late List<AudioHighlight> saved;
  late Future<bool> Function() save;
  late TunnelMoment moment;

  setUp(() {
    saved = [];
    save = () async => true;
  });

  JournalAudio recording({String? quote, bool timed = true}) =>
      penguinRecording('said', at, _words, quote: quote, timed: timed);

  Future<void> pump(
    WidgetTester tester, {
    String? summary = _summary,
    String? ownWords = _words,
    JournalAudio? recording,
  }) => tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Scaffold(
        body: SingleChildScrollView(
          child: TunnelCheckInWords(
            moment: moment = TunnelMoment(
              id: 'said',
              at: at,
              title: '',
              cue: '',
              weight: 0,
              checkIn: TunnelCheckIn(
                kind: TunnelCheckInKind.goal,
                name: 'Ice journal',
                path: '/goals/details/coach/entries/said',
                summary: summary,
                ownWords: ownWords,
                recording: recording,
              ),
            ),
            onHighlight: (highlight) {
              saved.add(highlight);
              return save();
            },
          ),
        ),
      ),
      overrides: [tunnelYearControllerProvider.overrideWith(_Year.new)],
    ),
  );

  testWidgets('leads with the best moment, to be heard, then the summary and '
      'all of the words', (tester) async {
    await pump(tester, recording: recording(quote: _quote));

    final quote = find.text('“$_quote”');
    expect(tester.widget<Text>(quote).style!.fontStyle, FontStyle.italic);
    expect(find.byType(TunnelQuotePlayer), findsOneWidget);
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    expect(top(quote), lessThan(top(find.text(_summary))));
    expect(top(find.text(_summary)), lessThan(top(find.text(_words))));
    expect(find.text('In your own words'), findsOneWidget);
    expect(find.text('Play the whole recording'), findsOneWidget);
    expect(find.byType(RecordingPlayback), findsOneWidget);
  });

  testWidgets('a passage nobody timed has no play button of its own', (
    tester,
  ) async {
    await pump(tester, recording: recording(quote: _quote, timed: false));
    expect(find.text('“$_quote”'), findsOneWidget);
    expect(find.byType(TunnelQuotePlayer), findsNothing);
    expect(find.text('Play the whole recording'), findsOneWidget);
  });

  testWidgets('leads with the summary where no moment stands out', (
    tester,
  ) async {
    await pump(tester, recording: recording());
    expect(find.text(_summary), findsOneWidget);
    expect(find.text(_words), findsOneWidget);
    expect(choose, findsOneWidget);
    expect(remove, findsNothing);
  });

  testWidgets('what was typed is said once, and has nothing to play or '
      'choose', (tester) async {
    await pump(tester, summary: null);
    expect(find.text(_words), findsOneWidget);
    expect(find.text('In your own words'), findsNothing);
    expect(find.byType(RecordingPlayback), findsNothing);
    expect(choose, findsNothing);
  });

  testWidgets('a recording nobody wrote down has the name of its goal, and '
      'can be heard', (tester) async {
    await pump(
      tester,
      summary: null,
      ownWords: null,
      recording: penguinRecording('said', at, ''),
    );
    expect(find.text('Ice journal'), findsOneWidget);
    expect(find.text('Play the whole recording'), findsOneWidget);
    expect(choose, findsNothing);
  });

  testWidgets('a note beside a recording nobody wrote down offers no passage '
      'of it to choose', (tester) async {
    await pump(
      tester,
      summary: null,
      ownWords: 'A long walk.',
      recording: penguinRecording('said', at, ''),
    );
    expect(find.text('A long walk.'), findsOneWidget);
    expect(find.byType(RecordingPlayback), findsOneWidget);
    expect(choose, findsNothing);
  });

  testWidgets('long words unfold on a tap and fold again', (tester) async {
    final long = List.filled(40, _words).join(' ');
    await pump(tester, ownWords: long);
    double height() => tester.getSize(find.text(long)).height;
    final folded = height();
    await tester.tap(find.text(long));
    await tester.pump();
    expect(height(), greaterThan(folded * 3));
    await tester.tapAt(
      tester.getTopLeft(find.text(long)) + const Offset(20, 10),
    );
    await tester.pump();
    expect(height(), folded);
  });

  testWidgets('another passage is chosen by a tap on it, shows at once and is '
      'saved as the choice of the owner', (tester) async {
    await pump(tester, recording: recording(quote: _quote));
    await tester.ensureVisible(choose);
    await tester.tap(choose);
    await tester.pump();
    expect(find.text('Tap the words worth hearing again.'), findsOneWidget);
    expect(find.text('Choir went late again.'), findsOneWidget);

    await tester.tap(find.text('Choir went late again.'));
    await tester.pump();
    expect(saved, const [
      AudioHighlight(
        source: AudioHighlightSource.user,
        quote: 'Choir went late again.',
      ),
    ]);
    expect(find.text('“Choir went late again.”'), findsOneWidget);
    expect(find.text('“$_quote”'), findsNothing);
  });

  testWidgets('choosing can be left as it was', (tester) async {
    await pump(tester, recording: recording(quote: _quote));
    await tester.ensureVisible(choose);
    await tester.tap(choose);
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    expect(find.text('“$_quote”'), findsOneWidget);
    expect(saved, isEmpty);
  });

  testWidgets('a moment can be taken away, and comes back when that was not '
      'saved', (tester) async {
    final saving = Completer<bool>();
    save = () => saving.future;
    await pump(tester, recording: recording(quote: _quote));
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pump();
    expect(saved, const [AudioHighlight(source: AudioHighlightSource.user)]);
    expect(find.text('“$_quote”'), findsNothing);
    expect(find.text(_summary), findsOneWidget);
    // Nothing can be chosen that would not be saved.
    await tester.tap(choose);
    await tester.pump();
    expect(find.text('Cancel'), findsNothing);

    saving.complete(false);
    await tester.pump();
    await tester.pump();
    expect(find.text('“$_quote”'), findsOneWidget);
    await tester.tap(choose);
    await tester.pump();
    expect(find.text('Cancel'), findsOneWidget);
  });

  /// The year comes back with [quote] stored as the best moment.
  void stored(WidgetTester tester, String quote) {
    final year = penguinTunnelYear();
    ProviderScope.containerOf(tester.element(find.byType(TunnelCheckInWords)))
        .read(tunnelYearControllerProvider.notifier)
        .state = AsyncData(
      TunnelYear(
        now: year.now,
        weeks: year.weeks,
        currents: year.currents,
        moments: [
          TunnelMoment(
            id: moment.id,
            at: at,
            title: '',
            cue: '',
            weight: 0,
            checkIn: moment.checkIn!.withRecording(recording(quote: quote)),
          ),
        ],
      ),
    );
  }

  testWidgets('a card opened while a choice was still being saved shows it '
      'once the year has it', (tester) async {
    await pump(tester, recording: recording(quote: _quote));
    await tester.pump();
    stored(tester, 'Choir went late again.');
    await tester.pump();
    expect(find.text('“Choir went late again.”'), findsOneWidget);
    expect(saved, isEmpty);
  });

  testWidgets('a choice that fails goes back to what was stored meanwhile', (
    tester,
  ) async {
    final saving = Completer<bool>();
    save = () => saving.future;
    await pump(tester, recording: recording(quote: _quote));
    await tester.pump();
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pump();

    stored(tester, 'Choir went late again.');
    await tester.pump();
    expect(find.text('“Choir went late again.”'), findsNothing);
    saving.complete(false);
    await tester.pump();
    await tester.pump();
    expect(find.text('“Choir went late again.”'), findsOneWidget);
  });

  testWidgets('the words unfold from the keyboard too', (tester) async {
    final long = List.filled(30, _words).join(' ');
    await pump(tester, ownWords: long);
    final folded = tester.getSize(find.text(long)).height;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(tester.getSize(find.text(long)).height, greaterThan(folded * 3));
  });
}
