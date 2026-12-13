import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/g_counter.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/classes/sync/sync_secret.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';

import 'sync_message_test_helpers.dart';

void main() {
  group('SyncMessage.agentWakeCoordination', () {
    final wire = <String, dynamic>{
      'runtimeType': 'agentWakeCoverage',
      'agentId': 'agent-1',
      'kind': 'done',
      'watermark': {'host-a': 7, 'host-b': 0},
      'readsPrivate': true,
      'definitionsDigest': 'sha256-v1:definitions',
      'runKey': 'run-1',
      'hostId': 'host-a',
      'sentAt': '2024-03-15T10:00:00.000Z',
      'reportUpdated': true,
      'clocklessInputs': ['link:old-1'],
    };

    test('travels under its own wire name with the watermark', () {
      final message = SyncMessage.agentWakeCoordination(
        agentId: 'agent-1',
        kind: AgentWakeCoordinationKind.done,
        watermark: const {'host-a': 7, 'host-b': 0},
        readsPrivate: true,
        definitionsDigest: 'sha256-v1:definitions',
        runKey: 'run-1',
        hostId: 'host-a',
        sentAt: DateTime.utc(2024, 3, 15, 10),
        clocklessInputs: const ['link:old-1'],
      );

      expect(jsonDecode(jsonEncode(message.toJson())), wire);
      expect(SyncMessage.fromJson(wire), message);
    });

    test('a 1.1.30 completion, which carries no report verdict, counts as '
        'a refreshed report', () {
      final decoded = SyncMessage.fromJson(
        Map.of(wire)
          ..remove('reportUpdated')
          ..remove('clocklessInputs'),
      ) as SyncAgentWakeCoordination;

      expect(decoded.reportUpdated, isTrue);
      expect(decoded.clocklessInputs, isEmpty);
    });

    test("1.1.29's digest message is an unknown type, which the sync "
        'pipeline skips instead of retrying', () {
      expect(
        () => SyncMessage.fromJson({
          'runtimeType': 'agentWakeCoordination',
          'agentId': 'agent-1',
          'kind': 'done',
          'stateHash': 'sha256-v1:state',
          'runKey': 'run-1',
          'hostId': 'host-a',
          'sentAt': '2024-03-15T10:00:00.000Z',
        }),
        throwsA(isA<CheckedFromJsonException>()),
      );
    });
  });

  group('SyncMessage.backfillRequest', () {
    test('preserves an announced sequence head without inventing entries', () {
      final wire = <String, dynamic>{
        'runtimeType': 'backfillRequest',
        'entries': <dynamic>[],
        'requesterId': 'origin-a',
        'requesterSequenceHead': 42,
      };

      final decoded = SyncMessage.fromJson(wire) as SyncBackfillRequest;

      expect(decoded.entries, isEmpty);
      expect(decoded.requesterId, 'origin-a');
      expect(decoded.toJson(), wire);
    });

    test('legacy requests keep their wire shape without an optional head', () {
      final wire = <String, dynamic>{
        'runtimeType': 'backfillRequest',
        'entries': <dynamic>[],
        'requesterId': 'origin-a',
      };

      expect(SyncMessage.fromJson(wire).toJson(), wire);
    });
  });

  group('deep backfill messages', () {
    test('an inventory batch round-trips its range, records and conflicts', () {
      const message = SyncMessage.deepBackfillInventory(
        roundId: 'round-1',
        hostId: 'host-a',
        payloadType: SyncSequencePayloadType.consumptionEvent,
        batch: 2,
        rangeStart: 'b',
        rangeEnd: 'k',
        records: [
          DeepBackfillRecord(id: 'c', vectorClock: VectorClock({'a': 3})),
        ],
        unclocked: ['photo-1', 'text-2'],
        unclockedMediaSizes: {'photo-1': 1024},
        conflicts: [
          DeepBackfillRecord(
            id: 'c',
            vectorClock: VectorClock({'a': 2, 'b': 1}),
          ),
        ],
      );

      final decoded = hRoundTripSyncMessage(message);

      expect(decoded, message);
      expect(
        (message.toJson()['records'] as List<dynamic>).first,
        isA<Map<String, dynamic>>(),
        reason: 'nested records serialise as JSON, not as objects',
      );
    });

    test('an inventory without ranges or lists reads as unbounded and '
        'empty', () {
      final decoded = SyncMessage.fromJson(const {
        'runtimeType': 'deepBackfillInventory',
        'roundId': 'round-1',
        'hostId': 'host-a',
        'payloadType': 'journalEntity',
        'batch': 0,
      }) as SyncDeepBackfillInventory;

      expect(decoded.rangeStart, isNull);
      expect(decoded.rangeEnd, isNull);
      expect(decoded.records, isEmpty);
      expect(decoded.conflicts, isEmpty);
      expect(decoded.unclocked, isEmpty);
      expect(decoded.unclockedMediaSizes, isEmpty);
    });

    test('a request round-trips its target and records, absent defaulting '
        'to false', () {
      const message = SyncMessage.deepBackfillRequest(
        requesterId: 'host-b',
        targetHostId: 'host-a',
        payloadType: SyncSequencePayloadType.agentLink,
        records: [
          DeepBackfillRequestRecord(id: 'x', absent: true),
          DeepBackfillRequestRecord(id: 'y'),
        ],
        jsonPath: '/deep_backfill/u.json',
        attachmentEventId: r'$u',
      );

      expect(hRoundTripSyncMessage(message), message);
      expect(
        DeepBackfillRequestRecord.fromJson(const {'id': 'y'}).absent,
        isFalse,
      );
    });

    test("a record's file size travels only when there is one, and a record "
        'from a peer that predates it reads as none', () {
      const withMedia = DeepBackfillRecord(
        id: 'img',
        vectorClock: VectorClock({'a': 1}),
        mediaSize: 2048,
      );
      const withoutMedia = DeepBackfillRecord(
        id: 'txt',
        vectorClock: VectorClock({'a': 1}),
      );

      expect(
        DeepBackfillRecord.fromJson(
          jsonDecode(jsonEncode(withMedia.toJson())) as Map<String, dynamic>,
        ),
        withMedia,
      );
      // 5000 records a batch: no `"mediaSize": null` on every text entry.
      expect(withoutMedia.toJson().containsKey('mediaSize'), isFalse);
      expect(
        DeepBackfillRecord.fromJson(const {
          'id': 'img',
          'vectorClock': {'a': 1},
        }).mediaSize,
        isNull,
      );
    });

    test("a record's agents travel only when it has some, and a record from "
        'a peer that predates them names none', () {
      const ofAgent = DeepBackfillRecord(
        id: 'state-1',
        vectorClock: VectorClock({'a': 1}),
        agentIds: ['agent-1'],
      );
      const plain = DeepBackfillRecord(
        id: 'entry',
        vectorClock: VectorClock({'a': 1}),
      );

      expect(
        DeepBackfillRecord.fromJson(
          jsonDecode(jsonEncode(ofAgent.toJson())) as Map<String, dynamic>,
        ).agentIds,
        ['agent-1'],
      );
      expect(plain.toJson().containsKey('agentIds'), isFalse);
      expect(
        DeepBackfillRecord.fromJson(const {
          'id': 'state-1',
          'vectorClock': {'a': 1},
        }).agentIds,
        isNull,
      );
    });

    test('a request for a file round-trips, and one from a peer that '
        'predates it asks for none', () {
      const record = DeepBackfillRequestRecord(id: 'img', media: true);

      expect(
        DeepBackfillRequestRecord.fromJson(
          jsonDecode(jsonEncode(record.toJson())) as Map<String, dynamic>,
        ),
        record,
      );
      expect(
        DeepBackfillRequestRecord.fromJson(const {
          'id': 'img',
          'absent': false,
        }).media,
        isFalse,
      );
    });
  });

  group('SyncMessage.configFlag', () {
    test('round-trips a config flag through JSON', () {
      const flag = ConfigFlag(
        name: 'enableDailyOs',
        description: 'Enable DailyOS Page?',
        status: true,
      );
      final message = SyncMessage.configFlag(
        name: flag.name,
        description: flag.description,
        status: flag.status,
        originatingHostId: 'host-a',
      );

      final decoded = SyncMessage.fromJson(message.toJson()) as SyncConfigFlag;

      expect(decoded.name, flag.name);
      expect(decoded.description, flag.description);
      expect(decoded.status, flag.status);
      expect(decoded.originatingHostId, 'host-a');
      expect(decoded.toJson()['runtimeType'], 'configFlag');
    });
  });

  group('SyncMessage.themingSelection', () {
    test('serializes to JSON correctly', () {
      const message = SyncMessage.themingSelection(
        lightThemeName: 'Indigo',
        darkThemeName: 'Shark',
        themeMode: 'dark',
        updatedAt: 1234567890,
        status: SyncEntryStatus.update,
      );

      final json = message.toJson();

      expect(json['runtimeType'], 'themingSelection');
      expect(json['lightThemeName'], 'Indigo');
      expect(json['darkThemeName'], 'Shark');
      expect(json['themeMode'], 'dark');
      expect(json['updatedAt'], 1234567890);
      expect(json['status'], 'update');
    });

    test('deserializes from JSON correctly', () {
      final json = {
        'runtimeType': 'themingSelection',
        'lightThemeName': 'Indigo',
        'darkThemeName': 'Shark',
        'themeMode': 'dark',
        'updatedAt': 1234567890,
        'status': 'update',
      };

      final message = SyncMessage.fromJson(json) as SyncThemingSelection;

      expect(message.lightThemeName, 'Indigo');
      expect(message.darkThemeName, 'Shark');
      expect(message.themeMode, 'dark');
      expect(message.updatedAt, 1234567890);
      expect(message.status, SyncEntryStatus.update);
    });

    test('round-trip preserves all fields', () {
      const original = SyncMessage.themingSelection(
        lightThemeName: 'Indigo',
        darkThemeName: 'Shark',
        themeMode: 'light',
        updatedAt: 9876543210,
        status: SyncEntryStatus.initial,
      ) as SyncThemingSelection;

      final json = original.toJson();
      final decoded = SyncMessage.fromJson(json) as SyncThemingSelection;

      expect(decoded.lightThemeName, original.lightThemeName);
      expect(decoded.darkThemeName, original.darkThemeName);
      expect(decoded.themeMode, original.themeMode);
      expect(decoded.updatedAt, original.updatedAt);
      expect(decoded.status, original.status);
    });

    test('handles extra JSON fields gracefully', () {
      final json = {
        'runtimeType': 'themingSelection',
        'lightThemeName': 'Indigo',
        'darkThemeName': 'Shark',
        'themeMode': 'dark',
        'updatedAt': 1234567890,
        'status': 'update',
        'extraField': 'should be ignored',
      };

      final message = SyncMessage.fromJson(json) as SyncThemingSelection;

      expect(message.lightThemeName, 'Indigo');
      expect(message.darkThemeName, 'Shark');
    });
  });

  group('SyncMessage.gitHubAccount', () {
    test('round-trips a token as a secret, and a disconnection', () {
      const connected = SyncMessage.gitHubAccount(
        updatedAt: 42,
        status: SyncEntryStatus.update,
        token: SyncSecret('ghp_secret'),
        login: 'pingu',
      );
      const disconnected = SyncMessage.gitHubAccount(
        updatedAt: 43,
        status: SyncEntryStatus.update,
      );

      // As it is sent: JSON text, where the secret is its value.
      final json =
          jsonDecode(jsonEncode(connected.toJson())) as Map<String, dynamic>;
      expect(json['runtimeType'], 'gitHubAccount');
      expect(json['token'], 'ghp_secret');
      expect(SyncMessage.fromJson(json), connected);
      expect(SyncMessage.fromJson(disconnected.toJson()), disconnected);
    });
  });

  group('SyncMessage.dailyOsUserName', () {
    test('serializes to JSON correctly', () {
      const message = SyncMessage.dailyOsUserName(
        userName: 'Sam',
        updatedAt: 1234567890,
        status: SyncEntryStatus.update,
      );

      final json = message.toJson();

      expect(json['runtimeType'], 'dailyOsUserName');
      expect(json['userName'], 'Sam');
      expect(json['updatedAt'], 1234567890);
      expect(json['status'], 'update');
    });

    test('round-trip preserves all fields', () {
      const original = SyncMessage.dailyOsUserName(
        userName: 'Sam',
        updatedAt: 9876543210,
        status: SyncEntryStatus.initial,
      ) as SyncDailyOsUserName;

      final decoded =
          SyncMessage.fromJson(original.toJson()) as SyncDailyOsUserName;

      expect(decoded.userName, original.userName);
      expect(decoded.updatedAt, original.updatedAt);
      expect(decoded.status, original.status);
    });
  });

  group('SyncMessage.companionCustomization', () {
    test('serializes to JSON, carrying her customization as it is', () {
      const message = SyncMessage.companionCustomization(
        customization: '{"hairStyle":"afro"}',
        updatedAt: 1234567890,
        status: SyncEntryStatus.update,
      );

      final json = message.toJson();

      expect(json['runtimeType'], 'companionCustomization');
      expect(json['customization'], '{"hairStyle":"afro"}');
      expect(json['updatedAt'], 1234567890);
      expect(json['status'], 'update');
    });

    test('round-trip preserves all fields', () {
      const original = SyncMessage.companionCustomization(
        customization: '{"skinTone":"tone4"}',
        updatedAt: 9876543210,
        status: SyncEntryStatus.initial,
      ) as SyncCompanionCustomization;

      final decoded =
          SyncMessage.fromJson(original.toJson()) as SyncCompanionCustomization;

      expect(decoded.customization, original.customization);
      expect(decoded.updatedAt, original.updatedAt);
      expect(decoded.status, original.status);
    });
  });

  group('SyncMessage.syncNodeProfile', () {
    final updatedAt = DateTime.utc(2026, 3, 15, 12, 30);

    test('round-trips a node profile through JSON', () {
      final profile = SyncNodeProfile(
        hostId: 'host-uuid-abc',
        displayName: 'Studio Mac',
        platform: 'macos',
        cpuModel: 'Apple M4 Max',
        ramMb: 65536,
        capabilities: const [
          NodeCapability.whisper,
          NodeCapability.ollamaLlm,
        ],
        updatedAt: updatedAt,
      );

      final message = SyncMessage.syncNodeProfile(profile: profile);

      final json = jsonEncode(message.toJson());
      final decoded = SyncMessage.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      ) as SyncSyncNodeProfile;

      expect(decoded.profile.hostId, 'host-uuid-abc');
      expect(decoded.profile.displayName, 'Studio Mac');
      expect(decoded.profile.platform, 'macos');
      expect(decoded.profile.cpuModel, 'Apple M4 Max');
      expect(decoded.profile.ramMb, 65536);
      expect(decoded.profile.capabilities, [
        NodeCapability.whisper,
        NodeCapability.ollamaLlm,
      ]);
      expect(decoded.profile.updatedAt, updatedAt);
    });

    test('sherpa wire capability does not break a legacy profile decoder', () {
      final profile = SyncNodeProfile(
        hostId: 'h',
        displayName: 'Local',
        platform: 'linux',
        capabilities: const [NodeCapability.sherpa, NodeCapability.ollamaLlm],
        updatedAt: updatedAt,
      );
      final json = jsonDecode(
        jsonEncode(
          SyncMessage.syncNodeProfile(profile: profile).toJson(),
        ),
      ) as Map<String, dynamic>;
      final wireProfile = json['profile'] as Map<String, dynamic>;
      expect(wireProfile['capabilities'], ['ollamaLlm']);
      expect(wireProfile['capabilitiesV2'], ['sherpa', 'ollamaLlm']);
      final decoded = SyncMessage.fromJson(json) as SyncSyncNodeProfile;
      expect(decoded.profile, profile);
    });

    test('emits a stable runtimeType discriminator', () {
      final profile = SyncNodeProfile(
        hostId: 'h',
        displayName: 'A',
        platform: 'macos',
        capabilities: const [NodeCapability.whisper],
        updatedAt: updatedAt,
      );

      final json = SyncMessage.syncNodeProfile(profile: profile).toJson();

      expect(json['runtimeType'], 'syncNodeProfile');
    });
  });

  group('onboarding snapshot protocol', () {
    test('begin round-trips its target, coverage, and bounded lease', () {
      const original = SyncMessage.onboardingSnapshotBegin(
        protocolVersion: 1,
        roundId: 'round-1',
        senderHostId: 'desktop-host',
        senderUserId: '@sync:example.org',
        senderDeviceId: 'DESKTOP',
        recipientUserId: '@sync:example.org',
        recipientDeviceId: 'PHONE',
        coverageUpperBounds: {
          'desktop-host': 32155,
          'old-phone-host': 867,
        },
        leaseSeconds: 3600,
      );

      expect(original.toJson()['runtimeType'], 'onboardingSnapshotBegin');
      expect(hRoundTripSyncMessage(original), original);
    });

    test('accepted round-trips the recipient host identity', () {
      const original = SyncMessage.onboardingSnapshotAccepted(
        protocolVersion: 1,
        roundId: 'round-1',
        senderHostId: 'desktop-host',
        senderUserId: '@sync:example.org',
        senderDeviceId: 'DESKTOP',
        recipientHostId: 'phone-host',
        recipientDeviceId: 'PHONE',
      );

      expect(original.toJson()['runtimeType'], 'onboardingSnapshotAccepted');
      expect(hRoundTripSyncMessage(original), original);
    });

    test('terminal coverage round-trips compact counter ranges', () {
      const original = SyncMessage.onboardingTerminalCounters(
        protocolVersion: 1,
        roundId: 'round-1',
        senderHostId: 'desktop-host',
        recipientUserId: '@sync:example.org',
        recipientDeviceId: 'PHONE',
        ranges: [
          SyncCounterRange(start: 4, end: 9),
          SyncCounterRange(start: 15, end: 15),
        ],
      );

      expect(original.toJson()['runtimeType'], 'onboardingTerminalCounters');
      expect(hRoundTripSyncMessage(original), original);
    });

    for (final (reason, name) in const [
      (OnboardingSyncEndReason.complete, 'complete'),
      (OnboardingSyncEndReason.aborted, 'aborted'),
    ]) {
      test('end encodes the $name reason', () {
        final original = SyncMessage.onboardingSnapshotEnd(
          protocolVersion: 1,
          roundId: 'round-1',
          senderHostId: 'desktop-host',
          recipientUserId: '@sync:example.org',
          recipientDeviceId: 'PHONE',
          reason: reason,
        );

        final wire = original.toJson();
        expect(wire['runtimeType'], 'onboardingSnapshotEnd');
        expect(wire['reason'], name);
        expect(hRoundTripSyncMessage(original), original);
      });
    }
  });

  group('file-backed attachment identity', () {
    const path = '/sync/payload.json';
    const eventId = r'$attachment-event';
    const clock = VectorClock({'host-a': 7, 'host-b': 2});
    const coverage = [
      VectorClock({'host-a': 5}),
      VectorClock({'host-a': 6, 'host-b': 1}),
    ];
    final messages = <String, SyncMessage Function(String?)>{
      'journalEntity': (id) => SyncMessage.journalEntity(
        id: 'journal-1',
        jsonPath: path,
        vectorClock: clock,
        status: SyncEntryStatus.update,
        originatingHostId: 'host-a',
        coveredVectorClocks: coverage,
        includeAttachments: true,
        attachmentEventId: id,
      ),
      'notification': (id) => SyncMessage.notification(
        id: 'notification-1',
        jsonPath: path,
        vectorClock: clock,
        originatingHostId: 'host-a',
        coveredVectorClocks: coverage,
        attachmentEventId: id,
      ),
      'embeddingVectors': (id) => SyncMessage.embeddingVectors(
        id: 'register-1',
        entityId: 'journal-1',
        entityType: 'journal',
        modelId: 'model-1',
        vectorClock: clock,
        originatingHostId: 'host-a',
        contentHash: 'sha256:content',
        sourceVectorClock: const VectorClock({'host-b': 8}),
        taskId: 'task-1',
        subtype: 'text',
        coveredVectorClocks: coverage,
        jsonPath: path,
        attachmentEventId: id,
      ),
      'deepBackfillInventory': (id) => SyncMessage.deepBackfillInventory(
        roundId: 'round-1',
        hostId: 'host-a',
        payloadType: SyncSequencePayloadType.journalEntity,
        batch: 3,
        rangeStart: 'a',
        rangeEnd: 'd',
        jsonPath: path,
        attachmentEventId: id,
      ),
      'deepBackfillRequest': (id) => SyncMessage.deepBackfillRequest(
        requesterId: 'host-b',
        targetHostId: 'host-a',
        payloadType: SyncSequencePayloadType.agentLink,
        jsonPath: path,
        attachmentEventId: id,
      ),
      'agentEntity': (id) => SyncMessage.agentEntity(
        status: SyncEntryStatus.update,
        jsonPath: path,
        originatingHostId: 'host-a',
        coveredVectorClocks: coverage,
        attachmentEventId: id,
      ),
      'agentLink': (id) => SyncMessage.agentLink(
        status: SyncEntryStatus.update,
        jsonPath: path,
        originatingHostId: 'host-a',
        coveredVectorClocks: coverage,
        attachmentEventId: id,
      ),
      'agentBundle': (id) => SyncMessage.agentBundle(
        agentId: 'agent-1',
        wakeRunKey: 'wake-1',
        jsonPath: path,
        originatingHostId: 'host-a',
        attachmentEventId: id,
      ),
      'outboxBundle': (id) => SyncMessage.outboxBundle(
        children: const [],
        jsonPath: path,
        originatingHostId: 'host-a',
        attachmentEventId: id,
      ),
    };

    for (final MapEntry(key: type, value: build) in messages.entries) {
      test('$type preserves the envelope across protocol versions', () {
        final message = build(eventId);
        final wire = jsonDecode(jsonEncode(message)) as Map<String, dynamic>;
        expect(wire['runtimeType'], type);
        expect(wire['jsonPath'], path);
        expect(wire['attachmentEventId'], eventId);
        expect(SyncMessage.fromJson(wire), message);

        // A path is still usable when an older sender omitted the event id.
        final legacy = Map.of(wire)..remove('attachmentEventId');
        expect(SyncMessage.fromJson(legacy), build(null));

        expect(
          SyncMessage.fromJson({...wire, 'futurePayloadDigest': 'sha256:test'}),
          message,
        );
      });
    }

    test('an inline outbox bundle retains child order and attachment ids', () {
      final message = SyncMessage.outboxBundle(
        children: [
          messages['notification']!(eventId),
          const SyncMessage.aiConfigDelete(id: 'child-2'),
        ],
      );

      expect(hRoundTripSyncMessage(message), message);
    });

    test('a fileless embedding receipt is distinct from a deletion', () {
      const receipt = <String, dynamic>{
        'runtimeType': 'embeddingVectors',
        'id': 'register-1',
        'entityId': 'journal-1',
        'entityType': 'journal',
        'modelId': 'model-1',
        'vectorClock': {'host-a': 7, 'host-b': 2},
        'originatingHostId': 'host-a',
        'contentHash': 'sha256:content',
      };
      final live = SyncMessage.fromJson(receipt) as SyncEmbeddingVectors;
      expect(live.deleted, isFalse);
      expect(live.jsonPath, isNull);
      expect(live.attachmentEventId, isNull);

      final deleted = SyncMessage.fromJson({...receipt, 'deleted': true});
      expect(deleted, live.copyWith(deleted: true));
      expect(hRoundTripSyncMessage(deleted), deleted);
    });
  });

  group('SyncAgentEntity serialization', () {
    final testDate = DateTime(2024, 3, 15);
    const testVectorClock = VectorClock({'host-a': 1, 'host-b': 2});

    test('round-trips agent identity entity', () {
      final entity = AgentDomainEntity.agent(
        id: 'agent-1',
        agentId: 'agent-1',
        kind: 'task_agent',
        displayName: 'Test Agent',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {'cat-1'},
        currentStateId: 'state-1',
        config: const AgentConfig(),
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: testVectorClock,
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      final decodedEntity = hRoundTripAgentEntity(
        msg,
        expectStatus: SyncEntryStatus.update,
      );
      expect(decodedEntity, isA<AgentIdentityEntity>());
      final identity = decodedEntity as AgentIdentityEntity;
      expect(identity.id, 'agent-1');
      expect(identity.kind, 'task_agent');
      expect(identity.displayName, 'Test Agent');
      expect(identity.lifecycle, AgentLifecycle.active);
      expect(identity.allowedCategoryIds, {'cat-1'});
      expect(identity.vectorClock?.vclock, testVectorClock.vclock);
    });

    test('round-trips agent state entity', () {
      final entity = AgentDomainEntity.agentState(
        id: 'state-1',
        agentId: 'agent-1',
        revision: 5,
        slots: const AgentSlots(),
        updatedAt: testDate,
        vectorClock: testVectorClock,
        wakeCounter: const GCounter({'host-a': 41, 'host-b': 1}),
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.initial,
      );

      final decodedEntity = hRoundTripAgentEntity(
        msg,
        expectStatus: SyncEntryStatus.initial,
      );
      expect(decodedEntity, isA<AgentStateEntity>());
      final state = decodedEntity as AgentStateEntity;
      expect(state.revision, 5);
      // Full per-host equality, not just the sum — proves the by-host map
      // survives the JSON round-trip rather than being flattened to a value.
      expect(state.wakeCounter, const GCounter({'host-a': 41, 'host-b': 1}));
    });

    test('round-trips agent message entity', () {
      final entity = AgentDomainEntity.agentMessage(
        id: 'msg-1',
        agentId: 'agent-1',
        threadId: 'thread-1',
        kind: AgentMessageKind.thought,
        createdAt: testDate,
        vectorClock: testVectorClock,
        metadata: const AgentMessageMetadata(),
        tokensApprox: 100,
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      final decodedEntity = hRoundTripAgentEntity(
        msg,
        expectStatus: SyncEntryStatus.update,
      );
      expect(decodedEntity, isA<AgentMessageEntity>());
      final message = decodedEntity as AgentMessageEntity;
      expect(message.threadId, 'thread-1');
      expect(message.kind, AgentMessageKind.thought);
      expect(message.tokensApprox, 100);
    });

    test('round-trips agent message payload entity', () {
      final entity = AgentDomainEntity.agentMessagePayload(
        id: 'payload-1',
        agentId: 'agent-1',
        createdAt: testDate,
        vectorClock: testVectorClock,
        content: const {'text': 'hello world', 'role': 'assistant'},
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      final decodedEntity = hRoundTripAgentEntity(
        msg,
        expectStatus: SyncEntryStatus.update,
      );
      expect(decodedEntity, isA<AgentMessagePayloadEntity>());
      final payload = decodedEntity as AgentMessagePayloadEntity;
      expect(payload.content['text'], 'hello world');
      expect(payload.content['role'], 'assistant');
    });

    test('round-trips agent report entity', () {
      final entity = AgentDomainEntity.agentReport(
        id: 'report-1',
        agentId: 'agent-1',
        scope: 'current',
        createdAt: testDate,
        vectorClock: testVectorClock,
        content: 'The agent observed changes in 3 tasks.',
        confidence: 0.85,
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      final decodedEntity = hRoundTripAgentEntity(
        msg,
        expectStatus: SyncEntryStatus.update,
      );
      expect(decodedEntity, isA<AgentReportEntity>());
      final report = decodedEntity as AgentReportEntity;
      expect(report.scope, 'current');
      expect(report.content, 'The agent observed changes in 3 tasks.');
      expect(report.confidence, 0.85);
    });

    test('round-trips agent report head entity', () {
      final entity = AgentDomainEntity.agentReportHead(
        id: 'head-1',
        agentId: 'agent-1',
        scope: 'current',
        reportId: 'report-1',
        updatedAt: testDate,
        vectorClock: testVectorClock,
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      final decodedEntity = hRoundTripAgentEntity(
        msg,
        expectStatus: SyncEntryStatus.update,
      );
      expect(decodedEntity, isA<AgentReportHeadEntity>());
      final head = decodedEntity as AgentReportHeadEntity;
      expect(head.scope, 'current');
      expect(head.reportId, 'report-1');
    });

    test('round-trips with null vectorClock', () {
      final entity = AgentDomainEntity.agent(
        id: 'agent-1',
        agentId: 'agent-1',
        kind: 'task_agent',
        displayName: 'Test Agent',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: 'state-1',
        config: const AgentConfig(),
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
      );

      final msg = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      final identity = hRoundTripAgentEntity(
        msg,
        expectStatus: SyncEntryStatus.update,
      ) as AgentIdentityEntity;
      expect(identity.vectorClock, isNull);
    });
  });
}
