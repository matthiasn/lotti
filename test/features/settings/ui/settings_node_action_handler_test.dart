import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/settings/domain/settings_node.dart';
import 'package:lotti/features/settings/ui/settings_node_action_handler.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_in_space_page.dart';
import 'package:lotti/features/time_tunnel/ui/time_tunnel_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../../time_tunnel/test_utils.dart';

class _PenguinYear extends TunnelYearController {
  @override
  Future<TunnelYear> build() async => penguinTunnelYear();
}

SettingsNode _node(SettingsNodeAction? action) => SettingsNode(
  id: 'node',
  icon: LottiIcons.route,
  title: 'Node',
  desc: '',
  action: action,
);

void main() {
  late List<bool> handled;

  /// A settings row inside a nested navigator, as in the desktop detail
  /// pane, that runs the handler for [node] when tapped.
  Future<void> pump(WidgetTester tester, SettingsNode node) {
    handled = [];
    return tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Navigator(
          key: const ValueKey('pane'),
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () =>
                    handled.add(handleSettingsNodeAction(context, ref, node)),
                child: const Text('row'),
              ),
            ),
          ),
        ),
        overrides: [
          tunnelYearControllerProvider.overrideWith(_PenguinYear.new),
        ],
      ),
    );
  }

  testWidgets('a row with no action is left to navigation', (tester) async {
    await pump(tester, _node(null));
    await tester.tap(find.text('row'));
    await tester.pumpAndSettle();
    expect(handled, [false]);
    expect(find.byType(TimeTunnelPage), findsNothing);
  });

  testWidgets('the time tunnel opens over the whole window', (tester) async {
    await pump(tester, _node(SettingsNodeAction.openTimeTunnel));
    await tester.tap(find.text('row'));
    await tester.pumpAndSettle();

    expect(handled, [true]);
    expect(find.byType(TimeTunnelPage), findsOneWidget);
    // On the root navigator, not inside the pane the row lives in.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('pane')),
        matching: find.byType(TimeTunnelPage),
      ),
      findsNothing,
    );

    // Its own close control leads back to the row.
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(TimeTunnelPage), findsNothing);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('the year in space opens over the whole window, and not the '
      'tunnel', (tester) async {
    await pump(tester, _node(SettingsNodeAction.openYearInSpace));
    await tester.tap(find.text('row'));
    await tester.pumpAndSettle();
    // The test engine has no Flutter GPU to draw the world with.
    expect('${tester.takeException()}', contains('No GPU backend'));

    expect(handled, [true]);
    expect(find.byType(YearInSpacePage), findsOneWidget);
    expect(find.byType(TimeTunnelPage), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('pane')),
        matching: find.byType(YearInSpacePage),
      ),
      findsNothing,
    );

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(YearInSpacePage), findsNothing);
    expect(find.text('row'), findsOneWidget);
  });
}
