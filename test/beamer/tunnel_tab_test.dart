import 'package:beamer/beamer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/tunnel_tab.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/service/tunnel_month_banners.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_notes.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_providers.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/time_tunnel_page.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_months_page.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../features/time_tunnel/test_utils.dart';
import '../helpers/test_app.dart';
import '../mocks/mocks.dart';

class _Year extends TunnelYearController {
  @override
  Future<TunnelYear> build() async => penguinTunnelYear();
}

class _Month extends Mock implements TunnelMonthBanners {
  @override
  Future<void> opened(DateTime month) async {}
}

class _Delegate extends Mock implements BeamerDelegate {
  new(this.go);

  final void Function(String to) go;

  @override
  void beamToReplacementNamed(
    String uri, {
    Object? routeState,
    Object? data,
    String? popToNamed,
    TransitionDelegate<dynamic>? transitionDelegate,
    bool? beamBackOnPop,
    bool? popBeamLocationOnPop,
    bool? stacked,
  }) => go(uri);
}

/// The service as far as the tab needs it: which route is active, and what the
/// tunnel's own tab is at.
class _Nav extends MockNavService {
  final ValueNotifier<String> route = ValueNotifier('/tunnel');
  String tunnel = '/tunnel';
  bool desktop = false;

  void go(String to) {
    if (to.startsWith('/tunnel')) tunnel = to;
    route.value = to;
  }

  @override
  BeamerDelegate get tunnelDelegate => _Delegate((to) => tunnel = to);
  @override
  Listenable get activeRouteChanges => route;
  @override
  String get activeRoute => route.value;
  @override
  bool get isDesktopMode => desktop;
  @override
  String routeForTab(String rootPath) => tunnel;
  @override
  void beamToNamed(String path, {Object? data}) => go(path);
}

void main() {
  late _Nav nav;

  setUp(() {
    nav = _Nav();
    when(() => nav.canBeamTo(any())).thenReturn(true);
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        ValueListenableBuilder(
          valueListenable: nav.route,
          builder: (_, _, _) =>
              TunnelTab(view: tunnelViewOf(Uri.parse(nav.tunnel))),
        ),
        overrides: [
          navServiceProvider.overrideWithValue(nav),
          tunnelYearControllerProvider.overrideWith(_Year.new),
          journalDbProvider.overrideWithValue(MockJournalDb()),
          tunnelMonthBannersProvider.overrideWithValue(_Month()),
          tunnelMonthNotesProvider.overrideWith((ref, month) async => const []),
        ],
      ),
    );
    await tester.pump();
  }

  TimeTunnelPage page(WidgetTester tester) =>
      tester.widget(find.byType(TimeTunnelPage, skipOffstage: false));
  State? scene(WidgetTester tester) => tester
      .stateList<State>(find.byType(TimeTunnelPage, skipOffstage: false))
      .firstOrNull;

  Future<void> go(WidgetTester tester, String to) async {
    nav.go(to);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('is there only while it is looked at, and starts afresh with the '
      'next visit', (tester) async {
    nav.route.value = '/tasks';
    await pump(tester);
    expect(scene(tester), isNull);

    await go(tester, '/tunnel');
    final first = scene(tester);
    expect(first, isNotNull);
    await go(tester, '/tasks');
    expect(scene(tester), isNull);
    await go(tester, '/tunnel');
    expect(scene(tester), isNot(same(first)));
  });

  testWidgets('a month is where one visit starts, what it is narrowed to '
      'stays', (tester) async {
    nav.go('/tunnel?month=2026-11');
    await pump(tester);
    expect(page(tester).view.filter?.asMonth, DateTime(2026, 11));
    // Looking at an original is part of the visit.
    page(tester).goTo!('/calendar/plan/2026-11-18')!();
    await tester.pump();
    await tester.pump();
    expect(nav.tunnel, '/tunnel?month=2026-11');

    for (final (left, next) in [
      ('/tunnel?month=2026-11', '/tunnel'),
      ('/tunnel?months=2026', '/tunnel'),
      ('/tunnel?months=2026-11', '/tunnel'),
      ('/tunnel?event=feast', '/tunnel?event=feast'),
      ('/tunnel?person=pebble', '/tunnel?person=pebble'),
    ]) {
      await go(tester, left);
      expect(nav.tunnel, left);
      await go(tester, '/tasks');
      expect(nav.tunnel, next);
    }
  });

  testWidgets('an original opens inside the tab, under the same view, and the '
      'scene stays as it was', (tester) async {
    nav.go('/tunnel?person=pebble');
    await pump(tester);
    final before = scene(tester);
    page(tester).goTo!('/events/feast')!();
    await tester.pump();
    await tester.pump();
    expect(nav.activeRoute, '/tunnel/events/feast?person=pebble');
    expect(scene(tester), same(before));
  });

  testWidgets('left for an original in another tab it waits, until the user '
      'goes elsewhere', (tester) async {
    await pump(tester);
    final before = scene(tester);
    page(tester).goTo!('/calendar/plan/2026-12-18')!();
    await tester.pump();
    await tester.pump();
    expect(nav.activeRoute, '/calendar/plan/2026-12-18');
    expect(scene(tester), same(before));
    await go(tester, '/calendar');
    expect(scene(tester), same(before));
    await go(tester, '/tunnel');
    expect(scene(tester), same(before));

    page(tester).goTo!('/calendar/plan/2026-12-18')!();
    await go(tester, '/tasks');
    expect(scene(tester), isNull);
  });

  testWidgets('leads nowhere while the tab of the original is off', (
    tester,
  ) async {
    when(() => nav.canBeamTo('/events/feast')).thenReturn(false);
    await pump(tester);
    expect(page(tester).goTo!('/events/feast'), isNull);
  });

  testWidgets('closes to where the user came from; beside a sidebar there is '
      'no close button', (tester) async {
    nav.route.value = '/goals';
    await pump(tester);
    await go(tester, '/people/pebble');
    await go(tester, '/tunnel?person=pebble');
    page(tester).onClose!();
    expect(nav.activeRoute, '/people/pebble');

    nav.desktop = true;
    await go(tester, '/tunnel');
    expect(page(tester).onClose, isNull);
  });

  testWidgets('a name on a card narrows the year to it', (tester) async {
    await pump(tester);
    page(tester).onFilter!(
      const TunnelFilter(TunnelFilterKind.project, 'ice-shelf'),
    );
    await tester.pump();
    expect(nav.activeRoute, '/tunnel?project=ice-shelf');
    expect(page(tester).view.filter?.id, 'ice-shelf');
  });

  testWidgets('goes to the pages of the months and back, and flies through '
      'one', (tester) async {
    TunnelMonthsPage months() => tester.widget(find.byType(TunnelMonthsPage));
    await pump(tester);
    page(tester).onMonths!((year: 2026, month: null));
    await tester.pump();
    expect(nav.activeRoute, '/tunnel?months=2026');
    expect(find.byType(TimeTunnelPage), findsNothing);
    months().onMonths((year: 2026, month: 11));
    await tester.pump();
    expect(nav.activeRoute, '/tunnel?months=2026-11');
    // An original lies over the page, which stays as it was.
    final before = tester.state(find.byType(TunnelMonthsPage));
    months().goTo('/events/feast')!();
    await tester.pump();
    await tester.pump();
    expect(nav.activeRoute, '/tunnel/events/feast?months=2026-11');
    expect(tester.state(find.byType(TunnelMonthsPage)), same(before));

    months().onFilter(TunnelFilter.month(DateTime(2026, 11)));
    await tester.pump();
    expect(nav.activeRoute, '/tunnel?month=2026-11');
    expect(page(tester).view.filter?.asMonth, DateTime(2026, 11));
    page(tester).onMonths!((year: 2026, month: 11));
    await tester.pump();
    months().onFlight();
    await tester.pump();
    expect(nav.activeRoute, '/tunnel');
    expect(page(tester).view, tunnelWholeYear);
  });

  testWidgets('taking the filter away shows the whole year', (tester) async {
    nav.go('/tunnel?person=pebble');
    await pump(tester);
    expect(page(tester).view.filter?.id, 'pebble');
    page(tester).onShowAll!();
    await tester.pump();
    expect(nav.activeRoute, '/tunnel');
    expect(page(tester).view.filter, isNull);
  });
}
