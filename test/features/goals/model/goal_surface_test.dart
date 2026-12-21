import 'dart:convert';

import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';

void main() {
  // Goal ids are UUIDs: hyphens, and a digit may lead.
  const first = '0f6c1d2e-3a4b-4c5d-8e9f-a1b2c3d4e5f6';
  const second = 'b7e8f9a0-1b2c-4d3e-9f4a-5b6c7d8e9f0a';

  test('names one block per goal, in order, and reads them back', () {
    final surface = goalTodaySurface(
      surfaceId: 'today',
      goalIds: [second, first],
    );

    expect(surface.surfaceId, 'today');
    expect(surface.wordsOnly, isFalse);
    expect(goalSurfaceBlocks(surface), [
      (
        component: GoalBlockComponents.today,
        goalId: second,
        text: null,
        tone: null,
      ),
      (
        component: GoalBlockComponents.today,
        goalId: first,
        text: null,
        tone: null,
      ),
    ]);
  });

  test('is a surface the goal block catalog draws: the processor takes it, '
      "whatever a goal's id looks like", () {
    final processor = MessageProcessor<ComponentImplementation>(
      catalogs: [goalBlockCatalog],
    );
    addTearDown(processor.dispose);

    processor.processMessages([
      goalTodaySurface(surfaceId: 'today', goalIds: [first, second]).message,
    ]);

    expect(processor.model.getSurface('today'), isNotNull);
  });

  test('a goal keeps its component when the goals around it change, so its '
      'block is updated in place', () {
    Object? idOf(AgentReplySurface surface, String goalId) =>
        ((surface.message['createSurface']! as Map)['components']! as List)
            .cast<Map<String, Object?>>()
            .singleWhere((component) => component['goalId'] == goalId)['id'];

    expect(
      idOf(goalTodaySurface(surfaceId: 's', goalIds: [first, second]), second),
      idOf(goalTodaySurface(surfaceId: 's', goalIds: [second]), second),
    );
  });

  group('parseGoalReportBlocks', () {
    test('reads no blocks as a read of words alone', () {
      for (final raw in <Object?>[null, const <Object?>[]]) {
        final result = parseGoalReportBlocks(raw, goalId: first);

        expect(result.blocks, isEmpty, reason: '$raw');
        expect(result.error, isNull, reason: '$raw');
      }
    });

    test('reads a callout and progress for the goal, in order, the line '
        'trimmed', () {
      final result = parseGoalReportBlocks([
        {'kind': 'callout', 'tone': 'celebrate', 'text': '  Three in a row. '},
        {'kind': 'progress'},
      ], goalId: first);

      expect(result.error, isNull);
      expect(result.blocks, [
        (
          component: GoalBlockComponents.callout,
          goalId: first,
          text: 'Three in a row.',
          tone: 'celebrate',
        ),
        (
          component: GoalBlockComponents.progress,
          goalId: first,
          text: null,
          tone: null,
        ),
      ]);
    });

    test(
      'refuses what the card could not draw as one glance, and says why',
      () {
        final cases = <(Object?, String)>[
          ('callout', 'at most 2'),
          (
            [
              {'kind': 'progress'},
              {'kind': 'callout', 'tone': 'steady', 'text': 'Steady.'},
              {'kind': 'progress'},
            ],
            'at most 2',
          ),
          (
            [
              {'kind': 'chart'},
            ],
            'kind: callout, progress',
          ),
          (['callout'], 'kind: callout, progress'),
          (
            [
              {'kind': 'progress'},
              {'kind': 'progress'},
            ],
            'each kind once',
          ),
          (
            [
              {'kind': 'callout', 'tone': 'steady'},
            ],
            'at most 120 characters',
          ),
          (
            [
              {'kind': 'callout', 'tone': 'steady', 'text': '   '},
            ],
            'at most 120 characters',
          ),
          (
            [
              {'kind': 'callout', 'tone': 'steady', 'text': 'x' * 121},
            ],
            'at most 120 characters',
          ),
          (
            [
              {'kind': 'callout', 'tone': 'loud', 'text': 'Steady.'},
            ],
            'tone: celebrate, steady, nudge',
          ),
        ];
        for (final (raw, reason) in cases) {
          final result = parseGoalReportBlocks(raw, goalId: first);

          expect(result.blocks, isEmpty, reason: '$raw');
          expect(result.error, contains(reason), reason: '$raw');
        }
      },
    );

    test('takes a line of exactly the longest length', () {
      final result = parseGoalReportBlocks([
        {'kind': 'callout', 'tone': 'nudge', 'text': 'x' * 120},
      ], goalId: first);

      expect(result.error, isNull);
      expect(result.blocks.single.text, hasLength(goalCalloutMaxLength));
    });
  });

  group('goalReportSurface', () {
    final blocks = <GoalSurfaceBlock>[
      (
        component: GoalBlockComponents.callout,
        goalId: first,
        text: 'Three in a row.',
        tone: GoalCalloutTones.celebrate,
      ),
      (
        component: GoalBlockComponents.progress,
        goalId: first,
        text: null,
        tone: null,
      ),
    ];

    test('is an A2UI v1.0 surface in the goal block catalog that the '
        'processor takes and that reads back as its blocks', () {
      final surface = goalReportSurface(surfaceId: 'read', blocks: blocks);
      final processor = MessageProcessor<ComponentImplementation>(
        catalogs: [goalBlockCatalog],
      );
      addTearDown(processor.dispose);

      processor.processMessages([surface.message]);

      expect(surface.message['version'], '1.0');
      expect(
        (surface.message['createSurface']! as Map)['catalogId'],
        goalBlockCatalogId,
      );
      expect(processor.model.getSurface('read'), isNotNull);
      expect(goalSurfaceBlocks(surface), blocks);
    });

    test('survives storage: what a report keeps reads back the same', () {
      final stored = AgentReplySurface.fromJson(
        jsonDecode(
          jsonEncode(
            goalReportSurface(surfaceId: 'read', blocks: blocks).message,
          ),
        ),
      );

      expect(stored, isNotNull);
      expect(goalSurfaceBlocks(stored!), blocks);
    });

    test('stores no line or tone for a block that has none', () {
      final components =
          ((goalReportSurface(
                        surfaceId: 'read',
                        blocks: blocks,
                      ).message['createSurface']!
                      as Map)['components']!
                  as List)
              .cast<Map<String, Object?>>();

      expect(components.last, {
        'id': 'block_1',
        'component': GoalBlockComponents.progress,
        'goalId': first,
      });
    });
  });

  test('a surface of another shape has no goal blocks', () {
    expect(
      goalSurfaceBlocks(
        AgentReplySurface.compose(surfaceId: 'reply', text: 'Hello'),
      ),
      isEmpty,
    );
    expect(goalSurfaceBlocks(const AgentReplySurface({})), isEmpty);
    expect(
      goalSurfaceBlocks(
        const AgentReplySurface({
          'createSurface': {'surfaceId': 's', 'components': 'none'},
        }),
      ),
      isEmpty,
    );
  });
}
