import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  /// The penguin year, with a photo of everything in [photos].
  TunnelMonthBook bookOf({
    Map<String, TunnelMark> marks = const {},
    bool showQuiet = false,
    Set<String> photos = const {'seals', 'feast', 'snow'},
  }) {
    final sources = penguinTunnelSources(
      marks: marks,
      checkIns: penguinCheckIns(),
    );
    return TunnelMonthBook(
      buildTunnelYears([
        TunnelSources(
          now: sources.now,
          categories: sources.categories,
          projects: sources.projects,
          people: sources.people,
          checkIns: sources.checkIns,
          marks: sources.marks,
          events: [
            for (final it in sources.events)
              TunnelEventSource(
                id: it.id,
                at: it.at,
                title: it.title,
                projectId: it.projectId,
                categoryId: it.categoryId,
                personIds: it.personIds,
                photoPath: photos.contains(it.id) ? '${it.id}.webp' : null,
                stars: it.id == 'seals' ? 5 : 1,
              ),
          ],
        ),
      ], showQuiet: showQuiet),
    );
  }

  final book = bookOf();
  List<String> ids(List<TunnelMoment> moments) => [
    for (final it in moments) it.id,
  ];

  test('a month begins with its events, the strongest with a photo first', () {
    final november = book[DateTime(2026, 11, 20)];
    expect(november.month, DateTime(2026, 11));
    expect(november.hero!.id, 'seals');
    // From the first day of the month to the last.
    expect(ids(november.events), ['feast', 'snow']);
    expect(november.ended!.title, 'Ice shelf expedition');
    expect(november.voice, isNull);
    expect(november.others, isEmpty);
    expect(november.count, 4);
  });

  test('what was said is there once: the best words, and the rest', () {
    final december = book[DateTime(2026, 12)];
    expect(december.voice!.checkIn!.quote, isNotNull);
    expect(december.others, isNotEmpty);
    expect(ids(december.others), isNot(contains(december.voice!.id)));
    // The planner's own summary stays a point of light.
    expect(
      ids(december.others),
      isNot(contains('day_agent_summary:dayplan-2026-12-18')),
    );
    // Without a photo there is no hero, and nothing is lost.
    expect(december.hero, isNull);
    expect(
      december.count,
      december.events.length + 1 + december.others.length,
    );
  });

  test('a memory kept quiet is not in it, also while they are shown', () {
    for (final showQuiet in [false, true]) {
      final november = bookOf(
        marks: {'seals': TunnelMark.quiet},
        showQuiet: showQuiet,
      )[DateTime(2026, 11)];
      expect(november.hero!.id, isNot('seals'));
      expect(ids(november.events), isNot(contains('seals')));
      expect(november.count, 3);
    }
  });

  test('of what ended, a trip goes before a project', () {
    TunnelMoment ended(String id, TunnelCurrentKind kind, double weight) =>
        TunnelMoment(
          id: id,
          at: DateTime(2026, 11, 3),
          title: id,
          cue: '',
          weight: weight,
          isSummary: true,
          summaryKind: kind,
        );
    final month = TunnelMonth(DateTime(2026, 11), [
      ended('launch', TunnelCurrentKind.project, 1),
      ended('shelf', TunnelCurrentKind.trip, 0.2),
    ], const []);
    expect(month.ended!.id, 'shelf');
    expect(ids(month.others), ['launch']);
    expect(month.hero, isNull);
  });

  test('its time is that of its own days, the most first', () {
    final now = DateTime(2026, 12, 21, 12);
    final month = TunnelMonthBook(
      buildTunnelYears([
        TunnelSources(
          now: now,
          categories: [
            for (final (place, id) in ['colony', 'choir'].indexed)
              TunnelCategorySource(
                id: id,
                name: id,
                color: Colors.teal,
                place: place,
                weekSeconds: List.filled(tunnelWeekCount, 60),
              ),
          ],
          daySeconds: {
            DateTime(2026, 10, 31): const {'choir': 9000},
            DateTime(2026, 11): const {'choir': 600, 'colony': 1000},
            DateTime(2026, 11, 30): const {'colony': 200, null: 60},
            DateTime(2026, 12): const {'choir': 9000},
          },
        ),
      ]),
    )[DateTime(2026, 11)];
    expect(
      [for (final it in month.times) (it.category?.id, it.seconds)],
      [('colony', 1200), ('choir', 600), (null, 60)],
    );
    expect(month.seconds, 1860);
    // Time alone is no memory.
    expect(month.count, 0);
  });

  group('the pages', () {
    TunnelMonthBook lived({
      DateTime? first,
      List<int> years = const [],
      int lifeWeeks = tunnelWeekCount,
      int read = 1,
    }) => TunnelMonthBook(
      buildTunnelYears(
        [
          for (var back = 0; back < read; back++)
            TunnelSources(
              now: penguinTunnelNow.subtract(Duration(days: 364 * back)),
            ),
        ],
        lifeWeeks: lifeWeeks,
        lifeYears: years,
        firstEntry: first,
      ),
    );

    test('go from this month back to that of the first entry', () {
      final book = lived(
        first: DateTime(2024, 10, 5),
        years: const [2026, 2025, 2024],
        lifeWeeks: 120,
      );
      expect(book.latest, DateTime(2026, 12));
      expect(book.earliest, DateTime(2024, 10));
      expect(book.years, [2026, 2025, 2024]);
      expect(book.monthsOf(2026).first, DateTime(2026, 12));
      expect(book.monthsOf(2026), hasLength(12));
      expect(book.monthsOf(2024), [
        DateTime(2024, 12),
        DateTime(2024, 11),
        DateTime(2024, 10),
      ]);
      expect(book.monthsOf(2027), isEmpty);
      expect(book.has(DateTime(2027)), isFalse);
      // Only the last year is there so far.
      expect(book.isRead(DateTime(2026)), isTrue);
      expect(book.isRead(DateTime(2025, 12)), isFalse);
      expect(book.isCut(2024), isFalse);
    });

    test('of a new user are the months the tunnel holds all of', () {
      final book = lived();
      expect(book.earliest, DateTime(2026));
      expect(book.years, [2026]);
      expect(book.isCut(2026), isFalse);
      expect(book.isRead(DateTime(2026)), isTrue);
    });

    test('that could not be read are missing, and the year says so', () {
      final book = lived(years: const [2026, 2025, 2024]);
      expect(book.isCut(2026), isFalse);
      expect(book.isCut(2025), isTrue);
      expect(book.isCut(2024), isTrue);
      expect(book.monthsOf(2025), isEmpty);
      expect(book.openingOf(2025), isNull);
    });

    test('open at the latest month with a memory', () {
      expect(lived().openingOf(2026), DateTime(2026, 12));
      final quiet = TunnelMonthBook(
        buildTunnelYears([
          TunnelSources(
            now: penguinTunnelNow,
            events: [
              TunnelEventSource(
                id: 'dive',
                at: DateTime(2026, 9, 4),
                title: 'Dive',
              ),
            ],
          ),
        ]),
      );
      expect(quiet.openingOf(2026), DateTime(2026, 9));
    });
  });
}
