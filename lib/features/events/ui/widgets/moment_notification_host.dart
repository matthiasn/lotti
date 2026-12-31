import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/events/state/moment_controller.dart';
import 'package:lotti/features/events/ui/widgets/moment_sheet.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/platform.dart';

/// Opens Apple's picker when one of its notifications was tapped (iOS 26), for
/// as long as the app is mounted. Draws nothing of its own.
///
/// The tap waits on the native side until this host asks: at the start, on each
/// return to the app and when it is told of one. So a tap that starts the app is
/// not lost, and none is followed twice.
class MomentNotificationHost extends ConsumerStatefulWidget {
  const new({required this.navigatorContext, required this.child, super.key});

  /// Where the picker and the draft open.
  final BuildContext? Function() navigatorContext;
  final Widget child;

  @override
  ConsumerState<MomentNotificationHost> createState() =>
      _MomentNotificationHostState();
}

class _MomentNotificationHostState extends ConsumerState<MomentNotificationHost>
    with WidgetsBindingObserver {
  late final AppleMoments _moments = ref.read(appleMomentsProvider);

  @override
  void initState() {
    super.initState();
    if (!isIOS) return;
    WidgetsBinding.instance
      ..addObserver(this)
      // There is no navigator before the first frame.
      ..addPostFrameCallback((_) => _follow());
    _moments.listen(_follow);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _follow();

  /// Follows the last tap, if nobody has. Handles its own errors.
  Future<void> _follow() async {
    // Nothing opens over an app that is still coming to the front. It is asked
    // again when it has.
    final isInFront =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (!isInFront || !mounted || widget.navigatorContext() == null) return;
    try {
      final suggestion = await _moments.takeTapped();
      if (suggestion == null || !mounted) return;
      final hasEvents = await ref
          .read(journalDbProvider)
          .getConfigFlag(enableEventsFlag);
      // A draft that is open stays: a new moment would take its place.
      if (!hasEvents ||
          !mounted ||
          ref.read(momentControllerProvider.notifier).isShown) {
        return;
      }
      final target = widget.navigatorContext();
      if (target == null || !target.mounted) return;
      await pickMoment(target, suggestion: suggestion);
    } on Object catch (error, stackTrace) {
      if (!mounted) return;
      ref
          .read(domainLoggerProvider)
          .error(
            LogDomain.general,
            error,
            stackTrace: stackTrace,
            subDomain: 'momentNotification',
          );
    }
  }

  @override
  void dispose() {
    // It stays the one that is called until the next host is.
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
