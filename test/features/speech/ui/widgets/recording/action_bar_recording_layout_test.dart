import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording_layout.dart';
import 'package:material_ui/material_ui.dart';

const _actions = Key('actions');
const _between = Key('between');
const _row = Key('row');
const double _gap = 12;

void main() {
  var rowTaps = 0;

  setUp(() => rowTaps = 0);

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    bool withRow = true,
    bool withBetween = true,
    double gap = _gap,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: ActionBarRecordingLayout(
              gap: gap,
              actions: const SizedBox(key: _actions, width: 200, height: 48),
              between: withBetween
                  ? const SizedBox(key: _between, height: 10)
                  : null,
              row: withRow
                  ? GestureDetector(
                      key: _row,
                      behavior: HitTestBehavior.opaque,
                      onTap: () => rowTaps++,
                      child: const SizedBox(height: 40),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Rect rectOf(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

  testWidgets('a new gap lays the line out again with it', (tester) async {
    await pump(tester, width: 1000);
    final before = rectOf(tester, _row).left - rectOf(tester, _actions).right;

    await pump(tester, width: 1000, gap: 24);
    final after = rectOf(tester, _row).left - rectOf(tester, _actions).right;

    expect(before, _gap);
    expect(after, 24);
    expect(
      tester
          .renderObject<RenderActionBarRecordingLayout>(
            find.byType(ActionBarRecordingLayout),
          )
          .gap,
      24,
    );
  });

  testWidgets('with at least the row minimum beside the actions, the row '
      'shares their line and takes that room', (tester) async {
    // Exactly the minimum: 200 actions + 12 gap + 320.
    const width = 200 + _gap + kActionBarRecordingRowMinWidth;
    await pump(tester, width: width);

    final actions = rectOf(tester, _actions);
    final row = rectOf(tester, _row);
    expect(row.left, actions.right + _gap);
    expect(row.width, kActionBarRecordingRowMinWidth);
    expect(row.center.dy, actions.center.dy);
    // The line is centred in the bar and the middle slot goes under it.
    expect(actions.left, 0);
    expect(rectOf(tester, _between).top, actions.bottom);
    expect(tester.getSize(find.byType(ActionBarRecordingLayout)).height, 58);
  });

  testWidgets('on a wide bar the inline row stops at its maximum, the line '
      'centred', (tester) async {
    await pump(tester, width: 1400);

    final actions = rectOf(tester, _actions);
    final row = rectOf(tester, _row);
    expect(row.width, kActionBarRecordingRowMaxWidth);
    const lineWidth = 200 + _gap + kActionBarRecordingRowMaxWidth;
    expect(actions.left, (1400 - lineWidth) / 2);
  });

  testWidgets('without that room the row wraps under the actions and the '
      'middle slot, across the whole bar', (tester) async {
    // One pixel short of the minimum beside the actions.
    const width = 200 + _gap + kActionBarRecordingRowMinWidth - 1;
    await pump(tester, width: width);

    final actions = rectOf(tester, _actions);
    final between = rectOf(tester, _between);
    final row = rectOf(tester, _row);
    expect(actions.left, (width - 200) / 2);
    expect(between.top, actions.bottom);
    expect(row.top, between.bottom + _gap);
    expect(row.width, width);
  });

  testWidgets('with no row the actions stand alone, centred', (tester) async {
    await pump(tester, width: 1400, withRow: false, withBetween: false);

    expect(rectOf(tester, _actions).left, 600);
    expect(tester.getSize(find.byType(ActionBarRecordingLayout)).height, 48);
  });

  testWidgets('taps reach the row wherever it is laid out', (tester) async {
    await pump(tester, width: 600);
    await tester.tap(find.byKey(_row));
    await pump(tester, width: 390);
    await tester.tap(find.byKey(_row));
    expect(rowTaps, 2);
  });
}
