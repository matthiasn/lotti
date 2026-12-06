import 'package:beamer/beamer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/beamer/locations/route_state_mirror.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/state/selected_date_provider.dart';
import 'package:lotti/features/daily_os_next/ui/daily_os_next_routes.dart';
import 'package:lotti/features/daily_os_next/ui/pages/daily_os_next_root.dart';
import 'package:lotti/features/daily_os_next/ui/pages/shutdown_page.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/insights/ui/time_analysis_page.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

class CalendarLocation extends BeamLocation<BeamState> {
  new(RouteInformation super.routeInformation);

  @override
  List<String> get pathPatterns => [
    '/calendar',
    '/calendar/time',
    '/calendar/shutdown/:date',
    '/calendar/plan/:date',
  ];

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    final dailyOsNextRoute = _dailyOsNextRouteFrom(state.uri);
    final isTimeAnalysis = state.uri.path == '/calendar/time';
    // Single writer for the sidebar sub-entry highlights: the URL.
    // Registration-guarded for location-level tests that build pages
    // without the service locator; deferred past the frame when this runs
    // inside a build, because the entries listening are siblings of the
    // delegate — see [mirrorRouteState].
    if (getIt.isRegistered<NavService>()) {
      final navService = getIt<NavService>();
      mirrorRouteState(() {
        navService
          ..desktopShowTimeAnalysis.value = isTimeAnalysis
          ..desktopShowAiImpact.value = false;
      });
    }

    final pages = [
      const BeamPage(
        key: ValueKey('calendar_page'),
        child: CalendarRoot(),
      ),
    ];

    if (isTimeAnalysis) {
      // Full-screen analytics surface, deliberately NOT a split pane.
      pages.add(
        const BeamPage(
          key: ValueKey('calendar_time_analysis'),
          child: TimeAnalysisPage(),
        ),
      );
    }

    if (dailyOsNextRoute != null) {
      pages.add(
        BeamPage(
          key: ValueKey(
            'daily_os_next_${dailyOsNextRoute.target.name}_'
            '${dailyOsNextRoute.datePath}',
          ),
          child: _DailyOsNextRoutePage(
            target: dailyOsNextRoute.target,
            date: dailyOsNextRoute.date,
          ),
        ),
      );
    }

    return pages;
  }
}

({DailyOsNextRouteTarget target, DateTime date, String datePath})?
_dailyOsNextRouteFrom(Uri uri) {
  final segments = uri.pathSegments;
  if (segments.length != 3 || segments.first != 'calendar') return null;

  DailyOsNextRouteTarget? target;
  for (final value in DailyOsNextRouteTarget.values) {
    if (value.name == segments[1]) {
      target = value;
      break;
    }
  }
  if (target == null) return null;

  final date = parseDailyOsNextRouteDate(segments[2]);
  if (date == null) return null;

  return (target: target, date: date, datePath: segments[2]);
}

class _DailyOsNextRoutePage extends StatelessWidget {
  const new({
    required this.target,
    required this.date,
  });

  final DailyOsNextRouteTarget target;
  final DateTime date;

  @override
  Widget build(BuildContext context) => switch (target) {
    DailyOsNextRouteTarget.shutdown => ShutdownPage(forDate: date),
    DailyOsNextRouteTarget.plan => _PlanningChatRedirect(date: date),
  };
}

/// `/calendar/plan/<date>` — a banner's way to a day's planning chat: picks
/// the day, opens its chat, and goes back to the Daily OS surface, which
/// shows the chat beside the day or over it.
class _PlanningChatRedirect extends ConsumerStatefulWidget {
  const new({required this.date});

  final DateTime date;

  @override
  ConsumerState<_PlanningChatRedirect> createState() =>
      _PlanningChatRedirectState();
}

class _PlanningChatRedirectState extends ConsumerState<_PlanningChatRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(dailyOsNextSelectedDateProvider.notifier).select(widget.date);
      ref.read(dayPlannerChatOpenProvider.notifier).open();
      beamToNamed('/calendar');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.designTokens.colors.background.level01,
  );
}

/// The calendar tab's root surface: the agentic DailyOS.
///
/// Kept as a thin wrapper so the [BeamPage] key stays stable —
/// pushing/popping inside Capture / Reconcile doesn't blow away the
/// calendar tab's navigation history.
@visibleForTesting
class CalendarRoot extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const DailyOsNextRoot();
  }
}
