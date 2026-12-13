import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:json_annotation/json_annotation.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/vector_clock.dart';

import 'sync_message_test_helpers.dart';

void main() {
  group('SyncAgentLink serialization', () {
    final created = DateTime.utc(2024, 3, 15, 8);
    final updated = DateTime.utc(2024, 3, 16, 10, 15);
    const clock = VectorClock({'host-a': 0, 'host-b': 2});

    for (final (kind, create) in [
      ('basic', AgentLink.basic),
      ('agentState', AgentLink.agentState),
      ('messagePrev', AgentLink.messagePrev),
      ('messagePayload', AgentLink.messagePayload),
      ('toolEffect', AgentLink.toolEffect),
      ('agentTask', AgentLink.agentTask),
      ('captureToParsedItem', AgentLink.captureToParsedItem),
      ('parsedItemToTask', AgentLink.parsedItemToTask),
      ('captureToPlan', AgentLink.captureToPlan),
      ('attentionRequestEvidence', AgentLink.attentionRequestEvidence),
      ('attentionAwardRequest', AgentLink.attentionAwardRequest),
      ('attentionAwardPlan', AgentLink.attentionAwardPlan),
      ('templateAssignment', AgentLink.templateAssignment),
      ('improverTarget', AgentLink.improverTarget),
      ('agentProject', AgentLink.agentProject),
      ('agentEvent', AgentLink.agentEvent),
      ('agentGoal', AgentLink.agentGoal),
      ('agentDay', AgentLink.agentDay),
      ('agentRelationship', AgentLink.agentRelationship),
      ('goalFollows', AgentLink.goalFollows),
      ('soulAssignment', AgentLink.soulAssignment),
    ]) {
      test('$kind keeps its wire tag, direction, clock and deletion', () {
        final link = create(
          id: 'link-1',
          fromId: 'source',
          toId: 'target',
          createdAt: created,
          updatedAt: updated,
          vectorClock: clock,
          deletedAt: updated,
        );
        final message = SyncMessage.agentLink(
          agentLink: link,
          status: SyncEntryStatus.update,
        );
        // A renamed tag can still round-trip locally but older peers would
        // decode an unrecognised variant as a basic link.
        expect(link.toJson()['runtimeType'], kind);
        expect(
          hRoundTripAgentLink(message, expectStatus: SyncEntryStatus.update),
          link,
        );
      });
    }

    test('a payload reference keeps its source and original chronology', () {
      final link = AgentLink.messagePayload(
        id: 'reference',
        fromId: 'message',
        toId: 'digest',
        contentEntryId: 'journal-entry',
        sourceCreatedAt: DateTime.utc(2024, 1, 15),
        createdAt: created,
        updatedAt: updated,
        vectorClock: clock,
      );
      final message = SyncMessage.agentLink(
        agentLink: link,
        status: SyncEntryStatus.initial,
      );
      expect(
        hRoundTripAgentLink(message, expectStatus: SyncEntryStatus.initial),
        link,
      );
    });

    test('legacy inline links decode without attachment or clock fields', () {
      final decoded = SyncMessage.fromJson({
        'runtimeType': 'agentLink',
        'status': 'update',
        'agentLink': {
          'runtimeType': 'basic',
          'id': 'link-1',
          'fromId': 'agent-1',
          'toId': 'state-1',
          'createdAt': '2024-03-15T08:00:00.000Z',
          'updatedAt': '2024-03-16T10:15:00.000Z',
        },
      });
      expect(hRoundTripSyncMessage(decoded), decoded);
      expect(
        decoded,
        SyncMessage.agentLink(
          status: SyncEntryStatus.update,
          agentLink: AgentLink.basic(
            id: 'link-1',
            fromId: 'agent-1',
            toId: 'state-1',
            createdAt: created,
            updatedAt: updated,
            vectorClock: null,
          ),
        ),
      );
    });
  });

  test('legacy descriptors without an event ID retain their path', () {
    for (final (kind, path, expected) in const [
      (
        'agentEntity',
        '/agent_entities/a.json',
        SyncMessage.agentEntity(
          status: SyncEntryStatus.update,
          jsonPath: '/agent_entities/a.json',
        ),
      ),
      (
        'agentLink',
        '/agent_links/b.json',
        SyncMessage.agentLink(
          status: SyncEntryStatus.update,
          jsonPath: '/agent_links/b.json',
        ),
      ),
    ]) {
      final decoded = SyncMessage.fromJson({
        'runtimeType': kind,
        'status': 'update',
        'jsonPath': path,
      });
      expect(decoded, expected);
    }
  });

  group('SyncAgentEntity serialization', () {
    test('materializes an inline entity as nested JSON', () {
      final entity = AgentDomainEntity.agent(
        id: 'agent-1',
        agentId: 'agent-1',
        kind: 'task_agent',
        displayName: 'Test',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: 'state-1',
        config: const AgentConfig(),
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        vectorClock: null,
      );
      final message = SyncMessage.agentEntity(
        status: SyncEntryStatus.update,
        agentEntity: entity,
      );

      final encodedEntity = message.toJson()['agentEntity'];

      expect(encodedEntity, isA<Map<String, dynamic>>());
      expect(
        (encodedEntity! as Map<String, dynamic>)['runtimeType'],
        'agent',
      );
    });

    test(
      'entity descriptors keep the exact attachment and covered versions',
      () {
        const message = SyncMessage.agentEntity(
          status: SyncEntryStatus.update,
          jsonPath: '/agent_entities/agent-1.json',
          attachmentEventId: r'$entity-version',
          originatingHostId: 'host-a',
          coveredVectorClocks: [
            VectorClock({'host-a': 3}),
            VectorClock({'host-a': 4, 'host-b': 0}),
          ],
        );
        expect(hRoundTripSyncMessage(message), message);
      },
    );

    test('backward compat: inline entity with null jsonPath', () {
      final entity = AgentDomainEntity.agent(
        id: 'agent-1',
        agentId: 'agent-1',
        kind: 'task_agent',
        displayName: 'Test',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: 'state-1',
        config: const AgentConfig(),
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        vectorClock: null,
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      expect(hRoundTripSyncMessage(msg), msg);
    });
  });

  test('link descriptors keep the exact attachment and covered versions', () {
    const message = SyncMessage.agentLink(
      status: SyncEntryStatus.update,
      jsonPath: '/agent_links/link-1.json',
      attachmentEventId: r'$link-version',
      originatingHostId: 'host-b',
      coveredVectorClocks: [
        VectorClock({'host-b': 1}),
        VectorClock({'host-b': 2, 'host-a': 7}),
      ],
    );
    expect(hRoundTripSyncMessage(message), message);
  });

  group('SyncAgentBundle serialization', () {
    test('round-trips inline child messages', () {
      final testDate = DateTime(2024, 3, 15);
      final entity = AgentDomainEntity.agentState(
        id: 'state-1',
        agentId: 'agent-1',
        revision: 2,
        slots: const AgentSlots(),
        updatedAt: testDate,
        vectorClock: const VectorClock({'host-a': 10}),
      );
      final link = AgentLink.basic(
        id: 'link-1',
        fromId: 'agent-1',
        toId: 'state-1',
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: const VectorClock({'host-a': 11}),
      );

      final msg = SyncMessage.agentBundle(
        agentId: 'agent-1',
        wakeRunKey: 'run-1',
        originatingHostId: 'host-a',
        entities: [
          SyncMessage.agentEntity(
            status: SyncEntryStatus.update,
            agentEntity: entity,
            originatingHostId: 'host-a',
          ) as SyncAgentEntity,
        ],
        links: [
          SyncMessage.agentLink(
            status: SyncEntryStatus.update,
            agentLink: link,
            originatingHostId: 'host-a',
          ) as SyncAgentLink,
        ],
      );

      expect(hRoundTripSyncMessage(msg), msg);
    });

    test('round-trips descriptor-only bundle with jsonPath', () {
      const msg = SyncMessage.agentBundle(
        agentId: 'agent-1',
        wakeRunKey: 'run-1',
        jsonPath: '/agent_bundles/run-1.json',
        originatingHostId: 'host-a',
        attachmentEventId: r'$bundle-version',
      );

      expect(hRoundTripSyncMessage(msg), msg);
    });
  });

  // -------------------------------------------------------------------------
  // Glados — generative JSON round-trip properties
  // -------------------------------------------------------------------------

  group('SyncMessage — Glados JSON round-trip', () {
    glados.Glados(
      glados.any.generatedThemingSelection,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'themingSelection round-trip preserves all scalar fields',
      (gen) {
        final msg = SyncMessage.themingSelection(
          lightThemeName: gen.lightThemeName,
          darkThemeName: gen.darkThemeName,
          themeMode: gen.themeMode,
          updatedAt: gen.updatedAt,
          status: gen.status,
        );
        final decoded = hRoundTripSyncMessage(msg) as SyncThemingSelection;
        expect(decoded.lightThemeName, gen.lightThemeName, reason: '$gen');
        expect(decoded.darkThemeName, gen.darkThemeName, reason: '$gen');
        expect(decoded.themeMode, gen.themeMode, reason: '$gen');
        expect(decoded.updatedAt, gen.updatedAt, reason: '$gen');
        expect(decoded.status, gen.status, reason: '$gen');
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.generatedThemingSelection,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'themingSelection runtimeType discriminator is stable across variants',
      (gen) {
        final msg = SyncMessage.themingSelection(
          lightThemeName: gen.lightThemeName,
          darkThemeName: gen.darkThemeName,
          themeMode: gen.themeMode,
          updatedAt: gen.updatedAt,
          status: gen.status,
        );
        final json =
            jsonDecode(jsonEncode(msg.toJson())) as Map<String, dynamic>;
        expect(json['runtimeType'], 'themingSelection', reason: '$gen');
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.generatedAiConfigDelete,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'aiConfigDelete round-trip preserves id',
      (gen) {
        final msg = SyncMessage.aiConfigDelete(id: gen.id);
        final decoded = hRoundTripSyncMessage(msg) as SyncAiConfigDelete;
        expect(decoded.id, gen.id, reason: '$gen');
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.generatedBackfillRequest,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'backfillRequest round-trip preserves requester and entry list',
      (gen) {
        final msg = SyncMessage.backfillRequest(
          entries: gen.entries,
          requesterId: gen.requesterId,
        );
        final decoded = hRoundTripSyncMessage(msg) as SyncBackfillRequest;
        expect(decoded.requesterId, gen.requesterId, reason: '$gen');
        expect(decoded.entries.length, gen.entries.length, reason: '$gen');
        for (var i = 0; i < gen.entries.length; i++) {
          expect(
            decoded.entries[i].hostId,
            gen.entries[i].hostId,
            reason: 'entry[$i] $gen',
          );
          expect(
            decoded.entries[i].counter,
            gen.entries[i].counter,
            reason: 'entry[$i] $gen',
          );
        }
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.generatedBackfillResponse,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'backfillResponse round-trip preserves all fields',
      (gen) {
        final msg = SyncMessage.backfillResponse(
          hostId: gen.hostId,
          counter: gen.counter,
          deleted: gen.deleted,
          unresolvable: gen.unresolvable,
          payloadType: gen.payloadType,
        );
        final decoded = hRoundTripSyncMessage(msg) as SyncBackfillResponse;
        expect(decoded.hostId, gen.hostId, reason: '$gen');
        expect(decoded.counter, gen.counter, reason: '$gen');
        expect(decoded.deleted, gen.deleted, reason: '$gen');
        expect(decoded.unresolvable, gen.unresolvable, reason: '$gen');
        expect(decoded.payloadType, gen.payloadType, reason: '$gen');
      },
      tags: 'glados',
    );
  });
  group('forward compatibility', () {
    test('an unknown runtimeType from a newer peer throws on fromJson', () {
      // Pins the current contract: freezed unions have no fallback case, so
      // a message type this build does not know fails deserialization. The
      // sync inbound pipeline treats that as a per-message error rather
      // than a crash; if a silent-skip fallback is ever desired, add a
      // fallback union case and update this test.
      expect(
        () => SyncMessage.fromJson(const {
          'runtimeType': 'unknownFutureVariant',
          'somePayload': 42,
        }),
        throwsA(isA<CheckedFromJsonException>()),
      );
    });
  });
}
