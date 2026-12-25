import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/ui/time_tunnel_page.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_months_page.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// The originals the tunnel opens over itself, by the root of their own tab.
/// The others open in their own tab.
const _overTunnel = {
  'events',
  'projects',
  'people',
  'tasks',
  'journal',
  'goals',
};

/// The time tunnel as a tab: the scene, or its pages month by month.
///
/// The shell keeps every tab mounted, and the tunnel reads a whole year and
/// opens at the current week, so it is there only while it is looked at: it
/// goes when its tab is left and starts afresh with the next visit. Left for
/// an original, it stays where it was.
class TunnelTab extends ConsumerStatefulWidget {
  const new({required this.view, super.key});

  final TunnelView view;

  @override
  ConsumerState<TunnelTab> createState() => _TunnelTabState();
}

class _TunnelTabState extends ConsumerState<TunnelTab> {
  late final NavService _nav = ref.read(navServiceProvider);

  /// The tab the scene was left for to look at an original there. It waits
  /// while the user stays in it.
  String? _awayIn;

  /// Where the user was before, for the close button.
  String _before = '/tasks';

  /// Whether the scene was there at the last build.
  bool _wasShown = false;

  bool get _onTunnel => _rootOf(_nav.activeRoute) == _rootOf(tunnelRootPath);

  bool get _isShown => _onTunnel || _awayIn != null;

  static String? _rootOf(String route) =>
      Uri.parse(route).pathSegments.firstOrNull;

  @override
  void initState() {
    super.initState();
    if (!_onTunnel) _before = _nav.activeRoute;
    _nav.activeRouteChanges.addListener(_onRoute);
  }

  @override
  void dispose() {
    _nav.activeRouteChanges.removeListener(_onRoute);
    super.dispose();
  }

  void _onRoute() {
    final isHere = _onTunnel;
    if (!isHere) _before = _nav.activeRoute;
    if (isHere || _rootOf(_nav.activeRoute) != _awayIn) _awayIn = null;
    if (_isShown == _wasShown) return;
    // Routes can change while the shell builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {});
      // A month is where one visit starts, not the next.
      final (:filter, :months) = widget.view;
      if (!_isShown && (months != null || filter?.asMonth != null)) {
        _nav.tunnelDelegate.beamToReplacementNamed(tunnelRootPath);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// The way to the page at [path], or null while its tab is off.
  VoidCallback? _goTo(String path) {
    if (!_nav.canBeamTo(path)) return null;
    final root = _rootOf(path);
    if (!_overTunnel.contains(root)) {
      return () {
        _awayIn = root;
        _nav.beamToNamed(path);
      };
    }
    // The view stays in the route, so the scene beneath does too.
    final here = Uri.parse(_nav.routeForTab(tunnelRootPath));
    return () => _nav.beamToNamed(
      here.replace(path: '$tunnelRootPath$path').toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    _wasShown = _isShown;
    if (!_isShown) return const SizedBox.expand();
    // The sidebar is the way out where there is one.
    final onClose = _nav.isDesktopMode ? null : () => _nav.beamToNamed(_before);
    void showAll() => _nav.beamToNamed(tunnelRootPath);
    void filterBy(TunnelFilter filter) =>
        _nav.beamToNamed(tunnelFilterPath(filter));
    void showMonths(TunnelMonths months) =>
        _nav.beamToNamed(tunnelMonthsPath(months));
    if (widget.view.months case final months?) {
      return TunnelMonthsPage(
        months: months,
        goTo: _goTo,
        onClose: onClose,
        onMonths: showMonths,
        onFlight: showAll,
        onFilter: filterBy,
      );
    }
    return TimeTunnelPage(
      view: widget.view,
      goTo: _goTo,
      onClose: onClose,
      onShowAll: showAll,
      onFilter: filterBy,
      onMonths: showMonths,
    );
  }
}
