import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  group('DesignSystemChip', () {
    testWidgets(
      'compact touch pills respond at the edge of a forty-pixel target',
      (tester) async {
        var taps = 0;
        await _pumpChip(
          tester,
          DesignSystemChip(
            label: 'Notes',
            outlined: true,
            size: DesignSystemChipSize.compactPillTouch,
            onPressed: () => taps++,
          ),
        );
        final target = find.byType(InkWell).first;
        final rect = tester.getRect(target);
        expect(rect.height, greaterThanOrEqualTo(40));
        final painted = tester.getRect(find.byType(Ink).first);
        expect(painted.height, lessThan(rect.height));
        expect(painted.center.dy, rect.center.dy);
        expect(painted.contains(rect.topCenter + const Offset(0, 1)), isFalse);
        await tester.tapAt(rect.topCenter + const Offset(0, 1));
        expect(taps, 1);
        expect(
          tester.widget<Text>(find.text('Notes')).style?.fontSize ??
              DefaultTextStyle.of(
                tester.element(find.text('Notes')),
              ).style.fontSize,
          dsTokensLight.typography.styles.others.caption.fontSize,
        );
      },
    );

    testWidgets(
      "a touch pill keeps the compact touch pill's target and type, with a "
      'taller pill inside it: two rows of them stand closer than their own '
      'height',
      (tester) async {
        Future<({Rect target, Rect painted})> measure(
          DesignSystemChipSize size,
        ) async {
          await _pumpChip(
            tester,
            DesignSystemChip(
              label: 'Notes',
              outlined: true,
              size: size,
              onPressed: () {},
            ),
          );
          return (
            target: tester.getRect(find.byType(InkWell).first),
            painted: tester.getRect(find.byType(Ink).first),
          );
        }

        final compact = await measure(DesignSystemChipSize.compactPillTouch);
        final pill = await measure(DesignSystemChipSize.pillTouch);

        // The same target, the same caption type.
        expect(pill.target.height, compact.target.height);
        expect(
          DefaultTextStyle.of(
            tester.element(find.text('Notes')),
          ).style.fontSize,
          dsTokensLight.typography.styles.others.caption.fontSize,
        );
        // More of it is drawn, centred in it, and still inside it.
        expect(pill.painted.height, greaterThan(compact.painted.height));
        expect(pill.painted.height, lessThan(pill.target.height));
        expect(pill.painted.center.dy, pill.target.center.dy);
        // What two stacked rows leave between their pills is less than a
        // pill; for the compact one it is more.
        expect(
          pill.target.height - pill.painted.height,
          lessThan(pill.painted.height),
        );
        expect(
          compact.target.height - compact.painted.height,
          greaterThan(compact.painted.height),
        );
      },
    );

    testWidgets('a muted label wears the medium-emphasis ink, any other '
        'the high-emphasis one', (tester) async {
      Future<Color?> labelInk({required bool muted}) async {
        await _pumpChip(
          tester,
          DesignSystemChip(
            label: 'No due date',
            outlined: true,
            mutedLabel: muted,
            onPressed: () {},
          ),
        );
        return DefaultTextStyle.of(
          tester.element(find.text('No due date')),
        ).style.color;
      }

      final muted = await labelInk(muted: true);
      final plain = await labelInk(muted: false);
      final ds = tester.element(find.byType(DesignSystemChip)).designTokens;
      expect(muted, ds.colors.text.mediumEmphasis);
      expect(plain, ds.colors.text.highEmphasis);
      expect(muted, isNot(plain));
    });

    testWidgets('a touch pill answers a tap at the edge of its target', (
      tester,
    ) async {
      var taps = 0;
      await _pumpChip(
        tester,
        DesignSystemChip(
          label: 'Notes',
          outlined: true,
          size: DesignSystemChipSize.pillTouch,
          onPressed: () => taps++,
        ),
      );
      final rect = tester.getRect(find.byType(InkWell).first);
      final painted = tester.getRect(find.byType(Ink).first);
      expect(painted.contains(rect.topCenter + const Offset(0, 1)), isFalse);

      await tester.tapAt(rect.topCenter + const Offset(0, 1));

      expect(taps, 1);
    });

    for (final size in [
      DesignSystemChipSize.compactPillTouch,
      DesignSystemChipSize.pillTouch,
    ]) {
      testWidgets('${size.name} answers pointer and keyboard on the pill, not '
          'on the target around it', (tester) async {
        // Off the chip, which sits in the corner.
        const away = Offset(700, 500);
        await _pumpChip(
          tester,
          DesignSystemChip(
            label: 'Notes',
            size: size,
            onPressed: () {},
          ),
        );
        final colors = dsTokensLight.colors.surface;
        final resting = _chipDecoration(tester).color;
        final ink = tester.widget<InkWell>(find.byType(InkWell)).overlayColor;
        for (final state in [
          WidgetState.hovered,
          WidgetState.pressed,
          WidgetState.focused,
        ]) {
          expect(ink?.resolve({state}), Colors.transparent);
        }

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: away);
        await mouse.moveTo(tester.getCenter(find.byType(DesignSystemChip)));
        await tester.pump();
        expect(_chipDecoration(tester).color, colors.hover);
        await mouse.moveTo(away);
        await tester.pump();
        expect(_chipDecoration(tester).color, resting);
      });
    }

    for (final outlined in [false, true]) {
      testWidgets('a selected touch pill, outlined $outlined, wears a ring '
          'under keyboard focus, keeps its fill and does not move', (
        tester,
      ) async {
        await _pumpChip(
          tester,
          DesignSystemChip(
            label: 'Notes',
            size: DesignSystemChipSize.compactPillTouch,
            selected: true,
            outlined: outlined,
            onPressed: () {},
          ),
        );
        BorderSide side() =>
            (_chipDecoration(tester).shape as RoundedRectangleBorder).side;
        final fill = _chipDecoration(tester).color;
        final label = tester.getRect(find.text('Notes'));
        final pill = tester.getSize(find.byType(Ink));
        expect(side().width, outlined ? 1 : 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(side().width, 2);
        expect(side().color, dsTokensLight.colors.interactive.enabled);
        expect(_chipDecoration(tester).color, fill);
        expect(tester.getRect(find.text('Notes')), label);
        expect(tester.getSize(find.byType(Ink)), pill);
      });
    }

    testWidgets(
      'outlined filters stay quiet until selected and retain activation semantics',
      (tester) async {
        var taps = 0;
        Future<void> pump({required bool selected}) => _pumpChip(
          tester,
          DesignSystemChip(
            label: 'Notes',
            semanticsLabel: 'Notes',
            outlined: true,
            selected: selected,
            size: DesignSystemChipSize.compactPill,
            onPressed: () => taps++,
          ),
        );
        await pump(selected: false);
        expect(_chipDecoration(tester).color, Colors.transparent);
        expect(
          (_chipDecoration(tester).shape as RoundedRectangleBorder).side.color,
          dsTokensLight.colors.decorative.level01,
        );
        await tester.tap(find.text('Notes'));
        expect(taps, 1);
        await pump(selected: true);
        expect(
          _chipDecoration(tester).color,
          dsTokensLight.colors.surface.active,
        );
        expect(
          (_chipDecoration(tester).shape as RoundedRectangleBorder).side.color,
          dsTokensLight.colors.interactive.enabled,
        );
        final semantics = tester.ensureSemantics();
        await tester.pump();
        try {
          expect(
            tester.getSemantics(find.bySemanticsLabel('Notes')),
            matchesSemantics(
              label: 'Notes',
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              hasSelectedState: true,
              isSelected: true,
              hasTapAction: true,
              hasFocusAction: true,
              isFocusable: true,
            ),
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('a chip without its own label is read out once, by its '
        'words', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpChip(
        tester,
        DesignSystemChip(label: 'Notes', onPressed: () {}),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Notes')).label,
        'Notes',
      );
      semantics.dispose();
    });

    testWidgets('a quiet selection is chosen in neutral ink — the pressed '
        'fill and the resting outline, never the accent', (tester) async {
      await _pumpChip(
        tester,
        DesignSystemChip(
          label: 'Notes',
          outlined: true,
          selected: true,
          quietSelection: true,
          onPressed: () {},
        ),
      );
      expect(
        _chipDecoration(tester).color,
        dsTokensLight.colors.surface.focusPressed,
      );
      expect(
        (_chipDecoration(tester).shape as RoundedRectangleBorder).side.color,
        dsTokensLight.colors.decorative.level01,
      );
    });

    testWidgets('renders the enabled label-only chip from tokens', (
      tester,
    ) async {
      var tapCount = 0;

      await _pumpChip(
        tester,
        DesignSystemChip(
          label: 'Plain',
          onPressed: () => tapCount++,
        ),
      );

      final decoration = _chipDecoration(tester);
      final richText = _findTextNode(tester, 'Plain');
      final expectedHeight =
          dsTokensLight.typography.lineHeight.bodySmall +
          (dsTokensLight.spacing.step1 * 2);

      expect(_chipSize(tester).height, expectedHeight);
      expect(decoration.color, dsTokensLight.colors.surface.enabled);
      expect(
        decoration.shape,
        isA<RoundedRectangleBorder>().having(
          (shape) => shape.borderRadius,
          'borderRadius',
          BorderRadius.circular(dsTokensLight.radii.s),
        ),
      );
      expectTextStyle(
        richText.text.style!,
        dsTokensLight.typography.styles.body.bodySmall,
        dsTokensLight.colors.text.highEmphasis,
      );

      await tester.tap(find.byType(DesignSystemChip));
      await tester.pump();

      expect(tapCount, 1);
    });

    testWidgets('renders the hover chip state from tokens', (tester) async {
      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'Hover',
          forcedState: DesignSystemChipVisualState.hover,
          onPressed: _noop,
        ),
      );

      expect(
        _chipDecoration(tester).color,
        dsTokensLight.colors.surface.hover,
      );
    });

    testWidgets('updates to the hover state during mouse interaction', (
      tester,
    ) async {
      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'Interactive hover',
          onPressed: _noop,
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer();
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.byType(DesignSystemChip)));
      await tester.pump();

      expect(
        _chipDecoration(tester).color,
        dsTokensLight.colors.surface.hover,
      );
    });

    testWidgets(
      'clears transient interaction flags when forced state changes',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const _ChipForcedStateHarness(),
            theme: DesignSystemTheme.light(),
          ),
        );

        expect(
          _chipDecoration(tester).color,
          dsTokensLight.colors.surface.hover,
        );

        await tester.tap(find.text('Reset state'));
        await tester.pump();

        expect(
          _chipDecoration(tester).color,
          dsTokensLight.colors.surface.enabled,
        );
      },
    );

    testWidgets('renders the pressed chip state from tokens', (tester) async {
      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'Pressed',
          forcedState: DesignSystemChipVisualState.pressed,
          onPressed: _noop,
        ),
      );

      expect(
        _chipDecoration(tester).color,
        dsTokensLight.colors.surface.focusPressed,
      );
    });

    testWidgets('renders the activated chip state from tokens', (
      tester,
    ) async {
      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'Activated',
          forcedState: DesignSystemChipVisualState.activated,
          onPressed: _noop,
        ),
      );

      final semantics = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.button == true,
        ),
      );

      expect(
        _chipDecoration(tester).color,
        dsTokensLight.colors.surface.active,
      );
      expect(semantics.properties.selected, isTrue);
    });

    testWidgets('selected: true renders the activated look and stays '
        'interactive', (tester) async {
      var tapCount = 0;

      await _pumpChip(
        tester,
        DesignSystemChip(
          label: 'Filter',
          selected: true,
          onPressed: () => tapCount++,
        ),
      );

      final semantics = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.button == true,
        ),
      );

      // selected drives the activated background + selected semantics, without
      // needing forcedState, and the chip still reports taps (so a filter chip
      // can be toggled off).
      expect(
        _chipDecoration(tester).color,
        dsTokensLight.colors.surface.active,
      );
      expect(semantics.properties.selected, isTrue);

      await tester.tap(find.byType(DesignSystemChip));
      await tester.pump();
      expect(tapCount, 1);
    });

    testWidgets('applies token-driven disabled opacity', (tester) async {
      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'Disabled',
          onPressed: null,
        ),
      );

      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      final inkWell = tester.widget<InkWell>(find.byType(InkWell));

      expect(opacity.opacity, dsTokensLight.colors.text.lowEmphasis.a);
      expect(inkWell.onTap, isNull);
    });

    testWidgets('renders the icon and remove affordances from tokens', (
      tester,
    ) async {
      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'With icon',
          leadingIcon: LottiIcons.location,
          showRemove: true,
          onPressed: _noop,
        ),
      );

      final iconTheme = tester.widget<IconTheme>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconTheme &&
              widget.data.size == dsTokensLight.typography.lineHeight.caption &&
              widget.data.color == dsTokensLight.colors.text.mediumEmphasis,
        ),
      );
      final squareSlots = tester.widgetList<SizedBox>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.width == dsTokensLight.typography.lineHeight.bodySmall &&
              widget.height == dsTokensLight.typography.lineHeight.bodySmall,
        ),
      );

      expect(iconTheme.data.color, dsTokensLight.colors.text.mediumEmphasis);
      expect(iconTheme.data.size, dsTokensLight.typography.lineHeight.caption);
      expect(find.byIcon(LottiIcons.location), findsOneWidget);
      expect(find.byIcon(LottiIcons.closeCircled), findsOneWidget);
      expect(squareSlots.length, 2);
    });

    testWidgets('renders caller-owned trailing content inside the chip', (
      tester,
    ) async {
      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'Failed',
          trailing: Text('2', key: ValueKey('count')),
          onPressed: _noop,
        ),
      );

      expect(
        find.descendant(
          of: find.byType(DesignSystemChip),
          matching: find.byKey(const ValueKey('count')),
        ),
        findsOneWidget,
      );
      expect(_findTextNode(tester, '2').text.style?.color, isNotNull);
    });

    testWidgets('renders the touch size with a larger tokenized hit target', (
      tester,
    ) async {
      var tapCount = 0;

      await _pumpChip(
        tester,
        DesignSystemChip(
          label: 'Touch',
          size: DesignSystemChipSize.touch,
          onPressed: () => tapCount++,
        ),
      );

      final richText = _findTextNode(tester, 'Touch');

      expect(_chipSize(tester).height, dsTokensLight.spacing.step9);
      expect(
        _chipDecoration(tester).shape,
        isA<RoundedRectangleBorder>().having(
          (shape) => shape.borderRadius,
          'borderRadius',
          BorderRadius.circular(dsTokensLight.radii.l),
        ),
      );
      expectTextStyle(
        richText.text.style!,
        dsTokensLight.typography.styles.body.bodyMedium,
        dsTokensLight.colors.text.highEmphasis,
      );

      await tester.tap(find.byType(DesignSystemChip));
      await tester.pump();

      expect(tapCount, 1);
    });

    testWidgets('renders an avatar chip and clips the avatar to a circle', (
      tester,
    ) async {
      await _pumpChip(
        tester,
        DesignSystemChip(
          label: 'With avatar',
          avatar: Container(color: Colors.red),
          onPressed: _noop,
        ),
      );

      expect(find.byType(ClipOval), findsOneWidget);
      expect(find.text('With avatar'), findsOneWidget);
    });

    testWidgets('uses semanticsLabel instead of visible child semantics', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await _pumpChip(
        tester,
        const DesignSystemChip(
          label: 'Failed',
          semanticsLabel: 'Failed, 2',
          leadingIcon: LottiIcons.filter,
          onPressed: _noop,
        ),
      );

      expect(find.byIcon(LottiIcons.filter), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.bySemanticsLabel('Failed, 2'), findsOneWidget);
      expect(find.bySemanticsLabel('Failed'), findsNothing);

      semantics.dispose();
    });

    test('asserts when both leading icon and avatar are provided', () {
      expect(
        () => DesignSystemChip(
          label: 'Invalid',
          leadingIcon: LottiIcons.schedule,
          avatar: Container(),
          onPressed: _noop,
        ),
        throwsAssertionError,
      );
    });

    test(
      'asserts when neither a visible label nor semanticsLabel is provided',
      () {
        expect(
          () => DesignSystemChip(
            label: '',
            onPressed: _noop,
          ),
          throwsAssertionError,
        );
      },
    );
  });
}

Future<void> _pumpChip(
  WidgetTester tester,
  Widget child,
) async {
  await tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      child,
      theme: DesignSystemTheme.light(),
    ),
  );
}

ShapeDecoration _chipDecoration(WidgetTester tester) {
  final ink = tester.widget<Ink>(find.byType(Ink));
  return ink.decoration! as ShapeDecoration;
}

Size _chipSize(WidgetTester tester) {
  return tester.getSize(find.byType(Ink));
}

RichText _findTextNode(WidgetTester tester, String label) {
  return tester.widget<RichText>(
    find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText() == label,
    ),
  );
}

void _noop() {}

class _ChipForcedStateHarness extends StatefulWidget {
  const new();

  @override
  State<_ChipForcedStateHarness> createState() =>
      _ChipForcedStateHarnessState();
}

class _ChipForcedStateHarnessState extends State<_ChipForcedStateHarness> {
  DesignSystemChipVisualState? _forcedState = DesignSystemChipVisualState.hover;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () => setState(() => _forcedState = null),
          child: const Text('Reset state'),
        ),
        DesignSystemChip(
          label: 'Interactive',
          forcedState: _forcedState,
          onPressed: _noop,
        ),
      ],
    );
  }
}
