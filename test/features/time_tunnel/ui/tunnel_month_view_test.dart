import 'package:flutter_test/flutter_test.dart';

import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_quote_player.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

void main() {
  DateTime day(int day) => DateTime(2026, 11, day, 12);

  TunnelMoment event(
    int at,
    String title, {
    String? photo,
    double weight = 1,
  }) => TunnelMoment(
    id: title,
    at: day(at),
    title: title,
    cue: '$title it was.',
    weight: weight,
    photoPath: photo,
  );

  TunnelMoment said(int at, String words, {String? quote}) => TunnelMoment(
    id: words,
    at: day(at),
    title: words,
    cue: '',
    weight: 0,
    checkIn: TunnelCheckIn(
      kind: TunnelCheckInKind.goal,
      name: 'Ice journal',
      path: '/goals/details/coach/entries/$at',
      ownWords: words,
      recording: penguinRecording('$at', day(at), words, quote: quote),
    ),
  );

  final shelf = TunnelMoment(
    id: 'shelf',
    at: day(16),
    title: 'Ice shelf expedition',
    cue: 'Three weeks on the ice.',
    weight: 1,
    isSummary: true,
    summaryKind: TunnelCurrentKind.trip,
  );

  final full = [
    event(5, 'Sunrise', photo: 'sunrise.webp', weight: 3),
    event(11, 'Feast'),
    event(29, 'First snow'),
    shelf,
    said(20, 'We got the third verse.', quote: 'We got the third verse.'),
    said(21, 'Too much krill.'),
  ];

  Future<List<String>> pump(
    WidgetTester tester,
    List<TunnelMoment> moments, {
    List<TunnelTime> times = const [],
    bool isRead = true,
    bool isWide = false,
    double textScale = 1,
    String? shut,
    VoidCallback? onAll,
  }) async {
    final went = <String>[];
    final size = Size(isWide ? 900 : 390, 2400);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: TunnelMonthView(
            month: TunnelMonth(DateTime(2026, 11), moments, times),
            isRead: isRead,
            isWide: isWide,
            goTo: (path) => path == shut ? null : () => went.add(path),
            chapter: const Text('the chapter'),
            notes: const Text('the notes'),
            onAll: onAll,
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
      ),
    );
    await tester.pump();
    return went;
  }

  testWidgets('begins with its events, then the notes, and then the rest', (
    tester,
  ) async {
    await pump(tester, full, times: [(category: null, seconds: 5400)]);
    final order = [
      'November 2026',
      'Sunrise',
      'Feast',
      'First snow',
      'the notes',
      'Ice shelf expedition',
      '“We got the third verse.”',
      'Also this month',
      'Too much krill.',
      'Where the time went, 1h 30m tracked',
    ];
    final places = [
      for (final it in order) tester.getTopLeft(find.text(it)).dy,
    ];
    expect(places, [...places]..sort());
  });

  testWidgets('where there is room the notes stand beside the events', (
    tester,
  ) async {
    await pump(tester, full, isWide: true);
    final notes = tester.getTopLeft(find.text('the notes'));
    final feast = tester.getRect(find.text('Feast'));
    expect(notes.dx, greaterThan(feast.right));
    expect(notes.dy, lessThan(feast.bottom));
  });

  testWidgets('every memory leads to its original', (tester) async {
    final went = await pump(tester, full);
    for (final it in [
      'Sunrise',
      'Feast',
      'Ice shelf expedition',
      '“We got the third verse.”',
      'Too much krill.',
    ]) {
      await tester.tapAt(tester.getCenter(find.text(it)));
    }
    expect(went, [
      '/events/Sunrise',
      '/events/Feast',
      '/projects/shelf',
      '/goals/details/coach/entries/20',
      '/goals/details/coach/entries/21',
    ]);
    // The best words can be heard, beside the way to all of them.
    expect(find.byType(TunnelQuotePlayer), findsOneWidget);
  });

  testWidgets('a post says where it was, and leads to its entry', (
    tester,
  ) async {
    final post = penguinPost('post', day(9));
    final went = await pump(tester, [
      TunnelMoment(
        id: post.id,
        at: post.at,
        title: post.checkIn.words!,
        cue: '',
        weight: 0,
        checkIn: post.checkIn,
      ),
    ]);
    expect(find.byIcon(LottiIcons.chat), findsOneWidget);
    expect(find.text('Facebook · Nov 9'), findsOneWidget);
    await tester.tap(find.text('The herring have names.'));
    expect(went, ['/journal/post']);
  });

  testWidgets('one whose tab is off leads nowhere, and is there', (
    tester,
  ) async {
    final went = await pump(tester, full, shut: '/events/Feast');
    await tester.tapAt(tester.getCenter(find.text('Feast')));
    expect(went, isEmpty);
  });

  testWidgets('of many events it shows the strongest, and all when asked', (
    tester,
  ) async {
    await pump(tester, [
      for (var i = 1; i <= 20; i++)
        event(i, 'Dive $i', weight: i % 4 == 0 ? 3 : 1),
    ]);
    Iterable<String?> shown() => tester
        .widgetList<Text>(find.textContaining(RegExp(r'^Dive \d+$')))
        .map((it) => it.data);
    expect(shown(), ['Dive 4', 'Dive 8', 'Dive 12', 'Dive 16', 'Dive 20']);
    await tester.tap(find.text('Show all (20)'));
    await tester.pump();
    expect(shown(), [for (var i = 1; i <= 20; i++) 'Dive $i']);
    expect(find.textContaining('Show all'), findsNothing);
  });

  testWidgets('one more event than fits is shown in place of a button', (
    tester,
  ) async {
    await pump(tester, [for (var i = 1; i <= 6; i++) event(i, 'Dive $i')]);
    expect(find.textContaining('Show all'), findsNothing);
    expect(find.text('Dive 6'), findsOneWidget);
  });

  testWidgets('says that it is empty once it is read, and takes notes all '
      'the same', (tester) async {
    await pump(tester, const [], isRead: false);
    expect(find.text('No memories'), findsNothing);
    expect(find.text('the notes'), findsOneWidget);
    await pump(tester, const []);
    expect(find.text('No memories'), findsOneWidget);
  });

  testWidgets('leads back to all months where they are not beside it', (
    tester,
  ) async {
    var all = 0;
    await pump(tester, full, onAll: () => all++);
    await tester.tap(find.text('All months'));
    expect(all, 1);
    await pump(tester, full);
    expect(find.text('All months'), findsNothing);
  });

  testWidgets('in twice the text size nothing runs over', (tester) async {
    for (final isWide in [false, true]) {
      await pump(
        tester,
        full,
        times: [(category: null, seconds: 5400)],
        textScale: 2,
        isWide: isWide,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
