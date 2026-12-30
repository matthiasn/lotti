import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_detail_view.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:lotti/features/events/ui/widgets/event_passive_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_people_row.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_gallery.dart';
import 'package:lotti/features/events/ui/widgets/event_places_section.dart';
import 'package:lotti/features/events/ui/widgets/event_project_row.dart';
import 'package:lotti/features/events/ui/widgets/event_star_rating.dart';
import 'package:lotti/features/events/ui/widgets/event_timeline.dart';
import 'package:lotti/features/journal/ui/widgets/time_span_bar.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/screenshot_harness.dart';
import '../../test_utils.dart';

const _tallMobile = Size(390, 1640);
const _tallDesktop = Size(1280, 1480);

/// An empty (just-created) event: status only, no cover, summary, timeline or
/// tasks — the case that must still offer affordances rather than a blank void.
EventDetailData _emptyData() => EventDetailData(
  card: buildEventCardData(
    title: 'Test Event',
    status: EventStatus.tentative,
    stars: 0,
    categoryName: null,
    summary: null,
    location: null,
  ),
  whenLabel: 'Sat, 20 Jun 2026 · 18:22',
);

void main() {
  // Where a title wraps decides how tall the cover is.
  setUpAll(loadAppFonts);

  group('EventDetailView', () {
    testWidgets('renders hero identity: title, category, status, rating', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );

      expect(find.text("Anna's 30th Birthday"), findsOneWidget);
      expect(find.text('Friends'), findsOneWidget);
      // Status is always shown now (it's editable); default is completed.
      expect(find.text('Completed'), findsOneWidget);
      // The hero carries the single date/time line (from whenLabel).
      expect(find.text('19:30 – 02:00 · 18 friends'), findsOneWidget);
      // A completed event shows its rating.
      expect(find.byType(EventStarRating), findsOneWidget);
    });

    testWidgets('the rating shares one row with the category and status '
        'pills, not a row of its own under the date', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallDesktop,
      );

      final stars = tester.getRect(find.byType(EventStarRating));
      final status = tester.getRect(find.text('Completed'));
      final category = tester.getRect(find.text('Friends'));
      final date = tester.getRect(find.text('19:30 – 02:00 · 18 friends'));

      // Same row: the stars' vertical band overlaps the pills' centre line,
      // and they sit to the right of the status pill.
      expect(stars.top, lessThan(status.center.dy));
      expect(stars.bottom, greaterThan(status.center.dy));
      expect(stars.left, greaterThan(status.right));
      expect(status.left, greaterThan(category.right));
      // …and that row is above the title and date, not below the date line
      // as the stars used to be.
      expect(stars.bottom, lessThan(date.top));
      // Left-aligned with the hero content rather than centred on it.
      expect(stars.left - status.right, lessThan(category.width));
    });

    testWidgets('the recap one-liner reads under the title', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          recapOneLiner: 'Rooftop surprise, cake at midnight.',
        ),
        size: _tallMobile,
      );

      final oneLiner = find.text('Rooftop surprise, cake at midnight.');
      expect(oneLiner, findsOneWidget);
      final title = tester.getRect(find.text("Anna's 30th Birthday"));
      final line = tester.getRect(oneLiner);
      final date = tester.getRect(find.text('19:30 – 02:00 · 18 friends'));
      expect(line.top, greaterThanOrEqualTo(title.bottom));
      expect(line.bottom, lessThanOrEqualTo(date.top));
    });

    testWidgets('a blank recap one-liner renders exactly like none', (
      tester,
    ) async {
      List<String?> heroTexts() => tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(FlexibleSpaceBar),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data)
          .toList();

      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      final withoutRecap = heroTexts();

      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData(), recapOneLiner: '  \n '),
        size: _tallMobile,
      );

      expect(heroTexts(), withoutRecap);
    });

    group('project', () {
      testWidgets('follows the people, under a title of its own', (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(),
            people: const [EventPerson(id: 'pip', name: 'Pip Penguin')],
            onEditPeople: () {},
            project: (id: 'waddle', title: 'Project Waddle'),
            onEditProject: () {},
          ),
          size: _tallMobile,
        );
        final title = tester.getRect(find.text('Project'));
        final people = tester.getRect(find.byType(EventPeopleRow));
        expect(title.top, greaterThan(people.bottom));
        expect(
          tester.getRect(find.byType(EventProjectRow)).bottom,
          lessThan(tester.getRect(find.text('Timeline')).top),
        );
        expect(find.text('Add to project'), findsNothing);
      });

      testWidgets('with neither, the two chips that add them share a row', (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(),
            onEditPeople: () {},
            onEditProject: () {},
          ),
          size: const Size(800, 2400),
        );
        expect(find.text('Project'), findsNothing);
        expect(
          tester.getRect(find.text('Add to project')).top,
          tester.getRect(find.text('Add people')).top,
        );
      });
    });

    group('people', () {
      const people = [
        EventPerson(id: 'pip', name: 'Pip Penguin'),
        EventPerson(id: 'rocko', name: 'Rocko'),
      ];

      testWidgets('who it was with sits between the summary and the timeline', (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(),
            people: people,
            onEditPeople: () {},
          ),
          size: _tallMobile,
        );

        expect(find.text('People'), findsOneWidget);
        expect(find.byType(EventPeopleRow), findsOneWidget);
        final header = tester.getRect(find.text('People'));
        final summary = tester.getRect(
          find.text('A surprise 30th for Anna on the rooftop.'),
        );
        final timeline = tester.getRect(find.text('Timeline'));
        expect(header.top, greaterThan(summary.bottom));
        expect(header.bottom, lessThan(timeline.top));
        expect(
          tester.widget<EventPeopleRow>(find.byType(EventPeopleRow)).people,
          people,
        );
      });

      testWidgets('with no one linked only the Add people chip shows', (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(data: buildEventDetailData(), onEditPeople: () {}),
          size: _tallMobile,
        );

        expect(find.text('People'), findsNothing);
        expect(find.text('Add people'), findsOneWidget);
      });

      testWidgets('read-only with no one linked shows nothing of it', (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(data: buildEventDetailData()),
          size: _tallMobile,
        );

        expect(find.byType(EventPeopleRow), findsNothing);
        expect(find.text('Add people'), findsNothing);
      });

      testWidgets('a person chip opens that person', (tester) async {
        final opened = <String>[];
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(),
            people: people,
            onOpenPerson: opened.add,
          ),
          size: _tallMobile,
        );

        await tester.tap(find.text('Rocko'));

        expect(opened, ['rocko']);
      });
    });

    group('places', () {
      Geolocation place(double latitude) => Geolocation(
        createdAt: DateTime(2026, 5, 12, 20),
        latitude: latitude,
        longitude: 13.4,
        geohashString: '',
      );

      testWidgets('without a located entry there is no section', (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(data: buildEventDetailData()),
          size: _tallMobile,
        );

        expect(find.text('Places'), findsNothing);
        expect(find.byType(EventPlacesSection), findsNothing);
      });

      testWidgets('the switch outlives a section appearing above it and a '
          'first task beside it, and not a turn to another event', (
        tester,
      ) async {
        // None of the places is from during the event, so a map means all, which
        // the switch is on for until it is turned off.
        bool showsAll() => find.byType(MapWidget).evaluate().isNotEmpty;
        Future<void> tapAndSettle(Finder finder) async {
          await tester.tap(finder);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }

        Future<void> pump({
          String eventId = 'e1',
          List<EventPerson> people = const [],
          List<Task> tasks = const [],
        }) => pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(
              card: buildEventCardData(id: eventId),
              places: [place(52.5), place(52.4)],
              tasks: tasks,
            ),
            people: people,
          ),
          size: _tallDesktop,
        );

        await pump();
        expect(find.text('Places'), findsOneWidget);
        expect(showsAll(), isTrue);
        final menu = find.descendant(
          of: find.byType(EventPlacesSection),
          matching: find.byIcon(LottiIcons.moreVertical),
        );
        await tester.ensureVisible(menu);
        await tester.pump();
        await tapAndSettle(menu);
        await tapAndSettle(find.byType(DesignSystemToggle));
        await tapAndSettle(find.byTooltip('Close'));
        expect(find.byType(DesignSystemToggle), findsNothing);
        expect(showsAll(), isFalse);

        await pump(
          people: const [EventPerson(id: 'pip', name: 'Pip')],
        );
        expect(showsAll(), isFalse);

        // The first task opens the rail: one column becomes two.
        await pump(
          tasks: [eventTestTask(id: 'task-1', title: 'Book it')],
        );
        expect(find.text('Book it'), findsOneWidget);
        expect(showsAll(), isFalse);

        await pump(eventId: 'e2');
        expect(showsAll(), isTrue);
      });
    });

    testWidgets('photos and a first task arriving out of sight leave the '
        'timeline where it is', (tester) async {
      Future<void> pump({
        List<EventPhoto> photos = const [],
        List<Task> tasks = const [],
      }) => pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            photos: photos,
            tasks: tasks,
            timeline: [
              for (var i = 0; i < 20; i++)
                EventTimelineEntry(
                  timeLabel: '20:15',
                  kind: EventTimelineKind.note,
                  entryId: 'note-$i',
                  text: 'Note $i',
                ),
            ],
          ),
        ),
        size: const Size(390, 700),
      );
      double read() => tester.getTopLeft(find.text('Note 19')).dy;

      await pump();
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      final top = read();
      final offset = position.pixels;

      final photos = [EventPhoto(testImage(), id: 'p1')];
      await pump(photos: photos);
      expect(read(), closeTo(top, .1));
      expect(position.pixels, greaterThan(offset + 20));
      final withPhotos = position.pixels;

      await pump(
        photos: photos,
        tasks: [eventTestTask(id: 'task-1', title: 'Book it')],
      );
      expect(read(), closeTo(top, .1));
      expect(position.pixels, greaterThan(withPhotos + 20));
    });

    testWidgets('hides the rating on a fresh, not-yet-happened event', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: _emptyData()),
        size: _tallMobile,
      );
      // A tentative event with no rating yet shows no stars.
      expect(find.byType(EventStarRating), findsNothing);
    });

    testWidgets('tapping the date opens the date-time picker', (tester) async {
      var dateTaps = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(data: _emptyData(), onTapDateTime: () => dateTaps++),
        size: _tallMobile,
      );
      await tester.tap(find.text('Sat, 20 Jun 2026 · 18:22'));
      expect(dateTaps, 1);
    });

    testWidgets('capitalizes the status label for any status', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(
              status: EventStatus.ongoing,
              coverImage: testImage(),
            ),
          ),
        ),
        size: _tallMobile,
      );
      expect(find.text('Ongoing'), findsOneWidget);
    });

    testWidgets('renders the meta line and the passive summary', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      expect(find.text('19:30 – 02:00 · 18 friends'), findsOneWidget);
      expect(find.text('Summary'), findsOneWidget);
      expect(
        find.text('A surprise 30th for Anna on the rooftop.'),
        findsOneWidget,
      );
    });

    testWidgets('renders all three timeline entry kinds', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );

      expect(find.text('Timeline'), findsOneWidget);
      final caption = tester.widget<Text>(find.text('The reveal moment.'));
      expect(caption.style?.fontStyle, isNot(FontStyle.italic));
      expect(find.text("Anna's speech."), findsOneWidget);
      // A voice memo reads as what was said; it plays from its entry.
      expect(find.byIcon(LottiIcons.playCircled), findsNothing);
      expect(find.text('21:30 · Voice note · 0:42'), findsOneWidget);
      expect(find.text('Toast from Dad'), findsOneWidget);
    });

    testWidgets('renders a time-recording beat as a span with its duration', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            timeline: const [
              EventTimelineEntry(
                timeLabel: '13:00',
                kind: EventTimelineKind.timeRecording,
                entryId: 'tr-1',
                endTimeLabel: '15:30',
                durationLabel: '2h 30m',
                text: 'Wandered the festival.',
              ),
            ],
          ),
        ),
        size: _tallMobile,
      );

      expect(find.byType(TimeSpanBar), findsOneWidget);
      expect(find.text('2h 30m'), findsOneWidget);
      expect(find.text('15:30'), findsOneWidget);
      expect(find.text('Wandered the festival.'), findsOneWidget);
    });

    testWidgets(
      'a time-recording beat without span labels falls back to text',
      (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(
              timeline: const [
                EventTimelineEntry(
                  timeLabel: '13:00',
                  kind: EventTimelineKind.timeRecording,
                  entryId: 'tr-x',
                  text: 'A note with no span labels.',
                  // endTimeLabel / durationLabel intentionally omitted.
                ),
              ],
            ),
          ),
          size: _tallMobile,
        );

        expect(find.text('A note with no span labels.'), findsOneWidget);
        expect(find.byType(TimeSpanBar), findsNothing);
      },
    );

    testWidgets(
      'renders tasks as the task page renders linked tasks: one card, '
      'divided rows with their status glyphs',
      (tester) async {
        await pumpEventScreen(
          tester,
          EventDetailView(data: buildEventDetailData()),
          size: _tallMobile,
        );
        expect(find.text('Tasks'), findsOneWidget);

        final rows = tester
            .widgetList<LinkedTaskRow>(find.byType(LinkedTaskRow))
            .toList();
        expect(
          rows.map((row) => row.data.task.data.title),
          ['Book the venue', 'Share the album'],
        );
        // Both rows share one section card, a divider between them.
        final card = find.ancestor(
          of: find.byType(LinkedTaskRow).first,
          matching: find.byType(DesignSystemSectionCard),
        );
        expect(card, findsOneWidget);
        expect(
          find.descendant(of: card, matching: find.byType(LinkedTaskRow)),
          findsNWidgets(2),
        );
        expect(
          find.descendant(of: card, matching: find.byType(DesignSystemDivider)),
          findsOneWidget,
        );
        // Each glyph carries its own task's status.
        final glyphs = tester
            .widgetList<StatusGlyph>(
              find.descendant(of: card, matching: find.byType(StatusGlyph)),
            )
            .map((glyph) => glyph.status)
            .toList();
        expect(glyphs.first, isA<TaskDone>());
        expect(glyphs.last, isA<TaskOpen>());
      },
    );

    testWidgets('renders tasks in both one- and two-column layouts', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      expect(find.text('Book the venue'), findsOneWidget);

      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallDesktop,
      );
      expect(find.text('Book the venue'), findsOneWidget);
    });

    for (final size in const [Size(402, 1640), Size(1440, 1480)]) {
      testWidgets('at ${size.width.toInt()} the photos follow the cover, '
          'before the question and the summary', (tester) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(
              photos: [
                for (var i = 0; i < 20; i++) EventPhoto(testImage(), id: 'p$i'),
              ],
            ),
            onSetNovelty: (_) {},
          ),
          size: size,
        );
        final strip = tester.getRect(find.byType(EventPhotoStrip));
        final cover = tester.getRect(find.byType(EventCoverImage).first);
        final question = tester.getRect(find.text('How new was it?'));
        final gutter = tester
            .element(find.byType(EventDetailView))
            .designTokens
            .spacing
            .step5;

        expect(strip.top, inInclusiveRange(cover.bottom, cover.bottom + 16));
        expect(question.top, greaterThan(strip.bottom));
        expect(
          tester.getRect(find.byType(EventPassiveSummaryCard)).top,
          greaterThan(strip.bottom),
        );
        // As wide as the cover, and the first photo on the page's edge.
        expect((strip.left, strip.right), (cover.left, cover.right));
        expect(
          tester.getRect(find.bySemanticsLabel('Photo 1 of 20')).left,
          size.width < kEventsWideMinWidth ? gutter : cover.left,
        );
      });
    }

    testWidgets('no strip when there are no photos', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      expect(find.byType(EventPhotoStrip), findsNothing);
    });

    testWidgets('on a phone the tasks stand above the timeline', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      expect(
        tester.getRect(find.text('Share the album')).bottom,
        lessThan(tester.getRect(find.text('Timeline')).top),
      );
    });

    testWidgets(
      'an empty event keeps the Timeline header over a quiet hint and shows '
      'no Tasks section',
      (tester) async {
        await pumpEventScreen(
          tester,
          EventDetailView(data: _emptyData()),
          size: _tallMobile,
        );

        expect(find.text('Timeline'), findsOneWidget);
        final hint = find.text('Add photos, notes or a voice memo');
        expect(hint, findsOneWidget);
        // The hint points at the bottom bar; it is not an add button itself.
        expect(
          find.ancestor(of: hint, matching: find.byType(InkWell)),
          findsNothing,
        );
        expect(find.byIcon(LottiIcons.add), findsNothing);
        // The hint spans the column like the cards above it, not a pill
        // hugging its sentence.
        final hintRect = tester.getRect(
          find.ancestor(of: hint, matching: find.byType(Material)).first,
        );
        final viewRect = tester.getRect(find.byType(EventDetailView));
        final inset = tester.element(hint).designTokens.spacing.step5;
        expect(hintRect.left, viewRect.left + inset);
        expect(hintRect.right, viewRect.right - inset);
        // Nothing to list, nothing to invite: the section waits for the
        // first task, which the bar adds.
        expect(find.text('Tasks'), findsNothing);
        expect(find.text('Link a prep or follow-up task'), findsNothing);
      },
    );

    testWidgets('no section carries an add button of its own', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(photos: [EventPhoto(testImage())]),
        ),
        size: _tallMobile,
      );

      // Photos, Timeline and Tasks all render — none with an "Add".
      expect(find.byType(EventPhotoStrip), findsOneWidget);
      expect(find.text('Timeline'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Add'), findsNothing);
    });

    testWidgets(
      'a wide body splits into a tasks rail only once there are tasks',
      (tester) async {
        await pumpEventScreen(
          tester,
          EventDetailView(data: buildEventDetailData()),
          size: _tallDesktop,
        );
        final tokens = tester
            .element(find.byType(EventDetailView))
            .designTokens;
        // The 1080 content cap minus the body's side insets; the rail is its
        // fixed 320 plus the gutter beside it.
        final contentWidth = kEventsContentMaxWidth - 2 * tokens.spacing.step5;
        final railWidth = 320 + tokens.spacing.step6;

        // Tasks beside the timeline, which gives up the rail's width.
        expect(
          tester.getRect(find.text('Tasks')).left,
          greaterThan(tester.getRect(find.text('Timeline')).right),
        );
        expect(
          tester.getSize(find.byType(EventTimeline)).width,
          contentWidth - railWidth,
        );

        await pumpEventScreen(
          tester,
          EventDetailView(data: buildEventDetailData(tasks: const [])),
          size: _tallDesktop,
        );
        // No tasks: one column at full width, no empty rail beside it.
        expect(find.text('Tasks'), findsNothing);
        expect(tester.getSize(find.byType(EventTimeline)).width, contentWidth);
      },
    );

    testWidgets('offers an add-cover affordance only when there is no cover', (
      tester,
    ) async {
      var coverAdds = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(data: _emptyData(), onAddCover: () => coverAdds++),
        size: _tallMobile,
      );
      await tester.tap(find.byIcon(LottiIcons.addPhoto));
      expect(coverAdds, 1);

      // With a cover present, the add-cover affordance is gone.
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData(), onAddCover: () {}),
        size: _tallMobile,
      );
      expect(find.byIcon(LottiIcons.addPhoto), findsNothing);
    });

    testWidgets(
      'shows an additive "+ Category" placeholder when uncategorized',
      (
        tester,
      ) async {
        var categoryTaps = 0;
        await pumpEventScreen(
          tester,
          // _emptyData has no category; with onTapCategory wired the placeholder
          // chip appears.
          EventDetailView(
            data: _emptyData(),
            onTapCategory: () => categoryTaps++,
          ),
          size: _tallMobile,
        );
        expect(find.text('Category'), findsOneWidget);
        await tester.tap(find.text('Category'));
        expect(categoryTaps, 1);
      },
    );

    testWidgets("the event's language is a pill in the state row, named in "
        "the reader's language, that opens the picker", (tester) async {
      var languageTaps = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(languageCode: 'de'),
          ),
          onTapLanguage: () => languageTaps++,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.text('German'));
      expect(languageTaps, 1);
    });

    testWidgets('without a language, an additive "+ Language" chip, only '
        'while it can be set', (tester) async {
      var languageTaps = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onTapLanguage: () => languageTaps++,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.text('Language'));
      expect(languageTaps, 1);

      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      expect(find.text('Language'), findsNothing);
    });

    testWidgets('a language code this build does not know reads as its code', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(languageCode: 'tlh'),
          ),
        ),
        size: _tallMobile,
      );

      expect(find.text('tlh'), findsOneWidget);
    });

    testWidgets('reflects an external title change (rename round-trip)', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(title: 'First', coverImage: testImage()),
          ),
        ),
        size: _tallMobile,
      );
      expect(find.text('First'), findsOneWidget);

      // Re-pump with a new title (as after a rename persists) — the title field
      // syncs to the new value while not editing.
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(title: 'Second', coverImage: testImage()),
          ),
        ),
        size: _tallMobile,
      );
      expect(find.text('Second'), findsOneWidget);
    });

    testWidgets(
      'a photo timeline beat with no images degrades to its caption',
      (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(
              timeline: const [
                EventTimelineEntry(
                  timeLabel: '20:00',
                  kind: EventTimelineKind.photo,
                  entryId: 'x',
                  text: 'just a caption, no image',
                ),
              ],
            ),
          ),
          size: _tallMobile,
        );
        expect(find.text('just a caption, no image'), findsOneWidget);
      },
    );

    testWidgets('tapping the category and status pills opens their pickers', (
      tester,
    ) async {
      var categoryTaps = 0;
      var statusTaps = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onTapCategory: () => categoryTaps++,
          onTapStatus: () => statusTaps++,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.text('Friends'));
      await tester.tap(find.text('Completed'));
      expect(categoryTaps, 1);
      expect(statusTaps, 1);
    });

    testWidgets('tapping the title swaps in a field that commits a rename', (
      tester,
    ) async {
      final renames = <String>[];
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onRenameTitle: renames.add,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.text("Anna's 30th Birthday"));
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Anna turns 30');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(renames, ['Anna turns 30']);
    });

    testWidgets('setting a star rating reports the new value', (tester) async {
      final ratings = <double>[];
      await pumpEventScreen(
        tester,
        // A completed event surfaces the (interactive) rating.
        EventDetailView(data: buildEventDetailData(), onSetRating: ratings.add),
        size: _tallMobile,
      );

      // The third star sets three stars.
      await tester.tap(find.bySemanticsLabel('Rate 3 of 5 stars'));
      expect(ratings, [3.0]);
    });

    testWidgets('asks how new it was once the event took place, until it is '
        'answered; a tap on the answer takes it back', (tester) async {
      final said = <EventNovelty?>[];
      Future<void> show(EventCardData card) => pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(card: card),
          onSetNovelty: said.add,
        ),
        size: _tallMobile,
      );
      final question = find.text('How new was it?');
      await show(buildEventCardData(status: EventStatus.tentative, stars: 0));
      expect(question, findsNothing);

      await show(buildEventCardData());
      expect(question, findsOneWidget);
      await tester.tap(find.text('First time'));

      await show(buildEventCardData(novelty: EventNovelty.firstTime));
      expect(question, findsNothing);
      expect(find.text('Routine'), findsNothing);
      await tester.tap(find.text('First time'));
      expect(said, [EventNovelty.firstTime, null]);
    });

    testWidgets('shows how new it was without asking where it is read only', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      expect(find.text('How new was it?'), findsNothing);
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(novelty: EventNovelty.routine),
          ),
        ),
        size: _tallMobile,
      );
      expect(find.text('Routine'), findsOneWidget);
    });

    testWidgets('the overflow menu leads into the time tunnel', (tester) async {
      var shown = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onDelete: () {},
          onShowInTunnel: () => shown++,
        ),
        size: _tallMobile,
      );
      await tester.tap(find.byIcon(LottiIcons.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show in time tunnel'));
      await tester.pumpAndSettle();
      expect(shown, 1);
    });

    testWidgets('the overflow menu deletes the event', (tester) async {
      var deletes = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onDelete: () => deletes++,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.byIcon(LottiIcons.more));
      await tester.pumpAndSettle();
      // The unified menu every agent surface opens, not a Material popup.
      expect(
        find.ancestor(
          of: find.text('Delete event'),
          matching: find.byType(DesignSystemContextMenu),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Delete event'));
      await tester.pumpAndSettle();

      expect(deletes, 1);
    });

    // Once there is a cover — chosen or the newest-photo default — the hero
    // carries no cover chip: changing it lives in the overflow menu only.
    testWidgets('the hero offers no Set cover chip once a cover is set', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(coverImage: testImage()),
          ),
          onAddCover: () {},
          onChangeCover: () {},
        ),
        size: _tallMobile,
      );
      expect(find.text('Set cover'), findsNothing);
      expect(find.text('Add cover photo'), findsNothing);
    });

    testWidgets('the photo strip receives the set-cover handler', (
      tester,
    ) async {
      Future<bool> setCover(String id) async => true;
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            photos: [EventPhoto(testImage(), id: 'p1')],
          ),
          onSetCover: setCover,
        ),
        size: _tallMobile,
      );

      final strip = tester.widget<EventPhotoStrip>(
        find.byType(EventPhotoStrip),
      );
      expect(strip.onSetCover, same(setCover));
    });

    testWidgets('the overflow menu changes the cover', (tester) async {
      var changes = 0;
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onChangeCover: () => changes++,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.byIcon(LottiIcons.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change cover'));
      await tester.pumpAndSettle();

      expect(changes, 1);
    });

    // Every width the page is used at: phone, tablet, laptop, large monitor.
    for (final size in const [
      Size(402, 874),
      Size(834, 1112),
      Size(1440, 900),
      Size(2304, 1300),
    ]) {
      testWidgets('at ${size.width.toInt()} the header and the page share one '
          'column', (tester) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(
              card: buildEventCardData(coverImage: testImage()),
            ),
            onDelete: () {},
          ),
          size: size,
        );
        final gutter = tester
            .element(find.byType(EventDetailView))
            .designTokens
            .spacing
            .step5;
        final cover = tester.getRect(find.byType(EventCoverImage).first);
        final timeline = tester.getRect(find.byType(EventTimeline));
        final back = tester.getRect(find.byIcon(LottiIcons.back));
        if (size.width < kEventsWideMinWidth) {
          // The photo runs to the edges; its words stand on the page's gutter.
          expect(cover.width, size.width);
          expect(cover.top, 0);
          expect(
            tester.getRect(find.text("Anna's 30th Birthday")).left,
            timeline.left,
          );
          expect(timeline.left, gutter);
        } else {
          expect(cover.width, kEventsContentMaxWidth - 2 * gutter);
          expect(cover.center.dx, size.width / 2);
          expect(cover.top, greaterThanOrEqualTo(kToolbarHeight));
          expect(timeline.left, cover.left);
          expect(back.left, cover.left);
          expect(
            tester.getRect(find.byIcon(LottiIcons.more)).right,
            cover.right,
          );
        }
      });

      for (final scale in const [1.3, 2.0]) {
        testWidgets('at ${size.width.toInt()} text at $scale makes the cover '
            'taller instead of being cut off', (tester) async {
          await pumpEventScreen(
            tester,
            MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(scale),
              ),
              child: EventDetailView(
                data: buildEventDetailData(
                  card: buildEventCardData(
                    title: 'The long launch gala of the northern penguins',
                    coverImage: testImage(),
                  ),
                ),
                recapOneLiner: 'The habitat opened on time and all were there.',
                onTapCategory: () {},
                onTapStatus: () {},
                onTapLanguage: () {},
                onTapDateTime: () {},
                onSetRating: (_) {},
                onRenameTitle: (_) {},
              ),
            ),
            size: size,
          );
          await tester.pump();

          expect(tester.takeException(), isNull);
          final cover = tester.getRect(find.byType(EventCoverImage).first);
          final pill = tester.getRect(find.byType(EventOverlayPill).first);
          // Clear of the bar with its two buttons, and inside the picture.
          expect(pill.top, greaterThanOrEqualTo(kToolbarHeight));
          expect(pill.top, greaterThanOrEqualTo(cover.top));
          expect(
            tester.getRect(find.byIcon(LottiIcons.edit)).bottom,
            lessThanOrEqualTo(cover.bottom),
          );
        });
      }
    }

    testWidgets('every control over the cover is a button of full height that '
        'the keyboard reaches', (tester) async {
      final semantics = tester.ensureSemantics();
      final taps = <String>[];
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            card: buildEventCardData(languageCode: 'de'),
          ),
          onBack: () {},
          onDelete: () {},
          onTapCategory: () => taps.add('category'),
          onTapStatus: () => taps.add('status'),
          onTapLanguage: () => taps.add('language'),
          onTapDateTime: () => taps.add('date'),
          onRenameTitle: (_) {},
          onSetRating: (_) {},
          onAddCover: () => taps.add('cover'),
        ),
        size: _tallMobile,
      );

      for (final label in const [
        'Friends',
        'Completed',
        'German',
        "Anna's 30th Birthday",
        'Rate 3 of 5 stars',
        'Add cover photo',
      ]) {
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        expect(node.flagsCollection.isButton, isTrue, reason: label);
        expect(
          node.rect.height,
          greaterThanOrEqualTo(TapTargets.minimum),
          reason: label,
        );
      }
      for (final icon in [LottiIcons.back, LottiIcons.more]) {
        expect(
          tester.getSize(find.widgetWithIcon(IconButton, icon)),
          const Size.square(TapTargets.minimum),
        );
      }

      for (var i = 0; i < 20; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        // Enter would swap the title for its field or open a menu.
        final label = find.descendant(
          of: find.byWidget(
            FocusManager.instance.primaryFocus!.context!.widget,
          ),
          matching: find.byType(EventOverlayPill),
        );
        if (label.evaluate().isNotEmpty) {
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        }
      }
      // Twenty steps may come round again; the order is the row's.
      expect(taps.take(3), ['category', 'status', 'language']);
      semantics.dispose();
    });

    for (final size in const [Size(402, 874), Size(1440, 900)]) {
      testWidgets('at ${size.width.toInt()} the bar names the event once its '
          'title has scrolled away', (tester) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(
              timeline: [
                for (var i = 0; i < 20; i++)
                  EventTimelineEntry(
                    timeLabel: '20:$i',
                    kind: EventTimelineKind.note,
                    entryId: 'note-$i',
                    text: 'Speech $i',
                  ),
              ],
            ),
          ),
          size: size,
        );
        final barTitle = find.byKey(const ValueKey('event-bar-title'));
        expect(barTitle, findsNothing);

        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -420),
        );
        await tester.pump();
        await tester.pump(MotionDurations.short3);
        expect(
          tester.widget<Text>(barTitle).data,
          "Anna's 30th Birthday",
        );
        expect(tester.getRect(barTitle).bottom, lessThan(kToolbarHeight));

        await tester.drag(find.byType(CustomScrollView), const Offset(0, 800));
        await tester.pumpAndSettle();
        expect(barTitle, findsNothing);
      });
    }

    for (final (name, recap, scale) in const [
      ('with a recap', 'All were there.', 1.0),
      ('without a recap', null, 1.0),
      ('at text scale 2', 'All were there.', 2.0),
    ]) {
      testWidgets('$name the bar waits until the framed title is behind it', (
        tester,
      ) async {
        const size = Size(1280, 700);
        await pumpEventScreen(
          tester,
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
            ),
            child: EventDetailView(
              data: buildEventDetailData(
                timeline: [
                  for (var i = 0; i < 20; i++)
                    EventTimelineEntry(
                      timeLabel: '20:$i',
                      kind: EventTimelineKind.note,
                      entryId: 'note-$i',
                      text: 'Speech $i',
                    ),
                ],
              ),
              recapOneLiner: recap,
              onTapDateTime: () {},
            ),
          ),
          size: size,
        );
        await tester.pump();
        const title = "Anna's 30th Birthday";
        final barTitle = find.byKey(const ValueKey('event-bar-title'));
        final gone = tester.getRect(find.text(title)).bottom - kToolbarHeight;
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;

        void scrollTo(double offset) => position.jumpTo(offset);
        scrollTo(gone - 2);
        await tester.pump();
        expect(barTitle, findsNothing);

        scrollTo(gone + 2);
        await tester.pump();
        expect(barTitle, findsOneWidget);
      });
    }

    testWidgets('a title half typed outlives the pane growing past the framed '
        'width and back', (tester) async {
      final renames = <String>[];
      Future<void> show(Size size) => pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onRenameTitle: renames.add,
        ),
        size: size,
      );
      await show(const Size(834, 1112));
      await tester.tap(find.text("Anna's 30th Birthday"));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Anna turns');

      for (final size in const [Size(1280, 1112), Size(834, 1112)]) {
        await show(size);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.widgetWithText(TextField, 'Anna turns'), findsOneWidget);
      }
      expect(renames, isEmpty);

      await tester.enterText(find.byType(TextField), 'Anna turns 30');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(renames, ['Anna turns 30']);
    });

    testWidgets('a title of one line is a full-height target too', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(card: buildEventCardData(title: 'Gala')),
          onRenameTitle: (_) {},
        ),
        size: _tallMobile,
      );
      final target = find.ancestor(
        of: find.text('Gala'),
        matching: find.byType(InkWell),
      );
      expect(
        tester.getSize(target).height,
        greaterThanOrEqualTo(TapTargets.minimum),
      );
    });

    testWidgets('wires the back callback', (tester) async {
      var back = false;

      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onBack: () => back = true,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.byIcon(LottiIcons.back));

      expect(back, isTrue);
    });

    testWidgets('the passive summary sits on the flat section card, with no '
        'refresh it cannot honour', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );

      final card = find.byType(EventPassiveSummaryCard);
      expect(card, findsOneWidget);
      expect(
        find.descendant(
          of: card,
          matching: find.text('A surprise 30th for Anna on the rooftop.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.byType(DesignSystemSectionCard),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(LottiIcons.refresh), findsNothing);
    });

    testWidgets('timeline rows are inert when nothing opens them', (
      tester,
    ) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData()),
        size: _tallMobile,
      );
      final rows = tester.widgetList<DesignSystemTimelineRow>(
        find.byType(DesignSystemTimelineRow),
      );
      expect(rows, isNotEmpty);
      expect(rows.every((row) => row.onTap == null), isTrue);
    });

    testWidgets('tapping a timeline row opens its source entry', (
      tester,
    ) async {
      final opened = <String>[];
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(),
          onOpenTimelineEntry: opened.add,
        ),
        size: _tallMobile,
      );

      // Every row with a source entry is a door to it; the whole row is the
      // target, as on a goal's or a person's timeline.
      final rows = tester
          .widgetList<DesignSystemTimelineRow>(
            find.byType(DesignSystemTimelineRow),
          )
          .toList();
      expect(rows.where((row) => row.onTap != null), hasLength(3));
      await tester.tap(find.text("Anna's speech."));
      await tester.pump();

      expect(opened, ['note-1']);
    });

    testWidgets('tapping a linked task row opens that task', (tester) async {
      final opened = <String>[];
      await pumpEventScreen(
        tester,
        EventDetailView(
          data: buildEventDetailData(
            tasks: [
              eventTestTask(id: 'task-1', title: 'Book the venue', done: true),
              eventTestTask(id: 'task-2', title: 'Share the album'),
            ],
          ),
          onOpenTask: opened.add,
        ),
        size: _tallMobile,
      );

      await tester.tap(find.text('Share the album'));
      await tester.pump();
      expect(opened, ['task-2']);
    });

    group('bottom bar', () {
      const barKey = ValueKey('bar');
      const barHeight = 72.0;

      Scaffold scaffoldOf(WidgetTester tester) => tester.widget<Scaffold>(
        find.descendant(
          of: find.byType(EventDetailView),
          matching: find.byType(Scaffold),
        ),
      );

      /// The bottom inset the scroll view reserves: its last sliver.
      double reservedBottom(WidgetTester tester) {
        final scrollView = tester.widget<CustomScrollView>(
          find.descendant(
            of: find.byType(EventDetailView),
            matching: find.byType(CustomScrollView),
          ),
        );
        final trailing = scrollView.slivers.last;
        expect(trailing, isA<SliverPadding>());
        return ((trailing as SliverPadding).padding as EdgeInsets).bottom;
      }

      testWidgets(
        "docks the bar in the Scaffold's bottom slot over an extended body, "
        'flush with the bottom edge',
        (tester) async {
          await pumpEventScreen(
            tester,
            EventDetailView(
              data: buildEventDetailData(),
              bottomBar: const SizedBox(key: barKey, height: barHeight),
            ),
            size: _tallMobile,
          );

          final scaffold = scaffoldOf(tester);
          // The bar's glass blur samples the body painting behind it.
          expect(scaffold.extendBody, isTrue);
          expect(scaffold.bottomNavigationBar, isA<SizedBox>());
          final viewRect = tester.getRect(find.byType(EventDetailView));
          final barRect = tester.getRect(find.byKey(barKey));
          expect(barRect.bottom, viewRect.bottom);
          expect(barRect.left, viewRect.left);
          expect(barRect.right, viewRect.right);
        },
      );

      testWidgets("the trailing sliver consumes exactly the bar's height", (
        tester,
      ) async {
        await pumpEventScreen(
          tester,
          EventDetailView(
            data: buildEventDetailData(),
            bottomBar: const SizedBox(key: barKey, height: barHeight),
          ),
          size: _tallMobile,
        );

        // With extendBody the Scaffold publishes the bar's height as the
        // body's bottom inset; the last section scrolls clear of the bar.
        expect(reservedBottom(tester), barHeight);
      });

      testWidgets('without a bar the bottom edge is bare and nothing is '
          'reserved', (tester) async {
        await pumpEventScreen(
          tester,
          EventDetailView(data: buildEventDetailData()),
          size: _tallMobile,
        );

        expect(scaffoldOf(tester).bottomNavigationBar, isNull);
        expect(reservedBottom(tester), 0);
      });
    });

    testWidgets('hides summary when none is provided', (tester) async {
      await pumpEventScreen(
        tester,
        EventDetailView(data: buildEventDetailData(summary: null)),
        size: _tallMobile,
      );
      expect(find.text('Summary'), findsNothing);
      expect(find.byIcon(LottiIcons.refresh), findsNothing);
    });
  });
}
