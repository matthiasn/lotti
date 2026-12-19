import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/ui/model/people_list_model.dart';

/// A Thursday, mid-morning — every date below is relative to it.
final _now = DateTime(2026, 8, 13, 10, 30);
final _trackingStart = DateTime(2026, 6, 1, 9);

/// One generated person, before it gets an id.
typedef _Spec = ({
  bool important,
  int statusIndex,
  int? cadenceDays,
  int? daysSinceLastCheckIn,
});

RelationshipListItem _itemFrom(
  String id,
  _Spec spec, {
  DateTime? trackingStart,
}) {
  final start = trackingStart ?? _trackingStart;
  final status = switch (spec.statusIndex) {
    0 => RelationshipStatus.active(id: 's-$id', createdAt: start, utcOffset: 0),
    1 => RelationshipStatus.dormant(
      id: 's-$id',
      createdAt: start,
      utcOffset: 0,
    ),
    _ => RelationshipStatus.archived(
      id: 's-$id',
      createdAt: start,
      utcOffset: 0,
    ),
  };
  final lastAt = spec.daysSinceLastCheckIn == null
      ? null
      : _now.subtract(Duration(days: spec.daysSinceLastCheckIn!, hours: 1));
  return (
    relationship: RelationshipEntry(
      meta: Metadata(
        id: id,
        createdAt: start,
        updatedAt: start,
        dateFrom: start,
        dateTo: start,
      ),
      data: RelationshipData(
        title: id,
        important: spec.important,
        checkInCadenceDays: spec.cadenceDays,
        status: status,
      ),
    ),
    lastMeeting: null,
    lastCheckIn: lastAt == null
        ? null
        : CheckInEntry(
            meta: Metadata(
              id: 'check-$id',
              createdAt: lastAt,
              updatedAt: lastAt,
              dateFrom: lastAt,
              dateTo: lastAt,
            ),
            data: CheckInData(
              relationshipId: id,
              interactionType: CheckInInteractionType.call,
            ),
          ),
  );
}

List<RelationshipListItem> _itemsFrom(List<_Spec> specs) => [
  for (final (index, spec) in specs.indexed) _itemFrom('p$index', spec),
];

extension _AnyPeople on glados.Any {
  glados.Generator<_Spec> get personSpec =>
      glados.any.combine5<bool, int, int, int, int, _Spec>(
        glados.any.bool,
        glados.IntAnys(this).intInRange(0, 3),
        glados.IntAnys(this).intInRange(0, 5),
        glados.IntAnys(this).intInRange(0, 120),
        glados.IntAnys(this).intInRange(0, 3),
        (important, statusIndex, cadenceIndex, daysAgo, hasCheckIn) => (
          important: important,
          statusIndex: statusIndex,
          cadenceDays: const [null, 7, 14, 30, 90][cadenceIndex],
          daysSinceLastCheckIn: hasCheckIn == 0 ? null : daysAgo,
        ),
      );

  glados.Generator<List<_Spec>> get people => glados.any.list(personSpec);
}

void main() {
  group('personMatchesQuery', () {
    final at = DateTime(2026, 8);
    RelationshipEntry person(String title, {String? nickname}) =>
        RelationshipEntry(
          meta: Metadata(
            id: 'rel-$title',
            createdAt: at,
            updatedAt: at,
            dateFrom: at,
            dateTo: at,
          ),
          data: RelationshipData(
            title: title,
            nickname: nickname,
            status: RelationshipStatus.active(
              id: 's',
              createdAt: at,
              utcOffset: 0,
            ),
          ),
        );
    final pip = person('Commander Pip Frostbeak', nickname: 'Captain');

    test('matches the name anywhere in it, ignoring case and padding', () {
      expect(personMatchesQuery(pip, 'frost'), isTrue);
      expect(personMatchesQuery(pip, '  PIP '), isTrue);
    });

    test('matches the nickname the user calls them', () {
      expect(personMatchesQuery(pip, 'capt'), isTrue);
    });

    test('a blank query matches everyone; a stranger matches nobody', () {
      expect(personMatchesQuery(pip, '   '), isTrue);
      expect(personMatchesQuery(pip, 'walrus'), isFalse);
      expect(personMatchesQuery(person('Mo Krillson'), 'captain'), isFalse);
    });
  });

  group('peopleListSections — properties', () {
    glados.Glados(
      glados.any.people,
      glados.ExploreConfig(numRuns: 200),
    ).test('partitions the list: every person lands in exactly one band, '
        'bands are non-empty and in display order', (specs) {
      final items = _itemsFrom(specs);
      final sections = peopleListSections(items, now: _now);

      final ids = [
        for (final section in sections)
          for (final item in section.items) item.relationship.id,
      ];
      expect(ids.toSet(), {for (final item in items) item.relationship.id});
      expect(ids, hasLength(items.length));
      for (final section in sections) {
        expect(section.items, isNotEmpty);
      }
      final groupOrder = [for (final s in sections) s.group.index];
      expect(groupOrder, List.of(groupOrder)..sort());
      expect(groupOrder.toSet(), hasLength(groupOrder.length));
    }, tags: 'glados');

    glados.Glados(
      glados.any.people,
      glados.ExploreConfig(numRuns: 200),
    ).test('each band orders by the thing that band is about', (specs) {
      for (final section in peopleListSections(_itemsFrom(specs), now: _now)) {
        final items = section.items;
        for (var i = 1; i < items.length; i++) {
          final prev = items[i - 1];
          final next = items[i];
          switch (section.group) {
            // The band exists to be discharged: the longest wait leads, so
            // the reader's first row is the one they owe most.
            case PeopleListGroup.due:
              expect(
                peopleOverdueDaysOf(prev, now: _now),
                greaterThanOrEqualTo(peopleOverdueDaysOf(next, now: _now)!),
              );
            // The next commitment leads — the person the summary card
            // names as next due must be the first row under this heading,
            // or the list contradicts its own headline.
            case PeopleListGroup.onTrack:
              expect(
                peopleDueDateOf(prev, now: _now)!.isAfter(
                  peopleDueDateOf(next, now: _now)!,
                ),
                isFalse,
              );
            // Nobody here has a deadline, so recency is the only honest
            // order left.
            case PeopleListGroup.notEnrolled:
              expect(
                peopleRecencyOf(prev).isBefore(peopleRecencyOf(next)),
                isFalse,
              );
          }
        }
      }
    }, tags: 'glados');

    glados.Glados(
      glados.any.people,
      glados.ExploreConfig(numRuns: 200),
    ).test('the On track band leads with the person the summary card names '
        'as next due', (specs) {
      final items = _itemsFrom(specs);
      final summary = peopleSummaryOf(items, now: _now);
      final nextDue = summary.nextDue;
      if (nextDue == null) return;
      final onTrack = peopleListSections(items, now: _now)
          .where((s) => s.group == PeopleListGroup.onTrack)
          .expand((s) => s.items)
          .toList();
      if (onTrack.isEmpty) return;
      // The *date* is the contract, not the identity: two people due the
      // same day are both correct leads, and the card and the band break
      // that tie independently.
      expect(
        peopleDueDateOf(onTrack.first, now: _now),
        summary.nextDueAt,
        reason:
            'the card names when the next lapse falls; the band must lead '
            'with a person due then, not bury them mid-list',
      );
      expect(peopleDueDateOf(nextDue, now: _now), summary.nextDueAt);
    }, tags: 'glados');

    glados.Glados(
      glados.any.people,
      glados.ExploreConfig(numRuns: 200),
    ).test('mostOverdue is the longest lapse, and exists exactly when the '
        'due count does', (specs) {
      final items = _itemsFrom(specs);
      final summary = peopleSummaryOf(items, now: _now);
      expect(summary.mostOverdue != null, summary.dueNow > 0);
      final overdue = summary.mostOverdue;
      if (overdue == null) return;
      final worst = peopleOverdueDaysOf(overdue, now: _now)!;
      for (final item in items) {
        final days = peopleOverdueDaysOf(item, now: _now);
        if (days != null && days >= 0) {
          expect(days, lessThanOrEqualTo(worst));
        }
      }
    }, tags: 'glados');

    glados.Glados2(
      glados.any.people,
      glados.any.int,
      glados.ExploreConfig(numRuns: 200),
    ).test('is a pure function of the set of people, not their order', (
      specs,
      seed,
    ) {
      final items = _itemsFrom(specs);
      final shuffled = List.of(items)..shuffle(Random(seed));
      final a = peopleListSections(items, now: _now);
      final b = peopleListSections(shuffled, now: _now);
      List<List<String>> shape(List<PeopleListSection> sections) => [
        for (final s in sections)
          [s.group.name, for (final i in s.items) i.relationship.id],
      ];
      // Ties on recency are the only freedom left; make them deterministic
      // by id before comparing.
      List<List<String>> normalised(List<PeopleListSection> sections) => [
        for (final s in sections)
          [
            s.group.name,
            ...(s.items.map((i) => i.relationship.id).toList()..sort(
              (x, y) {
                final ix = s.items.firstWhere((i) => i.relationship.id == x);
                final iy = s.items.firstWhere((i) => i.relationship.id == y);
                final byRecency = peopleRecencyOf(
                  iy,
                ).compareTo(peopleRecencyOf(ix));
                return byRecency != 0 ? byRecency : x.compareTo(y);
              },
            )),
          ],
      ];
      expect(normalised(b), normalised(a));
      expect(shape(a).length, shape(b).length);
    }, tags: 'glados');

    glados.Glados(
      glados.any.people,
      glados.ExploreConfig(numRuns: 200),
    ).test('the band and the pill never disagree about a person', (specs) {
      for (final item in _itemsFrom(specs)) {
        final group = peopleListGroupOf(item, now: _now);
        final pill = peopleCadencePillOf(item, now: _now);
        final expectedGroup = switch (pill.kind) {
          PeopleCadencePillKind.overdue => PeopleListGroup.due,
          PeopleCadencePillKind.dueSoon ||
          PeopleCadencePillKind.onTrack => PeopleListGroup.onTrack,
          PeopleCadencePillKind.notEnrolled ||
          PeopleCadencePillKind.dormant ||
          PeopleCadencePillKind.archived => PeopleListGroup.notEnrolled,
        };
        expect(group, expectedGroup, reason: item.relationship.id);
        // Due ON the due day counts as due — the runtime's rule.
        if (pill.kind == PeopleCadencePillKind.overdue) {
          expect(pill.daysOver, greaterThanOrEqualTo(0));
        } else {
          expect(pill.daysOver, 0);
        }
        expect(pill.dueAt != null, pill.kind == PeopleCadencePillKind.dueSoon);
        // A person who is not enrolled has no deadline in any form.
        if (group == PeopleListGroup.notEnrolled) {
          expect(peopleDueDateOf(item, now: _now), isNull);
          expect(peopleOverdueDaysOf(item, now: _now), isNull);
        }
      }
    }, tags: 'glados');

    glados.Glados(
      glados.any.people,
      glados.ExploreConfig(numRuns: 200),
    ).test('the summary counts what the bands hold, and names the earliest '
        'due among the on-track people', (specs) {
      final items = _itemsFrom(specs);
      final sections = {
        for (final s in peopleListSections(items, now: _now)) s.group: s.items,
      };
      final summary = peopleSummaryOf(items, now: _now);
      final due = sections[PeopleListGroup.due] ?? const [];
      final onTrack = sections[PeopleListGroup.onTrack] ?? const [];
      final notEnrolled = sections[PeopleListGroup.notEnrolled] ?? const [];

      expect(summary.dueNow, due.length);
      expect(summary.enrolled, due.length + onTrack.length);
      expect(summary.notEnrolled, notEnrolled.length);

      final candidates = [
        for (final item in onTrack)
          if (peopleDueDateOf(item, now: _now) case final d?) (item, d),
      ];
      if (candidates.isEmpty) {
        expect(summary.nextDue, isNull);
        expect(summary.nextDueAt, isNull);
      } else {
        final earliest = candidates
            .map((c) => c.$2)
            .reduce((a, b) => a.isBefore(b) ? a : b);
        expect(summary.nextDueAt, earliest);
        expect(
          peopleDueDateOf(summary.nextDue!, now: _now),
          earliest,
        );
        expect(onTrack, contains(summary.nextDue));
      }
    }, tags: 'glados');
  });

  group('peopleCadencePillOf — the edges', () {
    RelationshipListItem person({
      bool important = true,
      int statusIndex = 0,
      int? cadenceDays = 7,
      int? daysAgo,
    }) => _itemFrom('x', (
      important: important,
      statusIndex: statusIndex,
      cadenceDays: cadenceDays,
      daysSinceLastCheckIn: daysAgo,
    ));

    test('one day past the cadence is overdue by one', () {
      final pill = peopleCadencePillOf(person(daysAgo: 8), now: _now);
      expect(pill.kind, PeopleCadencePillKind.overdue);
      expect(pill.daysOver, 1);
    });

    test('the due day itself already counts as due — the runtime marks the '
        'cadence due once the day is no longer before the due day, and the '
        'list must agree with the nudge it sends', () {
      // Weekly, contacted seven days ago (plus an hour): due today.
      final item = person(daysAgo: 7);
      final pill = peopleCadencePillOf(item, now: _now);
      expect(pill.kind, PeopleCadencePillKind.overdue);
      expect(pill.daysOver, 0);
      expect(peopleListGroupOf(item, now: _now), PeopleListGroup.due);
      expect(peopleSummaryOf([item], now: _now).dueNow, 1);
    });

    test('due seven days out is still "due soon"; eight is on track', () {
      // Weekly cadence, contacted today → due in seven days.
      expect(
        peopleCadencePillOf(person(daysAgo: 0), now: _now).kind,
        PeopleCadencePillKind.dueSoon,
      );
      // Fortnightly, contacted six days ago → due in eight.
      expect(
        peopleCadencePillOf(
          person(cadenceDays: 14, daysAgo: 6),
          now: _now,
        ).kind,
        PeopleCadencePillKind.onTrack,
      );
    });

    test('a person never contacted counts from the tracking start', () {
      // Tracking since 1 Jun, weekly: long lapsed by 13 Aug.
      final pill = peopleCadencePillOf(person(), now: _now);
      expect(pill.kind, PeopleCadencePillKind.overdue);
      expect(
        pill.daysOver,
        _now.difference(_trackingStart.add(const Duration(days: 7))).inDays,
      );
    });

    test('an enrolled person without a stored cadence follows the runtime '
        'default (ADR 0039 Decision 2) instead of being on track forever', () {
      // Tracking since 1 Jun with no cadence set: the runtime applies the
      // 30-day default, so by 13 Aug the cadence has lapsed — as the nudge
      // the runtime would send says.
      expect(
        effectiveCadenceDaysOf(person(cadenceDays: null).relationship),
        30,
      );
      final pill = peopleCadencePillOf(person(cadenceDays: null), now: _now);
      expect(pill.kind, PeopleCadencePillKind.overdue);
      expect(
        pill.daysOver,
        _now.difference(_trackingStart.add(const Duration(days: 30))).inDays,
      );
      // Contacted this morning, the default keeps them on track for a month.
      expect(
        peopleCadencePillOf(
          person(cadenceDays: null, daysAgo: 0),
          now: _now,
        ).kind,
        PeopleCadencePillKind.onTrack,
      );
    });

    test('not important is not enrolled, whatever the cadence says — and '
        'carries no deadline, because the runtime schedules none', () {
      final item = person(important: false, daysAgo: 40);
      final pill = peopleCadencePillOf(item, now: _now);
      expect(pill.kind, PeopleCadencePillKind.notEnrolled);
      expect(effectiveCadenceDaysOf(item.relationship), isNull);
      expect(peopleDueDateOf(item, now: _now), isNull);
    });

    test('an important but dormant or archived person is kept, not nurtured '
        '(ADR 0039)', () {
      expect(
        peopleCadencePillOf(
          person(statusIndex: 1, daysAgo: 40),
          now: _now,
        ).kind,
        PeopleCadencePillKind.dormant,
      );
      expect(
        peopleCadencePillOf(
          person(statusIndex: 2, daysAgo: 40),
          now: _now,
        ).kind,
        PeopleCadencePillKind.archived,
      );
      expect(
        peopleListGroupOf(person(statusIndex: 1), now: _now),
        PeopleListGroup.notEnrolled,
      );
    });
  });

  test('peopleSummaryOf on an empty list is all zeros and names no one', () {
    final summary = peopleSummaryOf(const [], now: _now);
    expect(summary.dueNow, 0);
    expect(summary.enrolled, 0);
    expect(summary.notEnrolled, 0);
    expect(summary.nextDue, isNull);
  });
}
