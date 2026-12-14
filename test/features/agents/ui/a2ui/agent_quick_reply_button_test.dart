import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_quick_reply_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    String label = 'Move it to 15:00',
    bool suggested = false,
    VoidCallback? onPressed,
    bool enabled = true,
  }) => tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 320,
            child: AgentQuickReplyButton(
              label: label,
              suggested: suggested,
              onPressed: enabled ? (onPressed ?? () {}) : null,
            ),
          ),
        ),
      ),
    ),
  );

  Material box(WidgetTester tester) => tester.widget<Material>(
    find.descendant(
      of: find.byType(AgentQuickReplyButton),
      matching: find.byType(Material),
    ),
  );

  Color frame(WidgetTester tester) =>
      (box(tester).shape! as RoundedRectangleBorder).side.color;

  testWidgets('a tap calls onPressed', (tester) async {
    var taps = 0;
    await pump(tester, onPressed: () => taps++);

    await tester.tap(find.byType(AgentQuickReplyButton));

    expect(taps, 1);
  });

  testWidgets('without onPressed it is inert', (tester) async {
    await pump(tester, enabled: false);

    final button = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(AgentQuickReplyButton),
        matching: find.byType(InkWell),
      ),
    );

    expect(button.onTap, isNull);
  });

  testWidgets('the suggested reply is framed in the accent, the rest in a '
      'neutral frame, and neither is filled with the accent', (tester) async {
    await pump(tester, suggested: true);
    final tokens = tester
        .element(find.byType(AgentQuickReplyButton))
        .designTokens;
    final suggestedFrame = frame(tester);
    final suggestedFill = box(tester).color;

    await pump(tester);

    expect(suggestedFrame, tokens.colors.interactive.enabled);
    expect(frame(tester), tokens.colors.decorative.level02);
    expect(suggestedFill, tokens.colors.surface.enabled);
    expect(box(tester).color, tokens.colors.surface.enabled);
  });

  testWidgets('hover changes colours only: size and corners stay', (
    tester,
  ) async {
    await pump(tester);
    final before = tester.getSize(find.byType(AgentQuickReplyButton));
    final radius = (box(tester).shape! as RoundedRectangleBorder).borderRadius;
    final fill = box(tester).color;

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(AgentQuickReplyButton)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(box(tester).color, isNot(fill));
    expect(tester.getSize(find.byType(AgentQuickReplyButton)), before);
    expect((box(tester).shape! as RoundedRectangleBorder).borderRadius, radius);
  });

  testWidgets('a short reply is a comfortable target, and a long one wraps '
      'whole instead of being cut off', (tester) async {
    await pump(tester);
    final tokens = tester
        .element(find.byType(AgentQuickReplyButton))
        .designTokens;
    expect(
      tester.getSize(find.byType(AgentQuickReplyButton)).height,
      tokens.spacing.step9,
    );

    const long =
        'Yes, move the design review to 15:00 and shorten the focus block '
        'after it so the afternoon still fits';
    await pump(tester, label: long);

    final text = tester.widget<Text>(find.text(long));
    expect(text.maxLines, isNull);
    expect(
      tester.getSize(find.byType(AgentQuickReplyButton)).height,
      greaterThan(tokens.spacing.step9),
    );
  });

  testWidgets('a screen reader hears the words as a button, and can tap it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      var taps = 0;
      await pump(tester, onPressed: () => taps++);

      final node = tester.getSemantics(find.byType(AgentQuickReplyButton));
      expect(node.label, 'Move it to 15:00');
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled, Tristate.isTrue);

      tester.semantics.tap(find.semantics.byLabel('Move it to 15:00'));
      expect(taps, 1);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('a disabled reply is dimmed', (tester) async {
    await pump(tester, enabled: false);

    expect(
      tester
          .widget<Opacity>(
            find.descendant(
              of: find.byType(AgentQuickReplyButton),
              matching: find.byType(Opacity),
            ),
          )
          .opacity,
      lessThan(1),
    );
  });

  testWidgets('a press shows the pressed fill, and the suggested reply keeps '
      'its accent frame while pressed', (tester) async {
    await pump(tester, suggested: true);
    final tokens = tester
        .element(find.byType(AgentQuickReplyButton))
        .designTokens;

    final finger = await tester.startGesture(
      tester.getCenter(find.byType(AgentQuickReplyButton)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(box(tester).color, tokens.colors.surface.focusPressed);
    expect(frame(tester), tokens.colors.interactive.hover);

    await finger.up();
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('a reply disabled while hovered comes back at rest, not '
      'hovered', (tester) async {
    await pump(tester);
    final tokens = tester
        .element(find.byType(AgentQuickReplyButton))
        .designTokens;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(AgentQuickReplyButton)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(box(tester).color, tokens.colors.surface.hover);

    await pump(tester, enabled: false);
    await mouse.moveTo(const Offset(1, 1));
    await pump(tester);

    expect(box(tester).color, tokens.colors.surface.enabled);
  });
}
