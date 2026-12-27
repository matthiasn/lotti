import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_matching.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  final at = DateTime(2026, 6, 6);
  TunnelEventSource event(
    String id, {
    List<String> personIds = const [],
    String? categoryId,
  }) => TunnelEventSource(
    id: id,
    at: at,
    title: id,
    personIds: personIds,
    categoryId: categoryId,
  );
  TunnelProjectSource project(String id, String categoryId) =>
      TunnelProjectSource(
        id: id,
        title: id,
        color: Colors.blue,
        createdAt: at,
        weekSeconds: const [],
        categoryId: categoryId,
      );
  final dive = event('dive', personIds: ['pebble', 'krill']);
  final soup = event('soup', personIds: ['krill'], categoryId: 'kitchen');
  final sources = TunnelSources(
    now: at,
    events: [dive, soup],
    projects: [project('shelf', 'colony'), project('menu', 'kitchen')],
    people: [
      for (final id in ['pebble', 'krill', 'flaps'])
        TunnelPersonSource(
          id: id,
          name: id,
          color: Colors.pink,
          checkIns: [at],
        ),
    ],
    categories: [
      for (final (place, id) in ['colony', 'kitchen', 'choir'].indexed)
        TunnelCategorySource(
          id: id,
          name: id,
          color: Colors.teal,
          place: place,
        ),
    ],
  );

  ({
    Set<String> events,
    Set<String> projects,
    Map<String, int> checkInsOf,
    Set<String> categories,
  })
  kept(TunnelFilterKind kind, String id) {
    final it = tunnelMatching(
      sources,
      sources.events,
      const {'dive': 'shelf'},
      TunnelFilter(kind, id),
    );
    return (
      events: {for (final event in it.events) event.id},
      projects: {for (final project in it.projects) project.id},
      checkInsOf: {
        for (final person in it.people) person.id: person.checkIns.length,
      },
      categories: {for (final category in it.categories) category.id},
    );
  }

  test('of a person, nobody else who was there runs along', () {
    final it = kept(TunnelFilterKind.person, 'pebble');
    expect(it.events, {'dive'});
    expect(it.projects, {'shelf'});
    expect(it.checkInsOf, {'pebble': 1});
    // The thread the project branches off.
    expect(it.categories, {'colony'});
  });

  test('of a project, who took part is lit there and nowhere else', () {
    final it = kept(TunnelFilterKind.project, 'shelf');
    expect(it.events, {'dive'});
    expect(it.projects, {'shelf'});
    expect(it.checkInsOf, {'pebble': 0, 'krill': 0});
    expect(it.categories, {'colony'});
  });

  test('of a category, events on its projects count as its own', () {
    final colony = kept(TunnelFilterKind.category, 'colony');
    expect(colony.events, {'dive'});
    expect(colony.projects, {'shelf'});
    final kitchen = kept(TunnelFilterKind.category, 'kitchen');
    expect(kitchen.events, {'soup'});
    expect(kitchen.projects, {'menu'});
    expect(kitchen.checkInsOf, {'krill': 0});
  });

  test('a post belongs to its category and to nobody', () {
    Iterable<String> posts(TunnelFilter? filter) => tunnelMatching(
      TunnelSources(
        now: at,
        checkIns: [
          penguinPost('soup', at, categoryId: 'kitchen'),
          penguinPost('none', at),
        ],
      ),
      const [],
      const {},
      filter,
    ).checkIns.map((it) => it.id);

    expect(posts(null), ['soup', 'none']);
    for (final (kind, id, kept) in [
      (TunnelFilterKind.category, 'kitchen', ['soup']),
      (TunnelFilterKind.category, 'colony', <String>[]),
      (TunnelFilterKind.project, 'menu', <String>[]),
      (TunnelFilterKind.person, 'krill', <String>[]),
    ]) {
      expect(posts(TunnelFilter(kind, id)), kept, reason: '$kind $id');
    }
  });

  test('of a month, all of it: its moments are picked later', () {
    final it = kept(TunnelFilterKind.month, '2026-11');
    expect(it.events, {for (final event in sources.events) event.id});
    expect(it.projects, {for (final it in sources.projects) it.id});
    expect(it.checkInsOf, {
      for (final it in sources.people) it.id: it.checkIns.length,
    });
    expect(it.categories, {for (final it in sources.categories) it.id});
  });

  test('around an event, it stands alone with what is told of it', () {
    final it = kept(TunnelFilterKind.event, 'dive');
    expect(it.events, {'dive'});
    expect(it.projects, isEmpty);
    expect(it.categories, isEmpty);
    final told = TunnelCheckInSource(
      id: 'memo',
      at: at,
      checkIn: const TunnelCheckIn(
        kind: TunnelCheckInKind.recording,
        name: 'dive',
        path: '/events/dive/entries/memo',
      ),
    );
    List<TunnelCheckInSource> checkInsOf(TunnelFilterKind kind, String id) =>
        tunnelMatching(
          sources,
          sources.events,
          const {},
          TunnelFilter(kind, id),
          [
            told,
          ],
        ).checkIns;
    expect(checkInsOf(TunnelFilterKind.event, 'dive'), [told]);
    expect(checkInsOf(TunnelFilterKind.person, 'krill'), isEmpty);
  });
}
