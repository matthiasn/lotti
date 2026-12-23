import 'package:beamer/beamer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/beamer_delegates.dart';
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
import 'package:material_ui/material_ui.dart';

void main() {
  group('BeamerDelegates', () {
    test('habitsBeamerDelegate returns HabitsLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/habits'));
      final location = habitsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<HabitsLocation>());
    });

    test('tunnelBeamerDelegate has the tunnel and what is opened in it', () {
      BeamLocation<RouteInformationSerializable<dynamic>> at(String path) =>
          tunnelBeamerDelegate.locationBuilder(
            RouteInformation(uri: Uri.parse(path)),
            null,
          );
      for (final path in ['/tunnel', '/tunnel?person=p', '/tunnel/events/e']) {
        expect(at(path), isA<TunnelLocation>(), reason: path);
      }
      expect(at('/tunnels'), isA<NotFound>());
    });

    test('dashboardsBeamerDelegate returns DashboardsLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/dashboards'));
      final location = dashboardsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<DashboardsLocation>());
    });

    test('eventsBeamerDelegate returns EventsLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/events'));
      final location = eventsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<EventsLocation>());
    });

    test(
      'eventsBeamerDelegate root-matches (not substring) the events path',
      () {
        // A nested event route still resolves.
        expect(
          eventsBeamerDelegate.locationBuilder(
            RouteInformation(uri: Uri.parse('/events/abc')),
            null,
          ),
          isA<EventsLocation>(),
        );
        // But unrelated paths that merely contain "events" do not.
        for (final path in ['/settings/events', '/prevents']) {
          expect(
            eventsBeamerDelegate.locationBuilder(
              RouteInformation(uri: Uri.parse(path)),
              null,
            ),
            isA<NotFound>(),
            reason: path,
          );
        }
      },
    );

    test('goalsBeamerDelegate returns GoalsLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/goals'));
      final location = goalsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<GoalsLocation>());
    });

    test(
      'goalsBeamerDelegate root-matches (not substring) the goals path',
      () {
        // A nested goals route still resolves.
        expect(
          goalsBeamerDelegate.locationBuilder(
            RouteInformation(uri: Uri.parse('/goals/abc')),
            null,
          ),
          isA<GoalsLocation>(),
        );
        // But unrelated paths that merely contain "goals" do not.
        for (final path in ['/settings/goals', '/mygoals']) {
          expect(
            goalsBeamerDelegate.locationBuilder(
              RouteInformation(uri: Uri.parse(path)),
              null,
            ),
            isA<NotFound>(),
            reason: path,
          );
        }
      },
    );

    test(
      'relationshipsBeamerDelegate root-matches (not substring) the people '
      'path',
      () {
        for (final path in ['/people', '/people/rel-1']) {
          expect(
            relationshipsBeamerDelegate.locationBuilder(
              RouteInformation(uri: Uri.parse(path)),
              null,
            ),
            isA<RelationshipsLocation>(),
            reason: path,
          );
        }
        // Unrelated paths that merely contain "people" do not resolve here.
        for (final path in ['/settings/people', '/peoples']) {
          expect(
            relationshipsBeamerDelegate.locationBuilder(
              RouteInformation(uri: Uri.parse(path)),
              null,
            ),
            isA<NotFound>(),
            reason: path,
          );
        }
      },
    );

    test('journalBeamerDelegate returns JournalLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/journal'));
      final location = journalBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<JournalLocation>());
    });

    test('tasksBeamerDelegate returns TasksLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/tasks'));
      final location = tasksBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<TasksLocation>());
    });

    test('calendarBeamerDelegate returns CalendarLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/calendar'));
      final location = calendarBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<CalendarLocation>());
    });

    test('projectsBeamerDelegate returns ProjectsLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/projects'));
      final location = projectsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<ProjectsLocation>());
    });

    test('settingsBeamerDelegate returns SettingsLocation', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/settings'));
      final location = settingsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      expect(location, isA<SettingsLocation>());
    });

    test('returns NotFound for unknown routes', () {
      final routeInformation = RouteInformation(uri: Uri.parse('/unknown'));
      final habitsLocation = habitsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      final dashboardsLocation = dashboardsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      final journalLocation = journalBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      final eventsLocation = eventsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      final tasksLocation = tasksBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      final calendarLocation = calendarBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      final settingsLocation = settingsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );

      final projectsLocation = projectsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );
      final goalsLocation = goalsBeamerDelegate.locationBuilder(
        routeInformation,
        null,
      );

      expect(habitsLocation, isA<NotFound>());
      expect(goalsLocation, isA<NotFound>());
      expect(eventsLocation, isA<NotFound>());
      expect(projectsLocation, isA<NotFound>());
      expect(dashboardsLocation, isA<NotFound>());
      expect(journalLocation, isA<NotFound>());
      expect(tasksLocation, isA<NotFound>());
      expect(calendarLocation, isA<NotFound>());
      expect(settingsLocation, isA<NotFound>());
    });
  });
}
