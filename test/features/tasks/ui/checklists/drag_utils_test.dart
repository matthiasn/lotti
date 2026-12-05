import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/checklists/drag_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  group('buildDragDecorator', () {
    testWidgets('renders Material with elevation, rounded corners, and the '
        'level-02 background token (no chunky border)', (tester) async {
      Color? capturedTokenColor;

      await tester.pumpWidget(
        makeTestableWidget(
          Builder(
            builder: (context) {
              capturedTokenColor =
                  context.designTokens.colors.background.level02;
              final testChild = Container(key: const ValueKey('test-child'));
              return buildDragDecorator(context, testChild);
            },
          ),
        ),
      );

      await tester.pump();

      final material = tester.widget<Material>(
        find.ancestor(
          of: find.byKey(const ValueKey('test-child')),
          matching: find.byType(Material),
        ),
      );

      expect(material.elevation, 4);
      expect(material.borderRadius, BorderRadius.circular(8));
      expect(material.color, capturedTokenColor);
    });

    testWidgets('preserves child widget in decoration', (tester) async {
      const testKey = ValueKey('test-child');
      const testText = 'Test Content';

      await tester.pumpWidget(
        makeTestableWidget(
          Builder(
            builder: (context) {
              final testChild = Container(
                key: testKey,
                child: const Text(testText),
              );
              return buildDragDecorator(context, testChild);
            },
          ),
        ),
      );

      await tester.pump();

      expect(find.byKey(testKey), findsOneWidget);
      expect(find.text(testText), findsOneWidget);
    });
  });

  test('checklistItemDragData carries the item and its checklist', () {
    expect(
      checklistItemDragData(itemId: 'item-123', checklistId: 'checklist-456'),
      {'checklistItemId': 'item-123', 'checklistId': 'checklist-456'},
    );
  });

  group('checklistItemDraggable', () {
    final payload = checklistItemDragData(
      itemId: 'item-1',
      checklistId: 'list-1',
    );

    /// A draggable row above a drop target; returns what the target got.
    Future<List<ChecklistItemDragData>> pumpRowAndTarget(
      WidgetTester tester,
    ) async {
      final dropped = <ChecklistItemDragData>[];
      await tester.pumpWidget(
        makeTestableWidget(
          Column(
            children: [
              checklistItemDraggable(
                data: payload,
                title: 'Buy milk',
                child: const SizedBox(height: 48, child: Text('row')),
              ),
              DragTarget<ChecklistItemDragData>(
                onAcceptWithDetails: (details) => dropped.add(details.data),
                builder: (context, candidates, rejected) =>
                    const SizedBox(height: 200, child: Text('target')),
              ),
            ],
          ),
        ),
      );
      return dropped;
    }

    // The default test platform is Android: the pointer, not the platform,
    // decides how a drag starts.
    testWidgets('a mouse drag drops the payload at once, showing the title '
        'under the pointer', (tester) async {
      final dropped = await pumpRowAndTarget(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('row')),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(tester.getCenter(find.text('target')));
      await tester.pump();
      expect(find.text('Buy milk'), findsOneWidget);
      await gesture.up();
      await tester.pump();

      expect(dropped, [payload]);
    });

    testWidgets('a plain finger swipe does not drag, on a desktop touchscreen '
        'too', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final dropped = await pumpRowAndTarget(tester);

      await tester.dragFrom(
        tester.getCenter(find.text('row')),
        tester.getCenter(find.text('target')) -
            tester.getCenter(find.text('row')),
      );
      await tester.pump();

      expect(dropped, isEmpty);
    });

    testWidgets('on touch a long press starts the drag', (tester) async {
      final dropped = await pumpRowAndTarget(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('row')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveTo(tester.getCenter(find.text('target')));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(dropped, [payload]);
    });
  });
}
