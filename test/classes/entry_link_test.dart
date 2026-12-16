import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/conversions.dart';

import 'project_test_generators.dart';

void main() {
  group('EntryLink collapsed field', () {
    final dateTime = DateTime(2024);

    test('defaults to null when not specified', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
      );

      expect(link.collapsed, isNull);
    });

    test('can be set to true', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
        collapsed: true,
      );

      expect(link.collapsed, isTrue);
    });

    test('can be set to false', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
        collapsed: false,
      );

      expect(link.collapsed, isFalse);
    });

    test('copyWith updates collapsed field', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
      );

      final updated = link.copyWith(collapsed: true);
      expect(updated.collapsed, isTrue);
      expect(updated.id, equals(link.id));
      expect(updated.fromId, equals(link.fromId));
      expect(updated.toId, equals(link.toId));
    });

    test('copyWith toggles collapsed from true to false', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
        collapsed: true,
      );

      final toggled = link.copyWith(collapsed: false);
      expect(toggled.collapsed, isFalse);
    });

    test('serializes collapsed=true to JSON', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: const VectorClock({'a': 1}),
        collapsed: true,
      );

      final json = link.toJson();
      expect(json['collapsed'], isTrue);
    });

    test('serializes collapsed=null by omitting or setting null', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
      );

      final json = link.toJson();
      // collapsed should either be absent or null
      expect(json['collapsed'], isNull);
    });

    test('deserializes collapsed=true from JSON', () {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
        collapsed: true,
      );

      final json = jsonDecode(jsonEncode(link)) as Map<String, dynamic>;
      final deserialized = EntryLink.fromJson(json);

      expect(deserialized.collapsed, isTrue);
    });

    test('deserializes missing collapsed field as null (backward compat)', () {
      // Simulate JSON from an older version without the collapsed field
      final json = <String, dynamic>{
        'runtimeType': 'basic',
        'id': 'link-1',
        'fromId': 'from-1',
        'toId': 'to-1',
        'createdAt': dateTime.toIso8601String(),
        'updatedAt': dateTime.toIso8601String(),
        'vectorClock': null,
        'hidden': null,
        'deletedAt': null,
      };

      final link = EntryLink.fromJson(json);
      expect(link.collapsed, isNull);
    });

    test('roundtrip serialization preserves collapsed field', () {
      final original = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: const VectorClock({'host': 5}),
        hidden: false,
        collapsed: true,
      );

      final json = jsonEncode(original);
      final restored = EntryLink.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );

      expect(restored.collapsed, isTrue);
      expect(restored.hidden, isFalse);
      expect(restored.id, equals(original.id));
      expect(restored.fromId, equals(original.fromId));
      expect(restored.toId, equals(original.toId));
    });

    test('equality: two links differ only by collapsed', () {
      final link1 = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
        collapsed: false,
      );
      final link2 = link1.copyWith(collapsed: true);

      expect(link1, isNot(equals(link2)));
    });

    test('equality: two links with same collapsed value are equal', () {
      final link1 = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
        collapsed: true,
      );
      final link2 = EntryLink.basic(
        id: 'link-1',
        fromId: 'from-1',
        toId: 'to-1',
        createdAt: dateTime,
        updatedAt: dateTime,
        vectorClock: null,
        collapsed: true,
      );

      expect(link1, equals(link2));
    });

    glados.Glados(
      glados.any.generatedEntryLink,
      glados.ExploreConfig(numRuns: 160),
    ).test('round-trips generated link variants through JSON', (scenario) {
      final link = scenario.link;

      final restored = EntryLink.fromJson(
        jsonDecode(jsonEncode(link.toJson())) as Map<String, dynamic>,
      );

      expect(restored, equals(link), reason: '$scenario');
      expect(restored.collapsed, link.collapsed, reason: '$scenario');
      expect(restored.hidden, link.hidden, reason: '$scenario');
      expect(restored.runtimeType, link.runtimeType, reason: '$scenario');
    }, tags: 'glados');
  });

  final projectTestDate = DateTime(2024, 3, 15, 10, 30);

  group('EntryLink.project', () {
    final projectLink = EntryLink.project(
      id: 'link-001',
      fromId: 'project-001',
      toId: 'task-001',
      createdAt: projectTestDate,
      updatedAt: DateTime(2024, 3, 16),
      vectorClock: const VectorClock({'host-a': 3, 'host-b': 1}),
      hidden: true,
      collapsed: false,
      deletedAt: DateTime(2024, 3, 17),
    );

    test('round-trip JSON serialization', () {
      final json = jsonDecode(jsonEncode(projectLink)) as Map<String, dynamic>;
      expect(json['runtimeType'], 'project');
      expect(EntryLink.fromJson(json), projectLink);
    });

    test('linkedDbEntity indexes project fields', () {
      final dbLink = linkedDbEntity(projectLink);
      expect(dbLink.type, 'ProjectLink');
      expect(dbLink.id, projectLink.id);
      expect(dbLink.fromId, projectLink.fromId);
      expect(dbLink.toId, projectLink.toId);
      expect(dbLink.hidden, isTrue);
      expect(dbLink.createdAt, projectLink.createdAt);
      expect(dbLink.updatedAt, projectLink.updatedAt);
    });

    test('entryLinkFromLinkedDbEntry round-trips ProjectLink', () {
      final dbLink = linkedDbEntity(projectLink);
      expect(entryLinkFromLinkedDbEntry(dbLink), projectLink);
    });

    test('a future link retains its tag and deletion through storage', () {
      const envelope = <String, dynamic>{
        'runtimeType': 'totally_unknown',
        'id': 'link-999',
        'fromId': 'a',
        'toId': 'b',
        'createdAt': '2024-03-15T10:30:00.000Z',
        'updatedAt': '2024-03-16T08:00:00.000Z',
        'vectorClock': {'host-a': 5, 'host-b': 2},
        'hidden': true,
        'collapsed': false,
        'deletedAt': '2024-03-17T14:00:00.000Z',
      };

      final restored = EntryLink.fromJson({...envelope, 'strength': 3});
      expect(restored, isA<BasicLink>());
      final row = linkedDbEntity(restored);
      expect(row.type, 'BasicLink');
      expect(row.hidden, isTrue);
      expect(jsonDecode(row.serialized), envelope);
      expect(entryLinkFromLinkedDbEntry(row), restored);
    });

    glados.Glados(
      glados.any.generatedProjectLink,
      glados.ExploreConfig(numRuns: 140),
    ).test('round-trips generated project links through DB rows', (scenario) {
      final link = scenario.link;

      final dbLink = linkedDbEntity(link);
      final restored = entryLinkFromLinkedDbEntry(dbLink);

      expect(restored, equals(link), reason: '$scenario');
      expect(restored, isA<ProjectLink>(), reason: '$scenario');
      expect(dbLink.type, 'ProjectLink', reason: '$scenario');
      expect(dbLink.fromId, link.fromId, reason: '$scenario');
      expect(dbLink.toId, link.toId, reason: '$scenario');
      expect(dbLink.hidden, link.hidden ?? false, reason: '$scenario');
    }, tags: 'glados');
  });

  group('EntryLink.rating', () {
    final ratingTestDate = DateTime(2024, 3, 15, 10, 30);

    test('round-trip JSON serialization preserves the rating variant', () {
      final link = EntryLink.rating(
        id: 'link-002',
        fromId: 'rating-001',
        toId: 'entry-001',
        createdAt: ratingTestDate,
        updatedAt: ratingTestDate,
        vectorClock: const VectorClock({'host': 7}),
        hidden: true,
        collapsed: false,
      );

      final restored = EntryLink.fromJson(
        jsonDecode(jsonEncode(link)) as Map<String, dynamic>,
      );

      expect(restored, isA<RatingLink>());
      expect(restored, equals(link));
      final restoredLink = restored as RatingLink;
      expect(restoredLink.id, 'link-002');
      expect(restoredLink.fromId, 'rating-001');
      expect(restoredLink.toId, 'entry-001');
      expect(restoredLink.hidden, isTrue);
      expect(restoredLink.collapsed, isFalse);
      expect(restoredLink.vectorClock, const VectorClock({'host': 7}));
    });

    test('linkedDbEntity tags rating links with the RatingLink type', () {
      final link = EntryLink.rating(
        id: 'link-002',
        fromId: 'rating-001',
        toId: 'entry-001',
        createdAt: ratingTestDate,
        updatedAt: ratingTestDate,
        vectorClock: null,
      );

      final dbLink = linkedDbEntity(link);
      expect(dbLink.type, 'RatingLink');
      expect(dbLink.fromId, 'rating-001');
      expect(dbLink.toId, 'entry-001');
    });

    test(
      'entryLinkFromLinkedDbEntry round-trips RatingLink through DB rows',
      () {
        final link = EntryLink.rating(
          id: 'link-002',
          fromId: 'rating-001',
          toId: 'entry-001',
          createdAt: ratingTestDate,
          updatedAt: ratingTestDate,
          vectorClock: null,
        );

        final restored = entryLinkFromLinkedDbEntry(linkedDbEntity(link));
        expect(restored, isA<RatingLink>());
        expect(restored, equals(link));
      },
    );
  });

  group('Typed task-relationship links (ADR 0042)', () {
    final typedTestDate = DateTime(2024, 5, 1, 9);

    final variants =
        <
          ({
            String label,
            EntryLink Function({
              required String id,
              required String fromId,
              required String toId,
              required DateTime createdAt,
              required DateTime updatedAt,
              required VectorClock? vectorClock,
            })
            build,
            String dbType,
            EntryLinkType linkType,
          })
        >[
          (
            label: 'blocks',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.blocks(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'BlocksLink',
            linkType: EntryLinkType.blocks,
          ),
          (
            label: 'followsUp',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.followsUp(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'FollowsUpLink',
            linkType: EntryLinkType.followsUp,
          ),
          (
            label: 'duplicates',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.duplicates(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'DuplicatesLink',
            linkType: EntryLinkType.duplicates,
          ),
          (
            label: 'fixes',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.fixes(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'FixesLink',
            linkType: EntryLinkType.fixes,
          ),
          (
            label: 'supersedes',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.supersedes(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'SupersedesLink',
            linkType: EntryLinkType.supersedes,
          ),
          (
            label: 'relationship',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.relationship(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'RelationshipLink',
            linkType: EntryLinkType.relationship,
          ),
          (
            label: 'charter',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.charter(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'CharterLink',
            linkType: EntryLinkType.charter,
          ),
          (
            label: 'goal',
            build:
                ({
                  required id,
                  required fromId,
                  required toId,
                  required createdAt,
                  required updatedAt,
                  required vectorClock,
                }) => EntryLink.goal(
                  id: id,
                  fromId: fromId,
                  toId: toId,
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                  vectorClock: vectorClock,
                ),
            dbType: 'GoalLink',
            linkType: EntryLinkType.goal,
          ),
        ];

    for (final variant in variants) {
      EntryLink buildLink() => variant.build(
        id: 'link-${variant.label}',
        fromId: 'from-${variant.label}',
        toId: 'to-${variant.label}',
        createdAt: typedTestDate,
        updatedAt: typedTestDate,
        vectorClock: const VectorClock({'host': 3}),
      );

      test(
        '${variant.label}: round-trips through JSON preserving the variant',
        () {
          final link = buildLink();

          final restored = EntryLink.fromJson(
            jsonDecode(jsonEncode(link)) as Map<String, dynamic>,
          );

          expect(restored, equals(link));
          expect(restored.runtimeType, link.runtimeType);
          expect(restored.fromId, 'from-${variant.label}');
          expect(restored.toId, 'to-${variant.label}');
        },
      );

      test(
        '${variant.label}: linkedDbEntity tags rows with the '
        '${variant.dbType} type',
        () {
          final dbLink = linkedDbEntity(buildLink());

          expect(dbLink.type, variant.dbType);
          expect(dbLink.fromId, 'from-${variant.label}');
          expect(dbLink.toId, 'to-${variant.label}');
        },
      );

      test(
        '${variant.label}: entryLinkFromLinkedDbEntry round-trips through '
        'DB rows',
        () {
          final link = buildLink();

          final restored = entryLinkFromLinkedDbEntry(linkedDbEntity(link));

          expect(restored, equals(link));
          expect(restored.runtimeType, link.runtimeType);
        },
      );

      test(
        'EntryLinkType.${variant.label}.buildLink constructs the matching '
        'variant tagged as ${variant.dbType}',
        () {
          final built = variant.linkType.buildLink(
            id: 'built-${variant.label}',
            fromId: 'from-x',
            toId: 'to-x',
            createdAt: typedTestDate,
            updatedAt: typedTestDate,
            vectorClock: null,
          );

          expect(built.runtimeType, buildLink().runtimeType);
          expect(linkedDbEntity(built).type, variant.dbType);
        },
      );
    }

    test('EntryLinkType.rating.buildLink constructs a RatingLink', () {
      final built = EntryLinkType.rating.buildLink(
        id: 'built-rating',
        fromId: 'from-x',
        toId: 'to-x',
        createdAt: typedTestDate,
        updatedAt: typedTestDate,
        vectorClock: null,
      );

      expect(built, isA<RatingLink>());
      expect(linkedDbEntity(built).type, 'RatingLink');
    });

    test('EntryLinkType.project.buildLink constructs a ProjectLink', () {
      final built = EntryLinkType.project.buildLink(
        id: 'built-project',
        fromId: 'from-x',
        toId: 'to-x',
        createdAt: typedTestDate,
        updatedAt: typedTestDate,
        vectorClock: null,
      );

      expect(built, isA<ProjectLink>());
      expect(linkedDbEntity(built).type, 'ProjectLink');
    });

    test(
      'fallback union: a genuinely unknown future type degrades to '
      'BasicLink without crashing',
      () {
        // Simulates a build receiving a relationship variant introduced
        // after it shipped (e.g. the deferred 'causes'/'clones' verbs from
        // ADR 0042 §3) — must degrade to a visible plain link, not crash.
        final json = <String, dynamic>{
          'runtimeType': 'causes',
          'id': 'link-future',
          'fromId': 'a',
          'toId': 'b',
          'createdAt': typedTestDate.toIso8601String(),
          'updatedAt': typedTestDate.toIso8601String(),
          'vectorClock': null,
        };

        final restored = EntryLink.fromJson(json);

        expect(restored, isA<BasicLink>());
        expect(restored.hidden, isNull);
        expect(linkedDbEntity(restored).hidden, isFalse);
        expect(restored.id, 'link-future');
        expect(restored.fromId, 'a');
        expect(restored.toId, 'b');
      },
    );
  });

  group('entryLinkTypeOf', () {
    test('inverts buildLink for every link type', () {
      // Readers use this to recover a loaded link's semantics; it must agree
      // with the factory for every variant or a typed edge would be
      // misclassified after a round-trip.
      for (final type in EntryLinkType.values) {
        final link = type.buildLink(
          id: 'id-${type.name}',
          fromId: 'from',
          toId: 'to',
          createdAt: DateTime.utc(2024),
          updatedAt: DateTime.utc(2024),
          vectorClock: null,
        );
        expect(entryLinkTypeOf(link), type, reason: type.name);
      }
    });
  });

  group('entryLinkTypeDbName', () {
    test('maps every link type to its linked_entries.type column value', () {
      // Undo removes a link the caller only knows the *type* of, so this must
      // agree with entryLinkTypeName for every variant or an undo would fail
      // to match the row it just wrote.
      const expected = {
        EntryLinkType.basic: 'BasicLink',
        EntryLinkType.rating: 'RatingLink',
        EntryLinkType.project: 'ProjectLink',
        EntryLinkType.blocks: 'BlocksLink',
        EntryLinkType.followsUp: 'FollowsUpLink',
        EntryLinkType.duplicates: 'DuplicatesLink',
        EntryLinkType.fixes: 'FixesLink',
        EntryLinkType.supersedes: 'SupersedesLink',
        EntryLinkType.relationship: 'RelationshipLink',
        EntryLinkType.charter: 'CharterLink',
        EntryLinkType.goal: 'GoalLink',
      };
      expect(expected.keys, containsAll(EntryLinkType.values));
      for (final entry in expected.entries) {
        expect(entryLinkTypeDbName(entry.key), entry.value);
      }
    });
  });

  group('linkEditTimestamp', () {
    final now = DateTime(2026, 9, 24, 12);
    EntryLink stampedAt(DateTime updatedAt) => EntryLink.basic(
      id: 'link',
      fromId: 'from',
      toId: 'to',
      createdAt: DateTime(2026),
      updatedAt: updatedAt,
      vectorClock: null,
    );

    test('is now for a new link and for one stamped in the past', () {
      expect(linkEditTimestamp(null, now), now);
      expect(linkEditTimestamp(stampedAt(DateTime(2026, 9, 2)), now), now);
    });

    test(
      'keeps a stamp from a device whose clock runs ahead, so the edit is '
      'never older than the version it replaces',
      () {
        final ahead = DateTime(2100);
        expect(linkEditTimestamp(stampedAt(ahead), now), ahead);
      },
    );
  });
}

enum _GeneratedEntryLinkKind {
  basic,
  rating,
  project,
  blocks,
  followsUp,
  duplicates,
  fixes,
  supersedes,
}

class _GeneratedEntryLink {
  const new({
    required this.kind,
    required this.idSlot,
    required this.fromSlot,
    required this.toSlot,
    required this.createdAtSlot,
    required this.updatedAtSlot,
    required this.vectorClockSlot,
    required this.hiddenSlot,
    required this.collapsedSlot,
    required this.deletedAtSlot,
  });

  final _GeneratedEntryLinkKind kind;
  final int idSlot;
  final int fromSlot;
  final int toSlot;
  final int createdAtSlot;
  final int updatedAtSlot;
  final int vectorClockSlot;
  final int hiddenSlot;
  final int collapsedSlot;
  final int deletedAtSlot;

  EntryLink get link {
    final common = (
      id: 'link-$idSlot',
      fromId: 'from-$fromSlot',
      toId: 'to-$toSlot',
      createdAt: _linkDate(createdAtSlot),
      updatedAt: _linkDate(updatedAtSlot),
      vectorClock: _vectorClock(vectorClockSlot),
      hidden: _optionalBool(hiddenSlot),
      collapsed: _optionalBool(collapsedSlot),
      deletedAt: deletedAtSlot.isEven ? null : _linkDate(deletedAtSlot),
    );

    return switch (kind) {
      _GeneratedEntryLinkKind.basic => EntryLink.basic(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
      _GeneratedEntryLinkKind.rating => EntryLink.rating(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
      _GeneratedEntryLinkKind.project => EntryLink.project(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
      _GeneratedEntryLinkKind.blocks => EntryLink.blocks(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
      _GeneratedEntryLinkKind.followsUp => EntryLink.followsUp(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
      _GeneratedEntryLinkKind.duplicates => EntryLink.duplicates(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
      _GeneratedEntryLinkKind.fixes => EntryLink.fixes(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
      _GeneratedEntryLinkKind.supersedes => EntryLink.supersedes(
        id: common.id,
        fromId: common.fromId,
        toId: common.toId,
        createdAt: common.createdAt,
        updatedAt: common.updatedAt,
        vectorClock: common.vectorClock,
        hidden: common.hidden,
        collapsed: common.collapsed,
        deletedAt: common.deletedAt,
      ),
    };
  }

  @override
  String toString() {
    return '_GeneratedEntryLink('
        'kind: $kind, '
        'idSlot: $idSlot, '
        'fromSlot: $fromSlot, '
        'toSlot: $toSlot, '
        'createdAtSlot: $createdAtSlot, '
        'updatedAtSlot: $updatedAtSlot, '
        'vectorClockSlot: $vectorClockSlot, '
        'hiddenSlot: $hiddenSlot, '
        'collapsedSlot: $collapsedSlot, '
        'deletedAtSlot: $deletedAtSlot)';
  }
}

extension _AnyEntryLink on glados.Any {
  glados.Generator<_GeneratedEntryLinkKind> get _entryLinkKind =>
      glados.AnyUtils(this).choose(_GeneratedEntryLinkKind.values);

  glados.Generator<_GeneratedEntryLink> get generatedEntryLink =>
      glados.CombinableAny(this).combine9(
        _entryLinkKind,
        glados.IntAnys(this).intInRange(0, 80),
        glados.IntAnys(this).intInRange(0, 80),
        glados.IntAnys(this).intInRange(0, 80),
        glados.IntAnys(this).intInRange(0, 240),
        glados.IntAnys(this).intInRange(0, 240),
        glados.IntAnys(this).intInRange(0, 20),
        glados.IntAnys(this).intInRange(0, 20),
        glados.IntAnys(this).intInRange(0, 20),
        (
          _GeneratedEntryLinkKind kind,
          int idSlot,
          int fromSlot,
          int toSlot,
          int createdAtSlot,
          int updatedAtSlot,
          int vectorClockSlot,
          int hiddenSlot,
          int collapsedSlot,
        ) => _GeneratedEntryLink(
          kind: kind,
          idSlot: idSlot,
          fromSlot: fromSlot,
          toSlot: toSlot,
          createdAtSlot: createdAtSlot,
          updatedAtSlot: updatedAtSlot,
          vectorClockSlot: vectorClockSlot,
          hiddenSlot: hiddenSlot,
          collapsedSlot: collapsedSlot,
          deletedAtSlot: hiddenSlot + collapsedSlot,
        ),
      );
}

DateTime _linkDate(int slot) {
  return DateTime.utc(
    2024 + (slot % 4),
    (slot % 12) + 1,
    (slot % 28) + 1,
    slot % 24,
    slot % 60,
  );
}

VectorClock? _vectorClock(int slot) {
  if (slot % 4 == 0) {
    return null;
  }

  return VectorClock({
    'host-${slot % 3}': slot + 1,
    'shared': slot % 7,
  });
}

bool? _optionalBool(int slot) {
  return switch (slot % 3) {
    0 => null,
    1 => true,
    _ => false,
  };
}
