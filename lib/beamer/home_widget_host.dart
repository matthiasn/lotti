import 'dart:async';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/front_agent/ui/front_chat_surface.dart';
import 'package:lotti/features/home_widget/model/home_widget_link.dart';
import 'package:lotti/features/home_widget/model/home_widget_snapshot.dart';
import 'package:lotti/features/home_widget/service/companion_portrait.dart';
import 'package:lotti/features/home_widget/service/home_widget_publisher.dart';
import 'package:lotti/features/home_widget/service/home_widget_snapshot_builder.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/tasks/state/task_list_creation_category.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/platform.dart';
import 'package:material_ui/material_ui.dart';

final homeWidgetBridgeProvider = Provider<HomeWidgetBridge>(
  (ref) => const PluginHomeWidgetBridge(),
  name: 'homeWidgetBridgeProvider',
);

/// Draws one of the companion's portraits for the widgets; a test stands in for it,
/// since a picture only becomes an image on the real event loop.
final homeWidgetPortraitRendererProvider =
    Provider<
      Future<Uint8List> Function(CompanionLook look, CompanionPortrait portrait)
    >(
      (ref) =>
          (look, portrait) => renderCompanionPortrait(look, portrait: portrait),
      name: 'homeWidgetPortraitRendererProvider',
    );

/// Whether this platform has the home screen widgets; iOS only so far.
final homeWidgetsSupportedProvider = Provider<bool>(
  (ref) => isIOS,
  name: 'homeWidgetsSupportedProvider',
);

/// Whether the tap that launched the app has been followed. The plugin keeps
/// handing out that link for as long as the process lives, and a profile
/// switch mounts a new host: without this the capture would start again.
var _launchLinkFollowed = false;

/// Lets a test launch the app from a widget again.
@visibleForTesting
void resetHomeWidgetLaunchLink() => _launchLinkFollowed = false;

/// Publishes to the home screen widgets and follows their taps, for as long as
/// the app is mounted. Draws nothing of its own.
///
/// It sits below the app's localizations, so the widgets get the app's
/// language, and above the router, so [navigatorContext] is where a picker
/// opens.
class HomeWidgetHost extends ConsumerStatefulWidget {
  const new({
    required this.navigatorContext,
    required this.child,
    super.key,
  });

  final BuildContext? Function() navigatorContext;
  final Widget child;

  @override
  ConsumerState<HomeWidgetHost> createState() => _HomeWidgetHostState();
}

class _HomeWidgetHostState extends ConsumerState<HomeWidgetHost>
    with WidgetsBindingObserver {
  HomeWidgetPublisher? _publisher;
  DomainLogger? _logger;
  StreamSubscription<Set<String>>? _updates;
  StreamSubscription<Uri?>? _clicks;
  Map<String, String> _labels = const {};
  // Set with the labels, before the first build of a snapshot.
  late String Function(int count) _more;

  @override
  void initState() {
    super.initState();
    if (!ref.read(homeWidgetsSupportedProvider)) return;
    final bridge = ref.read(homeWidgetBridgeProvider);
    final logger = ref.read(domainLoggerProvider);
    _logger = logger;
    final publisher = HomeWidgetPublisher(
      bridge: bridge,
      onError: _report,
      build: () async {
        final journalDb = ref.read(journalDbProvider);
        if (!await journalDb.getConfigFlag(enableHomeWidgetsFlag)) {
          // Switched off: no numbers leave the app, and the widgets say so.
          return HomeWidgetSnapshot(
            days: const [],
            labels: _labels,
            enabled: false,
          );
        }
        return buildHomeWidgetSnapshot(
          journalDb: journalDb,
          now: clock.now(),
          showTitles: await journalDb.getConfigFlag(homeWidgetTitlesFlag),
          labels: _labels,
          more: _more,
        );
      },
    );
    _publisher = publisher;
    // Every change, synced ones included: an unchanged snapshot is not
    // written, so filtering by what changed would only risk missing one.
    _updates = ref
        .read(updateNotificationsProvider)
        .updateStream
        .listen((_) => publisher.schedule());
    // The widgets show the companion the user chose, and none when she is
    // switched off.
    ref
      ..listenManual(
        companionLookRollProvider,
        (_, _) => _publishPortrait(),
      )
      ..listenManual(
        configFlagProvider(enableCompanionFlag),
        (_, _) => _publishPortrait(),
        fireImmediately: true,
      )
      // Titles switched off have to leave the home screen at once, not at
      // the next change of an entry.
      ..listenManual(
        configFlagProvider(homeWidgetTitlesFlag),
        (previous, _) => _refresh(publisher, previous),
      )
      // The whole feature: switching it changes what the widgets may show.
      ..listenManual(
        configFlagProvider(enableHomeWidgetsFlag),
        (previous, _) {
          _refresh(publisher, previous);
          _publishPortrait();
        },
      );
    _clicks = bridge.clicks.listen(_follow, onError: _report);
    _openLaunchLink(bridge); // Handles its own errors.
    WidgetsBinding.instance.addObserver(this);
  }

  /// Publishes at once when a setting was changed. Its first value, read
  /// as the host starts, only joins the publish already scheduled: that
  /// keeps the first write well after a host that just left has retired
  /// its own.
  void _refresh(HomeWidgetPublisher publisher, AsyncValue<bool>? previous) {
    if (previous?.hasValue ?? false) {
      publisher.publish(); // Reports its own errors.
    } else {
      publisher.schedule();
    }
  }

  void _report(Object error, StackTrace stackTrace) => _logger?.error(
    LogDomain.general,
    error,
    stackTrace: stackTrace,
    subDomain: 'homeWidget',
  );

  void _publishPortrait() {
    final widgets = ref.read(configFlagProvider(enableHomeWidgetsFlag)).value;
    final companion = ref.read(configFlagProvider(enableCompanionFlag)).value;
    // Not known yet; the flags' values follow.
    if (widgets == null || companion == null) return;
    final enabled = widgets && companion;
    final roll = ref.read(companionLookRollProvider);
    // The chosen outfit for her plain portrait, then the character's next
    // ones in turn: each capture button gets its own.
    final outfits = roll.outfits;
    final chosen = outfits.indexOf(roll.outfitFor('homeWidget'));
    CompanionLook lookFor(CompanionPortrait portrait) => roll.customization
        .dress(outfits[(chosen + portrait.index) % outfits.length]);
    final render = ref.read(homeWidgetPortraitRendererProvider);
    // Reports its own errors.
    _publisher?.publishPortraits(
      enabled ? (portrait) => render(lookFor(portrait), portrait) : null,
    );
  }

  /// Follows the tap that launched the app, if a widget did, once.
  Future<void> _openLaunchLink(HomeWidgetBridge bridge) async {
    if (_launchLinkFollowed) return;
    try {
      await bridge.setAppGroupId(homeWidgetAppGroupId);
      final uri = await bridge.initialLaunchUri();
      // A host replaced while it asked leaves the link to its successor.
      if (_launchLinkFollowed || !mounted) return;
      await _follow(uri, launch: true);
    } catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final messages = context.messages;
    _labels = {
      'voice': messages.homeWidgetVoice,
      'note': messages.homeWidgetNote,
      'photo': messages.homeWidgetPhoto,
      'task': messages.homeWidgetTask,
      'due': messages.homeWidgetTasksDue,
      'today': messages.homeWidgetToday,
      'overdue': messages.homeWidgetOverdue,
      'nothingDue': messages.homeWidgetNothingDue,
      'habits': messages.homeWidgetHabits,
      'noHabits': messages.homeWidgetNoHabits,
      'allDone': messages.habitsAllDoneToday,
      'stale': messages.homeWidgetStale,
      'off': messages.homeWidgetOff,
    };
    _more = messages.homeWidgetMore;
    _publisher?.schedule();
  }

  /// A new day changes the counts without any entry changing, and leaving the
  /// app is when the widgets are about to be looked at.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused) {
      _publisher?.publish(); // Reports its own errors.
    }
  }

  /// Follows [uri] while the widgets are switched on. A [launch] link met
  /// while they are off is dropped for good, so it cannot fire later.
  Future<void> _follow(Uri? uri, {bool launch = false}) async {
    try {
      final enabled = await ref
          .read(journalDbProvider)
          .getConfigFlag(enableHomeWidgetsFlag);
      // Replaced meanwhile: the launch link is the next host's to judge.
      if (!mounted) return;
      if (!enabled) {
        if (launch) _launchLinkFollowed = true;
        return;
      }
      _open(uri, launch: launch);
    } catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  /// Follows [uri]. The [launch] link counts as followed only once this
  /// host has acted on it: a host replaced before then leaves it pending for
  /// its successor.
  void _open(Uri? uri, {bool launch = false}) {
    final link = HomeWidgetLink.parse(uri);
    if (link == null || !mounted) return;
    final nav = ref.read(navServiceProvider);
    switch (link) {
      case TasksLink(:final taskId):
        if (launch) _launchLinkFollowed = true;
        nav.beamToNamedWhenReady(taskId == null ? '/tasks' : '/tasks/$taskId');
      case HabitsLink():
        if (launch) _launchLinkFollowed = true;
        nav.beamToNamedWhenReady('/habits');
      case CaptureLink(:final kind):
        // A cold start delivers the link before the first frame: there is no
        // navigator to push on until it has drawn.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || (launch && _launchLinkFollowed)) return;
          _capture(kind, launch: launch); // Handles its own errors.
        });
        WidgetsBinding.instance.scheduleFrame();
    }
  }

  /// Whether this host may act on the capture now, marking the [launch]
  /// link followed as it does. False for a host replaced while it looked
  /// something up — the link stays pending for its successor — and for a
  /// launch link another host has acted on meanwhile.
  bool _claimCapture({required bool launch}) {
    if (!mounted || (launch && _launchLinkFollowed)) return false;
    if (launch) _launchLinkFollowed = true;
    return true;
  }

  Future<void> _capture(CaptureKind kind, {bool launch = false}) async {
    try {
      final entries = ref.read(entryCreationServiceProvider);
      switch (kind) {
        case CaptureKind.voice:
          // With the companion's chat on, talking goes to her: she opens
          // already listening and files what was said. Without it, or
          // under lockdown, a plain recording is all there is.
          final flagOn = await ref
              .read(journalDbProvider)
              .getConfigFlag(enableFrontAgentFlag);
          if (!_claimCapture(launch: launch)) return;
          final frontChat =
              flagOn && !ref.read(lockdownControllerProvider).isActive;
          final target = frontChat ? widget.navigatorContext() : null;
          if (target != null && target.mounted) {
            await ref.read(frontChatListeningOpenerProvider)(target);
          } else {
            await entries.startRecording();
          }
        case CaptureKind.note:
          if (!_claimCapture(launch: launch)) return;
          await entries.createTextEntry();
        case CaptureKind.task:
          // The widget has no filter of its own, so the task starts in the
          // category the task list was last narrowed to, with that
          // category's agent, rather than as an empty shell.
          final categoryId = await ref.read(taskListCreationCategoryProvider)();
          if (!_claimCapture(launch: launch)) return;
          await entries.createTaskAndOpen(categoryId: categoryId);
        case CaptureKind.photo:
          if (!_claimCapture(launch: launch)) return;
          final target = widget.navigatorContext();
          if (target != null && target.mounted) {
            await entries.importImage(target);
          }
      }
    } catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _publisher?.retire(); // Reports its own errors.
    _updates?.cancel();
    _clicks?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
