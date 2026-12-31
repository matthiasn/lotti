import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_floating_action_button.dart';
import 'package:lotti/features/design_system/components/chips/active_filter_chip.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/components/headers/tab_section_header.dart';
import 'package:lotti/features/design_system/components/search/design_system_search.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_tile.dart';
import 'package:lotti/features/events/ui/widgets/events_overview_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';

const _desktop = Size(1280, 900);

List<EventSection> _sections() => [
  EventSection(
    title: 'Upcoming',
    upcoming: true,
    events: [
      buildEventCardData(
        id: 'u1',
        title: 'Marathon 2026',
        status: EventStatus.planned,
        stars: 0,
        photoCount: 0,
        coverImage: testImage(),
        summary: 'Goal: sub-4:00.',
        location: 'Berlin',
      ),
    ],
  ),
  EventSection(
    title: '2026',
    events: [
      buildEventCardData(
        id: 'e2',
        title: 'Team Offsite',
        coverImage: testImage(),
      ),
      buildEventCardData(
        id: 'e3',
        title: 'The Wedding',
        coverImage: testImage(),
      ),
    ],
  ),
];

EventsActiveFilter _friends({VoidCallback? onRemove}) => EventsActiveFilter(
  label: 'Friends',
  color: eventPink,
  onRemove: onRemove ?? () {},
);
EventsActiveFilter _family({VoidCallback? onRemove}) => EventsActiveFilter(
  label: 'Family',
  color: eventBlue,
  onRemove: onRemove ?? () {},
);

bool _filtersSelected(WidgetTester tester) =>
    tester.widget<DsPill>(find.byKey(tabSectionHeaderFiltersKey)).selected;

void main() {
  group('EventsOverviewView', () {
    testWidgets('uses the shared tab header with a resting Filters pill', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventsOverviewView(sections: _sections()),
        size: _desktop,
      );

      expect(find.byType(TabSectionHeader), findsOneWidget);
      expect(find.text('Events'), findsOneWidget);
      expect(find.text('Search events'), findsOneWidget);
      expect(_filtersSelected(tester), isFalse);
      expect(find.byType(ActiveFilterChip), findsNothing);
    });

    testWidgets('typing reports every edit, clearing reports empty', (
      tester,
    ) async {
      final queries = <String>[];
      await pumpEventScreen(
        tester,
        EventsOverviewView(sections: _sections(), onQueryChanged: queries.add),
        size: _desktop,
      );

      await tester.enterText(find.byType(TextField), 'gala');
      await tester.pump();
      await tester.tap(find.byIcon(LottiIcons.closeCircled));
      await tester.pump();

      // The field reports the clear as an edit to '' as well as a clear;
      // both land on the same empty query.
      expect(queries.first, 'gala');
      expect(queries.skip(1), everyElement(isEmpty));
      expect(queries.length, greaterThan(1));
    });

    testWidgets('the search glyph submits the typed query', (tester) async {
      final queries = <String>[];
      await pumpEventScreen(
        tester,
        EventsOverviewView(sections: _sections(), onQueryChanged: queries.add),
        size: _desktop,
      );
      await tester.enterText(find.byType(TextField), 'gala');
      queries.clear();

      await tester.tap(find.byIcon(LottiIcons.search));
      await tester.pump();

      expect(queries, ['gala']);
    });

    testWidgets('seeds the search field with the current query', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventsOverviewView(sections: _sections(), query: 'wedding'),
        size: _desktop,
      );

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'wedding',
      );
    });

    testWidgets('the Filters pill opens the filter', (tester) async {
      var opened = 0;
      await pumpEventScreen(
        tester,
        EventsOverviewView(
          sections: _sections(),
          onFilterPressed: () => opened++,
        ),
        size: _desktop,
      );

      await tester.tap(find.byKey(tabSectionHeaderFiltersKey));

      expect(opened, 1);
    });

    testWidgets(
      'active filters select the pill and stand beside it as chips',
      (tester) async {
        var removed = 0;
        await pumpEventScreen(
          tester,
          EventsOverviewView(
            sections: _sections(),
            activeFilters: [_family(onRemove: () => removed++)],
            onClearFilters: () {},
          ),
          size: _desktop,
        );

        expect(_filtersSelected(tester), isTrue);
        final chip = tester.widget<ActiveFilterChip>(
          find.byType(ActiveFilterChip),
        );
        expect(chip.label, 'Family');
        // The chip wears the category's own colour, as its cards do.
        expect(chip.accentColor, eventBlue);
        expect(
          tester.getCenter(find.byType(ActiveFilterChip)).dy,
          tester.getCenter(find.byKey(tabSectionHeaderFiltersKey)).dy,
        );
        // A single narrowing is ended by its own chip — no "Clear all".
        expect(find.text('Clear all'), findsNothing);

        await tester.tap(find.text('Family'));

        expect(removed, 1);
      },
    );

    testWidgets('offers "Clear all" from two filters', (tester) async {
      var cleared = 0;
      await pumpEventScreen(
        tester,
        EventsOverviewView(
          sections: _sections(),
          activeFilters: [_friends(), _family()],
          onClearFilters: () => cleared++,
        ),
        size: _desktop,
      );

      expect(find.byType(ActiveFilterChip), findsNWidgets(2));
      await tester.tap(find.text('Clear all'));

      expect(cleared, 1);
    });

    testWidgets('a query counts toward "Clear all"', (tester) async {
      await pumpEventScreen(
        tester,
        EventsOverviewView(
          sections: _sections(),
          query: 'gala',
          activeFilters: [_family()],
          onClearFilters: () {},
        ),
        size: _desktop,
      );

      expect(find.text('Clear all'), findsOneWidget);
    });

    testWidgets('a filter matching nothing offers to clear it', (
      tester,
    ) async {
      var cleared = 0;
      await pumpEventScreen(
        tester,
        EventsOverviewView(
          sections: const [],
          query: 'nothing like this',
          onClearFilters: () => cleared++,
        ),
        size: _desktop,
      );

      expect(find.text('No matching events'), findsOneWidget);
      await tester.tap(find.text('Clear all'));

      expect(cleared, 1);
    });

    testWidgets('an empty archive without a filter shows no "no match" state', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        const EventsOverviewView(sections: []),
        size: _desktop,
      );

      expect(find.text('No matching events'), findsNothing);
      // Without a way to create one it offers none.
      expect(find.text('No events yet'), findsOneWidget);
      expect(find.text('New event'), findsNothing);
    });

    testWidgets('an empty archive offers the first event', (tester) async {
      var created = 0;
      await pumpEventScreen(
        tester,
        EventsOverviewView(sections: const [], onCreate: () => created++),
      );

      await tester.tap(
        find.descendant(
          of: find.byType(DesignSystemEmptyState),
          matching: find.text('New event'),
        ),
      );
      expect(created, 1);
    });

    testWidgets('an archive still loading does not call itself empty', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        const EventsOverviewView(sections: [], isLoadingMore: true),
      );
      expect(find.text('No events yet'), findsNothing);
    });

    testWidgets('creates from the header on a wide pane, and from the '
        'floating button on a narrow one', (tester) async {
      var created = 0;
      final view = EventsOverviewView(
        sections: _sections(),
        onCreate: () => created++,
      );
      await pumpEventScreen(tester, view, size: _desktop);
      expect(find.byType(DesignSystemFloatingActionButton), findsNothing);
      await tester.tap(find.widgetWithText(DesignSystemButton, 'New event'));
      expect(created, 1);

      // The list beside the desktop sidebar in a small window.
      await pumpEventScreen(
        tester,
        Align(child: SizedBox(width: 744, child: view)),
        size: const Size(1000, 900),
      );
      expect(
        find.widgetWithText(DesignSystemButton, 'New event'),
        findsNothing,
      );
      await tester.tap(find.byType(DesignSystemFloatingActionButton));
      expect(created, 2);

      // Without the sidebar, the menu button's row holds the action.
      await pumpEventScreen(tester, view, size: const Size(940, 900));
      expect(find.text('New event'), findsNothing);
      expect(find.byType(DesignSystemFloatingActionButton), findsNothing);
    });

    testWidgets('floats no create button without a create action', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventsOverviewView(sections: _sections()),
        size: _desktop,
      );

      expect(find.byType(DesignSystemFloatingActionButton), findsNothing);
    });

    testWidgets(
      'header and grid share one capped content column on desktop',
      (tester) async {
        const wide = Size(1600, 900);
        await pumpEventScreen(
          tester,
          EventsOverviewView(sections: _sections()),
          size: wide,
        );

        final title = tester.getRect(find.text('Events'));
        final search = tester.getRect(find.byType(DesignSystemSearch));
        final marathon = tester.getRect(find.byType(EventCard).at(0));
        final offsite = tester.getRect(find.byType(EventCard).at(1));
        final wedding = tester.getRect(find.byType(EventCard).at(2));
        // One left edge for the title, the search field and the cards, and
        // room for three cards in a row.
        expect(search.left, title.left);
        expect(marathon.left, title.left);
        expect(offsite.left, title.left);
        expect(
          wedding.width * 3 + 2 * (wedding.left - offsite.right),
          moreOrLessEquals(search.width),
        );
        // The column is capped and centred rather than spanning the window.
        final gutter = tester
            .element(find.byType(EventCard).first)
            .designTokens
            .spacing
            .step5;
        expect(search.width, kEventsContentMaxWidth - 2 * gutter);
        expect(search.center.dx, wide.width / 2);
        // A lone event keeps to its column.
        expect(marathon.width, offsite.width);
        expect(offsite.top, wedding.top);
      },
    );

    testWidgets('a full row of cards stays clear of a notch at the side', (
      tester,
    ) async {
      const size = Size(940, 1400);
      const notch = EdgeInsets.symmetric(horizontal: 44);
      await pumpEventScreen(
        tester,
        MediaQuery(
          data: const MediaQueryData(size: size, padding: notch),
          child: EventsOverviewView(sections: _sections()),
        ),
        size: size,
      );

      final gutter = tester
          .element(find.byType(EventCard).first)
          .designTokens
          .spacing
          .step5;
      final first = tester.getRect(find.byType(EventCard).at(1));
      final last = tester.getRect(find.byType(EventCard).last);
      expect(first.left, notch.left + gutter);
      expect(last.top, first.top);
      expect(last.right, moreOrLessEquals(size.width - notch.right - gutter));
    });

    testWidgets('renders every section with the same card, in one column on '
        'a phone', (tester) async {
      await pumpEventScreen(tester, EventsOverviewView(sections: _sections()));

      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('2026'), findsOneWidget);
      final cards = find.byType(EventCard);
      expect(cards, findsNWidgets(3));
      expect(
        [for (final card in tester.widgetList<EventCard>(cards)) card.upcoming],
        [true, false, false],
      );
      expect(
        tester.getTopLeft(cards.at(2)).dy,
        greaterThan(tester.getBottomLeft(cards.at(1)).dy),
      );
      expect(
        tester.getSize(cards.at(0)).width,
        tester.getSize(cards.at(1)).width,
      );
    });

    testWidgets('the count of cancelled events is as tall as the Filters pill, '
        'also with enlarged text', (tester) async {
      await pumpEventScreen(
        tester,
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(2),
          ),
          child: EventsOverviewView(sections: _sections(), cancelled: 3),
        ),
      );
      expect(
        tester.getSize(find.widgetWithText(DsPill, '3 cancelled')).height,
        tester.getSize(find.byKey(tabSectionHeaderFiltersKey)).height,
      );
    });

    testWidgets('as tiles, every section has the same ones, and the switch '
        'stands once', (tester) async {
      var compact = true;
      await pumpEventScreen(
        tester,
        StatefulBuilder(
          builder: (context, setState) => EventsOverviewView(
            sections: _sections(),
            compact: compact,
            onToggleCompact: () => setState(() => compact = !compact),
          ),
        ),
        size: const Size(1600, 1400),
      );
      expect(find.byType(EventTile), findsNothing);
      await tester.tap(find.byTooltip('Photo tiles'));
      await tester.pumpAndSettle();

      expect(find.byType(EventCard), findsNothing);
      final tiles = find.byType(EventTile);
      expect(tiles, findsNWidgets(3));
      expect(
        {for (final it in tiles.evaluate()) it.size!.width},
        hasLength(1),
      );

      final heading = tester.getRect(find.text('Upcoming'));
      final toggle = find.byTooltip('Compact list');
      expect(tester.getRect(toggle).center.dy, heading.center.dy);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.byType(EventCard), findsNWidgets(3));
    });

    testWidgets('a search shows the note it may have matched', (tester) async {
      await pumpEventScreen(tester, EventsOverviewView(sections: _sections()));
      expect(find.text('Goal: sub-4:00.'), findsNothing);

      await pumpEventScreen(
        tester,
        EventsOverviewView(sections: _sections(), query: 'goal'),
      );
      expect(find.text('Goal: sub-4:00.'), findsOneWidget);
    });

    testWidgets('invokes onOpenEvent with the tapped event', (tester) async {
      EventCardData? opened;
      await pumpEventScreen(
        tester,
        EventsOverviewView(
          sections: _sections(),
          onOpenEvent: (e) => opened = e,
        ),
        size: const Size(1280, 1400),
      );
      await tester.tap(find.text('Team Offsite'));
      expect(opened?.id, 'e2');
    });

    testWidgets(
      'builds grid cards lazily so a large event set does not mount them all',
      (tester) async {
        // The overview can hold hundreds of events. Eager rendering would build
        // every card and fire every full-resolution cover decode at once, which
        // OOM-kills the app on phones. The grid must build lazily.
        final manyEvents = [
          for (var i = 0; i < 200; i++)
            buildEventCardData(
              id: 'e$i',
              title: 'Event $i',
              coverImage: testImage(),
            ),
        ];
        // pumpEventScreen defaults to a 390x844 phone viewport.
        await pumpEventScreen(
          tester,
          EventsOverviewView(
            sections: [EventSection(title: '2026', events: manyEvents)],
          ),
        );

        // Only a viewport's worth (plus the sliver cache) is instantiated — far
        // fewer than the 200 events. Eager rendering would build all 200.
        final built = find.byType(EventCard).evaluate().length;
        expect(built, greaterThan(0));
        expect(built, lessThan(50));
      },
    );

    testWidgets('fires onLoadMore when scrolled near the bottom', (
      tester,
    ) async {
      var loadMoreCalls = 0;
      final events = [
        for (var i = 0; i < 12; i++)
          buildEventCardData(
            id: 'e$i',
            title: 'Event $i',
            coverImage: testImage(),
          ),
      ];
      await pumpEventScreen(
        tester,
        EventsOverviewView(
          sections: [EventSection(title: '2026', events: events)],
          onLoadMore: () => loadMoreCalls++,
        ),
      );

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
      await tester.pump();

      expect(loadMoreCalls, greaterThan(0));
    });

    testWidgets('shows a trailing progress indicator while loading more', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventsOverviewView(
          sections: [
            EventSection(
              title: '2026',
              events: [buildEventCardData(coverImage: testImage())],
            ),
          ],
          onLoadMore: () {},
          isLoadingMore: true,
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
