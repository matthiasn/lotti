import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_tick_tile.dart';
import 'package:lotti/features/events/ui/widgets/event_share_options.dart';
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../event_share_fixtures.dart';

final NotifierProvider<EventShareChoiceController, EventShareChoice?>
_provider = eventShareChoiceProvider('gala');

Future<EventShareChoice Function()> _pump(
  WidgetTester tester,
  Widget Function(EventShareChoice choice) child, {
  EventShareSource? source,
}) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.read(_provider.notifier).open(source ?? shareSource);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: makeTestableWidget2(
        Scaffold(
          body: SingleChildScrollView(
            child: Consumer(
              builder: (context, ref, _) => child(ref.watch(_provider)!),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return () => container.read(_provider)!;
}

Finder _iconOf(Finder tooltip) =>
    find.ancestor(of: tooltip, matching: find.byType(IconButton));

void main() {
  group('the switches', () {
    Future<EventShareChoice Function()> pump(
      WidgetTester tester, {
      EventShareSource? source,
      bool canMap = true,
    }) => _pump(
      tester,
      source: source,
      (choice) => EventShareSwitches(
        eventId: 'gala',
        source: source ?? shareSource,
        choice: choice,
        canMap: canMap,
      ),
    );

    testWidgets('each turn one thing on or off', (tester) async {
      final choice = await pump(tester);
      expect(find.text('Pip, Oona'), findsOneWidget);
      for (final label in [
        'Your report',
        'Map',
        'People',
        'Generated with Lotti',
      ]) {
        await tester.tap(find.text(label));
        await tester.pump();
      }
      final EventShareChoice(:hasReport, :hasMap, :hasPeople, :hasCredit) =
          choice();
      expect(
        (hasReport, hasMap, hasPeople, hasCredit),
        (false, false, true, false),
      );
    });

    testWidgets('are only there for what the event has', (tester) async {
      await pump(
        tester,
        source: const EventShareSource(title: '', when: '', stops: []),
      );
      expect(find.byType(SettingsSwitchRow), findsOneWidget);
      expect(find.text('Generated with Lotti'), findsOneWidget);
    });

    testWidgets('that of the map does nothing without one', (tester) async {
      final choice = await pump(tester, canMap: false);
      expect(find.text('Needs a connection'), findsOneWidget);
      await tester.tap(find.text('Map'));
      expect(choice().hasMap, isTrue);
    });
  });

  group('a stop', () {
    Future<EventShareChoice Function()> pump(
      WidgetTester tester,
      EventShareStop stop, {
      int? number = 2,
      ValueChanged<EventShareItem>? onFrame,
    }) => _pump(
      tester,
      (choice) => EventShareStopSection(
        eventId: 'gala',
        stop: stop,
        choice: choice,
        number: number,
        onFrame: onFrame ?? (_) {},
      ),
    );

    testWidgets('a photo that is in can be framed, and shows that it is', (
      tester,
    ) async {
      final framed = <String>[];
      final choice = await pump(
        tester,
        shareSource.stops[1],
        onFrame: (photo) => framed.add(photo.id),
      );
      // One of the two is ticked.
      final button = find.byTooltip('Zoom in or crop');
      expect(tester.widget<IconButton>(_iconOf(button)).isSelected, isFalse);
      await tester.tap(button);
      expect(framed, ['square-2']);
      expect(choice().photos, contains('square-2'), reason: 'still ticked');

      ProviderScope.containerOf(tester.element(button))
          .read(eventShareChoiceProvider('gala').notifier)
          .change(
            (it) => it.cropped('square-2', const Rect.fromLTWH(0, 0, 0.5, 1)),
          );
      await tester.pump();
      expect(tester.widget<IconButton>(_iconOf(button)).isSelected, isTrue);
    });

    testWidgets('ticks photos and words one by one', (tester) async {
      final choice = await pump(tester, shareSource.stops[1]);
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byType(EventPhotoTickTile).first);
      await tester.tap(find.text('What a band.'));
      await tester.pump();
      expect(choice().photos, containsAll(['square-1', 'square-2']));
      expect(choice().texts, contains('square-said'));
    });

    testWidgets('a private photo says so', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, shareSource.stops[1]);
      expect(find.text('Private'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Photo, 17:30, Private'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('a private note says so, on the screen and aloud', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        EventShareStop([
          shareItem('n', text: 'Secret.', isNote: true, isPrivate: true),
        ]),
      );
      expect(find.text('Private'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Private, Secret.')),
        isSemantics(
          label: 'Private, Secret.',
          hasCheckedState: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('All ticks its photos and turns into None', (tester) async {
      final choice = await pump(tester, shareSource.stops.first);
      await tester.tap(find.text('None'));
      await tester.pump();
      expect(choice().photos, isNot(contains('quay-1')));
      await tester.tap(find.text('All'));
      await tester.pump();
      expect(choice().photos, containsAll(['quay-1', 'quay-2']));
      expect(find.text('None'), findsOneWidget);
    });

    testWidgets('offers what is on a photo once that is ticked', (
      tester,
    ) async {
      final choice = await pump(
        tester,
        EventShareStop([
          shareItem('hall-1', photo: true, caption: 'A band on a floe.'),
        ]),
      );
      final caption = find.text('A band on a floe.');
      expect(caption, findsOneWidget);
      expect(choice().captions, isEmpty, reason: 'nobody asked for it yet');

      await tester.tap(caption);
      await tester.pump();
      expect(choice().captions, {'hall-1'});

      await tester.tap(find.byType(EventPhotoTickTile));
      await tester.pump();
      expect(caption, findsNothing);
    });

    testWidgets('is not offered for a single photo', (tester) async {
      await pump(tester, shareSource.stops[2]);
      expect(find.text('All'), findsNothing);
    });

    testWidgets('takes a name', (tester) async {
      final choice = await pump(tester, shareSource.stops.first);
      expect(find.text('Name this stop'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'The quay');
      expect(choice().names, {'quay-1': 'The quay'});
    });

    testWidgets('has a dash while nothing of it is in, and after the event '
        'no number at all', (tester) async {
      await pump(tester, shareSource.stops.first, number: null);
      expect(find.text('–'), findsOneWidget);
      await pump(tester, shareSource.stops.last, number: null);
      expect(find.text('–'), findsNothing);
    });
  });
}
