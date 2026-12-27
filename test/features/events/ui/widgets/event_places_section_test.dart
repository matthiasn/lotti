import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/events/ui/widgets/event_places_section.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../../widgets/map/map_test_utils.dart';

Geolocation _at(double latitude, double longitude) => Geolocation(
  createdAt: DateTime(2026, 5, 12, 20),
  latitude: latitude,
  longitude: longitude,
  geohashString: '',
);

final Geolocation _venue = _at(52.5163, 13.3777);
final Geolocation _home = _at(52.4009, 13.0591);

const _noneDuringEvent =
    "No place was recorded between the event's start and end.";

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required List<Geolocation> duringEvent,
    ScrollController? scrollController,
    bool present = true,
  }) async {
    await tester.pumpWidget(
      makeTestableWidget2(
        Scaffold(
          body: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                if (present)
                  EventPlacesSection(
                    duringEvent: duringEvent,
                    all: [_venue, _home],
                  ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
        overrides: [mapTilesOverride()],
      ),
    );
    await tester.pump();
  }

  List<double> dotLatitudes(WidgetTester tester) => [
    for (final dot in mapDots(tester))
      double.parse(dot.latitude.toStringAsFixed(4)),
  ];

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openOptions(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Show menu'));
    await settle(tester);
  }

  Future<void> flip(WidgetTester tester) async {
    await tester.tap(find.text('Show all linked entries'));
    await settle(tester);
  }

  bool switchValue(WidgetTester tester) =>
      tester.widget<DesignSystemToggle>(find.byType(DesignSystemToggle)).value;

  testWidgets('shows a place from after the event only while asked to', (
    tester,
  ) async {
    await pumpCard(tester, duringEvent: [_venue]);
    expect(dotLatitudes(tester), [_venue.latitude]);
    expect(find.text('Show all linked entries'), findsNothing);

    await openOptions(tester);
    expect(find.byType(DsActionModalHeader), findsOneWidget);
    expect(switchValue(tester), isFalse);

    await flip(tester);
    expect(switchValue(tester), isTrue);
    expect(dotLatitudes(tester), [_venue.latitude, _home.latitude]);

    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    expect(find.byType(DsActionModalHeader), findsNothing);
    expect(dotLatitudes(tester), [_venue.latitude, _home.latitude]);

    await openOptions(tester);
    expect(switchValue(tester), isTrue);

    await flip(tester);
    expect(dotLatitudes(tester), [_venue.latitude]);
  });

  testWidgets('shows every place when none is from during the event, and says '
      'so when asked for those only', (tester) async {
    await pumpCard(tester, duringEvent: const []);
    expect(dotLatitudes(tester), [_venue.latitude, _home.latitude]);
    expect(find.text(_noneDuringEvent), findsNothing);

    await openOptions(tester);
    expect(switchValue(tester), isTrue);
    await flip(tester);
    expect(find.text(_noneDuringEvent), findsOneWidget);
    expect(find.byType(FlutterMap), findsNothing);
  });

  testWidgets('goes back to the places of the event once there is one', (
    tester,
  ) async {
    await pumpCard(tester, duringEvent: const []);
    await pumpCard(tester, duringEvent: [_venue]);
    expect(dotLatitudes(tester), [_venue.latitude]);
  });

  testWidgets('the switch still works after the section has gone', (
    tester,
  ) async {
    await pumpCard(tester, duringEvent: [_venue]);
    await openOptions(tester);
    await pumpCard(tester, duringEvent: [_venue], present: false);
    expect(find.byType(EventPlacesSection), findsNothing);

    await flip(tester);
    expect(switchValue(tester), isTrue);
  });

  testWidgets('a finger dragged over the map scrolls the page', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpCard(
      tester,
      duringEvent: [_venue],
      scrollController: controller,
    );
    final center = tester
        .widget<FlutterMap>(find.byType(FlutterMap))
        .mapController!
        .camera
        .center;

    await tester.drag(find.byType(FlutterMap), const Offset(0, -200));
    await tester.pump();

    expect(controller.offset, greaterThan(100));
    expect(
      tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!
          .camera
          .center,
      center,
    );
  });
}
