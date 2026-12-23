import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/events/ui/widgets/event_places_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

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
  }) async {
    await tester.pumpWidget(
      makeTestableWidget2(
        Scaffold(
          body: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                EventPlacesCard(
                  duringEvent: duringEvent,
                  all: [_venue, _home],
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  List<double> pinLatitudes(WidgetTester tester) => [
    for (final marker
        in tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers)
      marker.point.latitude,
  ];

  Future<void> flip(WidgetTester tester) async {
    await tester.tap(find.text('Show all linked entries'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('shows a place from after the event only while asked to', (
    tester,
  ) async {
    await pumpCard(tester, duringEvent: [_venue]);
    expect(
      tester.widget<DesignSystemToggle>(find.byType(DesignSystemToggle)).value,
      isFalse,
    );
    expect(pinLatitudes(tester), [_venue.latitude]);

    await flip(tester);
    expect(pinLatitudes(tester), [_venue.latitude, _home.latitude]);

    await flip(tester);
    expect(pinLatitudes(tester), [_venue.latitude]);
  });

  testWidgets('says so, and requests no map, when nothing was recorded then', (
    tester,
  ) async {
    await pumpCard(tester, duringEvent: const []);
    expect(find.text(_noneDuringEvent), findsOneWidget);
    expect(find.byType(FlutterMap), findsNothing);

    await flip(tester);
    expect(find.text(_noneDuringEvent), findsNothing);
    expect(pinLatitudes(tester), [_venue.latitude, _home.latitude]);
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
