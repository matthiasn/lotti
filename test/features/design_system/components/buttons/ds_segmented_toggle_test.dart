import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';

enum _Mode { first, second, third }

Widget _wrap(Widget child) => makeTestableWidget2(
  Scaffold(body: Center(child: child)),
  mediaQueryData: const MediaQueryData(size: Size(800, 600)),
);

// Each segment stacks an invisible bold ghost under the visible label, so a
// plain find.text matches two Texts — the visible one is the Stack's last
// child.
Finder _visible(String label) => find.text(label).last;

void main() {
  group('DsSegmentedToggle', () {
    testWidgets('renders every segment label', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DsSegmentedToggle<_Mode>(
            selected: _Mode.first,
            onChanged: (_) {},
            segments: const [
              DsSegment(_Mode.first, 'Per day'),
              DsSegment(_Mode.second, 'Running total'),
            ],
          ),
        ),
      );

      expect(_visible('Per day'), findsOneWidget);
      expect(_visible('Running total'), findsOneWidget);
    });

    testWidgets('is as high as a finger needs when it is for touch', (
      tester,
    ) async {
      Future<double> height({required bool touch}) async {
        await tester.pumpWidget(
          _wrap(
            DsSegmentedToggle<_Mode>(
              selected: _Mode.first,
              touch: touch,
              onChanged: (_) {},
              segments: const [
                DsSegment(_Mode.first, 'Flight'),
                DsSegment(_Mode.second, 'Months'),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        // The frame around the segments does not answer a tap.
        return tester.getSize(find.byType(InkWell).first).height;
      }

      expect(
        await height(touch: true),
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
      expect(await height(touch: false), lessThan(kMinInteractiveDimension));
    });

    for (final (theme, name) in [
      (DesignSystemTheme.light(), 'light'),
      (DesignSystemTheme.dark(), 'dark'),
    ]) {
      testWidgets('the selected label is semibold and stands out from its tint '
          'in $name mode; others stay quiet', (tester) async {
        await tester.pumpWidget(
          makeTestableWidget2(
            Theme(
              data: theme,
              child: Scaffold(
                body: DsSegmentedToggle<_Mode>(
                  selected: _Mode.first,
                  onChanged: (_) {},
                  segments: const [
                    DsSegment(_Mode.first, 'Per day'),
                    DsSegment(_Mode.second, 'Running total'),
                  ],
                ),
              ),
            ),
          ),
        );

        final colors = tester
            .element(find.byType(DsSegmentedToggle<_Mode>))
            .designTokens
            .colors;
        final teal = colors.interactive.enabled;
        final selected = tester.widget<Text>(_visible('Per day')).style!;
        final unselected = tester.widget<Text>(_visible('Running total')).style;

        expect(
          selected.color,
          name == 'dark' ? teal : colors.text.highEmphasis,
        );
        expect(selected.fontWeight, FontWeight.w600);
        expect(unselected?.color, colors.text.mediumEmphasis);
        expect(unselected?.fontWeight, FontWeight.w500);

        final fill = Color.alphaBlend(
          teal.withValues(alpha: 0.18),
          colors.background.level02,
        );
        final a = Color.alphaBlend(selected.color!, fill).computeLuminance();
        final b = fill.computeLuminance();
        final contrast = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      });
    }

    testWidgets('each segment is announced as a selected/unselected button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          DsSegmentedToggle<_Mode>(
            selected: _Mode.first,
            onChanged: (_) {},
            segments: const [
              DsSegment(_Mode.first, 'Per day'),
              DsSegment(_Mode.second, 'Running total'),
            ],
          ),
        ),
      );

      // isSemantics (non-exhaustive) so InkWell's tap/focus actions
      // don't fail the match — we only assert the button role + selected state.
      expect(
        tester.getSemantics(_visible('Per day')),
        isSemantics(isButton: true, isSelected: true, label: 'Per day'),
      );
      expect(
        tester.getSemantics(_visible('Running total')),
        isSemantics(
          isButton: true,
          hasSelectedState: true,
          label: 'Running total',
        ),
      );
      handle.dispose();
    });

    testWidgets('is keyboard operable — Tab to a segment, Enter activates it', (
      tester,
    ) async {
      _Mode? received;
      await tester.pumpWidget(
        _wrap(
          DsSegmentedToggle<_Mode>(
            selected: _Mode.first,
            onChanged: (v) => received = v,
            segments: const [
              DsSegment(_Mode.first, 'Per day'),
              DsSegment(_Mode.second, 'Running total'),
            ],
          ),
        ),
      );

      // Tab into the first segment, then the second, and activate with Enter.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(received, _Mode.second);
    });

    testWidgets('tapping a segment reports its value', (tester) async {
      _Mode? received;
      await tester.pumpWidget(
        _wrap(
          DsSegmentedToggle<_Mode>(
            selected: _Mode.first,
            onChanged: (v) => received = v,
            segments: const [
              DsSegment(_Mode.first, 'Per day'),
              DsSegment(_Mode.second, 'Running total'),
            ],
          ),
        ),
      );

      await tester.tap(_visible('Running total'));
      await tester.pump();
      expect(received, _Mode.second);
    });

    testWidgets(
      'width is selection-invariant (the ghost reserves bold width)',
      (
        tester,
      ) async {
        DsSegmentedToggle<_Mode> build(_Mode selected) =>
            DsSegmentedToggle<_Mode>(
              selected: selected,
              onChanged: (_) {},
              segments: const [
                DsSegment(_Mode.first, 'Per day'),
                DsSegment(_Mode.second, 'Running total'),
              ],
            );

        await tester.pumpWidget(_wrap(build(_Mode.first)));
        final firstWidth = tester
            .getSize(find.byType(DsSegmentedToggle<_Mode>))
            .width;

        await tester.pumpWidget(_wrap(build(_Mode.second)));
        await tester.pump(const Duration(milliseconds: 200));
        final secondWidth = tester
            .getSize(find.byType(DsSegmentedToggle<_Mode>))
            .width;

        expect(secondWidth, firstWidth);
      },
    );

    testWidgets('expand mode fills its bounded width without overflowing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          // A bounded width is required: expand uses MainAxisSize.max.
          SizedBox(
            width: 360,
            child: DsSegmentedToggle<_Mode>(
              expand: true,
              selected: _Mode.first,
              onChanged: (_) {},
              segments: const [
                DsSegment(_Mode.first, 'Per day'),
                DsSegment(_Mode.second, 'Running total'),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsSegmentedToggle<_Mode>)).width, 360);
      expect(_visible('Per day'), findsOneWidget);
      expect(_visible('Running total'), findsOneWidget);
    });

    testWidgets('expand mode scales a long label instead of clipping it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 280,
            child: DsSegmentedToggle<_Mode>(
              expand: true,
              selected: _Mode.first,
              onChanged: (_) {},
              segments: const [
                DsSegment(_Mode.first, 'Tasks'),
                DsSegment(_Mode.second, 'Habits'),
                DsSegment(_Mode.third, 'Checklist items'),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final label = _visible('Checklist items');
      final fitted = find.ancestor(
        of: label,
        matching: find.byType(FittedBox),
      );
      expect(fitted, findsOneWidget);
      expect(
        tester.getSize(fitted).width,
        lessThan(tester.getSize(label).width),
      );
      expect(
        tester.getSemantics(label),
        isSemantics(
          isButton: true,
          hasSelectedState: true,
          label: 'Checklist items',
        ),
      );
    });

    testWidgets(
      'icon segments render the active glyph when selected (the base glyph '
      'otherwise), put the label on a tooltip, and report taps',
      (tester) async {
        _Mode? received;
        await tester.pumpWidget(
          _wrap(
            DsSegmentedToggle<_Mode>(
              selected: _Mode.first,
              onChanged: (v) => received = v,
              segments: const [
                DsSegment(
                  _Mode.first,
                  'Day',
                  icon: LottiIcons.star,
                  activeIcon: LottiIconsFilled.star,
                ),
                DsSegment(
                  _Mode.second,
                  'Night',
                  icon: LottiIcons.night,
                  activeIcon: LottiIconsFilled.moon,
                ),
              ],
            ),
          ),
        );

        // Selected → active glyph; unselected → the base glyph. No text.
        expect(find.byIcon(LottiIconsFilled.star), findsOneWidget);
        expect(find.byIcon(LottiIcons.star), findsNothing);
        expect(find.byIcon(LottiIcons.night), findsOneWidget);
        expect(find.byIcon(LottiIconsFilled.moon), findsNothing);
        expect(find.text('Day'), findsNothing);

        // The label rides a tooltip instead of visible text.
        expect(findMaterialTooltip('Day'), findsOneWidget);
        expect(findMaterialTooltip('Night'), findsOneWidget);

        // Tapping the inactive segment reports its value.
        await tester.tap(find.byIcon(LottiIcons.night));
        await tester.pump();
        expect(received, _Mode.second);
      },
    );
  });
}
