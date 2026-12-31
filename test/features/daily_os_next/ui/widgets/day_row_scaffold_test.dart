import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

const _child = Key('child');
const _leading = Key('leading');
const _trailing = Key('trailing');

Future<void> _pump(
  WidgetTester tester, {
  String time = '9:00 AM',
  String? overline,
  Widget? trailing,
  Widget? below,
  Widget? timeMark,
  bool active = false,
  double? firstLine,
  double width = 600,
  double textScale = 1,
  bool isNarrow = false,
  bool isPhone = false,
}) async {
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: DayRowScaffold(
            time: time,
            timeOverline: overline,
            timeMark: timeMark,
            firstLine: firstLine,
            leading: const SizedBox.square(key: _leading, dimension: 4),
            trailing: trailing,
            below: below,
            active: active,
            isNarrow: isNarrow,
            child: const Text('Words', key: _child),
          ),
        ),
      ),
      mediaQueryData: MediaQueryData(
        size: Size(isPhone ? width : max(width, kDesktopBreakpoint), 800),
        textScaler: TextScaler.linear(textScale),
      ),
    ),
  );
}

DsTokens _tokens(WidgetTester tester) =>
    tester.element(find.byType(DayRowScaffold)).designTokens;

void main() {
  group('DayRowScaffold', () {
    testWidgets('a narrow one gives the room of AM and PM to the words, and '
        'still tells them', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      final wide = tester.getSize(find.byKey(_child));
      final words = tester.getTopLeft(find.byKey(_child)).dx;
      expect(find.text('9:00 AM'), findsOneWidget);
      await _pump(tester, isNarrow: true);
      expect(find.text('9:00'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('9:00 AM')), findsOneWidget);
      expect(tester.getTopLeft(find.byKey(_child)).dx, lessThan(words - 16));
      expect(tester.getSize(find.byKey(_child)).height, wide.height);
      handle.dispose();
    });

    testWidgets('the words start on one line whether the row has a time, a '
        'mark in its place or neither', (tester) async {
      const meta = Key('meta');
      await _pump(tester, below: const Text('Meta', key: meta));
      final words = tester.getTopLeft(find.byKey(_child)).dx;

      await _pump(
        tester,
        time: '',
        below: const Text('Meta', key: meta),
      );
      expect(tester.getTopLeft(find.byKey(_child)).dx, words);
      expect(tester.getTopLeft(find.byKey(meta)).dx, words);

      const mark = Key('mark');
      await _pump(
        tester,
        time: '',
        timeMark: const SizedBox.square(key: mark, dimension: 10),
      );
      expect(tester.getTopLeft(find.byKey(_child)).dx, words);
      final column = tester.getRect(find.byKey(const Key('day_row_time')));
      final box = tester.getRect(find.byKey(mark));
      expect(box.right, column.right);
      // Level with the mark beside it.
      expect(
        box.center.dy,
        closeTo(tester.getCenter(find.byKey(_leading)).dy, 0.5),
      );
    });

    testWidgets('is at least a tap target tall', (tester) async {
      await _pump(tester);

      expect(
        tester.getSize(find.byType(DayRowScaffold)).height,
        greaterThanOrEqualTo(TapTargets.minimum),
      );
    });

    testWidgets(
      'lays out time, gutter, mark slot, gap and words on fixed lines',
      (tester) async {
        await _pump(tester);
        final tokens = _tokens(tester);
        final time = tester.getRect(find.byKey(const Key('day_row_time')));

        // The column as wide as the clock needs.
        expect(time.left, tokens.spacing.cardPadding);
        expect(
          time.width,
          DayRowScaffold.timeColumnWidth(
            tester.element(find.byType(DayRowScaffold)),
          ),
        );
        // The 4 px mark is centred in a caption-glyph-wide slot.
        final slot = tokens.typography.size.caption;
        final markLeft = time.right + tokens.spacing.step2;
        expect(
          tester.getCenter(find.byKey(_leading)).dx,
          closeTo(markLeft + slot / 2, 0.01),
        );
        expect(
          tester.getTopLeft(find.byKey(_child)).dx,
          closeTo(markLeft + slot + tokens.spacing.step3, 0.01),
        );
        // wordsInset names the same edge, from the row's inner edge.
        expect(
          tokens.spacing.cardPadding +
              DayRowScaffold.wordsInset(
                tester.element(find.byType(DayRowScaffold)),
              ),
          closeTo(tester.getTopLeft(find.byKey(_child)).dx, 0.01),
        );
      },
    );

    testWidgets('a wide pane insets the row by the card padding', (
      tester,
    ) async {
      await _pump(tester, width: kDesktopBreakpoint + 100);
      final tokens = _tokens(tester);

      expect(
        tester.getTopLeft(find.byKey(const Key('day_row_time'))).dx,
        tokens.spacing.cardPadding,
      );
    });

    testWidgets(
      "the time column is as wide as the device clock's widest time, and "
      'grows with the text size',
      (tester) async {
        // A 12-hour clock's widest time is a two-digit hour with its period.
        await _pump(tester, time: '10:55 PM');
        final width = tester
            .getSize(find.byKey(const Key('day_row_time')))
            .width;
        final text = tester.getSize(find.text('10:55 PM')).width;
        expect(width, greaterThanOrEqualTo(text));
        expect(width, lessThan(text + 2), reason: 'no width spent on a guess');

        await _pump(tester, time: '10:55 PM', textScale: 1.5);
        expect(
          tester.getSize(find.byKey(const Key('day_row_time'))).width,
          greaterThan(width * 1.4),
        );
      },
    );

    testWidgets("the column fits a long 'Now' under the time", (tester) async {
      await _pump(tester, overline: 'Now');
      final column = tester.getSize(find.byKey(const Key('day_row_time')));
      expect(
        column.width,
        greaterThanOrEqualTo(tester.getSize(find.text('Now')).width),
      );
    });

    testWidgets(
      'below starts under the words and runs under the trailing column',
      (tester) async {
        await _pump(
          tester,
          trailing: const SizedBox.square(key: _trailing, dimension: 10),
          below: const SizedBox(key: Key('below'), height: 10),
        );
        final below = tester.getRect(find.byKey(const Key('below')));

        expect(
          below.left,
          closeTo(tester.getTopLeft(find.byKey(_child)).dx, 0.01),
        );
        expect(
          below.right,
          closeTo(tester.getTopRight(find.byKey(_trailing)).dx, 0.01),
        );
        expect(
          below.top,
          greaterThan(tester.getBottomLeft(find.byKey(_child)).dy - 0.01),
        );
      },
    );

    group('on a phone', () {
      const long = Key('below');
      const below = SizedBox(key: long, height: 10, width: double.infinity);

      testWidgets(
        'the mark, the time, Now and the trailing lead, and the words '
        'get the full width under them',
        (tester) async {
          await _pump(
            tester,
            overline: 'Now',
            trailing: const SizedBox.square(key: _trailing, dimension: 10),
            below: below,
            width: 390,
            isPhone: true,
          );
          final tokens = _tokens(tester);
          final words = tester.getRect(find.byKey(_child));
          final context = tester.element(find.byType(DayRowScaffold));

          expect(words.left, tokens.spacing.step4);
          expect(words.right, 390 - tokens.spacing.step4);
          expect(DayRowScaffold.wordsInset(context), 0);
          expect(tester.getRect(find.byKey(long)).left, words.left);
          expect(tester.getRect(find.byKey(long)).right, words.right);
          final time = tester.getRect(find.text('9:00 AM'));
          final now = tester.getRect(find.text('Now'));
          expect(now.left, greaterThan(time.right));
          expect(
            tester.getCenter(find.byKey(_leading)).dx,
            lessThan(time.left),
          );
          for (final head in [
            time,
            now,
            tester.getRect(find.byKey(_trailing)),
          ]) {
            expect(head.bottom, lessThanOrEqualTo(words.top));
          }
        },
      );

      testWidgets('a row with only its mark and a chevron stays on one line; a '
          'figure or a mark for the time goes above', (tester) async {
        Future<bool> isAbove(Widget trailing, {Widget? timeMark}) async {
          await _pump(
            tester,
            time: '',
            timeMark: timeMark,
            trailing: trailing,
            width: 390,
            isPhone: true,
          );
          return tester.getCenter(find.byType(DayRowTrailing)).dy <
              tester.getTopLeft(find.byKey(_child)).dy;
        }

        const chevron = DayRowTrailing(icon: Icons.chevron_right);
        expect(await isAbove(chevron), isFalse);
        expect(await isAbove(const DayRowTrailing(figure: '1h')), isTrue);
        expect(await isAbove(const DayRowTrailing(progress: 0.4)), isTrue);
        expect(
          await isAbove(chevron, timeMark: const SizedBox.square(dimension: 9)),
          isTrue,
        );
      });

      testWidgets('the figure of a row without a time stands in its place, '
          'before the bar; with a time it stays at the end', (tester) async {
        Future<Rect> figure(String time) async {
          await _pump(
            tester,
            time: time,
            trailing: const DayRowTrailing(figure: '1h 50m', progress: 0.4),
            width: 390,
            isPhone: true,
          );
          expect(find.text('1h 50m'), findsOneWidget);
          return tester.getRect(find.text('1h 50m'));
        }

        final alone = await figure('');
        expect(alone.left, lessThan(100));
        expect(
          alone.right,
          lessThan(tester.getTopLeft(find.byType(DayProgressBar)).dx),
        );
        expect((await figure('9:00 AM')).left, greaterThan(200));
      });

      testWidgets(
        'at a large text size a wide pane keeps its columns, a narrow list '
        'in one does not',
        (
          tester,
        ) async {
          Future<bool> isStacked({required bool isNarrow}) async {
            await _pump(
              tester,
              width: kDesktopBreakpoint,
              textScale: 2,
              isNarrow: isNarrow,
            );
            return tester.getTopLeft(find.byKey(_child)).dy >=
                tester.getRect(find.byKey(const Key('day_row_time'))).bottom;
          }

          expect(await isStacked(isNarrow: false), isFalse);
          expect(await isStacked(isNarrow: true), isTrue);
        },
      );
    });

    testWidgets('an active row carries a teal edge at its start', (
      tester,
    ) async {
      await _pump(tester, active: true);
      final tokens = _tokens(tester);
      final edge = find.byKey(const Key('day_row_active_edge'));

      expect(edge, findsOneWidget);
      expect(tester.getSize(edge).width, tokens.spacing.step1);
      expect(
        tester.getSize(edge).height,
        tester.getSize(find.byType(DayRowScaffold)).height,
      );
      expect(
        tester
            .widget<ColoredBox>(
              find.descendant(of: edge, matching: find.byType(ColoredBox)),
            )
            .color,
        tokens.colors.interactive.enabled,
      );
    });

    testWidgets('a row at rest has no edge', (tester) async {
      await _pump(tester);
      expect(find.byKey(const Key('day_row_active_edge')), findsNothing);
    });

    testWidgets('the time is a quiet, tabular, right-aligned caption', (
      tester,
    ) async {
      await _pump(tester);
      final tokens = _tokens(tester);
      final time = tester.widget<Text>(find.text('9:00 AM'));

      expect(time.textAlign, TextAlign.end);
      expect(time.style!.color, tokens.colors.text.lowEmphasis);
      expect(time.style!.fontFeatures, dayFigures);
      expect(
        tester.getTopRight(find.text('9:00 AM')).dx,
        closeTo(
          tester.getTopRight(find.byKey(const Key('day_row_time'))).dx,
          0.01,
        ),
      );
    });

    testWidgets(
      'an overline sits under the time, in the teal of the edge of a row '
      'under way',
      (
        tester,
      ) async {
        Color? ink() => tester.widget<Text>(find.text('Now')).style!.color;
        await _pump(tester, overline: 'Now');
        final colors = _tokens(tester).colors;
        expect(ink(), colors.text.mediumEmphasis);

        await _pump(tester, overline: 'Now', active: true);
        expect(ink(), colors.interactive.enabled);
        expect(
          tester.getTopLeft(find.text('Now')).dy,
          greaterThan(tester.getTopLeft(find.text('9:00 AM')).dy),
        );
      },
    );

    testWidgets('without an overline the time stands alone', (tester) async {
      await _pump(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('day_row_time')),
          matching: find.byType(Text),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a trailing widget follows the words, a step3 apart', (
      tester,
    ) async {
      await _pump(
        tester,
        trailing: const SizedBox.square(key: _trailing, dimension: 10),
      );
      final tokens = _tokens(tester);

      // The words take the room left; the trailing ends on the inset.
      expect(
        tester.getTopLeft(find.byKey(_trailing)).dx,
        closeTo(
          tester.getTopRight(find.byType(Expanded).first).dx +
              tokens.spacing.step3,
          0.01,
        ),
      );
      expect(
        tester.getTopRight(find.byKey(_trailing)).dx,
        closeTo(600 - tokens.spacing.cardPadding, 0.01),
      );
    });

    testWidgets('the mark centres on a taller first line', (tester) async {
      await _pump(tester, firstLine: 40);
      final tokens = _tokens(tester);
      final rowTop = tester.getTopLeft(find.byType(DayRowScaffold)).dy;

      // The 4 px mark sits in a caption-wide slot centred on a 40 px line.
      final slot = tokens.typography.size.caption;
      expect(
        tester.getCenter(find.byKey(_leading)).dy - rowTop,
        closeTo(tokens.spacing.step3 + (40 - slot) / 2 + slot / 2, 0.01),
      );
    });
  });

  group('DayRowTrailing', () {
    Future<void> pumpTrailing(WidgetTester tester, Widget child) =>
        tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Align(alignment: Alignment.topLeft, child: child),
          ),
        );

    testWidgets('a figure, then the chevron slot', (tester) async {
      await pumpTrailing(
        tester,
        const DayRowTrailing(figure: '1h 30m', icon: LottiIcons.chevronRight),
      );
      final tokens = tester.element(find.byType(DayRowTrailing)).designTokens;

      final figure = tester.widget<Text>(find.text('1h 30m'));
      expect(figure.style!.color, tokens.colors.text.mediumEmphasis);
      expect(figure.style!.fontFeatures, dayFigures);
      expect(
        tester.getTopLeft(find.byIcon(LottiIcons.chevronRight)).dx -
            tester.getTopRight(find.text('1h 30m')).dx,
        closeTo(tokens.spacing.step2, 0.01),
      );
    });

    testWidgets(
      'an empty slot keeps its width, so figures end on one edge',
      (tester) async {
        await pumpTrailing(
          tester,
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DayRowTrailing(figure: '45m', icon: LottiIcons.chevronRight),
              DayRowTrailing(figure: '45m'),
            ],
          ),
        );
        final tokens = tester.element(find.byType(Column)).designTokens;
        final figures = tester.widgetList(find.text('45m')).toList();
        expect(figures, hasLength(2));
        final rights = [
          for (final e in find.text('45m').evaluate())
            tester.getTopRight(find.byWidget(e.widget)).dx,
        ];
        expect(rights.first, closeTo(rights.last, 0.01));
        expect(
          tester.getSize(find.byType(DayRowTrailing).last).width -
              tester.getSize(find.text('45m').last).width,
          closeTo(
            tokens.spacing.step2 + tokens.typography.size.subtitle2,
            0.01,
          ),
        );
      },
    );

    testWidgets('a bar has one size and one end, in place of the figure and '
        'under it', (tester) async {
      await pumpTrailing(
        tester,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            DayRowTrailing(progress: 0.5, icon: LottiIcons.chevronRight),
            DayRowTrailing(
              figure: '45m',
              progress: 1.4,
              progressColor: Colors.orange,
            ),
          ],
        ),
      );
      final tokens = tester.element(find.byType(Column).first).designTokens;
      final bars = find.byType(LinearProgressIndicator);
      final alone = tester.getRect(bars.first);
      final under = tester.getRect(bars.last);
      expect(alone.size, Size(tokens.spacing.step10, tokens.spacing.step2));
      expect(under.size, alone.size);
      expect(under.right, closeTo(alone.right, 0.01));
      expect(
        under.top,
        greaterThan(tester.getBottomLeft(find.text('45m')).dy),
      );
      LinearProgressIndicator bar(Finder f) => tester.widget(f);
      expect(bar(bars.first).value, 0.5);
      expect(bar(bars.first).color, tokens.colors.interactive.enabled);
      // Past its end it is drawn full, in the colour it was given.
      expect(bar(bars.last).value, 1);
      expect(bar(bars.last).color, Colors.orange);
    });

    testWidgets('a slot alone, with no figure', (tester) async {
      await pumpTrailing(
        tester,
        const DayRowTrailing(icon: LottiIcons.chevronDown),
      );

      expect(find.byIcon(LottiIcons.chevronDown), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });
  });

  group('DayCategoryDot', () {
    testWidgets('a step2 circle in the category colour, named by a tooltip', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const Center(
            child: DayCategoryDot(colorHex: '#E879F9', name: 'Home'),
          ),
        ),
      );
      final tokens = tester.element(find.byType(DayCategoryDot)).designTokens;

      expect(
        tester.getSize(find.byType(DayCategoryDot)),
        Size.square(tokens.spacing.step2),
      );
      final decoration =
          tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration
              as BoxDecoration;
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.color, const Color(0xFFE879F9));
      expect(tester.widget<Tooltip>(find.byType(Tooltip)).message, 'Home');
    });

    testWidgets('without a name it has no tooltip; a bad colour is grey', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const Center(child: DayCategoryDot(colorHex: '')),
        ),
      );

      expect(find.byType(Tooltip), findsNothing);
      final decoration =
          tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration
              as BoxDecoration;
      expect(decoration.color, Colors.grey);
    });
  });
}
