import 'dart:async';
import 'dart:io' show Platform;

import 'package:beamer/beamer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/beamer/beamer_app.dart';
import 'package:lotti/beamer/chrome/mobile_activity_island.dart';
import 'package:lotti/beamer/chrome/sidebar_activity_summary.dart';
import 'package:lotti/beamer/chrome/sidebar_audio_recording_section.dart';
import 'package:lotti/beamer/desktop_menu.dart';
import 'package:lotti/beamer/locations/calendar_location.dart';
import 'package:lotti/beamer/locations/events_location.dart';
import 'package:lotti/beamer/locations/goals_location.dart';
import 'package:lotti/beamer/locations/habits_location.dart';
import 'package:lotti/beamer/locations/journal_location.dart';
import 'package:lotti/beamer/locations/projects_location.dart';
import 'package:lotti/beamer/locations/relationships_location.dart';
import 'package:lotti/beamer/locations/settings_location.dart';
import 'package:lotti/beamer/locations/tasks_location.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/saved_task_filter.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/history_db.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/database/title_search.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/agent_pending_wake_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/sidebar_wake_queue.dart';
import 'package:lotti/features/ai/model_watch/model_watch_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart'
    as ai_config;
import 'package:lotti/features/ai/ui/settings/services/connection_verifier_service.dart';
import 'package:lotti/features/ai_consumption/model/consumption_aggregation_models.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/impact_sidebar_entry.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_onboarding_session.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_onboarding_session_controller.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_onboarding_trigger_service.dart';
import 'package:lotti/features/daily_os_next/state/day_processing_runtime_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_view_side_panel.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/sidebar_calendar.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/components/navigation/desktop_navigation_sidebar.dart';
import 'package:lotti/features/design_system/components/navigation/resizable_divider.dart';
import 'package:lotti/features/design_system/state/pane_width_controller.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/front_agent/model/front_agent_identity.dart';
import 'package:lotti/features/front_agent/model/front_chat_thread.dart';
import 'package:lotti/features/front_agent/state/front_chat_thread_provider.dart';
import 'package:lotti/features/front_agent/ui/front_chat_header.dart';
import 'package:lotti/features/front_agent/ui/front_chat_pane.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/history/state/history_providers.dart';
import 'package:lotti/features/history/ui/history_page.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/ui/app_command_controller.dart';
import 'package:lotti/features/keyboard/ui/command_catalog_view.dart';
import 'package:lotti/features/lockdown/state/lockdown_category_options.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/nudges/state/nudge_banner_providers.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_dock.dart';
import 'package:lotti/features/onboarding/state/onboarding_trigger_service.dart';
import 'package:lotti/features/profiles/service/profile_switch_chrome.dart';
import 'package:lotti/features/recent_searches/domain/recent_search.dart';
import 'package:lotti/features/settings/state/zoom_controller.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip_layer.dart';
import 'package:lotti/features/sync/matrix/key_verification_runner.dart';
import 'package:lotti/features/sync/models/sync_login_state.dart';
import 'package:lotti/features/sync/state/matrix_login_controller.dart';
import 'package:lotti/features/sync/state/matrix_service_provider.dart';
import 'package:lotti/features/sync/ui/pages/outbox/sync_queue_counts.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filter_activator.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filter_count_provider.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filters_controller.dart';
import 'package:lotti/features/tasks/ui/saved_filters/desktop/sidebar_saved_task_filters.dart';
import 'package:lotti/features/theming/state/theming_controller.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/features/whats_new/model/whats_new_content.dart';
import 'package:lotti/features/whats_new/model/whats_new_release.dart';
import 'package:lotti/features/whats_new/model/whats_new_state.dart';
import 'package:lotti/features/whats_new/state/whats_new_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/dev_logger.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/misc/contact_support_row.dart';
import 'package:lotti/widgets/misc/sidebar_timer_section.dart';
import 'package:lotti/widgets/misc/zoom_wrapper.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_drawer.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

import '../features/agents/test_data/entity_factories.dart';
import '../features/categories/test_utils.dart';
import '../features/recent_searches/test_utils.dart';
import '../helpers/fallbacks.dart';
import '../helpers/service_overrides.dart';
import '../helpers/stub_audio_recorder_controller.dart';
import '../mocks/mocks.dart';
import '../mocks/sync_config_test_mocks.dart';
import '../test_data/test_data.dart';
import '../test_utils/fake_journal_page_controller.dart';
import '../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../widget_test_utils.dart';
import '_beamer_test_utils.dart';

bool _enabled() => true;

bool _isFlatpakTestHost() {
  return Platform.isLinux &&
      ((Platform.environment['FLATPAK_ID']?.isNotEmpty ?? false) ||
          Platform.environment.containsKey('FLATPAK_SANDBOX') ||
          (Platform.environment['XDG_RUNTIME_DIR']?.contains('flatpak') ??
              false));
}

const _phoneViewportSize = Size(390, 844);
const _desktopViewportSize = Size(1280, 800);

void _useViewport(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Maps the flag combination to the destinations count and delegates to the
/// PRODUCTION clamp (`clampNavigationIndex`) — previously this was a local
/// re-implementation that tested itself.
int calculateClampedIndex({
  required int rawIndex,
  required bool isProjectsEnabled,
  required bool isCalendarEnabled,
  required bool isHabitsEnabled,
  required bool isDashboardsEnabled,
}) {
  final navItems = [
    true, // Tasks
    isProjectsEnabled, // Projects
    isCalendarEnabled, // Daily OS
    isHabitsEnabled, // Habits
    isDashboardsEnabled, // Dashboards
    true, // Journal
    true, // Settings
  ];
  final itemCount = navItems.where((isEnabled) => isEnabled).length;
  return clampNavigationIndex(rawIndex: rawIndex, itemCount: itemCount);
}

class _LoadingThemingController extends ThemingController {
  @override
  ThemingState build() => const ThemingState();
}

class _AppScreenLocation extends BeamLocation<BeamState> {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return const [
      BeamPage(
        key: ValueKey('app-screen'),
        child: AppScreen(),
      ),
    ];
  }

  @override
  List<Pattern> get pathPatterns => ['/'];
}

/// A [SettingsLocation] whose pages are inert stubs: route matching (and
/// therefore [settingsRouteHidesBottomNav]) behaves exactly like
/// production, but no real settings page — with its getIt dependency
/// fan-out — is ever built.
class _TestSettingsLocation extends SettingsLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return [
      BeamPage(
        key: ValueKey('test-settings-${state.uri.path}'),
        child: const SizedBox.shrink(),
      ),
    ];
  }
}

/// A [ProjectsLocation] whose pages are inert stubs: route matching (and
/// therefore [projectsRouteHidesBottomNav]) behaves exactly like production,
/// but neither the real list page nor the detail page — with their provider
/// and getIt dependency fan-out — is ever built.
class _TestProjectsLocation extends ProjectsLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return [
      BeamPage(
        key: ValueKey('test-projects-${state.uri.path}'),
        child: const SizedBox.shrink(),
      ),
    ];
  }
}

/// A [RelationshipsLocation] whose pages are inert stubs: route matching (and
/// therefore [peopleRouteHidesBottomNav]) behaves exactly like production,
/// but none of the People pages — with their provider and getIt dependency
/// fan-out — is ever built.
class _TestRelationshipsLocation extends RelationshipsLocation {
  new(super.routeInformation);

  /// Mirrors production's *stack* — list, then detail, then chat — with inert
  /// children. The shape matters: the back arrow pops a page rather than
  /// beaming, so a single-page stub could not exercise that path at all.
  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    final relationshipId = state.pathParameters['relationshipId'];
    return [
      const BeamPage(
        key: ValueKey('test-people'),
        child: SizedBox.shrink(),
      ),
      if (relationshipId != null)
        BeamPage(
          key: ValueKey('test-people-details-$relationshipId'),
          child: const SizedBox.shrink(),
        ),
      if (relationshipId != null &&
          state.uri.pathSegments.length == 3 &&
          state.uri.pathSegments[2] == 'chat')
        BeamPage(
          key: ValueKey('test-people-chat-$relationshipId'),
          child: const SizedBox.shrink(),
        ),
    ];
  }
}

/// A [GoalsLocation] whose pages are inert stubs: route matching (and
/// therefore [goalsRouteHidesBottomNav]) behaves exactly like production,
/// but none of the goal pages — with their provider and getIt dependency
/// fan-out — is ever built.
class _TestGoalsLocation extends GoalsLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return [
      BeamPage(
        key: ValueKey('test-goals-${state.uri.path}'),
        child: const SizedBox.shrink(),
      ),
    ];
  }
}

/// A [HabitsLocation] whose pages are inert stubs: route matching (and
/// therefore [habitsRouteHidesBottomNav]) behaves exactly like production,
/// without building the habits dashboard or editor dependency trees.
class _TestTasksLocation extends TasksLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) => [
    BeamPage(
      key: ValueKey('test-tasks-${state.uri.path}'),
      child: const SizedBox.shrink(),
    ),
  ];
}

class _TestHabitsLocation extends HabitsLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return [
      BeamPage(
        key: ValueKey('test-habits-${state.uri.path}'),
        child: const SizedBox.shrink(),
      ),
    ];
  }
}

/// An [EventsLocation] whose pages are inert stubs: route matching (and
/// therefore [isEventDetailRoute]) behaves exactly like production, without
/// building the events overview or event page dependency trees.
/// A real [CalendarLocation] — its state decides whether the route shows the
/// Day — that renders an empty page instead of Daily OS.
class _TestCalendarLocation extends CalendarLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return [
      BeamPage(
        key: ValueKey('test-calendar-${state.uri.path}'),
        child: const SizedBox.shrink(),
      ),
    ];
  }
}

class _TestEventsLocation extends EventsLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return [
      BeamPage(
        key: ValueKey('test-events-${state.uri.path}'),
        child: const SizedBox.shrink(),
      ),
    ];
  }
}

/// A real [JournalLocation] — its path patterns decide whether a route is an
/// entry's page — that renders an empty page instead of the logbook.
class _TestJournalLocation extends JournalLocation {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    return [
      BeamPage(
        key: ValueKey('test-journal-${state.uri.path}'),
        child: const SizedBox.shrink(),
      ),
    ];
  }
}

Future<BeamerDelegate> _createEmptyDelegate(String initialPath) async {
  final delegate = BeamerDelegate(
    setBrowserTabTitle: false,
    initialPath: initialPath,
    locationBuilder: (routeInformation, _) =>
        EmptyTestLocation(routeInformation),
  );
  await delegate.setNewRoutePath(
    RouteInformation(uri: Uri.parse(initialPath)),
  );
  return delegate;
}

/// Simulates the same task image retained in two independent tab histories.
class _HeroTestLocation extends EmptyTestLocation {
  new(super.routeInformation, {required this.label});

  final String label;

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) => [
    BeamPage(
      key: ValueKey(label),
      child: Center(
        child: Hero(
          tag: 'shared-task-image',
          child: Text(label),
        ),
      ),
    ),
  ];
}

bool _eventsDisabledByDefault() => false;

Future<void> _stubNavService(
  MockNavService navService, {
  required Stream<int> indexStream,
  required bool Function() isProjectsEnabled,
  required bool Function() isDailyOsEnabled,
  required bool Function() isHabitsEnabled,
  required bool Function() isDashboardsEnabled,
  bool Function() isEventsEnabled = _eventsDisabledByDefault,
  bool? isUnifiedGoalsEnabled,
  bool isTimeTunnelEnabled = false,
  BeamerDelegate? settingsDelegate,
  BeamerDelegate? projectsDelegate,
  BeamerDelegate? goalsDelegate,
  BeamerDelegate? habitsDelegate,
  BeamerDelegate? relationshipsDelegate,
  BeamerDelegate? eventsDelegate,
  BeamerDelegate? journalDelegate,
  BeamerDelegate? calendarDelegate,
  BeamerDelegate? tunnelDelegate,
  BeamerDelegate? tasksDelegate,
}) async {
  final taskStack = ValueNotifier<List<String>>([]);
  when(() => navService.desktopTaskDetailStack).thenReturn(taskStack);
  addTearDown(taskStack.dispose);
  final document = ValueNotifier<({String taskId, String documentId})?>(null);
  final reviewRequest =
      ValueNotifier<({String taskId, String documentId, String versionId})?>(
        null,
      );
  when(() => navService.desktopTaskDocument).thenReturn(document);
  when(() => navService.taskDocumentReviewRequest).thenReturn(reviewRequest);
  addTearDown(document.dispose);
  addTearDown(reviewRequest.dispose);

  tasksDelegate ??= await _createEmptyDelegate('/tasks');
  projectsDelegate ??= await _createEmptyDelegate('/projects');
  relationshipsDelegate ??= await _createEmptyDelegate('/people');
  calendarDelegate ??= await _createEmptyDelegate('/calendar');
  tunnelDelegate ??= await _createEmptyDelegate('/tunnel');
  habitsDelegate ??= await _createEmptyDelegate('/habits');
  final dashboardsDelegate = await _createEmptyDelegate('/dashboards');
  journalDelegate ??= await _createEmptyDelegate('/journal');
  eventsDelegate ??= await _createEmptyDelegate('/events');
  // AppScreen listens to the goals delegate too, so the bottom bar can
  // slide away on the unified Goals tab's hosted goal pages.
  goalsDelegate ??= await _createEmptyDelegate('/goals');
  settingsDelegate ??= await _createEmptyDelegate('/settings');

  // Real NavService.getIndexStream returns a broadcast stream (multiple
  // listeners — e.g. AppScreen + SidebarTimerSection — subscribe). Wrap
  // the test-supplied stream so single-subscription inputs like
  // Stream.value still satisfy multi-listener consumers.
  final broadcastIndex = indexStream.isBroadcast
      ? indexStream
      : indexStream.asBroadcastStream();
  when(() => navService.getIndexStream()).thenAnswer((_) => broadcastIndex);
  when(() => navService.tasksDelegate).thenReturn(tasksDelegate);
  when(() => navService.projectsDelegate).thenReturn(projectsDelegate);
  when(() => navService.calendarDelegate).thenReturn(calendarDelegate);
  when(() => navService.tunnelDelegate).thenReturn(tunnelDelegate);
  when(() => navService.isTimeTunnelEnabled).thenReturn(isTimeTunnelEnabled);
  when(() => navService.habitsDelegate).thenReturn(habitsDelegate);
  when(() => navService.dashboardsDelegate).thenReturn(dashboardsDelegate);
  when(() => navService.journalDelegate).thenReturn(journalDelegate);
  when(() => navService.settingsDelegate).thenReturn(settingsDelegate);
  when(() => navService.goalsDelegate).thenReturn(goalsDelegate);
  when(
    () => navService.relationshipsDelegate,
  ).thenReturn(relationshipsDelegate);
  // `isUnifiedGoalsPageEnabled` is a concrete member on MockNavService, so it
  // is flipped through the field rather than stubbed with `when()`. Left
  // alone unless the caller asks, so a test that set it before stubbing
  // keeps it.
  if (isUnifiedGoalsEnabled != null) {
    navService.unifiedGoalsPageEnabled = isUnifiedGoalsEnabled;
  }
  when(() => navService.isProjectsPageEnabled).thenAnswer(
    (_) => isProjectsEnabled(),
  );
  when(() => navService.isDailyOsPageEnabled).thenAnswer(
    (_) => isDailyOsEnabled(),
  );
  when(() => navService.isHabitsPageEnabled).thenAnswer(
    (_) => isHabitsEnabled(),
  );
  when(() => navService.isDashboardsPageEnabled).thenAnswer(
    (_) => isDashboardsEnabled(),
  );
  when(() => navService.eventsDelegate).thenReturn(eventsDelegate);
  when(
    () => navService.isEventsPageEnabled,
  ).thenAnswer((_) => isEventsEnabled());
  when(() => navService.tapIndex(any())).thenReturn(null);
  // Daily OS lives at the calendar index; the onboarding arm reads both to
  // decide whether to switch tabs. Same value → already on the tab, no tap.
  when(() => navService.calendarIndex).thenReturn(1);
  when(() => navService.index).thenReturn(1);
  when(() => navService.isDesktopMode).thenReturn(false);
  // The desktop tasks pane (`tasks_tab_page.dart`) reads
  // `desktopSelectedTaskId` for its detail selection; stub it with an
  // empty selection so the pane builds. (The sidebar running-timer card
  // no longer reads it — it stays visible whenever a timer runs.)
  when(
    () => navService.desktopSelectedTaskId,
  ).thenReturn(ValueNotifier<String?>(null));
  // The Time Analysis and AI Impact sidebar sub-entries read these for their
  // active-route highlights.
  when(
    () => navService.desktopShowTimeAnalysis,
  ).thenReturn(ValueNotifier<bool>(false));
  when(
    () => navService.desktopShowAiImpact,
  ).thenReturn(ValueNotifier<bool>(false));
  when(() => navService.currentPath).thenReturn('/');
  // The recording strip asks where the user is, to offer the way back.
  final activeRoute = ValueNotifier<String>('/tasks');
  addTearDown(activeRoute.dispose);
  when(() => navService.activeRoute).thenAnswer((_) => activeRoute.value);
  when(() => navService.activeRouteChanges).thenReturn(activeRoute);
  when(() => navService.canBeamTo(any())).thenReturn(true);
}

Future<void> _pumpAppScreen(
  WidgetTester tester, {
  required MockNavService navService,
  MockJournalDb? journalDb,
  Size viewportSize = _phoneViewportSize,
  AudioRecorderState? audioRecorderState,
  List<SavedTaskFilter> savedFilters = const [],
  List<RecentSearch> recents = const [],
  List<Override> extraOverrides = const [],
}) async {
  _useViewport(tester, viewportSize);

  final effectiveJournalDb = journalDb ?? MockJournalDb();
  final mockMatrix = MockMatrixService();
  when(
    () => mockMatrix.incomingVerificationRequests,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
  when(
    () => mockMatrix.incomingVerifications,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
  when(
    () => mockMatrix.outgoingVerifications,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());

  final mockOutboxService = MockOutboxService();
  when(
    () => mockOutboxService.notLoggedInGateStream,
  ).thenAnswer((_) => const Stream<void>.empty());

  final routerDelegate = BeamerDelegate(
    setBrowserTabTitle: false,
    locationBuilder: (routeInformation, _) =>
        _AppScreenLocation(routeInformation),
  );
  addTearDown(routerDelegate.dispose);
  await routerDelegate.setNewRoutePath(
    RouteInformation(uri: Uri.parse('/')),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: withServiceOverrides([
        matrixServiceProvider.overrideWithValue(mockMatrix),
        loginStateStreamProvider.overrideWith(
          (ref) => Stream<SyncLoginState>.value(SyncLoginState.loggedIn),
        ),
        outboxServiceProvider.overrideWithValue(mockOutboxService),
        journalDbProvider.overrideWithValue(effectiveJournalDb),
        audioRecorderControllerProvider.overrideWith(
          () => StubAudioRecorderController(
            audioRecorderState ??
                AudioRecorderState(
                  status: AudioRecorderStatus.stopped,
                  progress: Duration.zero,
                  dBFS: -160,
                  inlineHostVisible: false,
                ),
          ),
        ),
        shouldAutoShowWhatsNewProvider.overrideWith((ref) async => false),
        // FTUE welcome gate is off (matches the flag stub above), but pin it
        // explicitly rather than relying on the flag short-circuit alone.
        shouldAutoShowOnboardingProvider.overrideWith((ref) async => false),
        // Daily OS onboarding gate off too, pinned so its real provider (which
        // reads unstubbed config flags) never fires in the default harness.
        shouldAutoShowDailyOsOnboardingProvider.overrideWith(
          (ref) async => false,
        ),
        // Saved-filter surfaces watch these providers.
        // Override them with safe defaults so this test doesn't transitively
        // trigger the real JournalPageController build chain.
        savedTaskFiltersControllerProvider.overrideWith(
          () => _StubSavedTaskFiltersController(savedFilters),
        ),
        currentSavedTaskFilterIdProvider.overrideWith((ref) => null),
        tasksFilterHasUnsavedClausesProvider.overrideWith((ref) => false),
        // The drawer's Recents section reads this; the real controller
        // would reach for the settings store.
        fakeRecentSearches(FakeRecentSearchesController(recents)),
        ...extraOverrides,
      ]),
      child: MaterialApp.router(
        builder: LegacyMaterialBridge.builder,
        theme: withOverrides(ThemeData.dark(useMaterial3: true)),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        routerDelegate: routerDelegate,
        routeInformationParser: BeamerParser(),
        backButtonDispatcher: BeamerBackButtonDispatcher(
          delegate: routerDelegate,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Variant of [_pumpAppScreen] that allows the caller to supply custom
/// implementations for providers that [_pumpAppScreen] always overrides.
/// This avoids the "override twice within the same container" Riverpod error.
Future<void> _pumpAppScreenCustomProviders(
  WidgetTester tester, {
  required MockNavService navService,
  Size viewportSize = _phoneViewportSize,
  Future<bool> Function(Ref)? shouldAutoShowWhatsNew,
  Future<bool> Function(Ref)? shouldAutoShowOnboarding,
  Future<bool> Function(Ref)? shouldAutoShowDailyOsOnboarding,
  OnboardingWelcomeCadence Function()? onboardingWelcomeCadenceOverride,
  DailyOsOnboardingCadence Function()? dailyOsOnboardingCadenceOverride,
  WhatsNewController Function()? whatsNewOverride,
  List<Override> extraOverrides = const [],
}) async {
  _useViewport(tester, viewportSize);

  final mockMatrix = MockMatrixService();
  when(
    () => mockMatrix.incomingVerificationRequests,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
  when(
    () => mockMatrix.incomingVerifications,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
  when(
    () => mockMatrix.outgoingVerifications,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());

  final mockOutboxService = MockOutboxService();
  when(
    () => mockOutboxService.notLoggedInGateStream,
  ).thenAnswer((_) => const Stream<void>.empty());

  final routerDelegate = BeamerDelegate(
    setBrowserTabTitle: false,
    locationBuilder: (routeInformation, _) =>
        _AppScreenLocation(routeInformation),
  );
  addTearDown(routerDelegate.dispose);
  await routerDelegate.setNewRoutePath(
    RouteInformation(uri: Uri.parse('/')),
  );

  final mockJournalDb = MockJournalDb();
  await tester.pumpWidget(
    ProviderScope(
      overrides: withServiceOverrides([
        matrixServiceProvider.overrideWithValue(mockMatrix),
        loginStateStreamProvider.overrideWith(
          (ref) => Stream<SyncLoginState>.value(SyncLoginState.loggedIn),
        ),
        outboxServiceProvider.overrideWithValue(mockOutboxService),
        journalDbProvider.overrideWithValue(mockJournalDb),
        audioRecorderControllerProvider.overrideWith(
          () => StubAudioRecorderController(
            AudioRecorderState(
              status: AudioRecorderStatus.stopped,
              progress: Duration.zero,
              dBFS: -160,
              inlineHostVisible: false,
            ),
          ),
        ),
        shouldAutoShowWhatsNewProvider.overrideWith(
          shouldAutoShowWhatsNew ?? (ref) async => false,
        ),
        shouldAutoShowOnboardingProvider.overrideWith(
          shouldAutoShowOnboarding ?? (ref) async => false,
        ),
        shouldAutoShowDailyOsOnboardingProvider.overrideWith(
          shouldAutoShowDailyOsOnboarding ?? (ref) async => false,
        ),
        if (onboardingWelcomeCadenceOverride != null)
          onboardingWelcomeCadenceProvider.overrideWith(
            onboardingWelcomeCadenceOverride,
          ),
        if (dailyOsOnboardingCadenceOverride != null)
          dailyOsOnboardingCadenceProvider.overrideWith(
            dailyOsOnboardingCadenceOverride,
          ),
        if (whatsNewOverride != null)
          whatsNewControllerProvider.overrideWith(whatsNewOverride),
        savedTaskFiltersControllerProvider.overrideWith(
          () => _StubSavedTaskFiltersController(const []),
        ),
        currentSavedTaskFilterIdProvider.overrideWith((ref) => null),
        tasksFilterHasUnsavedClausesProvider.overrideWith((ref) => false),
        // These tests wait out a minute of retries, past the first
        // new-model check, which nothing here is set up to run.
        modelWatchSchedulerProvider.overrideWithValue(null),
        fakeRecentSearches(FakeRecentSearchesController()),
        ...extraOverrides,
      ]),
      child: MaterialApp.router(
        builder: LegacyMaterialBridge.builder,
        theme: withOverrides(ThemeData.dark(useMaterial3: true)),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        routerDelegate: routerDelegate,
        routeInformationParser: BeamerParser(),
        backButtonDispatcher: BeamerBackButtonDispatcher(
          delegate: routerDelegate,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _registerAppScreenGetIt(
  MockNavService navService, {
  JournalEntity? runningTimer,
  NavService? registeredNavService,
}) async {
  final mockTimeService = MockTimeService();
  if (runningTimer != null) {
    when(
      mockTimeService.getStream,
    ).thenAnswer((_) => Stream<JournalEntity?>.value(runningTimer));
    when(mockTimeService.getCurrent).thenReturn(runningTimer);
  } else {
    when(mockTimeService.getStream).thenAnswer(_emptyTimeStream);
    // SidebarTimerSection seeds its StreamBuilder with getCurrent() so it
    // doesn't flicker on first frame when a timer is already running.
    when(mockTimeService.getCurrent).thenReturn(null);
  }

  await setUpTestGetIt(
    additionalSetup: () {
      getIt
        ..registerSingleton<NavService>(registeredNavService ?? navService)
        ..registerSingleton<SyncDatabase>(mockSyncDatabaseWithCount(0))
        ..registerSingleton<TimeService>(mockTimeService);
    },
  );
}

Future<void> _pumpReadyMyBeamerApp(
  WidgetTester tester, {
  required MyBeamerApp app,
  List<Override> extraOverrides = const [],
}) async {
  final mockMatrix = MockMatrixService();
  when(
    () => mockMatrix.incomingVerificationRequests,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
  when(
    () => mockMatrix.incomingVerifications,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
  when(
    () => mockMatrix.outgoingVerifications,
  ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());

  final mockOutboxService = MockOutboxService();
  when(
    () => mockOutboxService.notLoggedInGateStream,
  ).thenAnswer((_) => const Stream<void>.empty());

  await tester.pumpWidget(
    ProviderScope(
      overrides: withServiceOverrides([
        themingControllerProvider.overrideWith(ReadyThemingController.new),
        manualLanguageControllerProvider.overrideWith(
          _FollowSystemManualLanguageController.new,
        ),
        enableTooltipsProvider.overrideWith((ref) => Stream.value(true)),
        zoomControllerProvider.overrideWith(TestZoomController.new),
        agentInitializationProvider.overrideWith((ref) async {}),
        dayProcessingRuntimeProvider.overrideWithValue(
          MockDayProcessingRuntime(),
        ),
        matrixServiceProvider.overrideWithValue(mockMatrix),
        loginStateStreamProvider.overrideWith(
          (ref) => Stream.value(SyncLoginState.loggedIn),
        ),
        outboxServiceProvider.overrideWithValue(mockOutboxService),
        audioRecorderControllerProvider.overrideWith(
          () => StubAudioRecorderController(
            AudioRecorderState(
              status: AudioRecorderStatus.stopped,
              progress: Duration.zero,
              dBFS: -160,
              inlineHostVisible: false,
            ),
          ),
        ),
        shouldAutoShowWhatsNewProvider.overrideWith((ref) async => false),
        shouldAutoShowOnboardingProvider.overrideWith((ref) async => false),
        savedTaskFiltersControllerProvider.overrideWith(
          () => _StubSavedTaskFiltersController(const []),
        ),
        currentSavedTaskFilterIdProvider.overrideWith((ref) => null),
        tasksFilterHasUnsavedClausesProvider.overrideWith((ref) => false),
        fakeRecentSearches(FakeRecentSearchesController()),
        ...extraOverrides,
      ]),
      child: app,
    ),
  );
  await tester.pump();
  await tester.pump();
}

final Finder _menuButton = find.byKey(MobileNavigationLauncherKeys.menuButton);

/// Opens the mobile drawer from the launcher's menu button and lets the
/// slide finish.
Future<void> _openMobileDrawer(WidgetTester tester) async {
  await tester.tap(_menuButton);
  await tester.pumpAndSettle();
}

/// A destination row's label in the sidebar — the open mobile drawer's, or
/// the desktop rail's.
Finder _sidebarText(String label) => find.descendant(
  of: find.byType(DesktopNavigationSidebar),
  matching: find.text(label),
);

Stream<JournalEntity?> _emptyTimeStream(Invocation _) =>
    const Stream<JournalEntity?>.empty();

void main() {
  // Width-driven layout: pin the bundled fonts so the numbers below read
  // the same whether or not another file in this isolate loaded them first
  // (test/README.md, "Committed per-feature harnesses").
  setUpAll(loadAppFonts);
  testWidgets(
    'the shell holds the new-model check schedule itself, on the Settings '
    'tab too, and lets go of it when it leaves',
    (tester) async {
      final nav = MockNavService()..relationshipsPageEnabled = true;
      // With every section on, index 9 is Settings: no banner dock there.
      await _stubNavService(
        nav,
        indexStream: Stream.value(9),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
        isUnifiedGoalsEnabled: true,
        isEventsEnabled: () => true,
      );
      when(() => nav.index).thenReturn(9);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(AppScreen)),
      );
      expect(container.read(modelWatchSchedulerProvider.exists), isTrue);
      expect(
        container.read(modelWatchServiceProvider.exists),
        isFalse,
        reason: 'holding the schedule builds nothing until a check is due',
      );

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'the launcher is the mobile navigation: its menu button opens a drawer '
    'listing every enabled section in nav order and routes the tapped one '
    'by its live index',
    (tester) async {
      final nav = MockNavService()..relationshipsPageEnabled = true;
      await _stubNavService(
        nav,
        indexStream: Stream.value(3),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
        isUnifiedGoalsEnabled: true,
        isEventsEnabled: () => true,
      );
      when(() => nav.index).thenReturn(3);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);

      // Nothing to opt into: the launcher and its menu button render on the
      // first frame, and the drawer's host is always in the tree.
      expect(find.byType(MobileNavigationLauncher), findsOneWidget);
      expect(_menuButton, findsOneWidget);
      expect(find.byType(MobileNavigationDrawerHost), findsOneWidget);
      expect(find.byType(DesktopNavigationSidebar), findsNothing);
      verifyNever(() => nav.tapIndex(any()));

      await _openMobileDrawer(tester);
      verifyNever(() => nav.tapIndex(any()));

      // All ten destinations, in the shell's navigation order, top to
      // bottom, Settings pinned below the rest.
      const expectedOrder = [
        'Tasks',
        'DailyOS',
        'Projects',
        'Goals',
        'Habits',
        'Insights',
        'People',
        'Logbook',
        'Events',
        'Settings',
      ];
      final positions = {
        for (final label in expectedOrder)
          label: tester.getTopLeft(_sidebarText(label)).dy,
      };
      final ordered = expectedOrder.toList()
        ..sort((a, b) => positions[a]!.compareTo(positions[b]!));
      expect(ordered, expectedOrder);

      await tester.tap(_sidebarText('Events'));
      await tester.pumpAndSettle();
      verify(() => nav.tapIndex(8)).called(1);
      // Selection closed the drawer.
      expect(find.byKey(MobileNavigationDrawerKeys.panel), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'the launcher docks the task list create action only while Tasks is the '
    'active tab',
    (tester) async {
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      final nav = MockNavService();
      await _stubNavService(
        nav,
        indexStream: indexController.stream,
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => false,
        isDashboardsEnabled: () => false,
      );
      var index = 0;
      when(() => nav.index).thenAnswer((_) => index);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);

      indexController.add(0);
      await tester.pumpAndSettle();
      final onTasks = tester
          .widget<MobileNavigationLauncher>(
            find.byType(MobileNavigationLauncher),
          )
          .pageAction;
      expect(onTasks, isNotNull);
      expect(onTasks!.icon, LottiIcons.add);
      expect(
        onTasks.label,
        tester
            .element(find.byType(MobileNavigationLauncher))
            .messages
            .addActionCreateTask,
      );
      expect(find.bySemanticsLabel(onTasks.label), findsOneWidget);

      // Daily OS sits at index 1 and docks its own step instead.
      index = 1;
      indexController.add(1);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<MobileNavigationLauncher>(
              find.byType(MobileNavigationLauncher),
            )
            .pageAction
            ?.label,
        tester
            .element(find.byType(MobileNavigationLauncher))
            .messages
            .dailyOsPlannerChatOpen,
      );
      expect(find.bySemanticsLabel(onTasks.label), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'every destination whose list floats a create button docks it on the '
    'launcher instead, Daily OS docks the way into its chat, and no other '
    'destination docks anything',
    (tester) async {
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      final nav = MockNavService()..relationshipsPageEnabled = true;
      await _stubNavService(
        nav,
        indexStream: indexController.stream,
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
        isUnifiedGoalsEnabled: true,
        isEventsEnabled: () => true,
      );
      var index = 0;
      when(() => nav.index).thenAnswer((_) => index);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);

      MobileNavDockAction? dockedAt(int destination) {
        index = destination;
        indexController.add(destination);
        return null;
      }

      // Destination order is fixed by `_buildNavigationDestinations`:
      // Tasks, Daily OS, Projects, Goals, Habits, Dashboards, People,
      // Logbook, Events, Settings.
      final messages = tester
          .element(find.byType(MobileNavigationLauncher))
          .messages;
      const add = LottiIcons.add;
      final expected = <int, ({String? label, bool worded, IconData icon})>{
        0: (label: messages.addActionCreateTask, worded: true, icon: add),
        1: (
          label: messages.dailyOsPlannerChatOpen,
          worded: true,
          icon: LottiIcons.chat,
        ),
        2: (label: messages.projectCreateButton, worded: false, icon: add),
        3: (label: messages.goalSetupTitle, worded: false, icon: add),
        4: (label: messages.habitEditorCreateTitle, worded: false, icon: add),
        5: (label: null, worded: false, icon: add),
        6: (label: messages.relationshipCreateTitle, worded: true, icon: add),
        7: (label: messages.createEntryLabel, worded: false, icon: add),
        8: (label: messages.eventsNewEvent, worded: false, icon: add),
        9: (label: null, worded: false, icon: add),
      };

      for (final entry in expected.entries) {
        dockedAt(entry.key);
        await tester.pumpAndSettle();
        final action = tester
            .widget<MobileNavigationLauncher>(
              find.byType(MobileNavigationLauncher),
            )
            .pageAction;
        if (entry.value.label == null) {
          expect(action, isNull, reason: 'destination ${entry.key}');
          continue;
        }
        expect(action, isNotNull, reason: 'destination ${entry.key}');
        expect(
          action!.label,
          entry.value.label,
          reason: 'destination ${entry.key}',
        );
        expect(
          action.icon,
          entry.value.icon,
          reason: 'destination ${entry.key}',
        );
        expect(
          action.worded,
          entry.value.worded,
          reason: 'destination ${entry.key}',
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  /// A delegate for one tab, parked at [path], whose test location keeps the
  /// production path patterns but renders empty pages.
  Future<BeamerDelegate> delegateAt(
    String initialPath,
    String path,
    BeamLocation<BeamState> Function(RouteInformation) locationBuilder,
  ) async {
    final delegate = BeamerDelegate(
      setBrowserTabTitle: false,
      initialPath: initialPath,
      locationBuilder: (routeInformation, _) =>
          locationBuilder(routeInformation),
    );
    await delegate.setNewRoutePath(RouteInformation(uri: Uri.parse(path)));
    return delegate;
  }

  Future<BeamerDelegate> journalDelegateAt(String path) =>
      delegateAt('/journal', path, _TestJournalLocation.new);

  Future<BeamerDelegate> eventsDelegateAt(String path) =>
      delegateAt('/events', path, _TestEventsLocation.new);

  Future<BeamerDelegate> calendarDelegateAt(String path) =>
      delegateAt('/calendar', path, _TestCalendarLocation.new);

  // Destination order with every tab enabled: Tasks, Daily OS, Projects,
  // Goals, Habits, Dashboards, People, Logbook, Events, Settings.
  const logbookDestination = 7;
  const eventsDestination = 8;

  /// The shell with every tab enabled; the tab under test hands in the
  /// delegate whose route the test moves.
  Future<MockNavService> stubEveryTab(
    Stream<int> indexStream, {
    BeamerDelegate? journalDelegate,
    BeamerDelegate? eventsDelegate,
    BeamerDelegate? calendarDelegate,
  }) async {
    final nav = MockNavService()..relationshipsPageEnabled = true;
    await _stubNavService(
      nav,
      indexStream: indexStream,
      isProjectsEnabled: () => true,
      isDailyOsEnabled: () => true,
      isHabitsEnabled: () => true,
      isDashboardsEnabled: () => true,
      isUnifiedGoalsEnabled: true,
      isEventsEnabled: () => true,
      journalDelegate: journalDelegate,
      eventsDelegate: eventsDelegate,
      calendarDelegate: calendarDelegate,
    );
    return nav;
  }

  testWidgets(
    'Daily OS docks no chat on the time analysis and docks it again when '
    'the route comes back to the Day, with no tab switch',
    (tester) async {
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      final calendarDelegate = await calendarDelegateAt('/calendar');
      addTearDown(calendarDelegate.dispose);
      final nav = await stubEveryTab(
        indexController.stream,
        calendarDelegate: calendarDelegate,
      );
      const dailyOsDestination = 1;
      when(() => nav.index).thenReturn(dailyOsDestination);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);
      indexController.add(dailyOsDestination);
      await tester.pumpAndSettle();

      final launcher = find.byType(MobileNavigationLauncher);
      String? docked() =>
          tester.widget<MobileNavigationLauncher>(launcher).pageAction?.label;
      final plan = tester.element(launcher).messages.dailyOsPlannerChatOpen;
      expect(docked(), plan);

      calendarDelegate.beamToNamed('/calendar/time');
      await tester.pumpAndSettle();
      expect(docked(), isNull);

      // Only the calendar delegate moves, as a system Back would.
      calendarDelegate.beamToNamed('/calendar');
      await tester.pumpAndSettle();
      expect(docked(), plan);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    "the launcher leaves on an event's page, where the page docks its own "
    'action bar, and comes back on the overview with its create action',
    (tester) async {
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      final eventsDelegate = await eventsDelegateAt('/events');
      addTearDown(eventsDelegate.dispose);
      final nav = await stubEveryTab(
        indexController.stream,
        eventsDelegate: eventsDelegate,
      );
      when(() => nav.index).thenReturn(eventsDestination);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);
      indexController.add(eventsDestination);
      await tester.pumpAndSettle();

      final launcher = find.byType(MobileNavigationLauncher);
      final newEvent = tester.element(launcher).messages.eventsNewEvent;
      expect(launcher, findsOneWidget);
      expect(_menuButton, findsOneWidget);
      expect(
        tester.widget<MobileNavigationLauncher>(launcher).pageAction?.label,
        newEvent,
      );

      // Only the events delegate moves — no tab switch — so the shell has
      // to hear about it from the route listener. Unmounted outright, like
      // an entry's page: the EntryActionBar takes the bottom edge.
      eventsDelegate.beamToNamed('/events/${const Uuid().v4()}');
      await tester.pumpAndSettle();
      expect(launcher, findsNothing);
      expect(_menuButton, findsNothing);
      expect(find.byType(MobileActivityIsland), findsNothing);

      eventsDelegate.beamToNamed('/events');
      await tester.pumpAndSettle();
      expect(launcher, findsOneWidget);
      expect(_menuButton, findsOneWidget);
      expect(
        tester.widget<MobileNavigationLauncher>(launcher).pageAction?.label,
        newEvent,
      );

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    "an event's page left open on the events tab does not hide the "
    'launcher while another tab is active',
    (tester) async {
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      final eventsDelegate = await eventsDelegateAt('/events');
      addTearDown(eventsDelegate.dispose);
      final nav = await stubEveryTab(
        indexController.stream,
        eventsDelegate: eventsDelegate,
      );
      when(() => nav.index).thenReturn(0);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);
      indexController.add(0);
      await tester.pumpAndSettle();

      // The events delegate sits on an event's page while Tasks is the
      // active tab — the state a user leaves behind by opening an event and
      // then switching tabs.
      eventsDelegate.beamToNamed('/events/${const Uuid().v4()}');
      await tester.pumpAndSettle();

      expect(isEventDetailRoute(eventsDelegate.currentBeamLocation), isTrue);
      // Tasks is up: its own launcher, with the Add a task chip, stays.
      expect(find.byType(MobileNavigationLauncher), findsOneWidget);
      expect(_menuButton, findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    "the launcher leaves on an entry's page, where the page docks its own "
    'action bar, and comes back on the logbook',
    (tester) async {
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      final journalDelegate = await journalDelegateAt('/journal');
      addTearDown(journalDelegate.dispose);
      final nav = await stubEveryTab(
        indexController.stream,
        journalDelegate: journalDelegate,
      );
      when(() => nav.index).thenReturn(logbookDestination);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);
      indexController.add(logbookDestination);
      await tester.pumpAndSettle();

      final launcher = find.byType(MobileNavigationLauncher);
      final createEntry = tester.element(launcher).messages.createEntryLabel;
      expect(launcher, findsOneWidget);
      expect(_menuButton, findsOneWidget);
      expect(
        tester.widget<MobileNavigationLauncher>(launcher).pageAction?.label,
        createEntry,
      );

      // Only the journal delegate moves — no tab switch — so the shell has
      // to hear about it from the route listener. Unmounted outright, like
      // a task's page: the EntryActionBar takes the bottom edge.
      journalDelegate.beamToNamed('/journal/${const Uuid().v4()}');
      await tester.pumpAndSettle();
      expect(launcher, findsNothing);
      expect(_menuButton, findsNothing);
      expect(find.byType(MobileActivityIsland), findsNothing);

      journalDelegate.beamToNamed('/journal');
      await tester.pumpAndSettle();
      expect(launcher, findsOneWidget);
      expect(_menuButton, findsOneWidget);
      expect(
        tester.widget<MobileNavigationLauncher>(launcher).pageAction?.label,
        createEntry,
      );

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    "an entry's page left open on the journal tab does not hide the "
    'launcher while another tab is active',
    (tester) async {
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      final journalDelegate = await journalDelegateAt('/journal');
      addTearDown(journalDelegate.dispose);
      final nav = await stubEveryTab(
        indexController.stream,
        journalDelegate: journalDelegate,
      );
      when(() => nav.index).thenReturn(0);
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: nav);
      indexController.add(0);
      await tester.pumpAndSettle();

      // The journal tab's delegate sits on an entry's page while Tasks is
      // the active tab — the state a user leaves behind by opening an entry
      // and then switching tabs.
      journalDelegate.beamToNamed('/journal/${const Uuid().v4()}');
      await tester.pumpAndSettle();

      expect(
        isLogbookEntryDetailRoute(journalDelegate.currentBeamLocation),
        isTrue,
      );
      // Tasks is up: its own launcher, with the Add a task chip, stays.
      expect(find.byType(MobileNavigationLauncher), findsOneWidget);
      expect(_menuButton, findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  group('isLogbookEntryDetailRoute', () {
    BeamLocation<dynamic> journalAt(String path) =>
        JournalLocation(RouteInformation(uri: Uri.parse(path)));

    test('the logbook feed is not an entry detail', () {
      expect(isLogbookEntryDetailRoute(journalAt('/journal')), isFalse);
    });

    test('an entry uuid is', () {
      expect(
        isLogbookEntryDetailRoute(journalAt('/journal/${const Uuid().v4()}')),
        isTrue,
      );
    });

    test('a non-uuid segment is not — /journal/fill_survey greedily matches '
        'the same pattern', () {
      expect(
        isLogbookEntryDetailRoute(journalAt('/journal/fill_survey/cfq11')),
        isFalse,
      );
    });

    test("another tab's location is not", () {
      expect(
        isLogbookEntryDetailRoute(
          TasksLocation(
            RouteInformation(uri: Uri.parse('/tasks/${const Uuid().v4()}')),
          ),
        ),
        isFalse,
      );
    });

    test('no location at all is not', () {
      expect(isLogbookEntryDetailRoute(null), isFalse);
    });
  });

  group('isEventDetailRoute', () {
    BeamLocation<dynamic> eventsAt(String path) =>
        EventsLocation(RouteInformation(uri: Uri.parse(path)));

    test('the events overview is not an event page', () {
      expect(isEventDetailRoute(eventsAt('/events')), isFalse);
    });

    test('an event id is', () {
      expect(
        isEventDetailRoute(eventsAt('/events/${const Uuid().v4()}')),
        isTrue,
      );
    });

    test('a non-uuid segment is not — the location renders the overview for '
        'it, and the overview keeps its launcher', () {
      expect(isEventDetailRoute(eventsAt('/events/not-an-id')), isFalse);
    });

    test("another tab's location is not", () {
      expect(
        isEventDetailRoute(
          JournalLocation(
            RouteInformation(uri: Uri.parse('/journal/${const Uuid().v4()}')),
          ),
        ),
        isFalse,
      );
    });

    test('no location at all is not', () {
      expect(isEventDetailRoute(null), isFalse);
    });
  });

  setUpAll(() {
    registerAllFallbackValues();
    // The AI provider FTUE path stubs AiConfigRepository.getConfigsByType,
    // whose argument is an AiConfigType — mocktail needs a fallback for `any()`.
    registerFallbackValue(AiConfigType.inferenceProvider);
    // Connecting a provider in the FTUE welcome saves AiConfigs.
    registerFallbackValue(fallbackAiConfig);
    registerFallbackValue(FakeLaunchOptions());
    // The lockdown guard is set and reset by delegate.
    registerFallbackValue(<BeamerDelegate>{});
    registerFallbackValue(
      BeamerDelegate(locationBuilder: (_, _) => NotFound()),
    );
  });

  group('Navigation Index Clamping Logic Tests', () {
    test('clamps index when optional tabs are disabled and index is high', () {
      final clampedIndex = calculateClampedIndex(
        rawIndex: 6,
        isProjectsEnabled: false,
        isCalendarEnabled: false,
        isHabitsEnabled: false,
        isDashboardsEnabled: false,
      );

      expect(clampedIndex, 2);
    });

    test('does not clamp index when within bounds', () {
      final clampedIndex = calculateClampedIndex(
        rawIndex: 4,
        isProjectsEnabled: true,
        isCalendarEnabled: true,
        isHabitsEnabled: true,
        isDashboardsEnabled: true,
      );

      expect(clampedIndex, 4);
    });

    test('clamps index when projects and calendar are toggled off', () {
      final clampedIndex = calculateClampedIndex(
        rawIndex: 6,
        isProjectsEnabled: false,
        isCalendarEnabled: false,
        isHabitsEnabled: true,
        isDashboardsEnabled: true,
      );

      expect(clampedIndex, 4);
    });

    test('handles zero index correctly', () {
      final clampedIndex = calculateClampedIndex(
        rawIndex: 0,
        isProjectsEnabled: false,
        isCalendarEnabled: false,
        isHabitsEnabled: false,
        isDashboardsEnabled: false,
      );

      expect(clampedIndex, 0);
    });

    test('clamp invariants hold over the full rawIndex x itemCount space', () {
      for (var itemCount = 1; itemCount <= 7; itemCount++) {
        for (var rawIndex = -3; rawIndex <= 10; rawIndex++) {
          final result = clampNavigationIndex(
            rawIndex: rawIndex,
            itemCount: itemCount,
          );
          final reason = 'rawIndex=$rawIndex itemCount=$itemCount';
          expect(result, greaterThanOrEqualTo(0), reason: reason);
          expect(result, lessThanOrEqualTo(itemCount - 1), reason: reason);
          if (rawIndex >= 0 && rawIndex <= itemCount - 1) {
            expect(result, rawIndex, reason: '$reason (identity in range)');
          }
        }
      }
    });

    test('clamps negative index to zero', () {
      final clampedIndex = calculateClampedIndex(
        rawIndex: -1,
        isProjectsEnabled: true,
        isCalendarEnabled: true,
        isHabitsEnabled: true,
        isDashboardsEnabled: true,
      );

      expect(clampedIndex, 0);
    });
  });

  group('MyBeamerApp loading shell', () {
    testWidgets('renders loading shell while themes are unresolved', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      when(() => mockNavService.currentPath).thenReturn('/');

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            themingControllerProvider.overrideWith(
              _LoadingThemingController.new,
            ),
            enableTooltipsProvider.overrideWith(
              (ref) => Stream<bool>.value(true),
            ),
            dayProcessingRuntimeProvider.overrideWithValue(
              MockDayProcessingRuntime(),
            ),
            agentInitializationProvider.overrideWith((ref) async {}),
          ]),
          child: MyBeamerApp(navService: mockNavService),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // The loading shell holds the colour carried across the profile
      // switch and mounts NO MaterialApp/Scaffold — either would fall back
      // to Flutter's default light theme and strobe the switch white.
      expect(find.byType(MaterialApp), findsNothing);
      expect(find.byType(Scaffold), findsNothing);
      expect(
        tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
        ProfileSwitchChrome.instance.background,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('MyBeamerApp agent initialization', () {
    testWidgets('logs a failed agent start instead of swallowing it', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      when(() => mockNavService.currentPath).thenReturn('/');
      final logger = MockDomainLogger();
      getIt.registerSingleton<DomainLogger>(logger);
      addTearDown(() => getIt.unregister<DomainLogger>());
      final failure = StateError('agent start failed');

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            themingControllerProvider.overrideWith(
              _LoadingThemingController.new,
            ),
            enableTooltipsProvider.overrideWith(
              (ref) => Stream<bool>.value(true),
            ),
            dayProcessingRuntimeProvider.overrideWithValue(
              MockDayProcessingRuntime(),
            ),
            agentInitializationProvider.overrideWith(
              (ref) async => throw failure,
            ),
          ]),
          child: MyBeamerApp(navService: mockNavService),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(
        () => logger.error(
          LogDomain.agentRuntime,
          failure,
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'agentInitialization',
        ),
      ).called(1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('AppScreen projects gating', () {
    testWidgets('hides Projects on the first frame when disabled', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
      );

      // The drawer is where destinations are named: Projects is absent from
      // it on the first frame, the always-on tabs are there.
      await _openMobileDrawer(tester);
      expect(_sidebarText('Projects'), findsNothing);
      expect(_sidebarText('Tasks'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('the flag-gated unified Goals destination appears in the '
        'desktop sidebar when enabled', (tester) async {
      final mockNavService = MockNavService()..unifiedGoalsPageEnabled = true;
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      final goalsDelegate = await _createEmptyDelegate('/goals');
      when(() => mockNavService.goalsDelegate).thenReturn(goalsDelegate);
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Icon &&
              (w.icon == LottiIcons.focus || w.icon == LottiIcons.focus),
        ),
        findsWidgets,
      );
      // The goals tab is mounted but not active, so its Beamer child sits
      // offstage in the shell's IndexedStack.
      expect(
        find.byWidgetPredicate(
          (w) => w is Beamer && w.routerDelegate == goalsDelegate,
          skipOffstage: false,
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('the flag-gated People destination appears in the desktop '
        'sidebar when enabled, and not otherwise', (tester) async {
      final mockNavService = MockNavService()..relationshipsPageEnabled = true;
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      final relationshipsDelegate = await _createEmptyDelegate('/people');
      when(
        () => mockNavService.relationshipsDelegate,
      ).thenReturn(relationshipsDelegate);
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      final peopleGlyph = find.byWidgetPredicate(
        (w) =>
            w is Icon &&
            (w.icon == LottiIcons.people || w.icon == LottiIcons.people),
      );
      expect(peopleGlyph, findsWidgets);
      // Mounted but not active, so its Beamer child sits offstage in the
      // shell's IndexedStack.
      expect(
        find.byWidgetPredicate(
          (w) => w is Beamer && w.routerDelegate == relationshipsDelegate,
          skipOffstage: false,
        ),
        findsOneWidget,
      );

      // Turning the flag off removes both the destination and its Beamer.
      mockNavService.relationshipsPageEnabled = false;
      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      expect(peopleGlyph, findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is Beamer && w.routerDelegate == relationshipsDelegate,
          skipOffstage: false,
        ),
        findsNothing,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'lists Projects in the drawer after a flag-driven nav update',
      (tester) async {
        final mockNavService = MockNavService();
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        var isProjectsEnabled = false;
        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => isProjectsEnabled,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
        );
        expect(find.text('Projects'), findsNothing);

        isProjectsEnabled = true;
        indexController.add(0);
        await tester.pump();
        await tester.pump();

        // Nothing on the page names the new tab — the drawer is where it
        // appears, built from the live destinations when it opens.
        expect(find.text('Projects'), findsNothing);
        await _openMobileDrawer(tester);

        expect(_sidebarText('Projects'), findsOneWidget);

        // The Settings row carries the sync counts, as the desktop rail's
        // does.
        expect(
          find.descendant(
            of: find.byType(DesktopNavigationSidebar),
            matching: find.byType(SyncQueueCounts),
          ),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'a drawer row tapped after its flag was disabled closes the drawer '
      'without routing',
      (tester) async {
        final mockNavService = MockNavService();
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        var isProjectsEnabled = true;
        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => isProjectsEnabled,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // Open the drawer while Projects is still enabled.
        await _openMobileDrawer(tester);
        expect(_sidebarText('Projects'), findsOneWidget);

        // The flag flips (e.g. synced from another device) while the drawer
        // is open. The row is still visible, but its tap-time index
        // resolution now returns null: the drawer closes and the tap is
        // dropped instead of routing through a stale index.
        isProjectsEnabled = false;
        await tester.tap(_sidebarText('Projects'));
        await tester.pumpAndSettle();

        expect(find.byKey(MobileNavigationDrawerKeys.panel), findsNothing);
        verifyNever(() => mockNavService.tapIndex(any()));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen relationships gating', () {
    testWidgets('surfaces the People tab when the flag is enabled', (
      tester,
    ) async {
      final mockNavService = MockNavService()..relationshipsPageEnabled = true;
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => false,
        isHabitsEnabled: () => false,
        isDashboardsEnabled: () => false,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(tester, navService: mockNavService);

      await _openMobileDrawer(tester);
      expect(_sidebarText('People'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('AppScreen events gating', () {
    Future<MockNavService> pumpShell(
      WidgetTester tester, {
      required bool eventsEnabled,
    }) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
        isEventsEnabled: () => eventsEnabled,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: mockNavService);
      return mockNavService;
    }

    testWidgets('surfaces Events in the drawer when the flag is enabled', (
      tester,
    ) async {
      await pumpShell(tester, eventsEnabled: true);

      // Nothing on the page names it — the drawer is where it lives.
      expect(find.text('Events'), findsNothing);
      await _openMobileDrawer(tester);

      expect(_sidebarText('Events'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('keeps Events out of the drawer when the flag is disabled', (
      tester,
    ) async {
      await pumpShell(tester, eventsEnabled: false);

      await _openMobileDrawer(tester);

      expect(_sidebarText('Tasks'), findsOneWidget);
      expect(_sidebarText('Events'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Flatpak audio indicator gating', () {
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = const Size(800, 1200)
        ..devicePixelRatio = 1.0;
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
      debugIsRunningInFlatpakOverride = null;
    });

    /// Pumps the mobile shell with a live recording, so the island's
    /// recording capsule is what the sandbox gate is observed on, and a
    /// running timer beside it when [runningTimer] is given.
    Future<void> pumpMobileShell(
      WidgetTester tester, {
      JournalEntity? runningTimer,
      Size viewportSize = _phoneViewportSize,
    }) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(
        mockNavService,
        runningTimer: runningTimer,
      );
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: viewportSize,
        audioRecorderState: AudioRecorderState(
          status: AudioRecorderStatus.recording,
          progress: const Duration(seconds: 30),
          dBFS: -18,
          inlineHostVisible: false,
        ),
      );
    }

    testWidgets(
      'a take has no strip inside the Flatpak sandbox, and nothing moves up '
      'for one',
      (tester) async {
        debugIsRunningInFlatpakOverride = true;
        await pumpMobileShell(tester);

        expect(find.byType(RecordingStripLayer), findsNothing);
        expect(find.byType(RecordingStrip), findsNothing);
        // No timer runs either, so no island and no reserved height.
        expect(find.byKey(MobileActivityIsland.islandKey), findsNothing);
        final pageContext = tester.element(find.byType(IndexedStack));
        expect(DesignSystemBottomNavigationOverlayHeight.of(pageContext), 0);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'a take shows the recording strip at the bottom edge, and the launcher '
      'and the pages move up by its height',
      (tester) async {
        debugIsRunningInFlatpakOverride = false;
        await pumpMobileShell(tester);
        await tester.pump(RecordingStripLayer.motion);

        final strip = tester.getRect(find.byType(RecordingStrip));
        final menu = tester.getRect(
          find.byKey(MobileNavigationLauncherKeys.menuButton),
        );
        // The strip is the lowest thing on screen; the launcher row sits
        // on top of it, as it sits on the safe area without one.
        expect(menu.bottom, lessThanOrEqualTo(strip.top));
        // Flush on the bottom edge, the safe area inside its glass.
        expect(strip.bottom, moreOrLessEquals(_phoneViewportSize.height));
        // The island no longer carries a recording: with no timer, none.
        expect(find.byKey(MobileActivityIsland.islandKey), findsNothing);
        // What the pages see as the bottom inset is now the strip's whole
        // extent.
        final pageContext = tester.element(find.byType(IndexedStack));
        expect(
          MediaQuery.paddingOf(pageContext).bottom,
          moreOrLessEquals(_phoneViewportSize.height - strip.top),
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'a timer and a take: the island keeps the timer in the row, the strip '
      'the take beneath it',
      (tester) async {
        debugIsRunningInFlatpakOverride = false;
        await pumpMobileShell(tester, runningTimer: _runningTimerEntry);
        await tester.pump(RecordingStripLayer.motion);

        final timer = tester.getRect(find.byKey(MobileActivityIsland.timerKey));
        final menu = tester.getRect(
          find.byKey(MobileNavigationLauncherKeys.menuButton),
        );
        final strip = tester.getRect(find.byType(RecordingStrip));
        expect(timer.center.dy, moreOrLessEquals(menu.center.dy));
        expect(timer.bottom, lessThan(strip.top));
        final pageContext = tester.element(find.byType(IndexedStack));
        expect(DesignSystemBottomNavigationOverlayHeight.of(pageContext), 0);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen bottom navigation style', () {
    // Pin a mobile-width surface so AppScreen takes the mobile-shell branch
    // regardless of any view-size leakage from earlier tests in a bundled
    // `very_good test` run. Without this, a contaminated view ≥960 px wide
    // routes AppScreen into the desktop layout, which mounts the desktop
    // tasks pane (`tasks_tab_page.dart`) and trips on the unstubbed
    // `MockNavService.desktopSelectedTaskId` getter.
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = const Size(800, 1200)
        ..devicePixelRatio = 1.0;
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    });

    // With every flag enabled the full index space is 0 Tasks, 1 DailyOS,
    // 2 Projects, 3 Habits, 4 Dashboards, 5 Journal, 6 Settings. Every tab
    // floats the same launcher; the drawer is where the active destination
    // shows.
    const gridLabels = [
      'Tasks',
      'DailyOS',
      'Projects',
      'Habits',
      'Insights',
      'Logbook',
      'Settings',
    ];
    for (final (index, label) in gridLabels.indexed) {
      testWidgets(
        'floats the launcher on the $label tab and marks it active in the '
        'drawer',
        (tester) async {
          final mockNavService = MockNavService();

          await _stubNavService(
            mockNavService,
            indexStream: Stream.value(index),
            isProjectsEnabled: () => true,
            isDailyOsEnabled: () => true,
            isHabitsEnabled: () => true,
            isDashboardsEnabled: () => true,
          );
          await _registerAppScreenGetIt(mockNavService);
          addTearDown(tearDownTestGetIt);

          await _pumpAppScreen(tester, navService: mockNavService);

          expect(find.byType(MobileNavigationLauncher), findsOneWidget);
          expect(_menuButton, findsOneWidget);

          // Docked flush: the launcher's strip reaches the screen's bottom
          // edge and spans the full width, so its corners are the window's
          // rather than whatever its parent happened to be.
          final rect = tester.getRect(find.byType(MobileNavigationLauncher));
          final screenSize =
              tester.view.physicalSize / tester.view.devicePixelRatio;
          expect(rect.bottom, screenSize.height);
          expect(rect.left, 0);
          expect(rect.right, screenSize.width);

          await _openMobileDrawer(tester);

          final rail = tester.widget<DesktopNavigationSidebar>(
            find.byType(DesktopNavigationSidebar),
          );
          if (label == 'Settings') {
            expect(rail.isSettingsActive, isTrue);
          } else {
            expect(rail.isSettingsActive, isFalse);
            expect(rail.destinations[rail.activeIndex].label, label);
          }

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        },
      );
    }

    testWidgets(
      'keeps the launcher, menu button in its corner, on a wide window below '
      'the desktop breakpoint',
      (tester) async {
        final mockNavService = MockNavService();

        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(6),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          // Wide, but below the desktop breakpoint: the launcher, not the
          // sidebar, and no slot-per-destination bar to fall back to.
          viewportSize: const Size(800, 1200),
        );

        expect(find.byType(MobileNavigationLauncher), findsOneWidget);
        expect(find.byType(DesktopNavigationSidebar), findsNothing);
        // Settings docks no page action, so the menu button sits alone in
        // the wider window's leading corner.
        expect(find.byType(DsGlassPill), findsNothing);
        expect(
          tester.getRect(_menuButton).left,
          MobileNavigationLauncher.leadingGutter(
            tester.element(find.byType(MobileNavigationLauncher)),
          ),
        );
      },
    );

    testWidgets('centres the activity island in the row between the menu '
        'button and the page action', (
      tester,
    ) async {
      final mockNavService = MockNavService();

      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(1),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(
        mockNavService,
        runningTimer: _runningTimerEntry,
      );
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
      );

      // The island is shell-owned and lives OUTSIDE the bar widget, so a
      // stack can rise above the bar's height; it leaves with the bar on
      // routes that slide it away.
      expect(
        find.descendant(
          of: find.byType(MobileNavigationLauncher),
          matching: find.byType(MobileActivityIsland),
        ),
        findsNothing,
      );
      expect(find.byType(MobileActivityIsland), findsOneWidget);
      final timer = find.byKey(MobileActivityIsland.timerKey);
      expect(timer, findsOneWidget);

      // It sits in the launcher's centre band, its capsule centred on the
      // row — the same geometry the launcher reserves room for.
      final positioned = tester.widget<AnimatedPositionedDirectional>(
        find
            .ancestor(
              of: find.byType(MobileActivityIsland),
              matching: find.byType(AnimatedPositionedDirectional),
            )
            .first,
      );
      final barContext = tester.element(
        find.byType(MobileNavigationLauncher),
      );
      final launcher = tester.widget<MobileNavigationLauncher>(
        find.byType(MobileNavigationLauncher),
      );
      final band = launcher.centerBand(barContext);
      expect(positioned.start, band.start);
      expect(positioned.end, band.end);
      expect(positioned.bottom, MobileActivityIsland.dockedBottom(barContext));
      expect(
        launcher.reservedCenterWidth,
        MobileActivityIsland.width(
          barContext,
          timerRuns: true,
        ),
      );

      // Centred in the band — clear of the menu button, not on the
      // window's centre line — and level with the chips.
      final menu = tester.getRect(
        find.byKey(MobileNavigationLauncherKeys.menuButton),
      );
      final capsule = tester.getRect(timer);
      final bandRect = band.resolve(TextDirection.ltr);
      expect(capsule.left, greaterThan(menu.right));
      expect(
        capsule.center.dx,
        moreOrLessEquals(
          (bandRect.left + _phoneViewportSize.width - bandRect.right) / 2,
          epsilon: 0.5,
        ),
      );
      expect(capsule.center.dy, moreOrLessEquals(menu.center.dy));
    });

    testWidgets(
      'floats the island above the row at full width when even the '
      'glyph-only row leaves it no band',
      (tester) async {
        // The narrowest phone at the largest text: the menu button and the
        // collapsed action alone outgrow what the island needs.
        tester.platformDispatcher.textScaleFactorTestValue = 3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(
          mockNavService,
          runningTimer: _runningTimerEntry,
        );
        addTearDown(tearDownTestGetIt);

        const narrow = Size(320, 700);
        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: narrow,
        );

        final barContext = tester.element(
          find.byType(MobileNavigationLauncher),
        );
        final launcher = tester.widget<MobileNavigationLauncher>(
          find.byType(MobileNavigationLauncher),
        );
        // The island would not fit the band, so the launcher reserves
        // nothing for it and keeps its own layout.
        final reserving = MobileNavigationLauncher(
          onOpenMenu: launcher.onOpenMenu,
          pageAction: launcher.pageAction,
          utilityAction: launcher.utilityAction,
          reservedCenterWidth: MobileActivityIsland.width(
            barContext,
            timerRuns: true,
          ),
        );
        expect(
          reserving.centerFits(barContext),
          isFalse,
          reason: 'the precondition: no band for the island in this row',
        );
        expect(launcher.reservedCenterWidth, 0);

        final positioned = tester.widget<AnimatedPositionedDirectional>(
          find.ancestor(
            of: find.byType(MobileActivityIsland),
            matching: find.byType(AnimatedPositionedDirectional),
          ),
        );
        expect(positioned.start, 0);
        expect(positioned.end, 0);
        expect(
          positioned.bottom,
          MobileNavigationLauncher.barHeight(barContext) +
              MobileActivityIsland.floatGap(barContext),
        );

        // Visible and whole: above the row, centred on the window, digits
        // intact, and pages pad for the whole floating capsule.
        final capsule = tester.getRect(
          find.byKey(MobileActivityIsland.timerKey),
        );
        expect(
          capsule.bottom,
          lessThanOrEqualTo(
            narrow.height - MobileNavigationLauncher.barHeight(barContext),
          ),
        );
        expect(capsule.center.dx, moreOrLessEquals(narrow.width / 2));
        expect(capsule.width, greaterThan(0));
        expect(find.text('00:05:00'), findsOneWidget);
        final pageContext = tester.element(find.byType(IndexedStack));
        expect(
          DesignSystemBottomNavigationBar.occupiedHeight(pageContext),
          MobileNavigationLauncher.barHeight(pageContext) +
              MobileActivityIsland.capsuleHeight(pageContext) +
              MobileActivityIsland.floatGap(pageContext),
        );
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      'occupiedHeight inside the page stack stays the bar while a lone '
      'timer sits in the row',
      (tester) async {
        final mockNavService = MockNavService();

        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(
          mockNavService,
          runningTimer: _runningTimerEntry,
        );
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // A single capsule sits inside the launcher row, so pages padding by
        // occupiedHeight reserve exactly the bar — no gutter for an island
        // that no longer floats above it.
        expect(find.byKey(MobileActivityIsland.timerKey), findsOneWidget);
        final pageContext = tester.element(find.byType(IndexedStack));
        expect(
          DesignSystemBottomNavigationBar.occupiedHeight(pageContext),
          MobileNavigationLauncher.barHeight(pageContext),
        );
      },
    );

    testWidgets(
      'occupiedHeight inside the page stack matches the bar while no '
      'indicator is visible',
      (tester) async {
        final mockNavService = MockNavService();

        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // The rendered strip, not a second computation of it: the page's
        // clearance has to match what is actually on screen.
        final rendered = tester
            .getSize(find.byType(MobileNavigationLauncher))
            .height;
        expect(rendered, greaterThan(0));
        final pageContext = tester.element(find.byType(IndexedStack));
        expect(
          DesignSystemBottomNavigationBar.occupiedHeight(pageContext),
          rendered,
        );
      },
    );

    testWidgets(
      'the goal banner tops the shell, displacing content and leaving the '
      'bottom bar reserve untouched',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);
        final nudge = NudgeEntityView.of(
          AgentDomainEntity.goalNudge(
            id: 'goal-banner',
            agentId: 'goal-walk',
            status: NudgeStatus.active,
            brief: const NudgeBrief(
              headline: 'One more walk keeps the week moving.',
              tone: NudgeTone.nudge,
              animation: NudgeBannerAnimation.steady,
            ),
            briefDigest: 'goal-banner',
            createdAt: DateTime.utc(2026, 8, 11),
            updatedAt: DateTime.utc(2026, 8, 11),
            vectorClock: null,
          ),
        )!;
        final entry = (
          nudge: nudge,
          subjectTitle: 'Walk',
          kind: NudgeBannerKind.goal,
          tapRoute: '/goals/details/goal-walk',
        );

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          extraOverrides: [
            // The shell's dock reads the merged provider; register the goal
            // source exactly as app_bootstrap does.
            nudgeBannerSourcesProvider.overrideWithValue([
              activeGoalNudgesProvider,
            ]),
            activeGoalNudgesProvider.overrideWith((ref) async => [entry]),
            nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          ],
        );

        expect(find.text(nudge.brief.headline), findsOneWidget);
        final pageContext = tester.element(find.byType(IndexedStack));

        // The dock no longer rides in the bottom overlay, so the bar's
        // reserve is the bar alone — page content and FABs must not be
        // pushed up by a banner that is nowhere near the bottom edge.
        expect(
          DesignSystemBottomNavigationBar.occupiedHeight(pageContext),
          MobileNavigationLauncher.barHeight(pageContext),
          reason: 'the top-anchored dock reserves no bottom lane',
        );

        // The dock is mounted from the first frame and animates its arrival
        // in, so let that finish before measuring — otherwise every geometry
        // assertion below reads a mid-transition zero and passes vacuously.
        await tester.pump(const Duration(milliseconds: 400));

        // Anchored to the very top, and DISPLACING the content rather than
        // covering it: the content stack starts below the banner's bottom
        // edge, which is what keeps scrolling content from passing under it.
        final dockRect = tester.getRect(find.byType(NudgeBannerDock));
        final contentTop = tester.getRect(find.byType(IndexedStack)).top;
        expect(dockRect.top, 0);
        expect(dockRect.height, greaterThan(0));
        expect(
          contentTop,
          greaterThanOrEqualTo(dockRect.bottom),
          reason: 'content must start below the banner, never under it',
        );

        final container = ProviderScope.containerOf(pageContext, listen: false);
        container
            .read(locallySnoozedNudgeDeadlinesProvider.notifier)
            .add(nudge.id, nudge.activationCount, DateTime.utc(2099));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // Collapsing gracefully: the lane gives every pixel back to the
        // content, which returns to the top of the shell.
        expect(find.text(nudge.brief.headline), findsNothing);
        expect(tester.getRect(find.byType(NudgeBannerDock)).height, 0);
        expect(
          tester.getRect(find.byType(IndexedStack)).top,
          lessThan(contentTop),
          reason: 'a hidden banner must not leave a blank lane behind',
        );
        expect(
          DesignSystemBottomNavigationBar.occupiedHeight(pageContext),
          MobileNavigationLauncher.barHeight(pageContext),
        );
      },
    );

    testWidgets(
      'a banner appearing or leaving never remounts the shell or the dock',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        final nudge = NudgeEntityView.of(
          AgentDomainEntity.goalNudge(
            id: 'goal-banner',
            agentId: 'goal-walk',
            status: NudgeStatus.active,
            brief: const NudgeBrief(
              headline: 'One more walk keeps the week moving.',
              tone: NudgeTone.nudge,
              animation: NudgeBannerAnimation.steady,
            ),
            briefDigest: 'goal-banner',
            createdAt: DateTime.utc(2026, 8, 11),
            updatedAt: DateTime.utc(2026, 8, 11),
            vectorClock: null,
          ),
        )!;
        final entry = (
          nudge: nudge,
          subjectTitle: 'Walk',
          kind: NudgeBannerKind.goal,
          tapRoute: '/goals/details/goal-walk',
        );

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          extraOverrides: [
            nudgeBannerSourcesProvider.overrideWithValue([
              activeGoalNudgesProvider,
            ]),
            activeGoalNudgesProvider.overrideWith((ref) async => [entry]),
            nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          ],
        );

        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text(nudge.brief.headline), findsOneWidget);

        // Element identity IS mount identity: if the lane swaps the wrapper
        // hierarchy above the shell when a banner arrives or leaves, Flutter
        // inflates a fresh subtree and every Beamer, scroll offset and
        // half-typed field below is silently reset.
        final shellBefore = tester.element(find.byType(IndexedStack));
        final dockBefore = tester.element(find.byType(NudgeBannerDock));

        final container = ProviderScope.containerOf(
          shellBefore,
          listen: false,
        );
        container
            .read(locallySnoozedNudgeDeadlinesProvider.notifier)
            .add(nudge.id, nudge.activationCount, DateTime.utc(2099));
        await tester.pump();

        expect(
          tester.element(find.byType(IndexedStack)),
          same(shellBefore),
          reason: 'a sync-driven banner change must not remount the shell',
        );
        expect(
          tester.element(find.byType(NudgeBannerDock)),
          same(dockBefore),
          reason: 'remounting the dock discards its rotation and tenure state',
        );

        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.getRect(find.byType(NudgeBannerDock)).height, 0);
      },
    );

    for (final active in [true, false]) {
      testWidgets(
        'the Tasks row in the drawer uses the plain list glyph while '
        '${active ? 'active' : 'inactive'}',
        (tester) async {
          final mockNavService = MockNavService();

          await _stubNavService(
            mockNavService,
            indexStream: Stream.value(active ? 0 : 1),
            isProjectsEnabled: () => true,
            isDailyOsEnabled: () => true,
            isHabitsEnabled: () => true,
            isDashboardsEnabled: () => true,
          );
          await _registerAppScreenGetIt(mockNavService);
          addTearDown(tearDownTestGetIt);

          await _pumpAppScreen(tester, navService: mockNavService);
          await _openMobileDrawer(tester);

          final tile = find
              .ancestor(
                of: _sidebarText('Tasks'),
                matching: find.byType(InkWell),
              )
              .first;
          final icon = tester.widget<Icon>(
            find.descendant(of: tile, matching: find.byType(Icon)),
          );
          expect(icon.icon, LottiIcons.list);

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        },
      );
    }

    testWidgets('disables tickers for inactive mobile tabs', (tester) async {
      final mockNavService = MockNavService();

      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(3),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
      );

      final stack = tester.widget<IndexedStack>(find.byType(IndexedStack));
      expect(stack.index, 3);
      for (var i = 0; i < stack.children.length; i++) {
        final child = stack.children[i];
        expect(child, isA<TickerMode>());
        expect((child as TickerMode).enabled, i == 3);
      }
    });
  });

  group('AppScreen restored tab', () {
    testWidgets(
      'renders the restored tab on the FIRST frame, with no emission to '
      'wait for',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          // Nav state is restored before `runApp`, so the emission that
          // selected the tab is long gone by the time the shell subscribes.
          // An empty stream is exactly that cold-start situation.
          indexStream: const Stream<int>.empty(),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        when(() => mockNavService.index).thenReturn(4);
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
        );

        // Seeded from the service rather than defaulting to 0 — otherwise the
        // app opens on Tasks and the whole restore is invisible to the user.
        expect(
          tester.widget<IndexedStack>(find.byType(IndexedStack)).index,
          4,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen breakpoint crossing', () {
    testWidgets(
      'keeps the tab content mounted and the delegates attached across a '
      'resize',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
        );

        expect(find.byType(DesktopNavigationSidebar), findsOneWidget);
        final stackFinder = find.byType(IndexedStack);
        final elementBefore = tester.element(stackFinder);
        // A nested delegate reaches the root router through `parent`. It is
        // the first thing `BeamerState.dispose` tears down, so it is the
        // sharpest witness that the subtree survived rather than being
        // re-inflated.
        expect(mockNavService.tasksDelegate.parent, isNotNull);
        expect(mockNavService.journalDelegate.parent, isNotNull);

        tester.view.physicalSize = _phoneViewportSize;
        await tester.pump();
        await tester.pump();

        expect(find.byType(MobileNavigationLauncher), findsOneWidget);
        expect(find.byType(DesktopNavigationSidebar), findsNothing);
        // Same Element, not merely a same-shaped widget: everything the tabs
        // hold — page stacks, scroll offsets, in-flight state — is still the
        // state the user built up before the resize.
        expect(tester.element(stackFinder), same(elementBefore));
        expect(mockNavService.tasksDelegate.parent, isNotNull);
        expect(mockNavService.journalDelegate.parent, isNotNull);

        // ...and back up again.
        tester.view.physicalSize = _desktopViewportSize;
        await tester.pump();
        await tester.pump();

        expect(find.byType(DesktopNavigationSidebar), findsOneWidget);
        expect(tester.element(stackFinder), same(elementBefore));
        expect(mockNavService.tasksDelegate.parent, isNotNull);
        expect(mockNavService.journalDelegate.parent, isNotNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen desktop layout', () {
    testWidgets('shows sidebar and hides bottom nav at desktop width', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      expect(find.byType(DesktopNavigationSidebar), findsOneWidget);
      expect(find.byType(SidebarSavedTaskFilters), findsOneWidget);
      expect(find.byType(MobileNavigationLauncher), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('pins the Contact Us footer beneath Settings in the sidebar', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      expect(find.byType(ContactSupportRow), findsOneWidget);
      // Below Settings, not among the destinations: nothing in the footer
      // switches tabs, so it must not read as one more place to navigate to.
      expect(
        tester.getRect(find.byType(ContactSupportRow)).top,
        greaterThan(tester.getRect(find.text('Settings')).bottom),
      );
      // And inside the rail, not floating over the content pane.
      final sidebarFinder = find.byType(DesktopNavigationSidebar);
      final sidebar = tester.getRect(sidebarFinder);
      final contact = tester.getRect(find.byType(ContactSupportRow));
      expect(
        contact.right,
        lessThanOrEqualTo(sidebar.right),
      );
      expect(
        sidebar.bottom - contact.bottom,
        closeTo(
          tester.element(sidebarFinder).designTokens.spacing.step3,
          0.5,
        ),
        reason: 'the inactive sync slot must not leave a footer gap',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('drops the Contact Us footer while the sidebar is collapsed', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      await tester.tap(find.byKey(desktopSidebarToggleKey));
      await tester.pump();

      // The icon-only rail is 72 px wide — narrower than the four glyphs.
      // The footer disappears rather than overflowing, the same as the
      // activity summary above Settings.
      expect(find.byType(ContactSupportRow), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'Daily OS month calendar renders under its sidebar row only while '
      'the Daily OS tab is active',
      (tester) async {
        Future<void> pumpWithActiveIndex(int index) async {
          final mockNavService = MockNavService();
          await _stubNavService(
            mockNavService,
            indexStream: Stream.value(index),
            isProjectsEnabled: () => true,
            isDailyOsEnabled: () => true,
            isHabitsEnabled: () => true,
            isDashboardsEnabled: () => true,
          );
          await _registerAppScreenGetIt(mockNavService);
          addTearDown(tearDownTestGetIt);

          await _pumpAppScreen(
            tester,
            navService: mockNavService,
            viewportSize: _desktopViewportSize,
          );
        }

        // Tasks active (index 0): no calendar in the sidebar.
        await pumpWithActiveIndex(0);
        expect(find.byType(DailyOsSidebarCalendar), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tearDownTestGetIt();

        // Daily OS active (index 1, right after Tasks): the calendar
        // renders as the destination's expanded subtree.
        await pumpWithActiveIndex(1);
        expect(find.byType(DailyOsSidebarCalendar), findsOneWidget);
        // It sits under the Daily OS row, above Habits.
        final calendarY = tester
            .getTopLeft(find.byType(DailyOsSidebarCalendar))
            .dy;
        final sidebar = find.byType(DesktopNavigationSidebar);
        final dailyOsRowY = tester
            .getCenter(
              find.descendant(of: sidebar, matching: find.text('DailyOS')),
            )
            .dy;
        final habitsRowY = tester
            .getCenter(
              find.descendant(of: sidebar, matching: find.text('Habits')),
            )
            .dy;
        expect(calendarY, greaterThan(dailyOsRowY));
        expect(calendarY, lessThan(habitsRowY));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'AI Impact sidebar entry renders under Insights, not Daily OS',
      (tester) async {
        Future<void> pumpWithActiveIndex(int index) async {
          final mockNavService = MockNavService();
          await _stubNavService(
            mockNavService,
            indexStream: Stream.value(index),
            isProjectsEnabled: () => true,
            isDailyOsEnabled: () => true,
            isHabitsEnabled: () => true,
            isDashboardsEnabled: () => true,
          );
          await _registerAppScreenGetIt(mockNavService);
          addTearDown(tearDownTestGetIt);

          await _pumpAppScreen(
            tester,
            navService: mockNavService,
            viewportSize: _desktopViewportSize,
          );
        }

        await pumpWithActiveIndex(1);
        expect(find.byType(DailyOsSidebarCalendar), findsOneWidget);
        expect(find.byType(ImpactSidebarEntry), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tearDownTestGetIt();

        await pumpWithActiveIndex(4);
        expect(find.byType(DailyOsSidebarCalendar), findsNothing);
        expect(find.byType(ImpactSidebarEntry), findsOneWidget);

        final sidebar = find.byType(DesktopNavigationSidebar);
        final impactY = tester.getTopLeft(find.byType(ImpactSidebarEntry)).dy;
        final insightsRowY = tester
            .getCenter(
              find.descendant(of: sidebar, matching: find.text('Insights')),
            )
            .dy;
        final journalRowY = tester
            .getCenter(
              find.descendant(of: sidebar, matching: find.text('Logbook')),
            )
            .dy;

        expect(impactY, greaterThan(insightsRowY));
        expect(impactY, lessThan(journalRowY));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('Tasks sidebar item has no trailing count badge', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      final sidebar = tester.widget<DesktopNavigationSidebar>(
        find.byType(DesktopNavigationSidebar),
      );
      final tasksDestination = sidebar.destinations.first;
      final icon = tasksDestination.iconBuilder(active: false);
      final activeIcon = tasksDestination.iconBuilder(active: true);

      expect(tasksDestination.label, 'Tasks');
      expect(tasksDestination.trailingBuilder, isNull);
      expect(icon, isA<Icon>());
      expect((icon as Icon).icon, LottiIcons.list);
      expect(activeIcon, isA<Icon>());
      expect((activeIcon as Icon).icon, LottiIcons.list);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('sidebar shows Settings at the bottom', (tester) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Projects'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'desktop sidebar keeps Settings navigation without a Manual utility link',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
        );

        final settings = find.text('Settings');
        expect(settings, findsOneWidget);
        expect(find.text('Manual'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('tapping sidebar destination calls tapIndex', (tester) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      // Tap Projects in the sidebar
      await tester.tap(find.text('Projects'));
      await tester.pump();

      // Projects is at index 2 in the full destinations list, after
      // Tasks and DailyOS.
      verify(() => mockNavService.tapIndex(2)).called(1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('tapping Settings in sidebar calls tapIndex for settings', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      await tester.tap(find.text('Settings'));
      await tester.pump();

      // Settings is at index 6 (last) in the full destinations list
      verify(() => mockNavService.tapIndex(6)).called(1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'desktop layout has no floating activity island and wires the '
      'compact activity summary into the sidebar',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
        );

        // The mobile shell's bottom-anchored island must not appear in the
        // desktop layout. Transient systems share the compact summary.
        expect(find.byType(MobileActivityIsland), findsNothing);
        expect(
          find.byType(SidebarActivitySummary),
          findsOneWidget,
          reason: 'SidebarActivitySummary should be wired into the desktop sidebar.',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('disables tickers for inactive desktop tabs', (tester) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(2),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      final stack = tester.widget<IndexedStack>(find.byType(IndexedStack));
      expect(stack.index, 2);
      for (var i = 0; i < stack.children.length; i++) {
        final child = stack.children[i];
        expect(child, isA<TickerMode>());
        final tickerMode = child as TickerMode;
        expect(tickerMode.enabled, i == 2);
        expect(tickerMode.child, isA<ExcludeFocus>());
        expect((tickerMode.child as ExcludeFocus).excluding, i != 2);
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    for (final viewport in [_phoneViewportSize, _desktopViewportSize]) {
      testWidgets('root navigation ignores retained inactive Heroes at '
          '${viewport.width}px', (tester) async {
        Future<BeamerDelegate> heroDelegate(String path) async {
          final delegate = BeamerDelegate(
            setBrowserTabTitle: false,
            initialPath: path,
            updateParent: false,
            updateFromParent: false,
            locationBuilder: (information, _) =>
                _HeroTestLocation(information, label: path),
          );
          addTearDown(delegate.dispose);
          await delegate.setNewRoutePath(
            RouteInformation(uri: Uri.parse(path)),
          );
          return delegate;
        }

        final indices = StreamController<int>.broadcast();
        addTearDown(indices.close);
        final nav = MockNavService();
        await _stubNavService(
          nav,
          indexStream: indices.stream,
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
          projectsDelegate: await heroDelegate('/projects'),
          settingsDelegate: await heroDelegate('/settings'),
        );
        await _registerAppScreenGetIt(nav);
        addTearDown(tearDownTestGetIt);
        await _pumpAppScreen(
          tester,
          navService: nav,
          viewportSize: viewport,
        );
        final departures = <String>[];
        final projectHero = find.ancestor(
          of: find.text('/projects', skipOffstage: false),
          matching: find.byType(Hero, skipOffstage: false),
        );
        final retained = tester.element(projectHero);

        // The pushed overlay has no Hero at all; Flutter still scans both routes.
        // A subsequent image-viewer transition must use the active tab only.
        for (final (index, path) in [(2, '/projects'), (6, '/settings')]) {
          indices.add(index);
          await tester.pump();
          await tester.pump();
          final navigator =
              Navigator.of(
                tester.element(find.text(path)),
                rootNavigator: true,
              )..push<void>(
                MaterialPageRoute(
                  builder: (_) => const Scaffold(body: Text('overlay route')),
                ),
              );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(navigator.canPop(), isTrue);
          navigator.pop();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(path), findsOneWidget);

          navigator.push<void>(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Hero(
                  tag: 'shared-task-image',
                  flightShuttleBuilder: (_, _, _, from, to) {
                    departures.add(
                      ((from.widget as Hero).child as Text).data!,
                    );
                    return (to.widget as Hero).child;
                  },
                  child: const Text('full-screen image'),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(departures.last, path);
          navigator.pop();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        expect(
          tester.element(projectHero),
          same(retained),
          reason: 'disabling Heroes must preserve the inactive tab state',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      });
    }

    testWidgets('excludes inactive mobile tabs from keyboard focus', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(2),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
      );

      final stack = tester.widget<IndexedStack>(find.byType(IndexedStack));
      expect(stack.index, 2);
      for (var i = 0; i < stack.children.length; i++) {
        final tickerMode = stack.children[i] as TickerMode;
        expect(tickerMode.child, isA<ExcludeFocus>());
        expect((tickerMode.child as ExcludeFocus).excluding, i != 2);
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('respects feature flags in sidebar', (tester) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => false,
        isHabitsEnabled: () => false,
        isDashboardsEnabled: () => false,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      // Only Tasks, Journal, Settings should be visible
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Projects'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('isTaskDetailRoute', () {
    // Single source of truth for the drives the predicate: this is the
    // exact same callsite shape used by the mobile shell in beamer_app.dart
    // for bottom-nav suppression.

    test('returns false when the active tab is not the tasks tab', () {
      // Even with a task-detail location, any non-tasks tab keeps the
      // bottom navigation visible — the TaskActionBar only renders inside
      // the tasks-tab pane.
      final location = TasksLocation(
        RouteInformation(uri: Uri.parse('/tasks/${const Uuid().v4()}')),
      );
      expect(isTaskDetailRoute(location, 1), isFalse);
      expect(isTaskDetailRoute(location, 5), isFalse);
    });

    test('returns false when the location is not a TasksLocation', () {
      final location = _ArbitraryLocation(
        RouteInformation(uri: Uri.parse('/tasks/abc')),
      );
      expect(isTaskDetailRoute(location, 0), isFalse);
    });

    test('returns false when the location is null', () {
      expect(isTaskDetailRoute(null, 0), isFalse);
    });

    test('returns false on the tasks list route (no taskId in path)', () {
      final location = TasksLocation(
        RouteInformation(uri: Uri.parse('/tasks')),
      );
      expect(isTaskDetailRoute(location, 0), isFalse);
    });

    test('returns false when the trailing path segment is not a uuid', () {
      // A non-uuid segment (legacy/typo path) must not falsely flag the
      // route as a task detail and hide the indicator.
      final location = TasksLocation(
        RouteInformation(uri: Uri.parse('/tasks/not-a-uuid')),
      );
      expect(isTaskDetailRoute(location, 0), isFalse);
    });

    test('returns true on /tasks/<uuid> with the tasks tab active', () {
      final taskId = const Uuid().v4();
      final location = TasksLocation(
        RouteInformation(uri: Uri.parse('/tasks/$taskId')),
      );
      expect(isTaskDetailRoute(location, 0), isTrue);
    });
  });

  group('dayViewColumnAllowance', () {
    test('hides below the minimum window width', () {
      final allowance = dayViewColumnAllowance(
        taskDetailOpen: false,
        windowWidth: kDayViewPanelMinWindowWidth - 1,
        sidebarWidth: defaultSidebarWidth,
      );
      expect(allowance.show, isFalse);
    });

    test('allows the full width range with no open task detail', () {
      final allowance = dayViewColumnAllowance(
        taskDetailOpen: false,
        windowWidth: 1280,
        sidebarWidth: defaultSidebarWidth,
      );
      expect(allowance.show, isTrue);
      expect(allowance.maxWidth, maxDayViewPanelWidth);
    });

    test(
      'clamps the column while a task detail is open on a wide window, '
      'preserving a desktop-wide split region',
      () {
        final allowance = dayViewColumnAllowance(
          taskDetailOpen: true,
          windowWidth: 1800,
          sidebarWidth: defaultSidebarWidth,
        );
        expect(allowance.show, isTrue);
        // 1800 - 256 sidebar - 960 split floor = 584.
        expect(allowance.maxWidth, 1800 - defaultSidebarWidth - 960);
        expect(allowance.maxWidth, lessThan(maxDayViewPanelWidth));
      },
    );

    test(
      'floors the clamp at the minimum column width while a detail is open '
      'instead of yielding, so the rail and its toggle stay reachable',
      () {
        // 1440 - 256 - 960 = 224 < minDayViewPanelWidth (300): the split
        // gives way, the column does not vanish.
        final allowance = dayViewColumnAllowance(
          taskDetailOpen: true,
          windowWidth: 1440,
          sidebarWidth: defaultSidebarWidth,
        );
        expect(allowance.show, isTrue);
        expect(allowance.maxWidth, minDayViewPanelWidth);
      },
    );

    test(
      'a default-size window with a task open still hosts the column at its '
      'minimum width',
      () {
        // The Linux runner opens at 1280 wide; 1280 - 256 - 960 = 64.
        final allowance = dayViewColumnAllowance(
          taskDetailOpen: true,
          windowWidth: 1280,
          sidebarWidth: defaultSidebarWidth,
        );
        expect(allowance.show, isTrue);
        expect(allowance.maxWidth, minDayViewPanelWidth);
      },
    );

    test('a collapsed sidebar frees room for the column beside a detail', () {
      // 1440 - 72 - 960 = 408 >= 300 — the same window that floors at the
      // minimum with an expanded sidebar hosts a wider clamped column.
      final allowance = dayViewColumnAllowance(
        taskDetailOpen: true,
        windowWidth: 1440,
        sidebarWidth: kCollapsedSidebarWidth,
      );
      expect(allowance.show, isTrue);
      expect(allowance.maxWidth, 1440 - kCollapsedSidebarWidth - 960);
    });
  });

  group('settingsRouteHidesBottomNav', () {
    SettingsLocation settingsLocationFor(String path) =>
        SettingsLocation(RouteInformation(uri: Uri.parse(path)));

    /// Asserts every path in [paths] resolves to [hides], with the path as
    /// the failure reason so a regression names the offending route.
    void expectHides(Iterable<String> paths, {required bool hides}) {
      for (final path in paths) {
        expect(
          settingsRouteHidesBottomNav(settingsLocationFor(path)),
          hides,
          reason: path,
        );
      }
    }

    group('guards', () {
      test('a null location keeps the bar', () {
        expect(settingsRouteHidesBottomNav(null), isFalse);
      });

      test('a non-settings location keeps the bar even at a settings-like '
          'path', () {
        expect(
          settingsRouteHidesBottomNav(
            _ArbitraryLocation(
              RouteInformation(uri: Uri.parse('/settings/categories/abc')),
            ),
          ),
          isFalse,
        );
      });

      test('the bare /settings root menu keeps the bar', () {
        expectHides(['/settings'], hides: false);
      });

      test('a SettingsLocation whose path is not under /settings keeps the '
          'bar', () {
        // Exercises the `segments.first != 'settings'` guard: a
        // SettingsLocation can be constructed for any URI.
        expectHides(['/elsewhere/deep/path'], hides: false);
      });
    });

    group('menu hubs keep the bar', () {
      test('the branch hubs with no page of their own', () {
        expectHides([
          '/settings/advanced',
          '/settings/sync',
          '/settings/definitions',
          '/settings/preferences',
        ], hides: false);
      });
    });

    group('AI and Agents sections hide the bar entirely', () {
      test('AI landing, per-tab lists, and editors all hide', () {
        expectHides([
          '/settings/ai',
          '/settings/ai/profiles',
          '/settings/ai/provider/some-provider-id',
          '/settings/ai/model/some-model-id',
          '/settings/ai/profile/some-profile-id',
        ], hides: true);
      });

      test('Agents landing, per-tab lists, editors, and review history all '
          'hide', () {
        expectHides([
          '/settings/agents',
          '/settings/agents/templates',
          '/settings/agents/instances',
          '/settings/agents/souls',
          '/settings/agents/pending-wakes',
          '/settings/agents/templates/some-template-id',
          '/settings/agents/templates/create',
          '/settings/agents/souls/some-soul-id',
          '/settings/agents/souls/create',
          '/settings/agents/instances/some-agent-id',
          '/settings/agents/templates/some-template-id/review',
          '/settings/agents/souls/some-soul-id/review',
        ], hides: true);
      });
    });

    group('Sync leaves hide, the hub keeps', () {
      test('every sync detail leaf hides the bar', () {
        expectHides([
          '/settings/sync/provisioned',
          '/settings/sync/node-profile',
          '/settings/sync/backfill',
          '/settings/sync/stats',
          '/settings/sync/outbox',
          '/settings/sync/matrix/maintenance',
        ], hides: true);
      });

      test('the sync hub keeps the bar', () {
        expectHides(['/settings/sync'], hides: false);
      });
    });

    group('Advanced leaves', () {
      test('non-conflict advanced leaves hide the bar', () {
        expectHides([
          '/settings/advanced/animations',
          '/settings/advanced/manual-language',
          '/settings/advanced/logging_domains',
          '/settings/advanced/system_health',
          '/settings/advanced/maintenance',
          '/settings/advanced/onboarding_metrics',
          '/settings/advanced/about',
        ], hides: true);
      });

      test('the conflicts list keeps the bar but conflict detail hides it', () {
        expectHides(['/settings/advanced/conflicts'], hides: false);
        expectHides([
          '/settings/advanced/conflicts/some-conflict-id',
        ], hides: true);
      });
    });

    group('top-level leaf pages hide the bar', () {
      test(
        'terminal single-segment leaves and the legacy maintenance alias',
        () {
          expectHides([
            '/settings/flags',
            '/settings/theming',
            '/settings/notifications',
            '/settings/daily-os',
            '/settings/speech',
            '/settings/onboarding',
            '/settings/health_import',
            '/settings/keyboard-shortcuts',
            '/settings/maintenance',
          ], hides: true);
        },
      );
    });

    group('entity definitions: lists keep, editors hide', () {
      test('list pages keep the bar', () {
        expectHides([
          '/settings/categories',
          '/settings/labels',
          '/settings/dashboards',
          '/settings/measurables',
          '/settings/habits',
        ], hides: false);
      });

      test('detail and create editors hide the bar', () {
        expectHides([
          '/settings/categories/some-category-id',
          '/settings/categories/create',
          '/settings/labels/some-label-id',
          '/settings/labels/create',
          '/settings/dashboards/some-dashboard-id',
          '/settings/dashboards/create',
          '/settings/measurables/some-measurable-id',
          '/settings/measurables/create',
        ], hides: true);
      });
    });

    group('habits list variants keep, editors hide', () {
      test('create and a real by_id/<id> editor hide the bar', () {
        expectHides([
          '/settings/habits/create',
          '/settings/habits/by_id/some-habit-id',
        ], hides: true);
      });

      test('the filtered search list and a bare by_id keep the bar', () {
        expectHides([
          // Search is the list page with a filter applied.
          '/settings/habits/search/morning',
          // Bare `by_id` without an id renders the list page.
          '/settings/habits/by_id',
        ], hides: false);
      });
    });

    group('projects: editors hide, the reserved create slug keeps', () {
      test('a project editor hides the bar', () {
        expectHides(['/settings/projects/some-project-id'], hides: true);
      });

      test('the unrouted create slug keeps the bar over the settings root', () {
        // Creation lives at /projects/create (a modal), so a stale deep link
        // must not hide the bar.
        expectHides(['/settings/projects/create'], hides: false);
      });
    });
  });

  group('calendarRouteShowsDay', () {
    CalendarLocation calendarLocationFor(String path) =>
        CalendarLocation(RouteInformation(uri: Uri.parse(path)));

    test('every calendar route shows the day but Time Analysis', () {
      expect(calendarRouteShowsDay(calendarLocationFor('/calendar')), isTrue);
      expect(
        calendarRouteShowsDay(calendarLocationFor('/calendar/plan/2026-06-08')),
        isTrue,
      );
      expect(
        calendarRouteShowsDay(calendarLocationFor('/calendar/time')),
        isFalse,
      );
    });

    test('no calendar location yet shows the day', () {
      expect(calendarRouteShowsDay(null), isTrue);
      expect(
        calendarRouteShowsDay(
          _ArbitraryLocation(RouteInformation(uri: Uri.parse('/x/time'))),
        ),
        isTrue,
      );
    });
  });

  group('projectsRouteHidesBottomNav', () {
    ProjectsLocation projectsLocationFor(String path) =>
        ProjectsLocation(RouteInformation(uri: Uri.parse(path)));

    test('a null location keeps the bar', () {
      expect(projectsRouteHidesBottomNav(null), isFalse);
    });

    test('a non-projects location keeps the bar even at a projects-like '
        'path', () {
      expect(
        projectsRouteHidesBottomNav(
          _ArbitraryLocation(
            RouteInformation(uri: Uri.parse('/projects/some-project-id')),
          ),
        ),
        isFalse,
      );
    });

    test('the /projects list root keeps the bar', () {
      expect(
        projectsRouteHidesBottomNav(projectsLocationFor('/projects')),
        isFalse,
      );
    });

    test('a ProjectsLocation whose path is not under /projects keeps the '
        'bar', () {
      // Exercises the `segments.first != 'projects'` guard: a
      // ProjectsLocation can be constructed for any URI.
      expect(
        projectsRouteHidesBottomNav(projectsLocationFor('/elsewhere/deep')),
        isFalse,
      );
    });

    test('a project detail hides the bar', () {
      expect(
        projectsRouteHidesBottomNav(
          projectsLocationFor('/projects/some-project-id'),
        ),
        isTrue,
      );
    });

    test('the reserved create slug keeps the bar', () {
      // `/projects/create` is a stale deep link from the retired full-screen
      // create route; ProjectsLocation renders the list for it, so the bar
      // must stay.
      expect(
        projectsRouteHidesBottomNav(projectsLocationFor('/projects/create')),
        isFalse,
      );
    });
  });

  group('peopleRouteHidesBottomNav', () {
    RelationshipsLocation peopleLocationFor(String path) =>
        RelationshipsLocation(RouteInformation(uri: Uri.parse(path)));

    test('a null location keeps the bar', () {
      expect(peopleRouteHidesBottomNav(null), isFalse);
    });

    test('a non-people location keeps the bar even at a people-like path', () {
      expect(
        peopleRouteHidesBottomNav(
          GoalsLocation(RouteInformation(uri: Uri.parse('/people/anna'))),
        ),
        isFalse,
      );
    });

    // The list root is the only way back to the other tabs from here.
    test('the /people list root keeps the bar', () {
      expect(peopleRouteHidesBottomNav(peopleLocationFor('/people')), isFalse);
    });

    test('a RelationshipsLocation outside /people keeps the bar', () {
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/elsewhere/deep')),
        isFalse,
      );
    });

    test("a person's detail page hides the bar", () {
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people/anna')),
        isTrue,
      );
    });

    // The pointed case: the chat composer owns the bottom edge.
    test("a person's chat hides the bar", () {
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people/anna/chat')),
        isTrue,
      );
    });

    // Codex review on #4348: the check-in's add bar owns the bottom edge.
    test("a person's check-in hides the bar", () {
      expect(
        peopleRouteHidesBottomNav(
          peopleLocationFor('/people/anna/check-ins/c-1'),
        ),
        isTrue,
      );
    });

    test('a person editor slides the bar away, adding someone included', () {
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people/anna/edit')),
        isTrue,
      );
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people/new')),
        isTrue,
      );
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people//edit')),
        isFalse,
      );
    });

    // Malformed shapes render the list, and the list must keep its tab bar.
    test('unknown sub-routes and deeper paths keep the bar', () {
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people/anna/unknown')),
        isFalse,
      );
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people/anna/chat/deep')),
        isFalse,
      );
    });

    test('an empty person id keeps the bar', () {
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people//chat')),
        isFalse,
      );
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people//check-ins/c-1')),
        isFalse,
      );
      expect(
        peopleRouteHidesBottomNav(peopleLocationFor('/people/anna/check-ins/')),
        isFalse,
      );
      expect(
        peopleRouteHidesBottomNav(
          peopleLocationFor('/people/anna/check-inz/c-1'),
        ),
        isFalse,
      );
    });
  });

  group('goalsRouteHidesBottomNav', () {
    GoalsLocation goalsLocationFor(String path) =>
        GoalsLocation(RouteInformation(uri: Uri.parse(path)));

    test('a null location keeps the bar', () {
      expect(goalsRouteHidesBottomNav(null), isFalse);
    });

    test('a non-goals location keeps the bar even at a goals-like path', () {
      expect(
        goalsRouteHidesBottomNav(
          ProjectsLocation(
            RouteInformation(uri: Uri.parse('/goals/details/goal-1')),
          ),
        ),
        isFalse,
      );
    });

    test('the /goals list root keeps the bar', () {
      expect(goalsRouteHidesBottomNav(goalsLocationFor('/goals')), isFalse);
    });

    test('a GoalsLocation whose path is not under /goals keeps the bar', () {
      expect(
        goalsRouteHidesBottomNav(goalsLocationFor('/elsewhere/deep')),
        isFalse,
      );
    });

    test(
      'detail, chat, timeline, edit and create hide the bar; unknown sub-routes '
      'keep it',
      () {
        expect(
          goalsRouteHidesBottomNav(goalsLocationFor('/goals/details/goal-1')),
          isTrue,
        );
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details/goal-1/chat'),
          ),
          isTrue,
        );
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details/goal-1/edit'),
          ),
          isTrue,
        );
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details/goal-1/timeline'),
          ),
          isTrue,
        );
        expect(
          goalsRouteHidesBottomNav(goalsLocationFor('/goals/create')),
          isTrue,
        );
        // The guided setup pins its answer field to the bottom edge.
        expect(
          goalsRouteHidesBottomNav(goalsLocationFor('/goals/new')),
          isTrue,
        );
        expect(
          goalsRouteHidesBottomNav(goalsLocationFor('/goals/settings')),
          isFalse,
        );
      },
    );

    group('a check-in opened inside its goal', () {
      const entryId = '22222222-2222-4222-8222-222222222222';

      test('opened from the goal page hides the bar: the entry docks its '
          'own action bar', () {
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details/goal-1/entries/$entryId'),
          ),
          isTrue,
        );
      });

      test('opened from the history hides the bar', () {
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor(
              '/goals/details/goal-1/timeline/entries/$entryId',
            ),
          ),
          isTrue,
        );
      });

      test('an entry id that is no uuid keeps the bar', () {
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details/goal-1/entries/nope'),
          ),
          isFalse,
        );
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details/goal-1/timeline/entries/nope'),
          ),
          isFalse,
        );
      });

      test('a five- or six-segment path of another shape keeps the bar', () {
        for (final path in [
          '/goals/details/goal-1/chat/$entryId',
          '/goals/other/goal-1/entries/$entryId',
          '/goals/details/goal-1/chat/entries/$entryId',
          '/goals/details/goal-1/timeline/other/$entryId',
          '/goals/other/goal-1/timeline/entries/$entryId',
        ]) {
          expect(
            goalsRouteHidesBottomNav(goalsLocationFor(path)),
            isFalse,
            reason: path,
          );
        }
      });

      test('a missing goal id keeps the bar', () {
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details//entries/$entryId'),
          ),
          isFalse,
        );
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor('/goals/details//timeline/entries/$entryId'),
          ),
          isFalse,
        );
      });

      test('a longer path keeps the bar', () {
        expect(
          goalsRouteHidesBottomNav(
            goalsLocationFor(
              '/goals/details/goal-1/timeline/entries/$entryId/more',
            ),
          ),
          isFalse,
        );
      });
    });
  });

  group('habitsRouteHidesBottomNav', () {
    HabitsLocation habitsLocationFor(String path) =>
        HabitsLocation(RouteInformation(uri: Uri.parse(path)));

    test('only valid create and edit routes hide the bar', () {
      expect(habitsRouteHidesBottomNav(null), isFalse);
      expect(
        habitsRouteHidesBottomNav(
          GoalsLocation(RouteInformation(uri: Uri.parse('/habits/create'))),
        ),
        isFalse,
      );
      expect(habitsRouteHidesBottomNav(habitsLocationFor('/habits')), isFalse);
      expect(
        habitsRouteHidesBottomNav(habitsLocationFor('/habits/create')),
        isTrue,
      );
      expect(
        habitsRouteHidesBottomNav(habitsLocationFor('/habits/edit/habit-1')),
        isTrue,
      );
      expect(
        habitsRouteHidesBottomNav(habitsLocationFor('/habits/edit')),
        isFalse,
      );
      expect(
        habitsRouteHidesBottomNav(
          habitsLocationFor('/habits/edit/habit-1/deep'),
        ),
        isFalse,
      );
    });
  });

  group('AppScreen settings entity-definition nav hiding', () {
    testWidgets(
      'slides the bar away inside an entity editor and back on the list',
      (tester) async {
        final mockNavService = MockNavService();
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        final settingsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/settings',
          locationBuilder: (routeInformation, _) =>
              _TestSettingsLocation(routeInformation),
        );
        addTearDown(settingsDelegate.dispose);
        await settingsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/settings')),
        );

        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
          settingsDelegate: settingsDelegate,
        );
        // A timer runs throughout, so the island has a capsule to show — or
        // to keep off the category editor.
        await _registerAppScreenGetIt(
          mockNavService,
          runningTimer: _runningTimerEntry,
        );
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // Activate the Settings tab (destinations: Tasks, Journal,
        // Settings).
        indexController.add(2);
        await tester.pump();

        AnimatedSlide slide() => tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );
        IgnorePointer ignorePointer() => tester.widget<IgnorePointer>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(IgnorePointer),
              )
              .first,
        );

        AnimatedPositionedDirectional island() =>
            tester.widget<AnimatedPositionedDirectional>(
              find
                  .ancestor(
                    of: find.byType(MobileActivityIsland),
                    matching: find.byType(AnimatedPositionedDirectional),
                  )
                  .first,
            );

        // On the settings root the bar sits in place and accepts taps, and
        // its slide keeps the design system's easeOutQuart.
        expect(slide().offset, Offset.zero);
        expect(slide().curve, MotionCurves.easeOutQuart);
        expect(ignorePointer().ignoring, isFalse);

        // The categories list page is a browse surface — the bar stays in
        // place there.
        settingsDelegate.beamToNamed('/settings/categories');
        await tester.pump();
        expect(slide().offset, Offset.zero);
        expect(ignorePointer().ignoring, isFalse);

        IgnorePointer islandIgnorePointer() => tester.widget<IgnorePointer>(
          find
              .ancestor(
                of: find.byType(MobileActivityIsland),
                matching: find.byType(IgnorePointer),
              )
              .first,
        );
        final barContext = tester.element(
          find.byType(MobileNavigationLauncher),
        );
        final timer = find.byKey(MobileActivityIsland.timerKey);

        // The list page has the launcher row — menu button on screen — so
        // the island shows there, live and in the row.
        expect(island().bottom, MobileActivityIsland.dockedBottom(barContext));
        expect(islandIgnorePointer().ignoring, isFalse);
        expect(
          tester.getRect(timer).bottom,
          lessThan(_phoneViewportSize.height),
        );

        // Entering a category editor keeps the bar mounted (so the move
        // can animate) but slides it down by its own height and makes it
        // inert. The editor owns the bottom edge with its sticky action
        // bar, so the island leaves with the launcher: down past the edge,
        // inert, reserving no estate.
        settingsDelegate.beamToNamed('/settings/categories/some-category-id');
        await tester.pump();
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);
        expect(slide().offset, const Offset(0, 1));
        expect(ignorePointer().ignoring, isTrue);
        expect(
          island().bottom,
          -MobileActivityIsland.capsuleHeight(barContext),
        );
        expect(island().duration, const Duration(milliseconds: 450));
        expect(islandIgnorePointer().ignoring, isTrue);
        await tester.pump(const Duration(milliseconds: 450));
        expect(
          tester.getRect(timer).top,
          greaterThanOrEqualTo(_phoneViewportSize.height),
          reason: 'the capsule must be wholly below the screen edge',
        );
        expect(
          DesignSystemBottomNavigationBar.occupiedHeight(
            tester.element(find.byType(IndexedStack)),
          ),
          0,
        );

        // Popping back to the list slides the bar into place and lifts
        // the island back into the row's centre band, live again.
        settingsDelegate.beamToNamed('/settings/categories');
        await tester.pump();
        expect(slide().offset, Offset.zero);
        expect(ignorePointer().ignoring, isFalse);
        expect(islandIgnorePointer().ignoring, isFalse);
        expect(
          island().bottom,
          MobileActivityIsland.dockedBottom(barContext),
        );
        expect(
          island().start,
          tester
              .widget<MobileNavigationLauncher>(
                find.byType(MobileNavigationLauncher),
              )
              .centerBand(barContext)
              .start,
        );
        await tester.pump(const Duration(milliseconds: 450));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'slides the bar away inside a project detail and back on the list',
      (tester) async {
        final mockNavService = MockNavService();
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        final projectsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/projects',
          locationBuilder: (routeInformation, _) =>
              _TestProjectsLocation(routeInformation),
        );
        addTearDown(projectsDelegate.dispose);
        await projectsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/projects')),
        );

        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
          projectsDelegate: projectsDelegate,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // Activate the Projects tab (destinations: Tasks, Projects,
        // Journal, Settings).
        indexController.add(1);
        await tester.pump();

        AnimatedSlide slide() => tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );
        IgnorePointer ignorePointer() => tester.widget<IgnorePointer>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(IgnorePointer),
              )
              .first,
        );

        // On the projects list the bar sits in place and accepts taps.
        expect(slide().offset, Offset.zero);
        expect(ignorePointer().ignoring, isFalse);

        // Entering a project detail keeps the bar mounted (so the move can
        // animate) but slides it down by its own height and makes it inert —
        // the same motion as the settings detail surfaces.
        projectsDelegate.beamToNamed('/projects/some-project-id');
        await tester.pump();
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);
        expect(slide().offset, const Offset(0, 1));
        expect(ignorePointer().ignoring, isTrue);
        await tester.pump(const Duration(milliseconds: 450));

        // Popping back to the list slides the bar into place.
        projectsDelegate.beamToNamed('/projects');
        await tester.pump();
        expect(slide().offset, Offset.zero);
        expect(ignorePointer().ignoring, isFalse);
        await tester.pump(const Duration(milliseconds: 450));

        // The reserved create slug renders the list, so the bar stays put.
        projectsDelegate.beamToNamed('/projects/create');
        await tester.pump();
        expect(slide().offset, Offset.zero);
        expect(ignorePointer().ignoring, isFalse);
        await tester.pump(const Duration(milliseconds: 450));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    // The back arrow pops the BeamPage rather than beaming to the list.
    // Nothing else in this suite covers that path, and it is the one users
    // actually take out of a person's page.
    testWidgets(
      'brings the bar back when the back arrow pops off a person',
      (tester) async {
        final mockNavService = MockNavService()
          ..relationshipsPageEnabled = true;
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        final relationshipsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/people',
          locationBuilder: (routeInformation, _) =>
              _TestRelationshipsLocation(routeInformation),
        );
        addTearDown(relationshipsDelegate.dispose);
        await relationshipsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/people')),
        );

        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
          relationshipsDelegate: relationshipsDelegate,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        indexController.add(1);
        await tester.pump();

        AnimatedSlide slide() => tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );

        relationshipsDelegate.beamToNamed('/people/anna');
        await tester.pump();
        expect(slide().offset, const Offset(0, 1));
        await tester.pump(const Duration(milliseconds: 450));

        // What the back arrow actually does: pop the BeamPage, not beam.
        relationshipsDelegate.navigatorKey.currentState!.pop();
        await tester.pump();
        await tester.pump();

        expect(
          slide().offset,
          Offset.zero,
          reason: 'popping back to the list must restore the bar',
        );
        await tester.pump(const Duration(milliseconds: 450));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      "slides the bar away on a person's pages and back on the People list",
      (tester) async {
        final mockNavService = MockNavService()
          ..relationshipsPageEnabled = true;
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        final relationshipsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/people',
          locationBuilder: (routeInformation, _) =>
              _TestRelationshipsLocation(routeInformation),
        );
        addTearDown(relationshipsDelegate.dispose);
        await relationshipsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/people')),
        );

        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
          relationshipsDelegate: relationshipsDelegate,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // Destinations: Tasks, People, Journal, Settings.
        indexController.add(1);
        await tester.pump();

        AnimatedSlide slide() => tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );

        // A person's own page owns its bottom edge. The bar stays mounted
        // but slides down, exactly like a goal's pages.
        relationshipsDelegate.beamToNamed('/people/anna');
        await tester.pump();
        expect(slide().offset, const Offset(0, 1));
        await tester.pump(const Duration(milliseconds: 450));

        // The chat is the pointed case: its composer owns the bottom edge.
        relationshipsDelegate.beamToNamed('/people/anna/chat');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        // Popping back to the list slides the bar into place.
        relationshipsDelegate.beamToNamed('/people');
        await tester.pump();
        expect(slide().offset, Offset.zero);
        await tester.pump(const Duration(milliseconds: 450));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'slides the bar away inside a Goals-hosted goal page and back on the '
      'unified list',
      (tester) async {
        final mockNavService = MockNavService();
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        final goalsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/goals',
          locationBuilder: (routeInformation, _) =>
              _TestGoalsLocation(routeInformation),
        );
        addTearDown(goalsDelegate.dispose);
        await goalsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/goals')),
        );

        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
          isUnifiedGoalsEnabled: true,
          goalsDelegate: goalsDelegate,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // Activate the Goals tab (destinations: Tasks, Goals, Journal,
        // Settings).
        indexController.add(1);
        await tester.pump();

        AnimatedSlide slide() => tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );

        // The /goals list is a tab you navigate from, so it keeps the bar.
        expect(slide().offset, Offset.zero);

        // A Goals-hosted goal page owns its bottom edge, exactly like its
        // The bar stays mounted but slides down.
        goalsDelegate.beamToNamed('/goals/details/goal-1');
        await tester.pump();
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);
        expect(slide().offset, const Offset(0, 1));
        await tester.pump(const Duration(milliseconds: 450));

        // Popping back to the unified list slides the bar into place.
        goalsDelegate.beamToNamed('/goals');
        await tester.pump();
        expect(slide().offset, Offset.zero);
        await tester.pump(const Duration(milliseconds: 450));
      },
    );

    testWidgets('has the tunnel after Daily OS, with the bar out of its way', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      await _stubNavService(
        mockNavService,
        indexStream: indexController.stream,
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => false,
        isDashboardsEnabled: () => false,
        isTimeTunnelEnabled: true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);
      await _pumpAppScreen(tester, navService: mockNavService);

      Offset slide() => tester
          .widget<AnimatedSlide>(
            find
                .ancestor(
                  of: find.byType(MobileNavigationLauncher),
                  matching: find.byType(AnimatedSlide),
                )
                .first,
          )
          .offset;
      for (final (index, hidden) in const [(1, false), (2, true), (3, false)]) {
        indexController.add(index);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(slide(), hidden ? const Offset(0, 1) : Offset.zero);
      }
      await _openMobileDrawer(tester);
      final labels = [
        for (final label in ['DailyOS', 'Time tunnel', 'Projects'])
          tester.getTopLeft(_sidebarText(label)).dy,
      ];
      expect(labels, [...labels]..sort());
    });

    testWidgets(
      'slides the bar away inside a Habits editor and back on the list',
      (tester) async {
        final mockNavService = MockNavService();
        final indexController = StreamController<int>.broadcast();
        addTearDown(indexController.close);

        final habitsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/habits',
          locationBuilder: (routeInformation, _) =>
              _TestHabitsLocation(routeInformation),
        );
        addTearDown(habitsDelegate.dispose);
        await habitsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/habits')),
        );

        await _stubNavService(
          mockNavService,
          indexStream: indexController.stream,
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => false,
          habitsDelegate: habitsDelegate,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        // Destinations: Tasks, Habits, Journal, Settings.
        indexController.add(1);
        await tester.pump();

        AnimatedSlide slide() => tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );

        expect(slide().offset, Offset.zero);

        habitsDelegate.beamToNamed('/habits/edit/habit-1');
        await tester.pump();
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);
        expect(slide().offset, const Offset(0, 1));
        await tester.pump(const Duration(milliseconds: 450));

        habitsDelegate.beamToNamed('/habits');
        await tester.pump();
        expect(slide().offset, Offset.zero);
        await tester.pump(const Duration(milliseconds: 450));
      },
    );

    testWidgets(
      'keeps the bar in place inside editors when another tab is active',
      (tester) async {
        final mockNavService = MockNavService();

        final settingsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/settings/habits/create',
          locationBuilder: (routeInformation, _) =>
              _TestSettingsLocation(routeInformation),
        );
        addTearDown(settingsDelegate.dispose);
        await settingsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/settings/habits/create')),
        );

        await _stubNavService(
          mockNavService,
          // Tasks tab active; the settings delegate's editor route is
          // background state and must not hide the bar.
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
          settingsDelegate: settingsDelegate,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        final slide = tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );
        expect(slide.offset, Offset.zero);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'keeps the bar in place over a background project detail when '
      'another tab is active',
      (tester) async {
        final mockNavService = MockNavService();

        final projectsDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          initialPath: '/projects/some-project-id',
          locationBuilder: (routeInformation, _) =>
              _TestProjectsLocation(routeInformation),
        );
        addTearDown(projectsDelegate.dispose);
        await projectsDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/projects/some-project-id')),
        );

        await _stubNavService(
          mockNavService,
          // Tasks tab active; the projects delegate's detail route is
          // background state and must not hide the bar.
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
          projectsDelegate: projectsDelegate,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);

        final slide = tester.widget<AnimatedSlide>(
          find
              .ancestor(
                of: find.byType(MobileNavigationLauncher),
                matching: find.byType(AnimatedSlide),
              )
              .first,
        );
        expect(slide.offset, Offset.zero);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen mobile sidebar navigation', () {
    // The launcher's menu button, pinned to the bottom-leading corner,
    // slides the desktop rail's sidebar in from the side; the page's create
    // action rides the same row in the bottom-trailing corner.
    const fish = RecentSearch(
      surface: RecentSearchSurface.tasks,
      query: 'fish feeder',
    );
    const run = RecentSearch(surface: RecentSearchSurface.habits, query: 'run');
    const waddle = RecentSearch(
      surface: RecentSearchSurface.projects,
      query: 'waddle',
    );

    Future<void> pumpShell(
      WidgetTester tester,
      MockNavService mockNavService, {
      Stream<int>? indexStream,
      bool Function() isProjectsEnabled = _enabled,
      List<RecentSearch> recents = const [],
      List<SavedTaskFilter> savedFilters = const [],
      JournalEntity? runningTimer,
      List<Override> extraOverrides = const [],
    }) async {
      await _stubNavService(
        mockNavService,
        indexStream: indexStream ?? Stream.value(0),
        isProjectsEnabled: isProjectsEnabled,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService, runningTimer: runningTimer);
      addTearDown(tearDownTestGetIt);
      if (savedFilters.isNotEmpty) {
        // The saved-filter rows resolve their category markers through it.
        final cache = MockEntitiesCacheService();
        when(() => cache.getCategoryById(any())).thenReturn(null);
        getIt.registerSingleton<EntitiesCacheService>(cache);
      }

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        recents: recents,
        savedFilters: savedFilters,
        extraOverrides: extraOverrides,
      );
      await tester.pump();
    }

    Future<void> openDrawer(WidgetTester tester) => _openMobileDrawer(tester);

    final panel = find.byKey(MobileNavigationDrawerKeys.panel);

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    DesktopNavigationSidebar sidebar(WidgetTester tester) =>
        tester.widget(find.byType(DesktopNavigationSidebar));

    MobileNavigationLauncher launcher(WidgetTester tester) =>
        tester.widget(find.byType(MobileNavigationLauncher));

    final menuButton = find.byKey(MobileNavigationLauncherKeys.menuButton);

    testWidgets('the launcher pins the menu button to the bottom-leading '
        'corner, and nothing is added at the top', (tester) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService);

      final button = tester.getRect(menuButton);
      final shell = tester.getRect(find.byType(MobileNavigationDrawerHost));
      final context = tester.element(find.byType(MobileNavigationLauncher));
      expect(button.left - shell.left, context.designTokens.spacing.step5);
      // On the launcher's row: its bottom sits exactly the launcher's own
      // bottom padding above the shell's bottom edge.
      final launcherRect = tester.getRect(
        find.byType(MobileNavigationLauncher),
      );
      expect(launcherRect.bottom, shell.bottom);
      expect(
        launcherRect.height,
        MobileNavigationLauncher.barHeight(context),
      );
      expect(button.bottom, lessThan(shell.bottom));
      expect(button.top, greaterThan(shell.center.dy));

      // The page starts where it always did: no lane above it takes the
      // status-bar inset or any height.
      final tasks = tester.getRect(find.byType(IndexedStack).first);
      expect(tasks.top, shell.top);

      await unmount(tester);
    });

    testWidgets('docks the launcher, so pages keep reserving its clearance', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService);

      final scope = tester.widget<DesignSystemBottomNavigationOverlayHeight>(
        find.byType(DesignSystemBottomNavigationOverlayHeight),
      );
      expect(scope.barDocked, isTrue);

      await unmount(tester);
    });

    testWidgets("docks the task list's create action in the bottom-trailing "
        'corner, opposite the menu button', (tester) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService);

      final context = tester.element(find.byType(MobileNavigationLauncher));
      final action = launcher(tester).pageAction;
      expect(action, isNotNull);
      expect(action!.label, context.messages.addActionCreateTask);

      final chip = tester.getRect(
        find.descendant(
          of: find.byType(MobileNavigationLauncher),
          matching: find.bySemanticsLabel(action.label),
        ),
      );
      final shell = tester.getRect(find.byType(MobileNavigationDrawerHost));
      expect(
        chip.right,
        closeTo(shell.right - context.designTokens.spacing.step3, 0.01),
      );
      expect(chip.center.dy, closeTo(tester.getRect(menuButton).center.dy, 1));

      await unmount(tester);
    });

    testWidgets('the menu button stays in its corner on a tab that docks no '
        'action', (tester) async {
      final mockNavService = MockNavService();
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);
      await pumpShell(
        tester,
        mockNavService,
        indexStream: indexController.stream,
      );
      indexController.add(0);
      await tester.pump();
      final onTasks = tester.getRect(menuButton);

      // Insights (index 4) floats no create action.
      indexController.add(4);
      await tester.pump();
      expect(launcher(tester).pageAction, isNull);
      expect(tester.getRect(menuButton), onTasks);

      await unmount(tester);
    });

    testWidgets('the menu button slides the sidebar in, listing every '
        'enabled destination', (tester) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService);

      expect(find.byType(DesktopNavigationSidebar), findsNothing);
      await openDrawer(tester);

      final panel = find.byKey(MobileNavigationDrawerKeys.panel);
      expect(tester.getRect(panel).left, 0);
      for (final label in [
        'Tasks',
        'DailyOS',
        'Projects',
        'Habits',
        'Insights',
        'Logbook',
        'Settings',
      ]) {
        expect(
          find.descendant(of: panel, matching: find.text(label)),
          findsOneWidget,
          reason: label,
        );
      }
      // Opening it navigates nowhere.
      verifyNever(() => mockNavService.tapIndex(any()));

      await unmount(tester);
    });

    testWidgets('hosts the rail expanded, without its toggle, at the drawer '
        'width, with the contact band at its foot', (tester) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService);
      await openDrawer(tester);

      final rail = sidebar(tester);
      expect(rail.collapsed, isFalse);
      expect(rail.showToggle, isFalse);
      // A tighter rhythm than the desktop rail, so Recents shows on a phone.
      expect(
        rail.destinationGap,
        tester
            .element(find.byType(DesktopNavigationSidebar))
            .designTokens
            .spacing
            .step1,
      );
      expect(find.byKey(desktopSidebarToggleKey), findsNothing);
      expect(
        rail.width,
        MobileNavigationDrawerHost.drawerWidth(
          tester.element(find.byType(MobileNavigationDrawerHost)),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(DesktopNavigationSidebar),
          matching: find.byType(ContactSupportRow),
        ),
        findsOneWidget,
      );

      await unmount(tester);
    });

    testWidgets('pushes the launcher aside with the page instead of '
        'floating it over the panel', (tester) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService);
      final restingLeft = tester.getTopLeft(menuButton).dx;
      await openDrawer(tester);

      expect(
        find.descendant(
          of: find.byKey(MobileNavigationDrawerKeys.page),
          matching: menuButton,
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(menuButton).dx,
        restingLeft + sidebar(tester).width,
      );

      await unmount(tester);
    });

    testWidgets('slides the launcher away inside a project detail and brings '
        'it back on the list', (tester) async {
      final mockNavService = MockNavService();
      final indexController = StreamController<int>.broadcast();
      addTearDown(indexController.close);

      final projectsDelegate = BeamerDelegate(
        setBrowserTabTitle: false,
        initialPath: '/projects',
        locationBuilder: (routeInformation, _) =>
            _TestProjectsLocation(routeInformation),
      );
      addTearDown(projectsDelegate.dispose);
      await projectsDelegate.setNewRoutePath(
        RouteInformation(uri: Uri.parse('/projects')),
      );

      await _stubNavService(
        mockNavService,
        indexStream: indexController.stream,
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => false,
        isHabitsEnabled: () => false,
        isDashboardsEnabled: () => false,
        projectsDelegate: projectsDelegate,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
      );
      // Activate the Projects tab (destinations: Tasks, Projects, Journal,
      // Settings).
      indexController.add(1);
      await tester.pump();
      await tester.pump();

      // The launcher's slide-away wrapper is the shell's private
      // `_SlideAwayBottomNav`; its `IgnorePointer` is what says hidden.
      bool launcherHidden() => tester
          .widget<IgnorePointer>(
            find
                .ancestor(
                  of: find.byType(MobileNavigationLauncher),
                  matching: find.byType(IgnorePointer),
                )
                .first,
          )
          .ignoring;
      double buttonTop() => tester.getRect(menuButton).top;

      // On the projects list navigation shows, and so does the menu button.
      expect(menuButton, findsOneWidget);
      expect(launcherHidden(), isFalse);
      final restingTop = buttonTop();

      // A project's own page is one of the routes that hide navigation: the
      // menu button leaves with the launcher, below the screen edge.
      projectsDelegate.beamToNamed('/projects/some-project-id');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(launcherHidden(), isTrue);
      expect(
        buttonTop(),
        greaterThanOrEqualTo(
          tester.getRect(find.byType(MobileNavigationDrawerHost)).bottom,
        ),
      );

      // Back on the list it slides up again.
      projectsDelegate.beamToNamed('/projects');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(launcherHidden(), isFalse);
      expect(buttonTop(), restingTop);

      await unmount(tester);
    });

    testWidgets('docks the activity island on the launcher row', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: _enabled,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(
        mockNavService,
        runningTimer: _runningTimerEntry,
      );
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
      );
      await tester.pump();

      final context = tester.element(find.byType(MobileActivityIsland));
      final island = tester.widget<AnimatedPositionedDirectional>(
        find.ancestor(
          of: find.byType(MobileActivityIsland),
          matching: find.byType(AnimatedPositionedDirectional),
        ),
      );
      expect(island.bottom, MobileActivityIsland.dockedBottom(context));
      expect(
        tester.getCenter(find.byKey(MobileActivityIsland.timerKey)).dy,
        moreOrLessEquals(
          tester
              .getCenter(find.byKey(MobileNavigationLauncherKeys.menuButton))
              .dy,
        ),
      );

      await unmount(tester);
    });

    // Sidebar row → its full destination index with all flags enabled.
    for (final (tabIndex, label) in <(int, String)>[
      (0, 'Tasks'),
      (1, 'DailyOS'),
      (2, 'Projects'),
      (3, 'Habits'),
      (4, 'Insights'),
      (5, 'Logbook'),
      (6, 'Settings'),
    ]) {
      testWidgets(
        'tapping $label in the sidebar closes it and calls '
        'tapIndex($tabIndex)',
        (tester) async {
          final mockNavService = MockNavService();
          await pumpShell(tester, mockNavService);
          await openDrawer(tester);

          await tester.tap(
            find.descendant(
              of: find.byType(DesktopNavigationSidebar),
              matching: find.text(label),
            ),
          );
          await tester.pumpAndSettle();

          verify(() => mockNavService.tapIndex(tabIndex)).called(1);
          expect(find.byType(DesktopNavigationSidebar), findsNothing);

          await unmount(tester);
        },
      );
    }

    testWidgets('sidebar taps resolve indices against the flags at tap time', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      var projectsEnabled = true;
      await pumpShell(
        tester,
        mockNavService,
        isProjectsEnabled: () => projectsEnabled,
      );
      await openDrawer(tester);

      // Projects gets disabled while the drawer is open: every destination
      // after it shifts down one index.
      projectsEnabled = false;
      await tester.tap(
        find.descendant(
          of: find.byType(DesktopNavigationSidebar),
          matching: find.text('Habits'),
        ),
      );
      await tester.pumpAndSettle();

      verify(() => mockNavService.tapIndex(2)).called(1);

      await unmount(tester);
    });

    testWidgets('highlights the active destination, and Settings instead of '
        'any list row while Settings is active', (tester) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService, indexStream: Stream.value(3));
      await openDrawer(tester);

      // Index 3 of the full list is Habits, which is also index 3 of the
      // list without Settings.
      expect(sidebar(tester).activeIndex, 3);
      expect(sidebar(tester).isSettingsActive, isFalse);
      await unmount(tester);

      final settingsNav = MockNavService();
      await pumpShell(tester, settingsNav, indexStream: Stream.value(6));
      await openDrawer(tester);

      expect(sidebar(tester).isSettingsActive, isTrue);
      await unmount(tester);
    });

    testWidgets('lists recent searches only for destinations that are '
        'switched on', (tester) async {
      final mockNavService = MockNavService();
      await pumpShell(
        tester,
        mockNavService,
        isProjectsEnabled: () => false,
        recents: const [fish, run, waddle],
      );
      await openDrawer(tester);

      expect(find.text('Recents'), findsOneWidget);
      expect(find.text('fish feeder'), findsOneWidget);
      expect(find.text('run'), findsOneWidget);
      // Remembered on Projects, which is off: no row that leads nowhere.
      expect(find.text('waddle'), findsNothing);

      await unmount(tester);
    });

    testWidgets('tapping a recent search closes the sidebar, opens its list '
        'and runs the query again', (tester) async {
      final mockNavService = MockNavService();
      final tasksController = FakeJournalPageController(
        const JournalPageState(),
      );
      await pumpShell(
        tester,
        mockNavService,
        recents: const [fish],
        extraOverrides: [
          journalPageControllerProvider(
            true,
          ).overrideWith(() => tasksController),
        ],
      );
      await openDrawer(tester);

      await tester.tap(find.text('fish feeder'));
      await tester.pumpAndSettle();

      verify(() => mockNavService.beamToNamed('/tasks')).called(1);
      expect(tasksController.searchStringCalls, ['fish feeder']);
      expect(find.byType(DesktopNavigationSidebar), findsNothing);

      await unmount(tester);
    });

    testWidgets('a drawer left open when the window crosses into the desktop '
        'layout is closed, not reopened, when the phone layout returns', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await pumpShell(tester, mockNavService);
      await openDrawer(tester);
      final drawer = ProviderScope.containerOf(
        tester.element(find.byType(AppScreen)),
      ).read(mobileNavigationDrawerControllerProvider);
      expect(drawer.isOpen, isTrue);

      _useViewport(tester, _desktopViewportSize);
      await tester.pump();
      await tester.pump();
      expect(find.byType(MobileNavigationDrawerHost), findsNothing);
      // The root back dispatcher reads this too: an "open" left behind here
      // would spend the next back press on a drawer nobody can see.
      expect(drawer.isOpen, isFalse);

      _useViewport(tester, _phoneViewportSize);
      await tester.pump();
      await tester.pump();
      expect(find.byType(MobileNavigationDrawerHost), findsOneWidget);
      expect(find.byKey(MobileNavigationDrawerKeys.panel), findsNothing);

      await unmount(tester);
    });

    group('saved filters', () {
      const dueToday = SavedTaskFilter(
        id: 'due-today',
        name: 'Due today',
        filter: TasksFilter(selectedTaskStatuses: {'OPEN'}),
      );
      const blocked = SavedTaskFilter(
        id: 'blocked',
        name: 'Blocked',
        filter: TasksFilter(selectedTaskStatuses: {'BLOCKED'}),
      );

      List<Override> countOverrides() => withServiceOverrides([
        savedTaskFilterCountsProvider.overrideWith(
          (ref) async => const {'due-today': 4, 'blocked': 2},
        ),
        allTasksTotalCountProvider.overrideWith((ref) async => 23),
      ]);

      testWidgets('are listed under the active Tasks row, as on desktop', (
        tester,
      ) async {
        final mockNavService = MockNavService();
        await pumpShell(
          tester,
          mockNavService,
          savedFilters: const [dueToday, blocked],
          extraOverrides: countOverrides(),
        );
        await openDrawer(tester);

        final filters = find.descendant(
          of: panel,
          matching: find.byType(SidebarSavedTaskFilters),
        );
        expect(filters, findsOneWidget);
        expect(
          find.descendant(of: filters, matching: find.text('Due today')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: filters, matching: find.text('Blocked')),
          findsOneWidget,
        );
        // Beneath the Tasks row, above the next destination.
        final list = tester.getRect(filters);
        expect(
          list.top,
          greaterThan(tester.getRect(_sidebarText('Tasks')).bottom),
        );
        expect(
          list.bottom,
          lessThan(tester.getRect(_sidebarText('DailyOS')).top),
        );

        await unmount(tester);
      });

      testWidgets('only Tasks carries an under-row subtree: the month '
          'calendar and the impact entry stay desktop-only', (tester) async {
        final mockNavService = MockNavService();
        await pumpShell(tester, mockNavService);
        await openDrawer(tester);

        final rail = sidebar(tester);
        expect(
          [
            for (final destination in rail.destinations)
              if (destination.expandedChildBuilder != null) destination.label,
          ],
          ['Tasks'],
        );

        await unmount(tester);
      });

      testWidgets('are not shown while another tab is active', (tester) async {
        final mockNavService = MockNavService();
        await pumpShell(
          tester,
          mockNavService,
          indexStream: Stream.value(3),
          savedFilters: const [dueToday],
          extraOverrides: countOverrides(),
        );
        await openDrawer(tester);

        expect(_sidebarText('Habits'), findsOneWidget);
        expect(find.byType(SidebarSavedTaskFilters), findsNothing);
        expect(find.text('Due today'), findsNothing);

        await unmount(tester);
      });

      testWidgets('tapping one applies it and closes the drawer, without '
          'navigating', (tester) async {
        final mockNavService = MockNavService();
        final tasksController = FakeJournalPageController(
          const JournalPageState(),
        );
        await pumpShell(
          tester,
          mockNavService,
          savedFilters: const [dueToday, blocked],
          extraOverrides: [
            ...countOverrides(),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => tasksController),
          ],
        );
        await openDrawer(tester);

        await tester.tap(
          find.byKey(SidebarSavedTaskFiltersKeys.filter('blocked')),
        );
        await tester.pumpAndSettle();

        expect(tasksController.setSelectedTaskStatusesCalls.single, {
          'BLOCKED',
        });
        expect(panel, findsNothing);
        verifyNever(() => mockNavService.tapIndex(any()));

        await unmount(tester);
      });

      testWidgets('tapping All tasks clears to the default and closes the '
          'drawer', (tester) async {
        final mockNavService = MockNavService();
        final tasksController = FakeJournalPageController(
          const JournalPageState(),
        );
        await pumpShell(
          tester,
          mockNavService,
          savedFilters: const [dueToday],
          extraOverrides: [
            ...countOverrides(),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => tasksController),
          ],
        );
        await openDrawer(tester);

        await tester.tap(find.byKey(SidebarSavedTaskFiltersKeys.allTasks));
        await tester.pumpAndSettle();

        expect(tasksController.applyBatchFilterUpdateCalled, 1);
        expect(panel, findsNothing);

        await unmount(tester);
      });
    });

    group('activity', () {
      testWidgets('shows the activity summary above Settings, as on desktop', (
        tester,
      ) async {
        final mockNavService = MockNavService();
        await pumpShell(
          tester,
          mockNavService,
          runningTimer: _runningTimerEntry,
          extraOverrides: [
            ongoingWakeRecordsProvider.overrideWith(
              (ref) async => [
                OngoingWakeRecord(
                  agentId: 'agent-1',
                  title: 'Penguin planner',
                  startedAt: DateTime(2024, 3, 15, 10),
                ),
              ],
            ),
            pendingWakeRecordsProvider.overrideWith((ref) async => const []),
          ],
        );
        await openDrawer(tester);

        final summary = find.descendant(
          of: panel,
          matching: find.byKey(SidebarActivitySummaryKeys.root),
        );
        expect(summary, findsOneWidget);
        expect(
          find.descendant(
            of: panel,
            matching: find.byKey(SidebarActivitySummaryKeys.timer),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: panel,
            matching: find.byKey(SidebarActivitySummaryKeys.agents),
          ),
          findsOneWidget,
        );
        expect(
          tester.getRect(summary).bottom,
          lessThan(tester.getRect(_sidebarText('Settings')).top),
        );

        await unmount(tester);
      });
    });

    group('a route change', () {
      testWidgets('closes an open drawer — how rows that navigate on their '
          'own, like the running timer or an agent wake, get it out of the '
          'way', (tester) async {
        final mockNavService = MockNavService();
        await pumpShell(tester, mockNavService);
        await openDrawer(tester);
        expect(panel, findsOneWidget);

        mockNavService.settingsDelegate.beamToNamed('/settings/agents');
        await tester.pumpAndSettle();

        expect(panel, findsNothing);
        final drawer = ProviderScope.containerOf(
          tester.element(find.byType(AppScreen)),
        ).read(mobileNavigationDrawerControllerProvider);
        expect(drawer.isOpen, isFalse);

        await unmount(tester);
      });

      testWidgets('leaves a closed drawer closed', (tester) async {
        final mockNavService = MockNavService();
        await pumpShell(tester, mockNavService);
        final drawer = ProviderScope.containerOf(
          tester.element(find.byType(AppScreen)),
        ).read(mobileNavigationDrawerControllerProvider);
        var notifications = 0;
        drawer.addListener(() => notifications++);

        mockNavService.tasksDelegate.beamToNamed('/tasks/some-task');
        await tester.pumpAndSettle();

        expect(drawer.isOpen, isFalse);
        expect(notifications, 0);
        expect(panel, findsNothing);

        await unmount(tester);
      });
    });
  });

  group('AppScreen desktop banner lane', () {
    testWidgets(
      'the goal banner spans the full width above the sidebar and pushes it '
      'down',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        final nudge = NudgeEntityView.of(
          AgentDomainEntity.goalNudge(
            id: 'goal-banner',
            agentId: 'goal-walk',
            status: NudgeStatus.active,
            brief: const NudgeBrief(
              headline: 'One more walk keeps the week moving.',
              tone: NudgeTone.nudge,
              animation: NudgeBannerAnimation.steady,
            ),
            briefDigest: 'goal-banner',
            createdAt: DateTime.utc(2026, 8, 11),
            updatedAt: DateTime.utc(2026, 8, 11),
            vectorClock: null,
          ),
        )!;
        final entry = (
          nudge: nudge,
          subjectTitle: 'Walk',
          kind: NudgeBannerKind.goal,
          tapRoute: '/goals/details/goal-walk',
        );

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
          extraOverrides: [
            nudgeBannerSourcesProvider.overrideWithValue([
              activeGoalNudgesProvider,
            ]),
            activeGoalNudgesProvider.overrideWith((ref) async => [entry]),
            nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          ],
        );

        expect(find.text(nudge.brief.headline), findsOneWidget);

        // Settle the dock's enter animation first; a mid-transition dock has
        // zero height, which would satisfy the displacement check below
        // without proving anything.
        await tester.pump(const Duration(milliseconds: 400));

        final dockRect = tester.getRect(find.byType(NudgeBannerDock));
        final sidebarRect = tester.getRect(
          find.byType(DesktopNavigationSidebar),
        );

        // Full width, at the very top: the banner is above the sidebar,
        // not beside it inside the content region.
        expect(dockRect.top, 0);
        expect(dockRect.left, 0);
        expect(dockRect.height, greaterThan(0));
        expect(dockRect.width, _desktopViewportSize.width);

        // And it DISPLACES the sidebar rather than overlaying it.
        expect(
          sidebarRect.top,
          greaterThanOrEqualTo(dockRect.bottom),
          reason: 'the sidebar must start below the banner',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen phone banner lane', () {
    testWidgets(
      'the banner strip sits below the status bar while it speaks, and is '
      'gone — never slid up under the status bar — the moment it stops',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);
        const statusBar = 47.0;
        tester.view.padding = const FakeViewPadding(top: statusBar);
        tester.view.viewPadding = const FakeViewPadding(top: statusBar);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewPadding);

        final nudge = NudgeEntityView.of(
          AgentDomainEntity.goalNudge(
            id: 'goal-banner',
            agentId: 'goal-walk',
            status: NudgeStatus.active,
            brief: const NudgeBrief(
              headline: 'One more walk keeps the week moving.',
              tone: NudgeTone.nudge,
              animation: NudgeBannerAnimation.steady,
            ),
            briefDigest: 'goal-banner',
            createdAt: DateTime.utc(2026, 8, 11),
            updatedAt: DateTime.utc(2026, 8, 11),
            vectorClock: null,
          ),
        )!;

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          extraOverrides: [
            nudgeBannerSourcesProvider.overrideWithValue([
              activeGoalNudgesProvider,
            ]),
            activeGoalNudgesProvider.overrideWith(
              (ref) async => [
                (
                  nudge: nudge,
                  subjectTitle: 'Walk',
                  kind: NudgeBannerKind.goal,
                  tapRoute: '/goals/details/goal-walk',
                ),
              ],
            ),
            nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          ],
        );
        await tester.pump(const Duration(milliseconds: 400));

        final frame = find.byKey(const ValueKey('nudge-banner-dock-frame'));
        final frameRect = tester.getRect(frame);
        expect(frameRect.top, statusBar);
        // Chrome, not a card: edge to edge, one tap-target row tall.
        expect(frameRect.left, 0);
        expect(frameRect.width, _phoneViewportSize.width);
        expect(
          tester.getRect(find.byType(NudgeBannerDock)).height,
          lessThan(60),
        );
        // The lane paints the page level behind the band and the inset
        // above it, so neither shows whatever lies under the shell.
        final laneSurface = tester.widget<ColoredBox>(
          find
              .ancestor(
                of: find.byType(NudgeBannerDock),
                matching: find.byType(ColoredBox),
              )
              .first,
        );
        expect(
          laneSurface.color,
          tester
              .element(find.byType(NudgeBannerDock))
              .designTokens
              .colors
              .background
              .level01,
        );

        // The last banner is snoozed on this device.
        ProviderScope.containerOf(
              tester.element(find.byType(NudgeBannerDock)),
            )
            .read(locallySnoozedNudgeDeadlinesProvider.notifier)
            .add('goal-banner', nudge.activationCount, DateTime(2100));
        await tester.pump();
        // The lane hands the inset back to the page at once, so a strip
        // still on screen mid-collapse would now be under the status bar.
        await tester.pump(const Duration(milliseconds: 50));
        expect(frame, findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen banner lane on detail pages', () {
    final nudge = NudgeEntityView.of(
      AgentDomainEntity.goalNudge(
        id: 'goal-banner',
        agentId: 'goal-walk',
        status: NudgeStatus.active,
        brief: const NudgeBrief(
          headline: 'One more walk keeps the week moving.',
          tone: NudgeTone.nudge,
          animation: NudgeBannerAnimation.steady,
        ),
        briefDigest: 'goal-banner',
        createdAt: DateTime.utc(2026, 8, 11),
        updatedAt: DateTime.utc(2026, 8, 11),
        vectorClock: null,
      ),
    )!;

    Future<BeamerDelegate> delegateAt(
      String path,
      BeamLocation<RouteInformationSerializable<dynamic>> Function(
        RouteInformation,
      )
      locationOf,
    ) async {
      final delegate = BeamerDelegate(
        setBrowserTabTitle: false,
        initialPath: path,
        locationBuilder: (routeInformation, _) => locationOf(routeInformation),
      );
      addTearDown(delegate.dispose);
      await delegate.setNewRoutePath(
        RouteInformation(uri: Uri.parse(path)),
      );
      return delegate;
    }

    for (final (window, size) in [
      ('phone', _phoneViewportSize),
      ('desktop', _desktopViewportSize),
    ]) {
      for (final (tab, index, list, detail) in [
        ('tasks', 0, '/tasks', '/tasks/7f9c2f50-6b1e-4a34-9a51-0d6c1d1b2e01'),
        ('people', 1, '/people', '/people/anna'),
        ('habits', 1, '/habits', '/habits/edit/walk'),
      ]) {
        testWidgets('on a $window, a reminder shows over the $tab list and '
            'not over a detail page', (tester) async {
          final navService = MockNavService()
            ..relationshipsPageEnabled = tab == 'people';
          final delegate = await delegateAt(
            list,
            switch (tab) {
              'tasks' => _TestTasksLocation.new,
              'people' => _TestRelationshipsLocation.new,
              _ => _TestHabitsLocation.new,
            },
          );
          final indexController = StreamController<int>.broadcast();
          addTearDown(indexController.close);
          await _stubNavService(
            navService,
            indexStream: indexController.stream,
            isProjectsEnabled: () => false,
            isDailyOsEnabled: () => false,
            isHabitsEnabled: () => tab == 'habits',
            isDashboardsEnabled: () => false,
            tasksDelegate: tab == 'tasks' ? delegate : null,
            relationshipsDelegate: tab == 'people' ? delegate : null,
            habitsDelegate: tab == 'habits' ? delegate : null,
          );
          await _registerAppScreenGetIt(navService);
          addTearDown(tearDownTestGetIt);
          await _pumpAppScreen(
            tester,
            navService: navService,
            viewportSize: size,
            extraOverrides: [
              nudgeBannerSourcesProvider.overrideWithValue([
                activeGoalNudgesProvider,
              ]),
              activeGoalNudgesProvider.overrideWith(
                (ref) async => [
                  (
                    nudge: nudge,
                    subjectTitle: 'Walk',
                    // The one kind every tab's list shows.
                    kind: NudgeBannerKind.relationship,
                    tapRoute: '/goals/details/goal-walk',
                  ),
                ],
              ),
              nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
            ],
          );
          indexController.add(index);
          await tester.pump();
          // The dock mounts, then its banners load.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          final banner = find.text('One more walk keeps the week moving.');
          expect(banner, findsOneWidget);

          delegate.beamToNamed(detail);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(banner, findsNothing);
          expect(find.byType(NudgeBannerDock), findsNothing);

          // Back on the list, the same reminder speaks again.
          delegate.beamToNamed(list);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(banner, findsOneWidget);

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        });
      }
    }
  });

  group('AppScreen desktop sidebar toggle-collapsed', () {
    testWidgets(
      'tapping toggle-collapsed button calls toggleSidebarCollapsed',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        var toggleCount = 0;
        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
          extraOverrides: [
            paneWidthControllerProvider.overrideWith(
              () => _SpyPaneWidthController(onToggle: () => toggleCount++),
            ),
          ],
        );

        // The sidebar toggle tile has the key `desktopSidebarToggleKey`.
        final toggleFinder = find.byKey(desktopSidebarToggleKey);
        expect(toggleFinder, findsOneWidget);
        await tester.tap(toggleFinder);
        await tester.pump();

        expect(toggleCount, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen desktop sidebar ResizableDivider drag', () {
    testWidgets('dragging the divider calls updateSidebarWidth', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);

      final deltas = <double>[];
      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
        extraOverrides: [
          paneWidthControllerProvider.overrideWith(
            () => _SpyPaneWidthController(onDrag: deltas.add),
          ),
        ],
      );

      // One divider on a fresh desktop shell: the sidebar's. The docked
      // day-view column starts hidden as a rail, which carries none.
      final divider = find.byType(ResizableDivider);
      expect(divider, findsOneWidget);

      // Perform a horizontal drag on the divider.
      await tester.drag(divider, const Offset(30, 0));
      await tester.pump();

      // At least one delta was reported to updateSidebarWidth.
      expect(deltas, isNotEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('AppScreen docked day-view column', () {
    Future<MockNavService> stubbedNavService({
      bool dailyOsEnabled = true,
      int activeIndex = 0,
    }) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(activeIndex),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => dailyOsEnabled,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);
      return mockNavService;
    }

    testWidgets(
      'starts hidden as a rail on a wide desktop window on the Tasks tab',
      (tester) async {
        final mockNavService = await stubbedNavService();
        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
        );

        // Opt-in: the column is a rail until the user brings it up.
        expect(find.byType(DayViewSidePanel), findsNothing);
        expect(find.byType(DayViewSidePanelRail), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'task chat temporarily hides the mounted day panel and restores it on close',
      (tester) async {
        final nav = await stubbedNavService();
        final stack = ValueNotifier<List<String>>(['task-42']);
        addTearDown(stack.dispose);
        when(() => nav.desktopTaskDetailStack).thenReturn(stack);
        await _pumpAppScreen(
          tester,
          navService: nav,
          viewportSize: _desktopViewportSize,
          extraOverrides: [queryChatEnabledProvider.overrideWithValue(true)],
        );
        await tester.tap(find.byKey(const Key('day_view_panel_show_button')));
        await tester.pump();
        final panel = tester.element(find.byType(DayViewSidePanel));
        final container = ProviderScope.containerOf(
          tester.element(find.byType(AppScreen)),
        );
        final widths = container.read(paneWidthControllerProvider);
        const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-42');
        container.read(queryPaneOpenProvider(scope).notifier).open = true;
        await tester.pump();
        expect(find.byType(DayViewSidePanel), findsNothing);
        expect(
          tester.element(find.byType(DayViewSidePanel, skipOffstage: false)),
          same(panel),
        );
        expect(container.read(paneWidthControllerProvider), widths);
        container.read(queryPaneOpenProvider(scope).notifier).open = false;
        await tester.pump();
        expect(tester.element(find.byType(DayViewSidePanel)), same(panel));
        expect(container.read(paneWidthControllerProvider), widths);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'a document review on screen hides the mounted day panel, and it comes '
      'back when the document closes',
      (tester) async {
        final nav = await stubbedNavService();
        final stack = ValueNotifier<List<String>>(['task-42']);
        final document = ValueNotifier<({String taskId, String documentId})?>(
          null,
        );
        addTearDown(stack.dispose);
        addTearDown(document.dispose);
        when(() => nav.desktopTaskDetailStack).thenReturn(stack);
        when(() => nav.desktopTaskDocument).thenReturn(document);
        await _pumpAppScreen(
          tester,
          navService: nav,
          viewportSize: _desktopViewportSize,
        );
        await tester.tap(find.byKey(const Key('day_view_panel_show_button')));
        await tester.pump();
        final panel = tester.element(find.byType(DayViewSidePanel));
        final container = ProviderScope.containerOf(
          tester.element(find.byType(AppScreen)),
        );
        final widths = container.read(paneWidthControllerProvider);
        document.value = (taskId: 'task-42', documentId: 'doc-1');
        final review =
            container.read(
              documentReviewOpenProvider('task-42').notifier,
            )..open((
              taskId: 'task-42',
              documentId: 'doc-1',
              versionId: 'version-2',
            ));
        await tester.pump();
        expect(find.byType(DayViewSidePanel), findsNothing);
        expect(
          tester.element(find.byType(DayViewSidePanel, skipOffstage: false)),
          same(panel),
        );
        expect(container.read(paneWidthControllerProvider), widths);

        // Back on the task, the review left open behind the document.
        document.value = null;
        await tester.pump();
        expect(tester.element(find.byType(DayViewSidePanel)), same(panel));

        document.value = (taskId: 'task-42', documentId: 'doc-1');
        await tester.pump();
        expect(find.byType(DayViewSidePanel), findsNothing);

        // The document it was of now stands beside its task, and the day
        // column makes way for that too, until it closes.
        review.close();
        await tester.pump();
        expect(find.byType(DayViewSidePanel), findsNothing);
        document.value = null;
        await tester.pump();
        expect(tester.element(find.byType(DayViewSidePanel)), same(panel));
        expect(container.read(paneWidthControllerProvider), widths);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'stays beside a document that covers its task, on a window that could '
      'not hold the two side by side',
      (tester) async {
        final nav = await stubbedNavService();
        final stack = ValueNotifier<List<String>>(['task-42']);
        final document = ValueNotifier<({String taskId, String documentId})?>(
          (taskId: 'task-42', documentId: 'doc-1'),
        );
        addTearDown(stack.dispose);
        addTearDown(document.dispose);
        when(() => nav.desktopTaskDetailStack).thenReturn(stack);
        when(() => nav.desktopTaskDocument).thenReturn(document);
        await _pumpAppScreen(
          tester,
          navService: nav,
          // 1210 less the sidebar's 256 and its divider's 3 is 951, under
          // the 963 a task and its document need.
          viewportSize: const Size(1210, 800),
        );

        expect(find.byType(DayViewSidePanelRail), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('is absent on tabs other than Tasks', (tester) async {
      // Index 1 is the Daily OS (calendar) tab with the flag enabled — the
      // column belongs beside the tasks list only, and would be redundant
      // next to the Daily OS surface itself.
      final mockNavService = await stubbedNavService(activeIndex: 1);
      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      expect(find.byType(DayViewSidePanel), findsNothing);
      expect(find.byType(DayViewSidePanelRail), findsNothing);
      expect(find.byType(ResizableDivider), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'the calendar toggle brings the column up from the rail and hides it '
      'again',
      (tester) async {
        final mockNavService = await stubbedNavService();
        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
        );

        await tester.tap(
          find.byKey(const Key('day_view_panel_show_button')),
        );
        await tester.pump();

        expect(find.byType(DayViewSidePanel), findsOneWidget);
        expect(find.byType(DayViewSidePanelRail), findsNothing);

        await tester.tap(
          find.byKey(const Key('day_view_panel_hide_button')),
        );
        await tester.pump();

        expect(find.byType(DayViewSidePanel), findsNothing);
        expect(find.byType(DayViewSidePanelRail), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('is absent when the Daily OS feature flag is off', (
      tester,
    ) async {
      final mockNavService = await stubbedNavService(dailyOsEnabled: false);
      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );

      expect(find.byType(DayViewSidePanel), findsNothing);
      expect(find.byType(DayViewSidePanelRail), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'is absent on a desktop window too narrow to host a third column',
      (tester) async {
        final mockNavService = await stubbedNavService();
        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          // Desktop layout (>= 960) but below kDayViewPanelMinWindowWidth.
          viewportSize: const Size(1100, 800),
        );

        expect(find.byType(DayViewSidePanel), findsNothing);
        expect(find.byType(DayViewSidePanelRail), findsNothing);
        // The sidebar's divider is still the only one.
        expect(find.byType(ResizableDivider), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('dragging its divider resizes the day-view column', (
      tester,
    ) async {
      final mockNavService = await stubbedNavService();
      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
      );
      await tester.tap(find.byKey(const Key('day_view_panel_show_button')));
      await tester.pump();

      final panelFinder = find.byType(DayViewSidePanel);
      final widthBefore = tester.getSize(panelFinder).width;

      // The panel's divider is the second one in the Row; dragging it left
      // grows the panel (the divider sits on the panel's leading edge).
      await tester.drag(
        find.byType(ResizableDivider).last,
        const Offset(-40, 0),
      );
      await tester.pump();

      final widthAfter = tester.getSize(panelFinder).width;
      expect(widthAfter, greaterThan(widthBefore));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('AppScreen provider listener error branches', () {
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = const Size(800, 1200)
        ..devicePixelRatio = 1.0;
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    });

    testWidgets(
      'outboxLoginGateStreamProvider error arm logs via DomainLogger once '
      'retries are exhausted',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        // Emit a Stream.error so the `error:` arm of the outboxLoginGate listener fires.
        final outboxController = StreamController<void>.broadcast();
        addTearDown(outboxController.close);

        final mockOutboxService = MockOutboxService();
        when(
          () => mockOutboxService.notLoggedInGateStream,
        ).thenAnswer((_) => outboxController.stream);

        final routerDelegate = BeamerDelegate(
          setBrowserTabTitle: false,
          locationBuilder: (routeInformation, _) =>
              _AppScreenLocation(routeInformation),
        );
        addTearDown(routerDelegate.dispose);
        await routerDelegate.setNewRoutePath(
          RouteInformation(uri: Uri.parse('/')),
        );

        _useViewport(tester, _phoneViewportSize);

        final mockMatrix = MockMatrixService();
        when(
          () => mockMatrix.incomingVerificationRequests,
        ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
        when(
          () => mockMatrix.incomingVerifications,
        ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
        when(
          () => mockMatrix.outgoingVerifications,
        ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());

        final mockJournalDb = MockJournalDb();

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              matrixServiceProvider.overrideWithValue(mockMatrix),
              loginStateStreamProvider.overrideWith(
                (ref) => Stream<SyncLoginState>.value(SyncLoginState.loggedIn),
              ),
              outboxServiceProvider.overrideWithValue(mockOutboxService),
              // Override outboxLoginGateStreamProvider directly to emit an error.
              outboxLoginGateStreamProvider.overrideWith(
                (ref) => Stream<void>.error(
                  Exception('test-outbox-error'),
                  StackTrace.empty,
                ),
              ),
              journalDbProvider.overrideWithValue(mockJournalDb),
              audioRecorderControllerProvider.overrideWith(
                () => StubAudioRecorderController(
                  AudioRecorderState(
                    status: AudioRecorderStatus.stopped,
                    progress: Duration.zero,
                    dBFS: -160,
                    inlineHostVisible: false,
                  ),
                ),
              ),
              shouldAutoShowWhatsNewProvider.overrideWith(
                (ref) async => false,
              ),
              shouldAutoShowOnboardingProvider.overrideWith(
                (ref) async => false,
              ),
              savedTaskFiltersControllerProvider.overrideWith(
                () => _StubSavedTaskFiltersController(const []),
              ),
              currentSavedTaskFilterIdProvider.overrideWith((ref) => null),
              tasksFilterHasUnsavedClausesProvider.overrideWith((ref) => false),
              // These tests wait out a minute of retries, past the first
              // new-model check, which nothing here is set up to run.
              modelWatchSchedulerProvider.overrideWithValue(null),
            ]),
            child: MaterialApp.router(
              builder: LegacyMaterialBridge.builder,
              theme: withOverrides(ThemeData.dark(useMaterial3: true)),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              routerDelegate: routerDelegate,
              routeInformationParser: BeamerParser(),
              backButtonDispatcher: BeamerBackButtonDispatcher(
                delegate: routerDelegate,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // AppScreen should still render its navigation despite the error.
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);

        // Riverpod retries a failing provider (reporting AsyncLoading) before
        // settling on AsyncError, so the error arm only runs once the retry
        // budget is spent.
        DevLogger.clear();
        await tester.pump(const Duration(minutes: 1));
        expect(
          DevLogger.capturedLogs,
          contains(
            allOf(contains('EXCEPTION'), contains('notLoggedInGateStream')),
          ),
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'shouldAutoShowWhatsNewProvider error arm logs the failure and does '
      'not crash AppScreen',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        // Build the widget directly so we can set shouldAutoShowWhatsNewProvider
        // to throw — _pumpAppScreen already overrides this provider and Riverpod
        // disallows double-overrides in the same container.
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          shouldAutoShowWhatsNew: (ref) async =>
              throw Exception('whats-new-error'),
        );

        // The error arm just logs; AppScreen continues rendering normally.
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);

        // The error arm runs only after Riverpod's automatic retries give up.
        DevLogger.clear();
        await tester.pump(const Duration(minutes: 1));
        expect(
          DevLogger.capturedLogs,
          contains(
            allOf(contains('EXCEPTION'), contains('shouldAutoShowWhatsNew')),
          ),
        );
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'shouldAutoShowOnboardingProvider error arm does not crash AppScreen',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          shouldAutoShowOnboarding: (ref) async =>
              throw Exception('onboarding-trigger-error'),
        );

        // The error arm just logs; AppScreen continues rendering normally.
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'whatsNewControllerProvider unseen→seen transition invalidates '
      'shouldAutoShowOnboardingProvider',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        // Same transition as above, but tracking
        // `shouldAutoShowOnboardingProvider` rebuilds instead -- the two
        // invalidations fire from the same whatsNew listener branch.
        var onboardingBuildCount = 0;
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _UnseenToSeenWhatsNewController.new,
          shouldAutoShowOnboarding: (ref) async {
            onboardingBuildCount++;
            return false;
          },
        );

        await tester.pump();
        final buildsBeforeTransition = onboardingBuildCount;

        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        expect(find.byType(MobileNavigationLauncher), findsOneWidget);
        expect(
          onboardingBuildCount,
          greaterThan(buildsBeforeTransition),
          reason:
              'shouldAutoShowOnboardingProvider should rebuild after the '
              'unseen -> seen transition invalidates it',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen listener happy-path side effects', () {
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = const Size(800, 1200)
        ..devicePixelRatio = 1.0;
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    });

    testWidgets(
      "shouldAutoShowWhatsNew data(true) shows the What's New modal",
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        // shouldAutoShowWhatsNew resolves to true → the post-frame callback in
        // AppScreen invokes WhatsNewModal.show. whatsNewController reports no
        // unseen content, so WhatsNewModal.show takes its empty-modal branch
        // ("You're all caught up!"), which is enough to prove the listener's
        // data(true) arm ran and opened the modal.
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          shouldAutoShowWhatsNew: (ref) async => true,
          whatsNewOverride: _EmptyWhatsNewController.new,
        );

        // Let the post-frame callback fire and the modal route animate in.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text("You're all caught up!"), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'shouldAutoShowOnboarding data(true) shows the FTUE welcome and '
      'records the show via recordShown',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        var recordShownCount = 0;
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _StableUnseenWhatsNewController.new,
          shouldAutoShowOnboarding: (ref) async => true,
          onboardingWelcomeCadenceOverride: () =>
              _CountingOnboardingWelcomeCadence(
                onRecordShown: () => recordShownCount++,
              ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 800));

        expect(find.text('Get started with one key'), findsOneWidget);
        expect(
          recordShownCount,
          1,
          reason:
              '_showOnboardingWelcome must record the show before opening '
              'the welcome',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'shouldAutoShowDailyOsOnboarding data(true) arms the walkthrough and '
      'defers the show count until the spotlight is visible',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          // The selected destination is already the Daily OS tab, so this
          // isolates session arming from navigation behavior.
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        var recordShownCount = 0;
        final sessionController = _CountingDailyOsOnboardingSessionController();
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _StableUnseenWhatsNewController.new,
          shouldAutoShowDailyOsOnboarding: (ref) async => true,
          dailyOsOnboardingCadenceOverride: () =>
              _CountingDailyOsOnboardingCadence(
                onRecordShown: () => recordShownCount++,
              ),
          extraOverrides: [
            dailyOsOnboardingSessionControllerProvider.overrideWith(
              () => sessionController,
            ),
          ],
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 800));

        expect(sessionController.startCount, 1);
        expect(
          recordShownCount,
          0,
          reason:
              'arming alone must not count a walkthrough the user never saw',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'arming the Daily OS walkthrough from another tab switches to the '
      'Daily OS tab first',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        // On Tasks (0), not on the Daily OS tab (calendarIndex == 1).
        when(() => mockNavService.index).thenReturn(0);
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        final sessionController = _CountingDailyOsOnboardingSessionController();
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _StableUnseenWhatsNewController.new,
          shouldAutoShowDailyOsOnboarding: (ref) async => true,
          dailyOsOnboardingCadenceOverride:
              _CountingDailyOsOnboardingCadence.new,
          extraOverrides: [
            dailyOsOnboardingSessionControllerProvider.overrideWith(
              () => sessionController,
            ),
          ],
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        verify(() => mockNavService.tapIndex(1)).called(1);
        expect(sessionController.startCount, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'a failure while arming the Daily OS walkthrough is logged instead of '
      'escaping as an unhandled error',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        DevLogger.clear();
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _StableUnseenWhatsNewController.new,
          shouldAutoShowDailyOsOnboarding: (ref) async => true,
          dailyOsOnboardingCadenceOverride:
              _CountingDailyOsOnboardingCadence.new,
          extraOverrides: [
            dailyOsOnboardingSessionControllerProvider.overrideWith(
              _ThrowingDailyOsOnboardingSessionController.new,
            ),
          ],
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(
          DevLogger.capturedLogs,
          contains(
            allOf(contains('EXCEPTION'), contains('showDailyOsOnboarding')),
          ),
        );
        expect(find.byType(MobileNavigationLauncher), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'an eligibility that lapses before the frame does not arm the '
      'walkthrough, and a later eligible emission still can',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        final sessionController = _CountingDailyOsOnboardingSessionController();
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _StableUnseenWhatsNewController.new,
          shouldAutoShowDailyOsOnboarding: (ref) async =>
              ref.watch(_dailyOsEligibleProvider),
          dailyOsOnboardingCadenceOverride:
              _CountingDailyOsOnboardingCadence.new,
          extraOverrides: [
            dailyOsOnboardingSessionControllerProvider.overrideWith(
              () => sessionController,
            ),
          ],
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(sessionController.startCount, 0);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(AppScreen)),
        );
        // A plan sync lands between the eligible emission and the frame
        // that would arm the walkthrough: the first eligible emission flips
        // eligibility straight back off.
        var lapsed = false;
        final lapse = container.listen(
          shouldAutoShowDailyOsOnboardingProvider,
          (_, next) {
            if (!lapsed && next.value == true) {
              lapsed = true;
              container.read(_dailyOsEligibleProvider.notifier).eligible =
                  false;
            }
          },
        );
        addTearDown(lapse.close);

        container.read(_dailyOsEligibleProvider.notifier).eligible = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(lapsed, isTrue);
        expect(
          sessionController.startCount,
          0,
          reason: 'the presentation-time re-read must see the lapsed gate',
        );

        // The stale attempt released the once-per-lifetime guard, so the
        // next eligible emission arms the walkthrough.
        container.read(_dailyOsEligibleProvider.notifier).eligible = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(sessionController.startCount, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'connecting a provider in the FTUE welcome retires it for good once '
      'the welcome closes',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        final aiRepo = MockAiConfigRepository();
        when(() => aiRepo.saveConfig(any())).thenAnswer((_) async {});
        when(() => aiRepo.restoreConfig(any())).thenAnswer((_) async {});
        var markCompletedCount = 0;
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _StableUnseenWhatsNewController.new,
          shouldAutoShowOnboarding: (ref) async => true,
          onboardingWelcomeCadenceOverride: () =>
              _CountingOnboardingWelcomeCadence(
                onMarkCompleted: () => markCompletedCount++,
              ),
          extraOverrides: [
            ai_config.aiConfigRepositoryProvider.overrideWithValue(aiRepo),
            // The welcome's connect step creates no category of its own.
            categoryRepositoryProvider.overrideWithValue(
              MockCategoryRepository(),
            ),
            connectionVerifierClientProvider.overrideWith(
              (ref) =>
                  () => MockClient((_) async => http.Response('', 200)),
            ),
            connectionProbeRegistryProvider.overrideWith(
              (ref) => {
                InferenceProviderType.ollama: _VerifiedConnectionProbe(),
              },
            ),
          ],
        );

        Future<void> step() async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 800));
        }

        await step();
        await tester.tap(find.text('Get started with one key'));
        await step();
        await tester.tap(find.text('Other providers'));
        await step();
        await tester.ensureVisible(find.text('Ollama'));
        await step();
        // A card chooses the provider; the main button goes on with it.
        await tester.tap(find.text('Ollama'));
        await step();
        await tester.ensureVisible(find.text('Continue with Ollama'));
        await tester.tap(find.text('Continue with Ollama'));
        await step();
        // The reachability probe holds its "checking" state for a moment.
        await tester.pump(const Duration(milliseconds: 1100));
        await step();
        await tester.ensureVisible(find.text('Continue with Ollama'));
        await tester.tap(find.text('Continue with Ollama'));
        await step();
        expect(find.text('Where should your AI work?'), findsOneWidget);
        expect(markCompletedCount, 0, reason: 'still open on the areas');

        // Close the welcome from the areas, the step the key leads to.
        await tester.tap(find.byIcon(LottiIcons.close));
        await step();

        expect(find.text('Where should your AI work?'), findsNothing);
        expect(markCompletedCount, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'FTUE welcome skip closes the welcome without marking it completed '
      '(so the shown-count/window grace period is preserved)',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        var markCompletedCount = 0;
        await _pumpAppScreenCustomProviders(
          tester,
          navService: mockNavService,
          whatsNewOverride: _StableUnseenWhatsNewController.new,
          shouldAutoShowOnboarding: (ref) async => true,
          onboardingWelcomeCadenceOverride: () =>
              _CountingOnboardingWelcomeCadence(
                onMarkCompleted: () => markCompletedCount++,
              ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 800));
        expect(find.text('Get started with one key'), findsOneWidget);

        // Skip out of the welcome without connecting — the welcome's own
        // close button (the `onDismiss` path).
        await tester.tap(find.byIcon(LottiIcons.close));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();

        // The welcome is gone...
        expect(find.text('Get started with one key'), findsNothing);
        // ...but skipping must NOT retire it: only connecting a provider marks
        // it completed, so a plain skip keeps the grace period open.
        expect(markCompletedCount, 0);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('AppScreen desktop sidebar activity summary', () {
    testWidgets(
      'consolidates timer, recording, and agents into one persistent surface',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(
          mockNavService,
          runningTimer: _runningTimerEntry,
        );
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
          extraOverrides: [
            ongoingWakeRecordsProvider.overrideWith(
              (ref) async => [
                OngoingWakeRecord(
                  agentId: 'agent-1',
                  title: 'Running wake',
                  startedAt: DateTime(2024, 3, 15, 10),
                ),
              ],
            ),
            pendingWakeRecordsProvider.overrideWith((ref) async => const []),
          ],
          audioRecorderState: AudioRecorderState(
            status: AudioRecorderStatus.recording,
            progress: const Duration(seconds: 8),
            dBFS: -40,
            inlineHostVisible: false,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.byKey(SidebarActivitySummaryKeys.root),
          findsOneWidget,
        );
        expect(
          find.byKey(SidebarActivitySummaryKeys.timer),
          findsOneWidget,
        );
        expect(
          find.byKey(SidebarActivitySummaryKeys.agents),
          findsOneWidget,
        );
        // With the sidebar open the take is one of the summary's
        // activities, and no strip draws it at the foot of the content
        // column.
        expect(
          find.byKey(SidebarActivitySummaryKeys.audio),
          _isFlatpakTestHost() ? findsNothing : findsOneWidget,
        );
        expect(find.byType(RecordingStrip), findsNothing);
        expect(find.byType(SidebarTimerSection), findsNothing);
        expect(find.byType(SidebarWakeQueue), findsNothing);

        await tester.tap(find.byKey(SidebarActivitySummaryKeys.header));
        await tester.pump(SidebarTimerSection.animationDuration);
        expect(find.byKey(SidebarActivitySummaryKeys.details), findsOneWidget);
        expect(
          find.byType(SidebarAudioRecordingSection),
          _isFlatpakTestHost() ? findsNothing : findsOneWidget,
        );
        expect(find.byType(SidebarTimerSection), findsOneWidget);
        expect(find.byType(SidebarWakeQueue), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'with the sidebar collapsed, the take falls back to the strip at the '
      'foot of the content column',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
          audioRecorderState: AudioRecorderState(
            status: AudioRecorderStatus.recording,
            progress: const Duration(seconds: 8),
            dBFS: -40,
            inlineHostVisible: false,
          ),
        );
        await tester.pump(RecordingStripLayer.motion);
        expect(find.byType(RecordingStrip), findsNothing);

        await tester.tap(find.byKey(desktopSidebarToggleKey));
        await tester.pump();
        await tester.pump(RecordingStripLayer.motion);

        expect(
          find.byType(RecordingStrip),
          _isFlatpakTestHost() ? findsNothing : findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'always shows the agent metric when agents are the sole activity',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
          extraOverrides: [
            ongoingWakeRecordsProvider.overrideWith(
              (ref) async => [
                OngoingWakeRecord(
                  agentId: 'agent-1',
                  title: 'Running wake',
                  startedAt: DateTime(2024, 3, 15, 10),
                ),
              ],
            ),
            pendingWakeRecordsProvider.overrideWith((ref) async => const []),
          ],
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.byKey(SidebarActivitySummaryKeys.root),
          findsOneWidget,
        );
        expect(
          find.byKey(SidebarActivitySummaryKeys.agents),
          findsOneWidget,
        );
        expect(find.byKey(SidebarActivitySummaryKeys.timer), findsNothing);

        await tester.tap(find.byKey(SidebarActivitySummaryKeys.header));
        await tester.pump(SidebarTimerSection.animationDuration);
        expect(find.byType(SidebarWakeQueue), findsOneWidget);
        expect(find.text('Running wake'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'collapses the activity surface when every system is idle',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(
          tester,
          navService: mockNavService,
          viewportSize: _desktopViewportSize,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(SidebarActivitySummary), findsOneWidget);
        expect(find.byKey(SidebarActivitySummaryKeys.root), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('MyBeamerApp back button', () {
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = _phoneViewportSize
        ..devicePixelRatio = 1.0;
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    });

    testWidgets('closes an open sidebar drawer before any tab walks back, '
        'even an offstage tab that could', (tester) async {
      // Configured as the app's tab delegates are.
      final projectsDelegate = BeamerDelegate(
        setBrowserTabTitle: false,
        initialPath: '/projects',
        updateParent: false,
        updateFromParent: false,
        locationBuilder: (routeInformation, _) =>
            EmptyTestLocation(routeInformation),
      );
      addTearDown(projectsDelegate.dispose);
      await projectsDelegate.setNewRoutePath(
        RouteInformation(uri: Uri.parse('/projects')),
      );

      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => false,
        isHabitsEnabled: () => false,
        isDashboardsEnabled: () => false,
        projectsDelegate: projectsDelegate,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);
      final activity = UserActivityService();
      addTearDown(activity.dispose);

      await _pumpReadyMyBeamerApp(
        tester,
        app: MyBeamerApp(
          navService: mockNavService,
          userActivityService: activity,
        ),
      );
      await tester.pump();

      // History on the Projects tab while Tasks is on screen: every tab's
      // router hears a back press ahead of the root, offstage or not.
      projectsDelegate.beamToNamed('/projects/penguin-project');
      await tester.pump();
      expect(projectsDelegate.canBeamBack, isTrue);

      await tester.tap(find.byKey(MobileNavigationLauncherKeys.menuButton));
      await tester.pump();
      await tester.pump(
        MotionDurations.medium2 + const Duration(milliseconds: 50),
      );
      expect(find.byKey(MobileNavigationDrawerKeys.panel), findsOneWidget);

      final handled = await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(
        MotionDurations.medium2 + const Duration(milliseconds: 50),
      );

      expect(handled, isTrue);
      expect(find.byKey(MobileNavigationDrawerKeys.panel), findsNothing);
      expect(
        projectsDelegate.configuration.uri.path,
        '/projects/penguin-project',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('MyBeamerApp activity tracking and focus', () {
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = const Size(800, 1200)
        ..devicePixelRatio = 1.0;
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
    });

    testWidgets(
      'pointer events call updateActivity and a tap unfocuses primary focus',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: const Stream<int>.empty(),
          isProjectsEnabled: () => false,
          isDailyOsEnabled: () => false,
          isHabitsEnabled: () => false,
          isDashboardsEnabled: () => false,
        );
        await _registerAppScreenGetIt(mockNavService);
        addTearDown(tearDownTestGetIt);

        final spyActivity = _SpyUserActivityService();
        addTearDown(spyActivity.dispose);

        await _pumpReadyMyBeamerApp(
          tester,
          app: MyBeamerApp(
            navService: mockNavService,
            userActivityService: spyActivity,
          ),
        );

        // The full app tree is up (not the loading shell).
        expect(find.byType(ZoomWrapper), findsOneWidget);
        expect(find.byType(DesktopMenuWrapper), findsOneWidget);

        // A pointer-down on the app surface drives the Listener callbacks.
        final gesture = await tester.startGesture(const Offset(20, 20));
        final afterDown = spyActivity.updateCount;
        expect(afterDown, greaterThan(0));
        await gesture.moveBy(const Offset(5, 5));
        await gesture.up();
        await tester.pump();
        expect(spyActivity.updateCount, greaterThan(afterDown));

        // A scroll wheel signal drives onPointerSignal → updateActivity.
        final beforeSignal = spyActivity.updateCount;
        final pointer = TestPointer(2, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(
          pointer.hover(const Offset(30, 30)),
        );
        await tester.sendEventToBinding(
          pointer.scroll(const Offset(0, 20)),
        );
        await tester.pump();
        expect(spyActivity.updateCount, greaterThan(beforeSignal));

        // Trackpad pan/zoom gestures drive the panZoom* listeners.
        final beforePanZoom = spyActivity.updateCount;
        final trackpad = TestPointer(3, PointerDeviceKind.trackpad);
        await tester.sendEventToBinding(
          trackpad.panZoomStart(const Offset(40, 40)),
        );
        await tester.sendEventToBinding(
          trackpad.panZoomUpdate(const Offset(40, 40), pan: const Offset(5, 5)),
        );
        await tester.sendEventToBinding(trackpad.panZoomEnd());
        await tester.pump();
        expect(spyActivity.updateCount, greaterThan(beforePanZoom + 1));

        // Focus a node inside the app, then tap empty space: the outer
        // GestureDetector.onTap clears the primary focus.
        final node = FocusNode();
        addTearDown(node.dispose);
        final context = tester.element(find.byType(ZoomWrapper));
        FocusScope.of(context).requestFocus(node);
        await tester.pump();
        expect(FocusManager.instance.primaryFocus, node);

        await tester.tapAt(const Offset(20, 20));
        await tester.pump();
        expect(FocusManager.instance.primaryFocus, isNot(node));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('global commands dispatch creation, navigation, and zoom', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      final registeredNavService = MockNavService();
      var dailyOsEnabled = false;
      var projectsEnabled = false;
      var habitsEnabled = false;
      var dashboardsEnabled = false;
      var eventsEnabled = false;
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => projectsEnabled,
        isDailyOsEnabled: () => dailyOsEnabled,
        isHabitsEnabled: () => habitsEnabled,
        isDashboardsEnabled: () => dashboardsEnabled,
        isEventsEnabled: () => eventsEnabled,
      );
      await _stubNavService(
        registeredNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
        isEventsEnabled: () => true,
      );
      const navIndexes = <AppCommandId, int>{
        AppCommandId.navigateTasks: 0,
        AppCommandId.navigateDailyOs: 1,
        AppCommandId.navigateProjects: 2,
        AppCommandId.navigateHabits: 3,
        AppCommandId.navigateDashboards: 4,
        AppCommandId.navigateJournal: 5,
        AppCommandId.navigateEvents: 6,
        AppCommandId.navigateSettings: 7,
      };
      when(() => mockNavService.tasksIndex).thenReturn(0);
      when(() => mockNavService.calendarIndex).thenReturn(1);
      when(() => mockNavService.projectsIndex).thenReturn(2);
      when(() => mockNavService.habitsIndex).thenReturn(3);
      when(() => mockNavService.dashboardsIndex).thenReturn(4);
      when(() => mockNavService.journalIndex).thenReturn(5);
      when(() => mockNavService.eventsIndex).thenReturn(6);
      when(() => mockNavService.settingsIndex).thenReturn(7);
      await _registerAppScreenGetIt(
        mockNavService,
        registeredNavService: registeredNavService,
      );
      addTearDown(tearDownTestGetIt);

      final resolvedLinkedIds = <String?>[];
      final persistence = MockPersistenceLogic();
      when(
        () => persistence.createTaskEntry(
          data: any(named: 'data'),
          entryText: any(named: 'entryText'),
          linkedId: any(named: 'linkedId'),
        ),
      ).thenAnswer((call) async {
        resolvedLinkedIds.add(call.namedArguments[#linkedId] as String?);
        return null;
      });
      var shouldFailScreenshot = false;
      Future<Object?> recordCreation({String? linkedId}) async {
        resolvedLinkedIds.add(linkedId);
        return null;
      }

      Future<Object?> captureScreenshot({String? linkedId}) async {
        if (shouldFailScreenshot) throw StateError('capture failed');
        resolvedLinkedIds.add(linkedId);
        return null;
      }

      final userActivityService = _SpyUserActivityService();
      addTearDown(userActivityService.dispose);

      await _pumpReadyMyBeamerApp(
        tester,
        app: MyBeamerApp(
          navService: mockNavService,
          userActivityService: userActivityService,
          linkedIdResolver: () async => 'linked-entry',
          createTextEntryAction: recordCreation,
          captureScreenshotAction: captureScreenshot,
        ),
        extraOverrides: [
          persistenceLogicProvider.overrideWithValue(persistence),
          projectRepositoryProvider.overrideWithValue(MockProjectRepository()),
          taskAgentServiceProvider.overrideWithValue(MockTaskAgentService()),
        ],
      );

      final commandContext = tester.element(find.byType(ZoomWrapper));
      final commandController = AppCommandControllerProvider.of(
        commandContext,
      );
      final messages = AppLocalizations.of(commandContext)!;

      for (final id in const [
        AppCommandId.navigateDailyOs,
        AppCommandId.navigateProjects,
        AppCommandId.navigateHabits,
        AppCommandId.navigateDashboards,
        AppCommandId.navigateEvents,
      ]) {
        expect(commandController.isAvailable(commandContext, id), isFalse);
      }
      dailyOsEnabled = true;
      projectsEnabled = true;
      habitsEnabled = true;
      dashboardsEnabled = true;
      eventsEnabled = true;

      Future<void> openAndClose(AppCommandId id, String title) async {
        expect(commandController.isAvailable(commandContext, id), isTrue);
        final invocation = commandController.invoke(commandContext, id);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(title), findsWidgets);
        Navigator.of(tester.element(find.text(title).first)).pop();
        await tester.pump();
        expect(await invocation, isTrue);
      }

      await openAndClose(
        AppCommandId.openCommandPalette,
        messages.commandPaletteTitle,
      );
      await openAndClose(
        AppCommandId.openShortcutHelp,
        messages.keyboardShortcutsTitle,
      );

      for (final id in const [
        AppCommandId.createTextEntry,
        AppCommandId.createTask,
        AppCommandId.captureScreenshot,
      ]) {
        expect(await commandController.invoke(commandContext, id), isTrue);
      }
      expect(resolvedLinkedIds, const [
        'linked-entry',
        'linked-entry',
        'linked-entry',
      ]);

      for (final entry in navIndexes.entries) {
        expect(
          await commandController.invoke(commandContext, entry.key),
          isTrue,
        );
        verify(() => mockNavService.tapIndex(entry.value)).called(1);
      }
      verifyNever(() => registeredNavService.tapIndex(any()));

      final container = ProviderScope.containerOf(commandContext);
      expect(container.read(zoomControllerProvider), defaultZoomScale);
      expect(
        await commandController.invoke(commandContext, AppCommandId.zoomIn),
        isTrue,
      );
      expect(container.read(zoomControllerProvider), 1.1);
      expect(
        await commandController.invoke(commandContext, AppCommandId.zoomOut),
        isTrue,
      );
      expect(container.read(zoomControllerProvider), defaultZoomScale);
      container.read(zoomControllerProvider.notifier).zoomIn();
      expect(
        await commandController.invoke(commandContext, AppCommandId.resetZoom),
        isTrue,
      );
      expect(container.read(zoomControllerProvider), defaultZoomScale);

      shouldFailScreenshot = true;
      expect(
        await commandController.invoke(
          commandContext,
          AppCommandId.captureScreenshot,
        ),
        isFalse,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('the palette finds a task by title and opens it by id', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      await _stubNavService(
        mockNavService,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
        isEventsEnabled: () => true,
      );
      await _registerAppScreenGetIt(mockNavService);
      addTearDown(tearDownTestGetIt);
      final journalDb = getIt<JournalDb>() as MockJournalDb;
      when(
        () => journalDb.getConfigFlag(privateFlag),
      ).thenAnswer((_) async => false);
      final fts = MockFts5Db();
      when(
        () => fts.searchTitles(
          any(),
          types: any(named: 'types'),
          categoryIds: any(named: 'categoryIds'),
          includePrivate: any(named: 'includePrivate'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const [
          TitleMatch(
            entityId: 'task-1',
            type: 'Task',
            title: 'Feed the chicks',
          ),
        ],
      );
      final userActivityService = _SpyUserActivityService();
      addTearDown(userActivityService.dispose);

      await _pumpReadyMyBeamerApp(
        tester,
        app: MyBeamerApp(
          navService: mockNavService,
          userActivityService: userActivityService,
        ),
        extraOverrides: [fts5DbProvider.overrideWithValue(() => fts)],
      );
      final commandContext = tester.element(find.byType(ZoomWrapper));
      unawaited(
        AppCommandControllerProvider.of(
          commandContext,
        ).invoke(commandContext, AppCommandId.openCommandPalette),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(EditableText).last, 'chicks');
      await tester.pump(CommandCatalogView.jumpSearchDebounce);
      await tester.pump();
      expect(find.text('Feed the chicks'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => mockNavService.openTask('task-1')).called(1);
      final asked = verify(
        () => fts.searchTitles(
          'chicks',
          types: any(named: 'types'),
          categoryIds: captureAny(named: 'categoryIds'),
          includePrivate: captureAny(named: 'includePrivate'),
          limit: any(named: 'limit'),
        ),
      ).captured;
      expect(asked, contains(false), reason: 'private mode is off');
      expect(asked, contains(null), reason: 'no lockdown, every category');
    });
  });

  group('AppScreen lockdown mode', () {
    CategoryDefinition category(String id, String name) => CategoryDefinition(
      id: id,
      name: name,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
      private: false,
      active: true,
    );

    /// Pumps the desktop shell on the Tasks tab with the lockdown options
    /// pinned to [categories]; returns the shell's provider container.
    Future<ProviderContainer> pumpLockdownShell(
      WidgetTester tester,
      MockNavService mockNavService, {
      required List<CategoryDefinition> categories,
    }) async {
      await _stubNavService(
        mockNavService,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      when(() => mockNavService.index).thenReturn(0);
      when(() => mockNavService.journalIndex).thenReturn(5);
      when(() => mockNavService.isTabAllowed(any())).thenReturn(true);
      when(() => mockNavService.setIndex(any())).thenReturn(null);
      when(
        () => mockNavService.resetTabRootWithinTab(any()),
      ).thenReturn(null);
      await _registerAppScreenGetIt(mockNavService);
      getIt.registerSingleton<EntitiesCacheService>(
        MockEntitiesCacheService(),
      );
      addTearDown(tearDownTestGetIt);

      await _pumpAppScreen(
        tester,
        navService: mockNavService,
        viewportSize: _desktopViewportSize,
        extraOverrides: [
          lockdownCategoryOptionsProvider.overrideWith((ref) {
            final lockdown = ref.watch(lockdownControllerProvider);
            return categories.where((c) => lockdown.allows(c.id)).toList();
          }),
        ],
      );
      return ProviderScope.containerOf(
        tester.element(find.byType(AppScreen)),
      );
    }

    testWidgets(
      'picking a category from the logo menu strips the rail down to Tasks '
      'and Logbook and resets both tabs; exiting restores everything',
      (tester) async {
        final mockNavService = MockNavService();
        final container = await pumpLockdownShell(
          tester,
          mockNavService,
          categories: [category('work', 'Work'), category('health', 'Health')],
        );

        // Full rail before lockdown.
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Habits'), findsOneWidget);
        expect(find.byType(ContactSupportRow), findsOneWidget);
        expect(find.text('Work'), findsNothing);

        await tester.tap(find.byKey(desktopSidebarLogoMenuTriggerKey));
        await tester.pumpAndSettle();
        expect(find.text('Lock to a category'), findsOneWidget);
        expect(find.text('Work'), findsOneWidget);
        expect(find.text('Health'), findsOneWidget);

        await tester.tap(find.byKey(const Key('lockdown-menu-category-work')));
        await tester.pumpAndSettle();

        expect(container.read(lockdownControllerProvider).categoryIds, {
          'work',
        });
        final sidebar = tester.widget<DesktopNavigationSidebar>(
          find.byType(DesktopNavigationSidebar),
        );
        expect(
          sidebar.destinations.map((d) => d.label).toList(),
          ['Tasks', 'Habits', 'Insights', 'Logbook'],
        );
        expect(sidebar.destinations.first.expandedChildBuilder, isNull);
        expect(sidebar.settingsDestination, isNull);
        expect(sidebar.aboveSettings, isNull);
        expect(sidebar.footerBand, isNull);
        expect(find.text('Settings'), findsNothing);
        expect(find.text('DailyOS'), findsNothing);
        expect(find.text('Projects'), findsNothing);
        expect(find.byType(ContactSupportRow), findsNothing);
        expect(find.byType(SidebarSavedTaskFilters), findsNothing);
        // The day-view column stays (as its rail here, the hidden default):
        // it redacts foreign blocks itself rather than leaving the shell.
        expect(find.byType(DayViewSidePanelRail), findsOneWidget);
        // The navigation guard covers shortcuts, the palette and path beams,
        // and is keyed by delegate so a flag flip cannot shift it.
        // The guard is re-synced on every build, so read the latest value.
        final allowed =
            verify(
                  () => mockNavService.allowedTabDelegates = captureAny(),
                ).captured.last
                as Set<BeamerDelegate>?;
        expect(allowed, {
          mockNavService.tasksDelegate,
          mockNavService.journalDelegate,
          mockNavService.habitsDelegate,
          mockNavService.dashboardsDelegate,
          mockNavService.goalsDelegate,
        });
        // Every surviving tab was reset to its root without being activated.
        for (final delegate in allowed!) {
          verify(
            () => mockNavService.resetTabRootWithinTab(delegate),
          ).called(1);
        }
        verifyNever(() => mockNavService.setTabRoot(any()));
        verifyNever(() => mockNavService.setIndex(any()));

        // A rail tap maps back to the full (content-stack) index.
        await tester.tap(find.text('Logbook'));
        await tester.pump();
        verify(() => mockNavService.tapIndex(5)).called(1);

        // The menu now offers only the locked category and the exit.
        await tester.tap(find.byKey(desktopSidebarLogoMenuTriggerKey));
        await tester.pumpAndSettle();
        expect(find.text('Locked down'), findsOneWidget);
        expect(find.text('Work'), findsOneWidget);
        expect(find.text('Health'), findsNothing);

        await tester.tap(find.byKey(const Key('lockdown-menu-clear')));
        await tester.pumpAndSettle();

        expect(container.read(lockdownControllerProvider).isActive, isFalse);
        expect(
          verify(
            () => mockNavService.allowedTabDelegates = captureAny(),
          ).captured.last,
          isNull,
        );
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('DailyOS'), findsOneWidget);
        expect(find.byType(ContactSupportRow), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'on the phone layout lockdown applies no navigation guard and no '
      'tab reset — the mobile shell is out of scope',
      (tester) async {
        final mockNavService = MockNavService();
        await _stubNavService(
          mockNavService,
          indexStream: Stream.value(0),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
        when(() => mockNavService.index).thenReturn(0);
        when(() => mockNavService.journalIndex).thenReturn(5);
        when(() => mockNavService.isTabAllowed(any())).thenReturn(true);
        await _registerAppScreenGetIt(mockNavService);
        getIt.registerSingleton<EntitiesCacheService>(
          MockEntitiesCacheService(),
        );
        addTearDown(tearDownTestGetIt);

        await _pumpAppScreen(tester, navService: mockNavService);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(AppScreen)),
        );

        container
            .read(lockdownControllerProvider.notifier)
            .lockToCategory(
              'work',
            );
        await tester.pumpAndSettle();

        final guards = verify(
          () => mockNavService.allowedTabDelegates = captureAny(),
        ).captured;
        expect(guards, everyElement(isNull));
        verifyNever(() => mockNavService.resetTabRootWithinTab(any()));
        verifyNever(() => mockNavService.setIndex(any()));
        expect(find.byType(DesktopNavigationSidebar), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'entering lockdown from a hidden tab switches to Tasks first',
      (tester) async {
        final mockNavService = MockNavService();
        final container = await pumpLockdownShell(
          tester,
          mockNavService,
          categories: [category('work', 'Work')],
        );
        // Projects is active: the guard reports it as not allowed.
        when(() => mockNavService.index).thenReturn(2);
        when(() => mockNavService.isTabAllowed(2)).thenReturn(false);

        container
            .read(lockdownControllerProvider.notifier)
            .lockToCategory(
              'work',
            );
        await tester.pumpAndSettle();

        verify(() => mockNavService.setIndex(0)).called(1);
        final reset = verify(
          () => mockNavService.resetTabRootWithinTab(captureAny()),
        ).captured;
        expect(reset, hasLength(5));
        expect(reset, contains(mockNavService.tasksDelegate));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  testWidgets('File → New → Task in the app starts the agent of the category '
      'the stored task took from the entry it is linked to', (tester) async {
    final nav = MockNavService();
    await _stubNavService(
      nav,
      indexStream: const Stream<int>.empty(),
      isProjectsEnabled: () => false,
      isDailyOsEnabled: () => false,
      isHabitsEnabled: () => false,
      isDashboardsEnabled: () => false,
    );
    await _registerAppScreenGetIt(nav);
    addTearDown(tearDownTestGetIt);
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(
      CategoryTestUtils.createTestCategory(
        id: 'cat-crew',
        defaultTemplateId: 'template-crew',
      ),
    );
    getIt.registerSingleton<EntitiesCacheService>(cache);
    // Creation hands back the task as built, in no category; only the
    // stored copy carries the linked entry's.
    final creator = _MockTaskCreator();
    when(
      () => creator.createTask(linkedId: 'linked-entry'),
    ).thenAnswer((_) async => testTask);
    when(() => getIt<JournalDb>().journalEntityById(testTask.meta.id))
        .thenAnswer(
          (_) async => testTask.copyWith(
            meta: testTask.meta.copyWith(categoryId: 'cat-crew'),
          ),
        );
    final agents = MockTaskAgentService();
    when(() => agents.getTaskAgentForTask(any())).thenAnswer((_) async => null);
    when(
      () => agents.createTaskAgent(
        taskId: any(named: 'taskId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).thenAnswer((_) async => makeTestIdentity());
    final userActivityService = _SpyUserActivityService();
    addTearDown(userActivityService.dispose);
    await _pumpReadyMyBeamerApp(
      tester,
      app: MyBeamerApp(
        navService: nav,
        userActivityService: userActivityService,
        linkedIdResolver: () async => 'linked-entry',
        createTextEntryAction: ({String? linkedId}) async => null,
        captureScreenshotAction: ({String? linkedId}) async => null,
      ),
      extraOverrides: [
        taskCreatorProvider.overrideWithValue(creator),
        taskAgentServiceProvider.overrideWithValue(agents),
      ],
    );

    final commandContext = tester.element(find.byType(ZoomWrapper));
    expect(
      await AppCommandControllerProvider.of(
        commandContext,
      ).invoke(commandContext, AppCommandId.createTask),
      isTrue,
    );
    verify(
      () => agents.createTaskAgent(
        taskId: testTask.meta.id,
        allowedCategoryIds: {'cat-crew'},
        templateId: 'template-crew',
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: 'cat-crew',
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).called(1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  group('the history command', () {
    Future<void> pumpShell(
      WidgetTester tester, {
      required List<Override> overrides,
    }) async {
      final nav = MockNavService();
      await _stubNavService(
        nav,
        indexStream: const Stream<int>.empty(),
        isProjectsEnabled: () => false,
        isDailyOsEnabled: () => false,
        isHabitsEnabled: () => false,
        isDashboardsEnabled: () => false,
      );
      await _registerAppScreenGetIt(nav);
      addTearDown(tearDownTestGetIt);
      final userActivityService = _SpyUserActivityService();
      addTearDown(userActivityService.dispose);
      await _pumpReadyMyBeamerApp(
        tester,
        app: MyBeamerApp(
          navService: nav,
          userActivityService: userActivityService,
          linkedIdResolver: () async => null,
          createTextEntryAction: ({String? linkedId}) async => null,
          captureScreenshotAction: ({String? linkedId}) async => null,
        ),
        extraOverrides: overrides,
      );
    }

    testWidgets('is unavailable on a host without a history database', (
      tester,
    ) async {
      await pumpShell(tester, overrides: const []);

      final commandContext = tester.element(find.byType(ZoomWrapper));
      expect(
        AppCommandControllerProvider.of(
          commandContext,
        ).isAvailable(commandContext, AppCommandId.openHistory),
        isFalse,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('opens the history page over the app', (tester) async {
      final historyDb = HistoryDb(inMemoryDatabase: true, background: false);
      addTearDown(historyDb.close);
      await pumpShell(
        tester,
        overrides: [
          historyDbProvider.overrideWithValue(historyDb),
          // The recorder watches real tab delegates; this shell's nav is a
          // stub, and recording is not what is under test here.
          historyRecorderProvider.overrideWithValue(null),
        ],
      );

      final commandContext = tester.element(find.byType(ZoomWrapper));
      final commandController = AppCommandControllerProvider.of(
        commandContext,
      );
      expect(
        commandController.isAvailable(
          commandContext,
          AppCommandId.openHistory,
        ),
        isTrue,
      );

      final invocation = commandController.invoke(
        commandContext,
        AppCommandId.openHistory,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(HistoryPage), findsOneWidget);

      Navigator.of(tester.element(find.byType(HistoryPage))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(await invocation, isTrue);
      expect(find.byType(HistoryPage), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('the companion chat entry points', () {
    List<Override> frontChatOverrides({required bool on}) => [
      configFlagProvider.overrideWith(
        (ref, flag) => Stream.value(on && flag == enableFrontAgentFlag),
      ),
      frontChatThreadProvider.overrideWith(
        (ref) async => FrontChatThread.empty,
      ),
      agentConsumptionTotalsProvider(
        frontAgentId,
      ).overrideWith((ref) => const Stream<ConsumptionTotals>.empty()),
    ];

    Future<MockNavService> stubbedNav() async {
      final nav = MockNavService();
      await _stubNavService(
        nav,
        indexStream: Stream.value(0),
        isProjectsEnabled: () => true,
        isDailyOsEnabled: () => true,
        isHabitsEnabled: () => true,
        isDashboardsEnabled: () => true,
      );
      when(() => nav.index).thenReturn(0);
      // Lockdown mirrors its scope into the cache and resets the tabs.
      when(() => nav.journalIndex).thenReturn(5);
      when(() => nav.isTabAllowed(any())).thenReturn(true);
      when(() => nav.setIndex(any())).thenReturn(null);
      when(() => nav.resetTabRootWithinTab(any())).thenReturn(null);
      await _registerAppScreenGetIt(nav);
      getIt.registerSingleton<EntitiesCacheService>(
        MockEntitiesCacheService(),
      );
      addTearDown(tearDownTestGetIt);
      return nav;
    }

    testWidgets('the desktop rail carries her row above Settings only while '
        'the flag is on, and the row opens her sheet', (tester) async {
      final nav = await stubbedNav();
      await _pumpAppScreen(
        tester,
        navService: nav,
        viewportSize: _desktopViewportSize,
        extraOverrides: frontChatOverrides(on: false),
      );
      expect(find.text('Ask the companion'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());

      await _pumpAppScreen(
        tester,
        navService: nav,
        viewportSize: _desktopViewportSize,
        extraOverrides: frontChatOverrides(on: true),
      );
      final row = find.text('Ask the companion');
      expect(row, findsOneWidget);
      expect(
        tester.getCenter(row).dy,
        lessThan(tester.getCenter(find.text('Settings')).dy),
      );
      final rail = tester.widget<DesktopNavigationSidebar>(
        find.byType(DesktopNavigationSidebar),
      );
      expect(rail.utilityDestination?.label, 'Ask the companion');

      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(FrontChatPane), findsOneWidget);
      // A sheet, not a tab: nothing was navigated.
      verifyNever(() => nav.tapIndex(any()));

      await tester.tap(find.byKey(FrontChatHeaderKeys.close));
      await tester.pumpAndSettle();
      expect(find.byType(FrontChatPane), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('the keyboard command is unavailable until the flag is on, '
        'then opens her sheet', (tester) async {
      final mockNavService = MockNavService();
      final registeredNavService = MockNavService();
      for (final nav in [mockNavService, registeredNavService]) {
        await _stubNavService(
          nav,
          indexStream: const Stream<int>.empty(),
          isProjectsEnabled: () => true,
          isDailyOsEnabled: () => true,
          isHabitsEnabled: () => true,
          isDashboardsEnabled: () => true,
        );
      }
      await _registerAppScreenGetIt(
        mockNavService,
        registeredNavService: registeredNavService,
      );
      // Lockdown mirrors its scope into the cache and resets the tabs.
      getIt.registerSingleton<EntitiesCacheService>(
        MockEntitiesCacheService(),
      );
      when(() => mockNavService.journalIndex).thenReturn(5);
      when(() => mockNavService.isTabAllowed(any())).thenReturn(true);
      when(() => mockNavService.setIndex(any())).thenReturn(null);
      when(
        () => mockNavService.resetTabRootWithinTab(any()),
      ).thenReturn(null);
      addTearDown(tearDownTestGetIt);
      final userActivityService = _SpyUserActivityService();
      addTearDown(userActivityService.dispose);
      final flag = StreamController<bool>.broadcast();
      addTearDown(flag.close);

      await _pumpReadyMyBeamerApp(
        tester,
        app: MyBeamerApp(
          navService: mockNavService,
          userActivityService: userActivityService,
          linkedIdResolver: () async => null,
          createTextEntryAction: ({String? linkedId}) async => null,
          captureScreenshotAction: ({String? linkedId}) async => null,
        ),
        extraOverrides: [
          configFlagProvider.overrideWith(
            (ref, name) => name == enableFrontAgentFlag
                ? flag.stream
                : Stream.value(false),
          ),
          frontChatThreadProvider.overrideWith(
            (ref) async => FrontChatThread.empty,
          ),
          agentConsumptionTotalsProvider(
            frontAgentId,
          ).overrideWith((ref) => const Stream<ConsumptionTotals>.empty()),
        ],
      );

      final commandContext = tester.element(find.byType(ZoomWrapper));
      final commandController = AppCommandControllerProvider.of(
        commandContext,
      );
      expect(
        commandController.isAvailable(
          commandContext,
          AppCommandId.openFrontChat,
        ),
        isFalse,
      );

      flag.add(true);
      await tester.pump();
      await tester.pump();
      expect(
        commandController.isAvailable(
          commandContext,
          AppCommandId.openFrontChat,
        ),
        isTrue,
      );

      final invocation = commandController.invoke(
        commandContext,
        AppCommandId.openFrontChat,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FrontChatPane), findsOneWidget);

      await tester.tap(find.byKey(FrontChatHeaderKeys.close));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(await invocation, isTrue);
      expect(find.byType(FrontChatPane), findsNothing);

      // Lockdown closes this door too, flag or no flag.
      ProviderScope.containerOf(
        commandContext,
      ).read(lockdownControllerProvider.notifier).lockToCategory('work');
      await tester.pump();
      expect(
        commandController.isAvailable(
          commandContext,
          AppCommandId.openFrontChat,
        ),
        isFalse,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('the phone launcher docks her button beside the menu only '
        'while the flag is on, and it opens her sheet', (tester) async {
      final nav = await stubbedNav();
      final utilityButton = find.byKey(
        MobileNavigationLauncherKeys.utilityButton,
      );
      await _pumpAppScreen(
        tester,
        navService: nav,
        extraOverrides: frontChatOverrides(on: false),
      );
      expect(utilityButton, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());

      await _pumpAppScreen(
        tester,
        navService: nav,
        extraOverrides: frontChatOverrides(on: true),
      );
      expect(utilityButton, findsOneWidget);
      expect(find.bySemanticsLabel('Ask the companion'), findsOneWidget);

      await tester.tap(utilityButton);
      await tester.pumpAndSettle();
      expect(find.byType(FrontChatPane), findsOneWidget);
      verifyNever(() => nav.tapIndex(any()));
      await tester.tap(find.byKey(FrontChatHeaderKeys.close));
      await tester.pumpAndSettle();

      // Her thread spans every category: lockdown takes the button away.
      ProviderScope.containerOf(
        tester.element(find.byType(AppScreen)),
      ).read(lockdownControllerProvider.notifier).lockToCategory('work');
      await tester.pump();
      expect(utilityButton, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

class _ArbitraryLocation extends BeamLocation<BeamState> {
  new(super.routeInformation);

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) => const [
    BeamPage(key: ValueKey('arbitrary'), child: SizedBox.shrink()),
  ];

  @override
  List<Pattern> get pathPatterns => ['*'];
}

class _StubSavedTaskFiltersController extends SavedTaskFiltersController {
  new(this._seed);
  final List<SavedTaskFilter> _seed;

  @override
  Future<List<SavedTaskFilter>> build() async => _seed;
}

/// A [PaneWidthController] that delegates [toggleSidebarCollapsed] and
/// [updateSidebarWidth] to spy callbacks so tests can verify the lambdas
/// wired in the desktop layout builder of [AppScreen].
class _SpyPaneWidthController extends PaneWidthController {
  new({
    this.onToggle,
    this.onDrag,
  });

  final VoidCallback? onToggle;
  final ValueChanged<double>? onDrag;

  @override
  PaneWidths build() => const PaneWidths();

  @override
  void toggleSidebarCollapsed() => onToggle?.call();

  @override
  void updateSidebarWidth(double delta) => onDrag?.call(delta);
}

/// Keeps ready-app tests focused on their feature rather than preference
/// hydration. A null value intentionally follows the platform locale.
class _FollowSystemManualLanguageController extends ManualLanguageController {
  @override
  ManualLanguage? build() => null;
}

/// An [OnboardingWelcomeCadence] that records [recordShown] / [markCompleted]
/// invocations instead of touching `SettingsDb`, so tests can assert
/// `_showOnboardingWelcome`'s wiring without needing a real `SettingsDb`.
class _CountingOnboardingWelcomeCadence extends OnboardingWelcomeCadence {
  new({this.onRecordShown, this.onMarkCompleted});

  final void Function()? onRecordShown;
  final void Function()? onMarkCompleted;

  @override
  Future<void> recordShown() async => onRecordShown?.call();

  @override
  Future<void> markCompleted() async => onMarkCompleted?.call();
}

/// Reports every probed connection as verified, so the welcome's connect step
/// resolves without a network call.
class _VerifiedConnectionProbe extends ConnectionProbe {
  @override
  Future<ConnectionCheckState> probe({
    required Uri baseUri,
    required String apiKey,
    required Duration timeout,
    required http.Client client,
  }) async => const ConnectionCheckVerified(
    modelCount: 2,
    latency: Duration(milliseconds: 5),
  );
}

/// A test-owned Daily OS eligibility the auto-show gate watches, so a test
/// can flip the gate and make the provider re-emit.
final _dailyOsEligibleProvider = NotifierProvider<_DailyOsEligible, bool>(
  _DailyOsEligible.new,
);

class _DailyOsEligible extends Notifier<bool> {
  @override
  bool build() => false;

  bool get eligible => state;

  set eligible(bool value) => state = value;
}

/// Counts `recordShown` without touching SettingsDb — proves the Daily OS
/// onboarding auto-show arm ran.
class _CountingDailyOsOnboardingCadence extends DailyOsOnboardingCadence {
  new({this.onRecordShown});

  final void Function()? onRecordShown;

  @override
  Future<void> recordShown() async => onRecordShown?.call();
}

class _CountingDailyOsOnboardingSessionController
    extends DailyOsOnboardingSessionController {
  int startCount = 0;

  @override
  DailyOsOnboardingSession start({
    required DateTime targetDate,
    String? sessionId,
  }) {
    startCount++;
    return super.start(
      targetDate: targetDate,
      sessionId: sessionId,
    );
  }
}

/// Fails the moment the walkthrough is armed, to drive the arming error path.
class _ThrowingDailyOsOnboardingSessionController
    extends DailyOsOnboardingSessionController {
  @override
  DailyOsOnboardingSession start({
    required DateTime targetDate,
    String? sessionId,
  }) => throw StateError('session start failed');
}

/// A [WhatsNewController] with no unseen releases, used so the What's New modal
/// takes its empty ("You're all caught up!") branch — enough to prove the
/// `shouldAutoShowWhatsNew` data(true) arm opened the modal.
class _EmptyWhatsNewController extends WhatsNewController {
  @override
  Future<WhatsNewState> build() async => const WhatsNewState();
}

/// Counts [updateActivity] calls so the [MyBeamerApp] pointer listeners can be
/// asserted on.
class _SpyUserActivityService extends UserActivityService {
  int updateCount = 0;

  @override
  void updateActivity() {
    updateCount++;
    super.updateActivity();
  }
}

/// A running-timer journal entry so the desktop sidebar's TimeService stream
/// reports `hasTimer == true`.
final JournalEntity _runningTimerEntry = JournalEntity.journalEntry(
  meta: Metadata(
    id: 'running-timer',
    createdAt: DateTime(2024, 3, 15, 10),
    updatedAt: DateTime(2024, 3, 15, 10),
    dateFrom: DateTime(2024, 3, 15, 10),
    dateTo: DateTime(2024, 3, 15, 10, 5),
  ),
);

/// A single unseen release used to seed [_UnseenToSeenWhatsNewController] so
/// that its first state genuinely has `hasUnseenRelease == true`.
final _unseenWhatsNewContent = WhatsNewContent(
  release: WhatsNewRelease(
    version: '0.9.999',
    date: DateTime(2026, 1, 7),
    title: 'Test Release',
    folder: '0.9.999',
  ),
  headerMarkdown: '# Test Release',
  sections: const ['## Feature'],
);

/// A [WhatsNewController] that starts with an unseen release
/// (`hasUnseenRelease == true`) and then transitions to seen
/// (`hasUnseenRelease == false`), which drives the
/// `prevHasUnseen && !nextHasUnseen` branch of the listener in [AppScreen].
class _UnseenToSeenWhatsNewController extends WhatsNewController {
  var _firstBuild = true;

  @override
  Future<WhatsNewState> build() async {
    if (_firstBuild) {
      _firstBuild = false;
      // Schedule the unseen -> seen transition on a real (1ms) timer rather
      // than a microtask: a timer is guaranteed to fire *after* this build's
      // future resolves, so the listener reliably observes
      // AsyncData(unseen) -> AsyncData(seen) instead of a racy ordering.
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 1), () {
          if (ref.mounted) {
            state = const AsyncData(WhatsNewState());
          }
        }),
      );
      // First state has an unseen release so the later transition to the empty
      // (all-seen) state is a real prevHasUnseen=true -> nextHasUnseen=false.
      return WhatsNewState(unseenContent: [_unseenWhatsNewContent]);
    }
    return const WhatsNewState();
  }
}

/// A [WhatsNewController] that stably reports an unseen release and never
/// transitions to seen. The AppScreen listener invalidates the onboarding
/// gates only on a `prevHasUnseen && !nextHasUnseen` transition; by never
/// producing one, this keeps each onboarding side effect single-shot. Pinning
/// it makes these tests independent of What's New state leaked from earlier
/// files in a bundled `very_good test` run, where extra transitions would
/// otherwise re-invalidate the providers.
class _StableUnseenWhatsNewController extends WhatsNewController {
  @override
  Future<WhatsNewState> build() async =>
      WhatsNewState(unseenContent: [_unseenWhatsNewContent]);
}

class _MockTaskCreator extends Mock implements TaskCreator;
