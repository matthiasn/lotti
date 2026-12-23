import 'package:beamer/beamer.dart';
import 'package:lotti/beamer/locations/calendar_location.dart';
import 'package:lotti/beamer/locations/dashboards_location.dart';
import 'package:lotti/beamer/locations/events_location.dart';
import 'package:lotti/beamer/locations/goals_location.dart';
import 'package:lotti/beamer/locations/habits_location.dart';
import 'package:lotti/beamer/locations/journal_location.dart';
import 'package:lotti/beamer/locations/projects_location.dart';
import 'package:lotti/beamer/locations/relationships_location.dart';
import 'package:lotti/beamer/locations/settings_location.dart';
import 'package:lotti/beamer/locations/tasks_location.dart';
import 'package:lotti/beamer/locations/tunnel_location.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/services/tab_delegates.dart';

final habitsBeamerDelegate = BeamerDelegate(
  initialPath: '/habits',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    if (routeInformation.uri.path.contains('habits')) {
      return HabitsLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final dashboardsBeamerDelegate = BeamerDelegate(
  initialPath: '/dashboards',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    if (routeInformation.uri.path.contains('dashboards')) {
      return DashboardsLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final eventsBeamerDelegate = BeamerDelegate(
  initialPath: '/events',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    // Root-path match (not a substring) so unrelated paths like
    // `/settings/events` or `/prevents` don't get routed to EventsLocation.
    final path = routeInformation.uri.path;
    if (path == '/events' || path.startsWith('/events/')) {
      return EventsLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final journalBeamerDelegate = BeamerDelegate(
  initialPath: '/journal',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    if (routeInformation.uri.path.contains('journal')) {
      return JournalLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final projectsBeamerDelegate = BeamerDelegate(
  initialPath: '/projects',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    if (routeInformation.uri.path.contains('projects')) {
      return ProjectsLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final tasksBeamerDelegate = BeamerDelegate(
  initialPath: '/tasks',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    if (routeInformation.uri.path.contains('tasks')) {
      return TasksLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final calendarBeamerDelegate = BeamerDelegate(
  initialPath: '/calendar',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    if (routeInformation.uri.path.contains('calendar')) {
      return CalendarLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final tunnelBeamerDelegate = BeamerDelegate(
  initialPath: tunnelRootPath,
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    final path = routeInformation.uri.path;
    if (path == tunnelRootPath || path.startsWith('$tunnelRootPath/')) {
      return TunnelLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final settingsBeamerDelegate = BeamerDelegate(
  initialPath: '/settings',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    if (routeInformation.uri.path.contains('settings')) {
      return SettingsLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final goalsBeamerDelegate = BeamerDelegate(
  initialPath: '/goals',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    // Root-path match (the events pattern), not a substring: `/goals` must
    // not swallow unrelated paths that merely contain the word.
    final path = routeInformation.uri.path;
    if (path == '/goals' || path.startsWith('/goals/')) {
      return GoalsLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

final relationshipsBeamerDelegate = BeamerDelegate(
  initialPath: '/people',
  updateParent: false,
  updateFromParent: false,
  locationBuilder: (routeInformation, _) {
    // Root-path match (not a substring) so unrelated paths don't get routed
    // here — the events delegate precedent.
    final path = routeInformation.uri.path;
    if (path == '/people' || path.startsWith('/people/')) {
      return RelationshipsLocation(routeInformation);
    }
    return NotFound(path: routeInformation.uri.path);
  },
);

/// Every tab's navigator, as the navigation service takes them.
final appTabDelegates = TabDelegates(
  tasks: tasksBeamerDelegate,
  projects: projectsBeamerDelegate,
  calendar: calendarBeamerDelegate,
  tunnel: tunnelBeamerDelegate,
  habits: habitsBeamerDelegate,
  goals: goalsBeamerDelegate,
  dashboards: dashboardsBeamerDelegate,
  journal: journalBeamerDelegate,
  events: eventsBeamerDelegate,
  relationships: relationshipsBeamerDelegate,
  settings: settingsBeamerDelegate,
);
