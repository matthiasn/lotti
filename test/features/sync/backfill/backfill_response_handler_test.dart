// ignore_for_file: unnecessary_lambdas, avoid_redundant_argument_values

import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart' show AgentLinkSoftDelete;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/notification_entity.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/ai/database/embedding_register.dart';
import 'package:lotti/features/ai/repository/ai_config_sync_sender.dart';
import 'package:lotti/features/sync/backfill/backfill_response_handler.dart';
import 'package:lotti/features/sync/embedding_vectors/embedding_vectors_sync.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart'
    show embeddingRegisterOf;
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/vector_clock_keys.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/agent_test_device.dart';
import '../../agents/test_utils.dart';
import '../../ai_consumption/test_utils.dart';
import 'sync_head_conformance.dart';

part 'backfill_response_handler_model_conformance.dart';

// ---------------------------------------------------------------------------
// Declarations moved from backfill_response_handler_generated_test.dart
// ---------------------------------------------------------------------------

enum _GeneratedRequestHost { own, foreign }

enum _GeneratedLogEntryShape { absent, withoutEntryId, withEntryId }

enum _GeneratedPayloadShape { deleted, exact, ahead, behind, missingHost }

enum _ExpectedMessageKind { payload, deleted, unresolvable, hint }

enum _GeneratedBatchOrder { sharedFirst, ownMissFirst, foreignMissFirst }

enum _GeneratedBatchCooldownTarget { none, firstShared, ownMiss }

enum _GeneratedIncomingResponseKind { deleted, unresolvable, hint }

enum _GeneratedResponsePayloadIdShape {
  none,
  legacyEntryId,
  payloadId,
  bothDifferent,
}

enum _GeneratedLocalPayloadShape {
  missing,
  withoutVectorClock,
  exact,
  ahead,
  behind,
  missingHost,
}

class _GeneratedBackfillResponseScenario {
  const _GeneratedBackfillResponseScenario({
    required this.payloadType,
    required this.requestHost,
    required this.logEntryShape,
    required this.payloadShape,
    required this.requestedCounter,
    required this.counterDelta,
  });

  final SyncSequencePayloadType payloadType;
  final _GeneratedRequestHost requestHost;
  final _GeneratedLogEntryShape logEntryShape;
  final _GeneratedPayloadShape payloadShape;
  final int requestedCounter;
  final int counterDelta;

  String get payloadId => 'generated-${payloadType.name}-payload';

  String hostId({
    required String ownHostId,
    required String foreignHostId,
  }) {
    return switch (requestHost) {
      _GeneratedRequestHost.own => ownHostId,
      _GeneratedRequestHost.foreign => foreignHostId,
    };
  }

  VectorClock? vectorClockFor(String hostId) {
    return switch (payloadShape) {
      _GeneratedPayloadShape.deleted => null,
      _GeneratedPayloadShape.exact => VectorClock({hostId: requestedCounter}),
      _GeneratedPayloadShape.ahead => VectorClock({
        hostId: requestedCounter + counterDelta,
      }),
      _GeneratedPayloadShape.behind => VectorClock({
        hostId: requestedCounter - _boundedDelta,
      }),
      _GeneratedPayloadShape.missingHost => const VectorClock({
        'unrelated-host': 1,
      }),
    };
  }

  List<_ExpectedMessageKind> get expectedMessages {
    return switch (logEntryShape) {
      _GeneratedLogEntryShape.absent ||
      _GeneratedLogEntryShape.withoutEntryId => switch (requestHost) {
        _GeneratedRequestHost.own => const [_ExpectedMessageKind.unresolvable],
        _GeneratedRequestHost.foreign => const [],
      },
      _GeneratedLogEntryShape.withEntryId => switch (payloadShape) {
        _GeneratedPayloadShape.deleted => const [_ExpectedMessageKind.deleted],
        _GeneratedPayloadShape.exact => const [_ExpectedMessageKind.payload],
        _GeneratedPayloadShape.ahead => const [
          _ExpectedMessageKind.payload,
          _ExpectedMessageKind.hint,
        ],
        _GeneratedPayloadShape.behind ||
        _GeneratedPayloadShape.missingHost => switch (requestHost) {
          _GeneratedRequestHost.own => const [
            _ExpectedMessageKind.unresolvable,
          ],
          _GeneratedRequestHost.foreign => const [],
        },
      },
    };
  }

  bool get expectsOwnUnresolvableWrite =>
      requestHost == _GeneratedRequestHost.own &&
      expectedMessages.contains(_ExpectedMessageKind.unresolvable);

  SyncSequencePayloadType get expectedOwnUnresolvablePayloadType {
    return logEntryShape != _GeneratedLogEntryShape.absent
        ? payloadType
        : SyncSequencePayloadType.journalEntity;
  }

  SyncSequencePayloadType? get expectedUnresolvableResponsePayloadType {
    return logEntryShape == _GeneratedLogEntryShape.absent ? null : payloadType;
  }

  int get _boundedDelta => (counterDelta % requestedCounter) + 1;

  @override
  String toString() {
    return '_GeneratedBackfillResponseScenario('
        'payloadType: $payloadType, '
        'requestHost: $requestHost, '
        'logEntryShape: $logEntryShape, '
        'payloadShape: $payloadShape, '
        'requestedCounter: $requestedCounter, '
        'counterDelta: $counterDelta'
        ')';
  }
}

class _GeneratedBackfillBatchScenario {
  const _GeneratedBackfillBatchScenario({
    required this.payloadType,
    required this.sharedRequestHost,
    required this.sharedHighFirst,
    required this.batchOrder,
    required this.cooldownTarget,
    required this.responseSlots,
  });

  static const sharedLowCounter = 1;
  static const sharedHighCounter = 2;
  static const ownMissCounter = 10;
  static const foreignMissCounter = 99;

  final SyncSequencePayloadType payloadType;
  final _GeneratedRequestHost sharedRequestHost;
  final bool sharedHighFirst;
  final _GeneratedBatchOrder batchOrder;
  final _GeneratedBatchCooldownTarget cooldownTarget;
  final int responseSlots;

  String get payloadId => 'batch-${payloadType.name}-${sharedRequestHost.name}';

  int get firstSharedCounter =>
      sharedHighFirst ? sharedHighCounter : sharedLowCounter;

  int get secondSharedCounter =>
      sharedHighFirst ? sharedLowCounter : sharedHighCounter;

  String sharedHostId({
    required String ownHostId,
    required String foreignHostId,
  }) {
    return switch (sharedRequestHost) {
      _GeneratedRequestHost.own => ownHostId,
      _GeneratedRequestHost.foreign => foreignHostId,
    };
  }

  Set<String> initialCooldownKeys({
    required String ownHostId,
    required String foreignHostId,
  }) {
    final sharedHost = sharedHostId(
      ownHostId: ownHostId,
      foreignHostId: foreignHostId,
    );
    return switch (cooldownTarget) {
      _GeneratedBatchCooldownTarget.none => const {},
      _GeneratedBatchCooldownTarget.firstShared => {
        _cooldownKey(sharedHost, firstSharedCounter),
      },
      _GeneratedBatchCooldownTarget.ownMiss => {
        _cooldownKey(ownHostId, ownMissCounter),
      },
    };
  }

  List<BackfillRequestEntry> requestEntries({
    required String ownHostId,
    required String foreignHostId,
  }) {
    final sharedHost = sharedHostId(
      ownHostId: ownHostId,
      foreignHostId: foreignHostId,
    );
    final firstShared = BackfillRequestEntry(
      hostId: sharedHost,
      counter: firstSharedCounter,
    );
    final secondShared = BackfillRequestEntry(
      hostId: sharedHost,
      counter: secondSharedCounter,
    );
    final duplicateFirstShared = BackfillRequestEntry(
      hostId: sharedHost,
      counter: firstSharedCounter,
    );
    final ownMiss = BackfillRequestEntry(
      hostId: ownHostId,
      counter: ownMissCounter,
    );
    final foreignMiss = BackfillRequestEntry(
      hostId: foreignHostId,
      counter: foreignMissCounter,
    );

    return switch (batchOrder) {
      _GeneratedBatchOrder.sharedFirst => [
        firstShared,
        secondShared,
        duplicateFirstShared,
        foreignMiss,
        ownMiss,
      ],
      _GeneratedBatchOrder.ownMissFirst => [
        ownMiss,
        firstShared,
        foreignMiss,
        secondShared,
        duplicateFirstShared,
      ],
      _GeneratedBatchOrder.foreignMissFirst => [
        foreignMiss,
        firstShared,
        ownMiss,
        secondShared,
        duplicateFirstShared,
      ],
    };
  }

  _ExpectedBatchOutcome expectedOutcome({
    required String ownHostId,
    required String foreignHostId,
  }) {
    final sharedHost = sharedHostId(
      ownHostId: ownHostId,
      foreignHostId: foreignHostId,
    );
    final cooldownKeys = {
      ...initialCooldownKeys(
        ownHostId: ownHostId,
        foreignHostId: foreignHostId,
      ),
    };
    final messages = <_ExpectedBatchMessage>[];
    final markedOwnUnresolvable =
        <({String hostId, int counter, SyncSequencePayloadType payloadType})>[];
    final sentPayloads = <String>{};
    var slotsRemaining = responseSlots;
    var responses = 0;

    if (slotsRemaining <= 0) {
      return _ExpectedBatchOutcome(
        messages: messages,
        cooldownKeys: cooldownKeys,
        markedOwnUnresolvable: markedOwnUnresolvable,
        responses: responses,
      );
    }

    for (final entry in requestEntries(
      ownHostId: ownHostId,
      foreignHostId: foreignHostId,
    )) {
      final key = _cooldownKey(entry.hostId, entry.counter);
      if (cooldownKeys.contains(key)) {
        continue;
      }

      if (slotsRemaining <= 0) {
        break;
      }

      if (_isSharedPayloadEntry(entry, sharedHost)) {
        responses++;
        slotsRemaining--;
        cooldownKeys.add(key);

        if (sentPayloads.add(payloadId)) {
          messages.add(
            _ExpectedBatchMessage.payload(
              payloadType: payloadType,
              payloadId: payloadId,
            ),
          );
        }

        if (entry.counter != sharedHighCounter) {
          messages.add(
            _ExpectedBatchMessage.hint(
              hostId: sharedHost,
              counter: entry.counter,
              payloadType: payloadType,
              payloadId: payloadId,
            ),
          );
        }
      } else if (entry.hostId == ownHostId && entry.counter == ownMissCounter) {
        responses++;
        slotsRemaining--;
        cooldownKeys.add(key);
        markedOwnUnresolvable.add((
          hostId: ownHostId,
          counter: ownMissCounter,
          payloadType: SyncSequencePayloadType.journalEntity,
        ));
        messages.add(
          _ExpectedBatchMessage.unresolvable(
            hostId: ownHostId,
            counter: ownMissCounter,
            payloadType: null,
          ),
        );
      }
    }

    return _ExpectedBatchOutcome(
      messages: messages,
      cooldownKeys: cooldownKeys,
      markedOwnUnresolvable: markedOwnUnresolvable,
      responses: responses,
    );
  }

  bool _isSharedPayloadEntry(BackfillRequestEntry entry, String sharedHost) {
    return entry.hostId == sharedHost &&
        (entry.counter == sharedLowCounter ||
            entry.counter == sharedHighCounter);
  }

  @override
  String toString() {
    return '_GeneratedBackfillBatchScenario('
        'payloadType: $payloadType, '
        'sharedRequestHost: $sharedRequestHost, '
        'sharedHighFirst: $sharedHighFirst, '
        'batchOrder: $batchOrder, '
        'cooldownTarget: $cooldownTarget, '
        'responseSlots: $responseSlots'
        ')';
  }
}

class _GeneratedHandleBackfillResponseScenario {
  const _GeneratedHandleBackfillResponseScenario({
    required this.explicitPayloadType,
    required this.omitPayloadType,
    required this.responseKind,
    required this.payloadIdShape,
    required this.localPayloadShape,
    required this.agentRepositoryAvailable,
  });

  static const counter = 7;
  static const legacyEntryId = 'legacy-response-entry';
  static const payloadId = 'payload-response-entry';

  final SyncSequencePayloadType explicitPayloadType;
  final bool omitPayloadType;
  final _GeneratedIncomingResponseKind responseKind;
  final _GeneratedResponsePayloadIdShape payloadIdShape;
  final _GeneratedLocalPayloadShape localPayloadShape;
  final bool agentRepositoryAvailable;

  SyncSequencePayloadType get effectivePayloadType => omitPayloadType
      ? SyncSequencePayloadType.journalEntity
      : explicitPayloadType;

  String? get wireEntryId {
    return switch (payloadIdShape) {
      _GeneratedResponsePayloadIdShape.none ||
      _GeneratedResponsePayloadIdShape.payloadId => null,
      _GeneratedResponsePayloadIdShape.legacyEntryId ||
      _GeneratedResponsePayloadIdShape.bothDifferent => legacyEntryId,
    };
  }

  String? get wirePayloadId {
    return switch (payloadIdShape) {
      _GeneratedResponsePayloadIdShape.none ||
      _GeneratedResponsePayloadIdShape.legacyEntryId => null,
      _GeneratedResponsePayloadIdShape.payloadId ||
      _GeneratedResponsePayloadIdShape.bothDifferent => payloadId,
    };
  }

  String? get effectivePayloadId => wirePayloadId ?? wireEntryId;

  bool get isAgentPayload =>
      effectivePayloadType == SyncSequencePayloadType.agentEntity ||
      effectivePayloadType == SyncSequencePayloadType.agentLink;

  bool get isNotificationPayload =>
      effectivePayloadType == SyncSequencePayloadType.notification ||
      effectivePayloadType == SyncSequencePayloadType.notificationStateUpdate;

  bool get canLoadPayload => !isAgentPayload || agentRepositoryAvailable;

  bool get payloadExists =>
      localPayloadShape != _GeneratedLocalPayloadShape.missing;

  VectorClock? vectorClockFor(String hostId) {
    if (localPayloadShape == _GeneratedLocalPayloadShape.withoutVectorClock &&
        isNotificationPayload) {
      return const VectorClock({});
    }

    return switch (localPayloadShape) {
      _GeneratedLocalPayloadShape.missing ||
      _GeneratedLocalPayloadShape.withoutVectorClock => null,
      _GeneratedLocalPayloadShape.exact => VectorClock({hostId: counter}),
      _GeneratedLocalPayloadShape.ahead => VectorClock({hostId: counter + 2}),
      _GeneratedLocalPayloadShape.behind => VectorClock({hostId: counter - 1}),
      _GeneratedLocalPayloadShape.missingHost => const VectorClock({
        'unrelated-host': 1,
      }),
    };
  }

  bool get expectsVerification {
    return responseKind == _GeneratedIncomingResponseKind.hint &&
        effectivePayloadId != null &&
        canLoadPayload &&
        payloadExists &&
        (localPayloadShape != _GeneratedLocalPayloadShape.withoutVectorClock ||
            isNotificationPayload);
  }

  SyncBackfillResponse response(String hostId) {
    return SyncBackfillResponse(
      hostId: hostId,
      counter: counter,
      deleted: responseKind == _GeneratedIncomingResponseKind.deleted,
      unresolvable: responseKind == _GeneratedIncomingResponseKind.unresolvable
          ? true
          : null,
      entryId: wireEntryId,
      payloadId: wirePayloadId,
      payloadType: omitPayloadType ? null : explicitPayloadType,
    );
  }

  @override
  String toString() {
    return '_GeneratedHandleBackfillResponseScenario('
        'explicitPayloadType: $explicitPayloadType, '
        'omitPayloadType: $omitPayloadType, '
        'responseKind: $responseKind, '
        'payloadIdShape: $payloadIdShape, '
        'localPayloadShape: $localPayloadShape, '
        'agentRepositoryAvailable: $agentRepositoryAvailable'
        ')';
  }
}

class _ExpectedBatchOutcome {
  const _ExpectedBatchOutcome({
    required this.messages,
    required this.cooldownKeys,
    required this.markedOwnUnresolvable,
    required this.responses,
  });

  final List<_ExpectedBatchMessage> messages;
  final Set<String> cooldownKeys;
  final List<
    ({String hostId, int counter, SyncSequencePayloadType payloadType})
  >
  markedOwnUnresolvable;
  final int responses;
}

class _ExpectedBatchMessage {
  const _ExpectedBatchMessage._({
    required this.kind,
    required this.hostId,
    required this.counter,
    required this.payloadType,
    required this.payloadId,
  });

  const _ExpectedBatchMessage.payload({
    required SyncSequencePayloadType payloadType,
    required String payloadId,
  }) : this._(
         kind: _ExpectedMessageKind.payload,
         hostId: null,
         counter: null,
         payloadType: payloadType,
         payloadId: payloadId,
       );

  const _ExpectedBatchMessage.hint({
    required String hostId,
    required int counter,
    required SyncSequencePayloadType payloadType,
    required String payloadId,
  }) : this._(
         kind: _ExpectedMessageKind.hint,
         hostId: hostId,
         counter: counter,
         payloadType: payloadType,
         payloadId: payloadId,
       );

  const _ExpectedBatchMessage.unresolvable({
    required String hostId,
    required int counter,
    required SyncSequencePayloadType? payloadType,
  }) : this._(
         kind: _ExpectedMessageKind.unresolvable,
         hostId: hostId,
         counter: counter,
         payloadType: payloadType,
         payloadId: null,
       );

  final _ExpectedMessageKind kind;
  final String? hostId;
  final int? counter;
  final SyncSequencePayloadType? payloadType;
  final String? payloadId;
}

class _GeneratedBackfillResponseBench {
  _GeneratedBackfillResponseBench._({
    required this.journalDb,
    required this.sequenceService,
    required this.outboxService,
    required this.agentRepository,
    required this.consumptionRepository,
    required this.aiConfigRepository,
    required this.embeddingVectors,
    required this.notificationsDb,
    required this.handler,
  });

  factory _GeneratedBackfillResponseBench.create({
    required String ownHostId,
  }) {
    SharedPreferences.setMockInitialValues({'backfill_enabled': true});

    final journalDb = MockJournalDb();
    final sequenceService = MockSyncSequenceLogService();
    final outboxService = MockOutboxService();
    final logging = MockDomainLogger();
    final vcService = MockVectorClockService();
    final agentRepository = MockAgentRepository();
    final consumptionRepository = MockConsumptionRepository();
    final aiConfigRepository = MockAiConfigRepository();
    final embeddingVectors = MockEmbeddingVectorsSync();
    final notificationsDb = MockNotificationsDb();
    final handler =
        BackfillResponseHandler(
            journalDb: journalDb,
            sequenceLogService: sequenceService,
            outboxService: outboxService,
            loggingService: logging,
            vectorClockService: vcService,
            notificationsDb: notificationsDb,
          )
          ..agentRepository = agentRepository
          ..consumptionRepository = consumptionRepository
          ..aiConfigRepository = aiConfigRepository
          ..embeddingVectors = embeddingVectors;
    when(
      () => consumptionRepository.getEvent(any()),
    ).thenAnswer((_) async => null);
    when(
      () => embeddingVectors.heldVersion(any()),
    ).thenAnswer((_) async => null);
    when(
      () => embeddingVectors.prepareResend(any()),
    ).thenAnswer((_) async => null);
    when(
      () => aiConfigRepository.heldVersion(any()),
    ).thenAnswer((_) async => null);
    // No reservation is live unless a test says so: own counters without a
    // bound row are then settled from the sequence log alone.
    when(
      () => vcService.isPending(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
      ),
    ).thenReturn(false);
    when(
      () => vcService.pendingPayload(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
      ),
    ).thenReturn(null);
    when(
      () => vcService.unrecordedReservation(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
      ),
    ).thenAnswer((_) async => null);

    final bench = _GeneratedBackfillResponseBench._(
      journalDb: journalDb,
      sequenceService: sequenceService,
      outboxService: outboxService,
      agentRepository: agentRepository,
      consumptionRepository: consumptionRepository,
      aiConfigRepository: aiConfigRepository,
      embeddingVectors: embeddingVectors,
      notificationsDb: notificationsDb,
      handler: handler,
    );

    when(
      () => logging.log(
        any<LogDomain>(),
        any<String>(),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenReturn(null);
    when(
      () => logging.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});
    when(() => vcService.initialized).thenAnswer(Future<void>.value);
    when(() => vcService.getHost()).thenAnswer((_) async => ownHostId);
    when(
      () => sequenceService.getNearestCoveringEntry(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => sequenceService.markOwnCounterUnresolvable(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
        payloadType: any(named: 'payloadType'),
      ),
    ).thenAnswer((invocation) async {
      bench.markedOwnUnresolvable.add((
        hostId: invocation.namedArguments[#hostId] as String,
        counter: invocation.namedArguments[#counter] as int,
        payloadType:
            invocation.namedArguments[#payloadType] as SyncSequencePayloadType,
      ));
    });
    when(
      () => sequenceService.handleBackfillResponse(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
        deleted: any(named: 'deleted'),
        unresolvable: any(named: 'unresolvable'),
        entryId: any(named: 'entryId'),
        payloadType: any(named: 'payloadType'),
      ),
    ).thenAnswer((invocation) async {
      bench.handledBackfillResponses.add((
        hostId: invocation.namedArguments[#hostId] as String,
        counter: invocation.namedArguments[#counter] as int,
        deleted: invocation.namedArguments[#deleted] as bool,
        unresolvable: invocation.namedArguments[#unresolvable] as bool,
        entryId: invocation.namedArguments[#entryId] as String?,
        payloadType:
            invocation.namedArguments[#payloadType] as SyncSequencePayloadType,
      ));
    });
    when(
      () => sequenceService.verifyAndMarkBackfilled(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
        entryId: any(named: 'entryId'),
        entryVectorClock: any(named: 'entryVectorClock'),
        payloadType: any(named: 'payloadType'),
      ),
    ).thenAnswer((invocation) async {
      bench.verifiedBackfills.add((
        hostId: invocation.namedArguments[#hostId] as String,
        counter: invocation.namedArguments[#counter] as int,
        entryId: invocation.namedArguments[#entryId] as String,
        entryVectorClock:
            invocation.namedArguments[#entryVectorClock] as VectorClock,
        payloadType:
            invocation.namedArguments[#payloadType] as SyncSequencePayloadType,
      ));
      return true;
    });
    when(() => outboxService.enqueueMessage(any())).thenAnswer((
      invocation,
    ) async {
      bench.sentMessages.add(
        invocation.positionalArguments.single as SyncMessage,
      );
    });
    when(() => outboxService.enqueueMessageOrThrow(any())).thenAnswer((
      invocation,
    ) async {
      bench.sentMessages.add(
        invocation.positionalArguments.single as SyncMessage,
      );
    });
    when(
      () => outboxService.enqueueNotification(
        any(),
        originatingHostId: any(named: 'originatingHostId'),
      ),
    ).thenAnswer((invocation) async {
      final notification =
          invocation.positionalArguments.single as NotificationEntity;
      final originatingHostId =
          invocation.namedArguments[#originatingHostId] as String?;
      bench.sentMessages.add(
        SyncMessage.notification(
          id: notification.meta.id,
          jsonPath: '/notifications/${notification.meta.id}.json',
          vectorClock: notification.meta.vectorClock,
          originatingHostId:
              originatingHostId ?? notification.meta.originatingHostId,
        ),
      );
    });
    when(
      () => outboxService.enqueueNotificationStateUpdate(
        id: any(named: 'id'),
        seenAt: any(named: 'seenAt'),
        actedOnAt: any(named: 'actedOnAt'),
        deletedAt: any(named: 'deletedAt'),
        vectorClock: any(named: 'vectorClock'),
        originatingHostId: any(named: 'originatingHostId'),
      ),
    ).thenAnswer((invocation) async {
      bench.sentMessages.add(
        SyncMessage.notificationStateUpdate(
          id: invocation.namedArguments[#id] as String,
          seenAt: invocation.namedArguments[#seenAt] as DateTime?,
          actedOnAt: invocation.namedArguments[#actedOnAt] as DateTime?,
          deletedAt: invocation.namedArguments[#deletedAt] as DateTime?,
          vectorClock: invocation.namedArguments[#vectorClock] as VectorClock,
          originatingHostId:
              invocation.namedArguments[#originatingHostId] as String,
        ),
      );
    });

    return bench;
  }

  final MockJournalDb journalDb;
  final MockSyncSequenceLogService sequenceService;
  final MockOutboxService outboxService;
  final MockAgentRepository agentRepository;
  final MockConsumptionRepository consumptionRepository;
  final MockAiConfigRepository aiConfigRepository;
  final MockEmbeddingVectorsSync embeddingVectors;
  final MockNotificationsDb notificationsDb;
  final BackfillResponseHandler handler;
  final sentMessages = <SyncMessage>[];
  final markedOwnUnresolvable =
      <({String hostId, int counter, SyncSequencePayloadType payloadType})>[];
  final handledBackfillResponses =
      <
        ({
          String hostId,
          int counter,
          bool deleted,
          bool unresolvable,
          String? entryId,
          SyncSequencePayloadType payloadType,
        })
      >[];
  final verifiedBackfills =
      <
        ({
          String hostId,
          int counter,
          String entryId,
          VectorClock entryVectorClock,
          SyncSequencePayloadType payloadType,
        })
      >[];
}

extension _AnyGeneratedBackfillResponseScenario on glados.Any {
  // Excludes `consumptionEvent` and `entityDefinition`: their backfill
  // responders reuse the generic `_processAgentBackfillEntry` path (already
  // exercised here via `agentEntity`/`agentLink`), so they are covered without
  // teaching this expectation model new payload families; each has a group of
  // its own below. The exhaustive-switch cases still handle them.
  glados.Generator<SyncSequencePayloadType> get generatedPayloadType =>
      glados.AnyUtils(this).choose(
        SyncSequencePayloadType.values
            .where(
              (t) =>
                  t != SyncSequencePayloadType.consumptionEvent &&
                  t != SyncSequencePayloadType.entityDefinition,
            )
            .toList(),
      );

  glados.Generator<_GeneratedRequestHost> get generatedRequestHost =>
      glados.AnyUtils(this).choose(_GeneratedRequestHost.values);

  glados.Generator<_GeneratedLogEntryShape> get generatedLogEntryShape =>
      glados.AnyUtils(this).choose(_GeneratedLogEntryShape.values);

  glados.Generator<_GeneratedPayloadShape> get generatedPayloadShape =>
      glados.AnyUtils(this).choose(_GeneratedPayloadShape.values);

  glados.Generator<_GeneratedBatchOrder> get generatedBatchOrder =>
      glados.AnyUtils(this).choose(_GeneratedBatchOrder.values);

  glados.Generator<_GeneratedBatchCooldownTarget>
  get generatedBatchCooldownTarget =>
      glados.AnyUtils(this).choose(_GeneratedBatchCooldownTarget.values);

  glados.Generator<_GeneratedIncomingResponseKind>
  get generatedIncomingResponseKind =>
      glados.AnyUtils(this).choose(_GeneratedIncomingResponseKind.values);

  glados.Generator<_GeneratedResponsePayloadIdShape>
  get generatedResponsePayloadIdShape =>
      glados.AnyUtils(this).choose(_GeneratedResponsePayloadIdShape.values);

  glados.Generator<_GeneratedLocalPayloadShape>
  get generatedLocalPayloadShape =>
      glados.AnyUtils(this).choose(_GeneratedLocalPayloadShape.values);

  glados.Generator<_GeneratedBackfillResponseScenario>
  get generatedBackfillResponseScenario => glados.CombinableAny(this).combine6(
    generatedPayloadType,
    generatedRequestHost,
    generatedLogEntryShape,
    generatedPayloadShape,
    glados.IntAnys(this).intInRange(1, 9),
    glados.IntAnys(this).intInRange(1, 5),
    (
      SyncSequencePayloadType payloadType,
      _GeneratedRequestHost requestHost,
      _GeneratedLogEntryShape logEntryShape,
      _GeneratedPayloadShape payloadShape,
      int requestedCounter,
      int counterDelta,
    ) => _GeneratedBackfillResponseScenario(
      payloadType: payloadType,
      requestHost: requestHost,
      logEntryShape: logEntryShape,
      payloadShape: payloadShape,
      requestedCounter: requestedCounter,
      counterDelta: counterDelta,
    ),
  );

  glados.Generator<_GeneratedBackfillBatchScenario>
  get generatedBackfillBatchScenario => glados.CombinableAny(this).combine6(
    generatedPayloadType,
    generatedRequestHost,
    glados.BoolAny(this).bool,
    generatedBatchOrder,
    generatedBatchCooldownTarget,
    glados.IntAnys(this).intInRange(0, 3),
    (
      SyncSequencePayloadType payloadType,
      _GeneratedRequestHost sharedRequestHost,
      bool sharedHighFirst,
      _GeneratedBatchOrder batchOrder,
      _GeneratedBatchCooldownTarget cooldownTarget,
      int responseSlots,
    ) => _GeneratedBackfillBatchScenario(
      payloadType: payloadType,
      sharedRequestHost: sharedRequestHost,
      sharedHighFirst: sharedHighFirst,
      batchOrder: batchOrder,
      cooldownTarget: cooldownTarget,
      responseSlots: responseSlots,
    ),
  );

  glados.Generator<_GeneratedHandleBackfillResponseScenario>
  get generatedHandleBackfillResponseScenario =>
      glados.CombinableAny(this).combine6(
        generatedPayloadType,
        glados.BoolAny(this).bool,
        generatedIncomingResponseKind,
        generatedResponsePayloadIdShape,
        generatedLocalPayloadShape,
        glados.BoolAny(this).bool,
        (
          SyncSequencePayloadType explicitPayloadType,
          bool omitPayloadType,
          _GeneratedIncomingResponseKind responseKind,
          _GeneratedResponsePayloadIdShape payloadIdShape,
          _GeneratedLocalPayloadShape localPayloadShape,
          bool agentRepositoryAvailable,
        ) => _GeneratedHandleBackfillResponseScenario(
          explicitPayloadType: explicitPayloadType,
          omitPayloadType: omitPayloadType,
          responseKind: responseKind,
          payloadIdShape: payloadIdShape,
          localPayloadShape: localPayloadShape,
          agentRepositoryAvailable: agentRepositoryAvailable,
        ),
      );
}

/// Stubs the sequence-log lookup for ([hostId], [counter]) to return
/// [logItem], and `enqueueMessage` as a no-op — the shared preamble of the
/// per-payload-type handleBackfillRequest tests.
void _stubRequestLookup(
  MockSyncSequenceLogService sequenceService,
  MockOutboxService outboxService, {
  required String hostId,
  required int counter,
  required SyncSequenceLogItem logItem,
}) {
  when(
    () => sequenceService.getEntryByHostAndCounter(hostId, counter),
  ).thenAnswer((_) async => logItem);
  when(
    () => outboxService.enqueueMessage(any()),
  ).thenAnswer((_) async {});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  registerMixedFamilyBackfillConformanceTests();

  late MockJournalDb mockJournalDb;
  late MockSyncSequenceLogService mockSequenceService;
  late MockOutboxService mockOutboxService;
  late MockDomainLogger mockLogging;
  late MockVectorClockService mockVcService;
  late MockAgentRepository mockAgentRepository;
  late BackfillResponseHandler handler;

  const aliceHostId = 'alice-host-uuid';
  const bobHostId = 'bob-host-uuid';
  const requesterId = 'requester-uuid';
  const entryId = 'test-entry-id';

  test(
    'sequence heads are observations and ignore disabled and self echoes',
    () async {
      final observations = <(String, int)>[];
      handler.onSequenceHead = (host, counter) =>
          observations.add((host, counter));
      for (final request in [
        const SyncBackfillRequest(
          entries: [],
          requesterId: aliceHostId,
          requesterSequenceHead: 9,
        ),
        const SyncBackfillRequest(
          entries: [],
          requesterId: bobHostId,
          requesterSequenceHead: 0,
        ),
        const SyncBackfillRequest(
          entries: [],
          requesterId: '',
          requesterSequenceHead: 9,
        ),
        const SyncBackfillRequest(
          entries: [],
          requesterId: bobHostId,
          requesterSequenceHead: 9,
        ),
      ]) {
        await handler.handleBackfillRequest(request);
      }
      expect(observations, [(bobHostId, 9)]);
      SharedPreferences.setMockInitialValues({'backfill_enabled': false});
      await handler.handleBackfillRequest(
        const SyncBackfillRequest(
          entries: [],
          requesterId: bobHostId,
          requesterSequenceHead: 10,
        ),
      );
      expect(observations, [(bobHostId, 9)]);
      verifyZeroInteractions(mockSequenceService);
      verifyZeroInteractions(mockOutboxService);
    },
  );

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(
      const SyncMessage.backfillRequest(
        entries: [],
        requesterId: '',
      ),
    );
    registerFallbackValue(
      const SyncMessage.backfillResponse(
        hostId: '',
        counter: 0,
        deleted: false,
      ),
    );
    registerFallbackValue(
      SyncMessage.entryLink(
        entryLink: EntryLink.basic(
          id: '',
          fromId: '',
          toId: '',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        ),
        status: SyncEntryStatus.initial,
      ),
    );
  });

  setUp(() {
    // Set up SharedPreferences with backfill enabled
    SharedPreferences.setMockInitialValues({'backfill_enabled': true});

    mockJournalDb = MockJournalDb();
    mockSequenceService = MockSyncSequenceLogService();
    mockOutboxService = MockOutboxService();
    when(
      () => mockOutboxService.enqueueMessageOrThrow(any()),
    ).thenAnswer((_) async {});
    mockLogging = MockDomainLogger();
    mockVcService = MockVectorClockService();

    when(
      () => mockLogging.log(
        any<LogDomain>(),
        any<String>(),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenReturn(null);
    when(
      () => mockLogging.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});
    when(() => mockVcService.initialized).thenAnswer((_) async {});
    when(() => mockVcService.getHost()).thenAnswer((_) async => aliceHostId);
    // No reservation is live unless a test says so: own counters without a
    // bound row are then settled from the sequence log alone.
    when(
      () => mockVcService.isPending(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
      ),
    ).thenReturn(false);
    when(
      () => mockVcService.pendingPayload(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
      ),
    ).thenReturn(null);
    when(
      () => mockVcService.unrecordedReservation(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
      ),
    ).thenAnswer((_) async => null);

    mockAgentRepository = MockAgentRepository();

    // Default stub for covering entry fallback — returns null (no covering entry)
    when(
      () => mockSequenceService.getNearestCoveringEntry(any(), any()),
    ).thenAnswer((_) async => null);

    // `_sendUnresolvableResponse` now also writes to our own sequence log so
    // the local state matches what peers will see after receiving the
    // broadcast. Stub as a no-op for every test — assertions that care can
    // still verify the call via `verify(...)`.
    when(
      () => mockSequenceService.markOwnCounterUnresolvable(
        hostId: any(named: 'hostId'),
        counter: any(named: 'counter'),
        payloadType: any(named: 'payloadType'),
      ),
    ).thenAnswer((_) async {});

    handler = BackfillResponseHandler(
      journalDb: mockJournalDb,
      sequenceLogService: mockSequenceService,
      outboxService: mockOutboxService,
      loggingService: mockLogging,
      vectorClockService: mockVcService,
    )..agentRepository = mockAgentRepository;
  });

  group('handleBackfillRequest', () {
    test(
      'defers covered requests from the onboarding recipient only',
      () async {
        const otherHostId = 'other-host';
        final onboarding = MockOnboardingSyncService();
        when(
          () => onboarding.activeOutboundCoverageForRequester(requesterId),
        ).thenAnswer((_) async => {bobHostId: 10});
        when(
          () => mockSequenceService.getEntryByHostAndCounter(otherHostId, 2),
        ).thenAnswer((_) async => null);
        final onboardingHandler = BackfillResponseHandler(
          journalDb: mockJournalDb,
          sequenceLogService: mockSequenceService,
          outboxService: mockOutboxService,
          loggingService: mockLogging,
          vectorClockService: mockVcService,
          onboardingSyncService: onboarding,
        );

        await onboardingHandler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [
              BackfillRequestEntry(hostId: bobHostId, counter: 5),
              BackfillRequestEntry(hostId: otherHostId, counter: 2),
            ],
            requesterId: requesterId,
          ),
        );

        verifyNever(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 5),
        );
        verify(
          () => mockSequenceService.getEntryByHostAndCounter(otherHostId, 2),
        ).called(1);
      },
    );

    test('filters covered requests before applying the response cap', () async {
      const uncoveredHost = 'uncovered-host';
      final onboarding = MockOnboardingSyncService();
      when(
        () => onboarding.activeOutboundCoverageForRequester(requesterId),
      ).thenAnswer(
        (_) async => {
          bobHostId: SyncTuning.maxBackfillResponseBatchSize,
        },
      );
      when(
        () => mockSequenceService.getEntryByHostAndCounter(uncoveredHost, 1),
      ).thenAnswer((_) async => null);
      final onboardingHandler = BackfillResponseHandler(
        journalDb: mockJournalDb,
        sequenceLogService: mockSequenceService,
        outboxService: mockOutboxService,
        loggingService: mockLogging,
        vectorClockService: mockVcService,
        onboardingSyncService: onboarding,
      );

      await onboardingHandler.handleBackfillRequest(
        SyncBackfillRequest(
          entries: [
            for (
              var counter = 1;
              counter <= SyncTuning.maxBackfillResponseBatchSize;
              counter++
            )
              BackfillRequestEntry(hostId: bobHostId, counter: counter),
            const BackfillRequestEntry(hostId: uncoveredHost, counter: 1),
          ],
          requesterId: requesterId,
        ),
      );

      verify(
        () => mockSequenceService.getEntryByHostAndCounter(uncoveredHost, 1),
      ).called(1);
      verifyNever(
        () => mockSequenceService.getEntryByHostAndCounter(bobHostId, any()),
      );
    });

    test('skips own backfill requests (self-request guard)', () async {
      // The handler's host is aliceHostId (set in setUp).
      // Send a request where requesterId matches our own host.
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: bobHostId, counter: 1),
          BackfillRequestEntry(hostId: bobHostId, counter: 2),
        ],
        requesterId: aliceHostId, // Same as our host
      );

      await handler.handleBackfillRequest(request);

      // Should NOT check backfill enabled, look up entries, or enqueue anything
      verifyNever(
        () => mockSequenceService.getEntryByHostAndCounter(any(), any()),
      );
      verifyNever(() => mockOutboxService.enqueueMessage(any()));

      // Logging now goes through DomainLogger (not injected in tests)
    });

    test('ignores request when backfill is disabled', () async {
      // Set backfill_enabled to false
      SharedPreferences.setMockInitialValues({'backfill_enabled': false});

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      // Should not call any database methods
      verifyNever(
        () => mockSequenceService.getEntryByHostAndCounter(any(), any()),
      );
      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });

    test(
      'processes all entries when at or below maxBackfillResponseBatchSize',
      () async {
        // A batch exactly at the limit must NOT be truncated.
        final entries = List.generate(
          SyncTuning.maxBackfillResponseBatchSize,
          (i) => BackfillRequestEntry(hostId: bobHostId, counter: i + 1),
        );
        final request = SyncBackfillRequest(
          entries: entries,
          requesterId: requesterId,
        );

        // All entries are for bob (not our host) with no log row, so each is
        // looked up and skipped silently.
        when(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, any()),
        ).thenAnswer((_) async => null);

        await handler.handleBackfillRequest(request);

        // Every entry is processed: capture the counters looked up and assert
        // the exact set is 1..N (not just the right COUNT, which would pass
        // even if the wrong subset of counters were processed).
        final captured = verify(
          () => mockSequenceService.getEntryByHostAndCounter(
            bobHostId,
            captureAny(),
          ),
        ).captured.cast<int>();
        expect(
          captured,
          List.generate(
            SyncTuning.maxBackfillResponseBatchSize,
            (i) => i + 1,
          ),
        );
      },
    );

    test(
      'truncates request to maxBackfillResponseBatchSize when oversized',
      () async {
        // Exercises the `.take(...).toList()` truncation branch: a request
        // larger than the batch cap must only process the first N entries.
        const overflow = 5;
        final entries = List.generate(
          SyncTuning.maxBackfillResponseBatchSize + overflow,
          (i) => BackfillRequestEntry(hostId: bobHostId, counter: i + 1),
        );
        final request = SyncBackfillRequest(
          entries: entries,
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, any()),
        ).thenAnswer((_) async => null);

        await handler.handleBackfillRequest(request);

        // Only the first batch-size entries (counters 1..N) are looked up; the
        // overflow tail (counters N+1..N+overflow) is dropped by truncation.
        // Capture the exact counters to prove the correct prefix is processed,
        // not merely that the right number of lookups happened.
        final captured = verify(
          () => mockSequenceService.getEntryByHostAndCounter(
            bobHostId,
            captureAny(),
          ),
        ).captured.cast<int>();
        expect(
          captured,
          List.generate(
            SyncTuning.maxBackfillResponseBatchSize,
            (i) => i + 1,
          ),
        );

        // None of the overflow tail counters (N+1..N+overflow) were looked up.
        for (
          var counter = SyncTuning.maxBackfillResponseBatchSize + 1;
          counter <= SyncTuning.maxBackfillResponseBatchSize + overflow;
          counter++
        ) {
          expect(captured, isNot(contains(counter)));
        }
      },
    );

    test(
      'ignores request when entry not in sequence log and not our host',
      () async {
        // Request for Bob's counter - we don't have it, skip silently
        // (another device might have it)
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: bobHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 3),
        ).thenAnswer((_) async => null);

        await handler.handleBackfillRequest(request);

        // Should not enqueue any messages - we don't own this counter
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );

    test(
      'skips notification backfill when notificationsDb is not wired',
      () async {
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 5),
          ],
          requesterId: requesterId,
        );
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 5),
        ).thenAnswer(
          (_) async => _createLogItem(
            aliceHostId,
            5,
            entryId: 'notif-no-db',
            originatingHostId: aliceHostId,
            payloadType: SyncSequencePayloadType.notification,
          ),
        );

        await handler.handleBackfillRequest(request);

        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );

    test(
      'skips notification state update backfill when notificationsDb is not wired',
      () async {
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 6),
          ],
          requesterId: requesterId,
        );
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 6),
        ).thenAnswer(
          (_) async => _createLogItem(
            aliceHostId,
            6,
            entryId: 'notif-state-no-db',
            originatingHostId: aliceHostId,
            payloadType: SyncSequencePayloadType.notificationStateUpdate,
          ),
        );

        await handler.handleBackfillRequest(request);

        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );

    test('defers an own reserved counter until its payload is bound', () async {
      const request = SyncBackfillRequest(
        entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 3)],
        requesterId: requesterId,
      );
      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 3,
        logItem: _createLogItem(
          aliceHostId,
          3,
          status: SyncSequenceStatus.reserved,
        ),
      );
      await handler.handleBackfillRequest(request);
      verifyNever(() => mockOutboxService.enqueueMessage(any()));
      verifyNever(
        () => mockSequenceService.markOwnCounterUnresolvable(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          payloadType: any(named: 'payloadType'),
        ),
      );

      // A later successful binding must be answerable immediately. Deferring
      // the reservation must not start the successful-response cooldown.
      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 3,
        logItem: _createLogItem(aliceHostId, 3, entryId: 'reserved-payload'),
      );
      when(
        () =>
            mockJournalDb.journalEntityByIdIncludingDeleted('reserved-payload'),
      ).thenAnswer(
        (_) async => _createJournalEntry(
          'reserved-payload',
          vectorClock: const VectorClock({aliceHostId: 3}),
        ),
      );
      await handler.handleBackfillRequest(request);
      verify(
        () => mockOutboxService.enqueueMessage(
          any(
            that: isA<SyncJournalEntity>().having(
              (message) => message.id,
              'id',
              'reserved-payload',
            ),
          ),
        ),
      ).called(1);
    });

    test('sends unresolvable when own counter not in sequence log', () async {
      // Request for Alice's counter (our own) - we can't find it
      // Only we can answer for our own counters, so send unresolvable
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenAnswer((_) async => null);
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      await handler.handleBackfillRequest(request);

      // Should send unresolvable response for our own counter
      verify(
        () => mockOutboxService.enqueueMessageOrThrow(
          const SyncMessage.backfillResponse(
            hostId: aliceHostId,
            counter: 3,
            deleted: false,
            unresolvable: true,
          ),
        ),
      ).called(1);
    });

    test(
      'does not terminalize own missing counter when unresolvable enqueue '
      'fails, leaving the retryable reservation/miss state intact',
      () async {
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).thenAnswer((_) async => null);
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async => throw StateError('outbox unavailable'));

        await handler.handleBackfillRequest(request);

        verify(
          () => mockOutboxService.enqueueMessageOrThrow(
            const SyncMessage.backfillResponse(
              hostId: aliceHostId,
              counter: 3,
              deleted: false,
              unresolvable: true,
            ),
          ),
        ).called(1);
        verifyNever(
          () => mockSequenceService.markOwnCounterUnresolvable(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            payloadType: any(named: 'payloadType'),
          ),
        );
      },
    );

    test(
      'ignores request when entry in log but has no entryId and not our host',
      () async {
        // Request for Bob's counter - entry exists but no entryId
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: bobHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(bobHostId, 3),
        );

        await handler.handleBackfillRequest(request);

        // Should not enqueue any messages - not our counter
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );

    test(
      'sends unresolvable when own counter in log but has no entryId',
      () async {
        // Request for Alice's counter (our own) - entry exists but no entryId
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(aliceHostId, 3),
        );
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        // Should send unresolvable response for our own counter
        verify(
          () => mockOutboxService.enqueueMessageOrThrow(
            const SyncMessage.backfillResponse(
              hostId: aliceHostId,
              counter: 3,
              deleted: false,
              unresolvable: true,
              payloadType: SyncSequencePayloadType.journalEntity,
            ),
          ),
        ).called(1);
      },
    );

    test(
      'covering fallback gives up when the covering row has no entryId '
      '(a gap-materialized placeholder cannot be re-sent)',
      () async {
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: bobHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 3),
        ).thenAnswer((_) async => null);
        // The nearest covering row exists but carries no entryId — the
        // valid DB state for rows materialized by gap detection.
        when(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(bobHostId, 5),
        );
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        // The fallback returns null on the entryId-less row: no payload and
        // no hint are enqueued, and the loop does not continue past it.
        verify(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 3),
        ).called(1);
        verifyNever(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 6),
        );
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );

    test('uses covering entry when exact counter not found', () async {
      // Request for Bob's counter 3, which is not in our log directly.
      // But we have a covering entry at counter 5 with the same host.
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: bobHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      // Exact counter returns null
      when(
        () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 3),
      ).thenAnswer((_) async => null);

      // Covering entry returns a resolved entry at counter 5
      when(
        () => mockSequenceService.getNearestCoveringEntry(bobHostId, 3),
      ).thenAnswer(
        (_) async => _createLogItem(
          bobHostId,
          5,
          entryId: entryId,
          originatingHostId: bobHostId,
        ),
      );

      // The journal entry exists locally
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer(
        (_) async => _createJournalEntry(
          entryId,
          vectorClock: const VectorClock({bobHostId: 5}),
        ),
      );
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      final captured = <SyncMessage>[];
      when(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).thenAnswer((inv) async {
        captured.add(inv.positionalArguments.first as SyncMessage);
      });

      await handler.handleBackfillRequest(request);

      // Two enqueues: (1) re-sync the journal entity, (2) backfill hint
      // because the VC counter 5 != requested counter 3
      expect(captured, hasLength(2));

      // First: re-send the journal entity
      final entityMsg = captured[0];
      expect(entityMsg, isA<SyncJournalEntity>());
      expect((entityMsg as SyncJournalEntity).id, entryId);
      // The requester is missing the entry entirely, so it is missing any
      // media the entry references. Without this opt-in the re-send carries
      // JSON only and the peer is left with an unrenderable image or audio
      // entry — the same defect that left re-synced devices blank.
      expect(entityMsg.includeAttachments, isTrue);

      // Second: backfill response hint mapping counter 3 → entryId
      final hintMsg = captured[1];
      expect(hintMsg, isA<SyncBackfillResponse>());
      final hint = hintMsg as SyncBackfillResponse;
      expect(hint.hostId, bobHostId);
      expect(hint.counter, 3);
      expect(hint.payloadId, entryId);
      expect(hint.deleted, isFalse);
    });

    test(
      'covering search skips a candidate whose payload VC is behind, then '
      'uses the next candidate that covers',
      () async {
        // Foreign host (bob): exact counter 3 missing, so the handler walks
        // covering candidates. The first candidate at counter 5 maps to a
        // payload whose VC ({bob: 2}) is BEHIND the requested counter 3, so it
        // is rejected and the search advances to counter 6. The second
        // candidate at counter 10 maps to a payload whose VC ({bob: 12})
        // covers counter 3, so it is used.
        const staleEntryId = 'stale-covering-id';
        const coveringEntryId = 'good-covering-id';
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: bobHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 3),
        ).thenAnswer((_) async => null);

        // First covering candidate at counter 5 — VC behind, will be skipped.
        when(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(
            bobHostId,
            5,
            entryId: staleEntryId,
            originatingHostId: bobHostId,
          ),
        );
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(staleEntryId),
        ).thenAnswer(
          (_) async => _createJournalEntry(
            staleEntryId,
            vectorClock: const VectorClock({bobHostId: 2}),
          ),
        );

        // Search advances to counter 6 (covering.counter + 1). The next
        // candidate at counter 10 has a VC that covers counter 3.
        when(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 6),
        ).thenAnswer(
          (_) async => _createLogItem(
            bobHostId,
            10,
            entryId: coveringEntryId,
            originatingHostId: bobHostId,
          ),
        );
        when(
          () =>
              mockJournalDb.journalEntityByIdIncludingDeleted(coveringEntryId),
        ).thenAnswer(
          (_) async => _createJournalEntry(
            coveringEntryId,
            vectorClock: const VectorClock({bobHostId: 12}),
          ),
        );

        final captured = <SyncMessage>[];
        when(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).thenAnswer((inv) async {
          captured.add(inv.positionalArguments.first as SyncMessage);
        });

        await handler.handleBackfillRequest(request);

        // The stale candidate must have been consulted (proves the skip path
        // ran) and then the next candidate at counter 6.
        verify(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 3),
        ).called(1);
        verify(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 6),
        ).called(1);

        // The good covering entry is re-sent, plus a hint mapping counter 3 to
        // it (VC counter 12 != requested 3).
        expect(captured, hasLength(2));
        expect(captured[0], isA<SyncJournalEntity>());
        expect((captured[0] as SyncJournalEntity).id, coveringEntryId);
        expect(
          captured[1],
          isA<SyncBackfillResponse>()
              .having((r) => r.hostId, 'hostId', bobHostId)
              .having((r) => r.counter, 'counter', 3)
              .having((r) => r.payloadId, 'payloadId', coveringEntryId)
              .having((r) => r.deleted, 'deleted', false),
        );

        // The stale payload must never be sent.
        expect(
          captured.whereType<SyncJournalEntity>().map((m) => m.id),
          isNot(contains(staleEntryId)),
        );
      },
    );

    test(
      'rejects covering entry when payload VC does not cover counter '
      'and no further candidates exist',
      () async {
        // Request for our own counter 100, not in the log directly.
        // Covering entry exists at counter 200 mapped to entryId, BUT
        // the entry's VC is {aliceHostId: 50} which is BEHIND counter 100.
        // No further covering entries exist after counter 200.
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 100),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 100),
        ).thenAnswer((_) async => null);

        when(
          () => mockSequenceService.getNearestCoveringEntry(aliceHostId, 100),
        ).thenAnswer(
          (_) async => _createLogItem(
            aliceHostId,
            200,
            entryId: entryId,
            originatingHostId: aliceHostId,
          ),
        );

        // No further covering entries after counter 200
        when(
          () => mockSequenceService.getNearestCoveringEntry(aliceHostId, 201),
        ).thenAnswer((_) async => null);

        // Entry exists but VC is behind the requested counter
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer(
          (_) async => _createJournalEntry(
            entryId,
            vectorClock: const VectorClock({aliceHostId: 50}),
          ),
        );
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        // Should send unresolvable (our own counter, all covering entries
        // exhausted)
        verify(
          () => mockOutboxService.enqueueMessageOrThrow(
            any(
              that: isA<SyncBackfillResponse>()
                  .having((r) => r.hostId, 'hostId', aliceHostId)
                  .having((r) => r.counter, 'counter', 100)
                  .having((r) => r.deleted, 'deleted', false)
                  .having((r) => r.unresolvable, 'unresolvable', true),
            ),
          ),
        ).called(1);

        // Should NOT have sent the journal entity (wrong covering entry)
        verifyNever(
          () => mockOutboxService.enqueueMessage(
            any(that: isA<SyncJournalEntity>()),
          ),
        );
      },
    );

    test(
      'own-host miss sends unresolvable immediately — does NOT attempt '
      'covering. A covering entity is a DIFFERENT entity whose VC '
      'monotonically dominates the requested counter only on the same '
      'host axis, which is not true VC dominance (would require same '
      'entity). For our own host the sequence log is authoritative, so '
      'a miss is definitively a burn and the correct answer is '
      'unresolvable — otherwise the requester mis-attributes the '
      "covering entity's payload to a counter it never carried.",
      () async {
        const staleEntryId = 'stale-entry-id';
        const validEntryId = 'valid-entry-id';
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 100),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 100),
        ).thenAnswer((_) async => null);

        // Even if a covering entity were available, own-host burns must
        // not take that path — these stubs model what USED to happen.
        when(
          () => mockSequenceService.getNearestCoveringEntry(aliceHostId, 100),
        ).thenAnswer(
          (_) async => _createLogItem(
            aliceHostId,
            200,
            entryId: staleEntryId,
            originatingHostId: aliceHostId,
          ),
        );
        when(
          () => mockSequenceService.getNearestCoveringEntry(aliceHostId, 201),
        ).thenAnswer(
          (_) async => _createLogItem(
            aliceHostId,
            300,
            entryId: validEntryId,
            originatingHostId: aliceHostId,
          ),
        );
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(staleEntryId),
        ).thenAnswer(
          (_) async => _createJournalEntry(
            staleEntryId,
            vectorClock: const VectorClock({aliceHostId: 50}),
          ),
        );
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(validEntryId),
        ).thenAnswer(
          (_) async => _createJournalEntry(
            validEntryId,
            vectorClock: const VectorClock({aliceHostId: 100}),
          ),
        );

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured.cast<SyncMessage>();

        // Exactly one response — unresolvable. No covering entity sent.
        expect(captured.length, 1);
        expect(
          captured.single,
          isA<SyncBackfillResponse>()
              .having((r) => r.hostId, 'hostId', aliceHostId)
              .having((r) => r.counter, 'counter', 100)
              .having((r) => r.unresolvable, 'unresolvable', true),
        );
        expect(captured.whereType<SyncJournalEntity>(), isEmpty);
      },
    );

    // ADR 0083: a deletion is a version. Answering `deleted` settled a lost
    // deletion with nothing applied, and the requester kept the entry.
    for (final (status, answers) in [
      (SyncSequenceStatus.missing, false),
      (SyncSequenceStatus.requested, false),
      (SyncSequenceStatus.received, true),
    ]) {
      test(
        'a payload it holds no row for is answered deleted only by a device '
        'that held it: row ${status.name} answers ${answers ? '' : 'nothing'}',
        () async {
          const request = SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: bobHostId, counter: 3)],
            requesterId: requesterId,
          );
          when(
            () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 3),
          ).thenAnswer(
            (_) async => _createLogItem(
              bobHostId,
              3,
              entryId: entryId,
              originatingHostId: bobHostId,
              status: status,
            ),
          );
          when(
            () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
          ).thenAnswer((_) async => null);
          final captured = <SyncMessage>[];
          when(
            () => mockOutboxService.enqueueMessage(captureAny()),
          ).thenAnswer((inv) async {
            captured.add(inv.positionalArguments.first as SyncMessage);
          });

          await handler.handleBackfillRequest(request);

          expect(
            captured.whereType<SyncBackfillResponse>().where(
              (r) => r.deleted,
            ),
            hasLength(answers ? 1 : 0),
          );
        },
      );
    }

    test('serves a soft-deleted journal entry like any version', () async {
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenAnswer(
        (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
      );
      final live = _createJournalEntry(
        entryId,
        vectorClock: const VectorClock({aliceHostId: 3}),
      );
      final deletion = live.copyWith(
        meta: live.meta.copyWith(deletedAt: DateTime(2024, 3, 15)),
      );
      // The live read hides the deletion; the stored row is the tombstone.
      when(
        () => mockJournalDb.journalEntityById(entryId),
      ).thenAnswer((_) async => null);
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer((_) async => deletion);
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      await handler.handleBackfillRequest(request);

      final captured = verify(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).captured.cast<SyncMessage>();
      expect(
        captured.single,
        isA<SyncJournalEntity>()
            .having((m) => m.id, 'id', entryId)
            .having(
              (m) => m.vectorClock,
              'vectorClock',
              const VectorClock({aliceHostId: 3}),
            ),
      );
    });

    test(
      'verifies a backfilled journal entry that is stored deleted',
      () async {
        const response = SyncBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: false,
          payloadType: SyncSequencePayloadType.journalEntity,
          payloadId: entryId,
        );
        final live = _createJournalEntry(
          entryId,
          vectorClock: const VectorClock({aliceHostId: 3}),
        );
        when(
          () => mockSequenceService.handleBackfillResponse(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            deleted: any(named: 'deleted'),
            unresolvable: any(named: 'unresolvable'),
            entryId: any(named: 'entryId'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async {});
        when(
          () => mockJournalDb.journalEntityById(entryId),
        ).thenAnswer((_) async => null);
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer(
          (_) async => live.copyWith(
            meta: live.meta.copyWith(deletedAt: DateTime(2024, 3, 15)),
          ),
        );
        when(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            entryVectorClock: any(named: 'entryVectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async => true);

        await handler.handleBackfillResponse(response);

        verify(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: aliceHostId,
            counter: 3,
            entryId: entryId,
            entryVectorClock: const VectorClock({aliceHostId: 3}),
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ).called(1);
      },
    );

    test('sends deleted response when the journal entry is gone', () async {
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenAnswer(
        (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
      );

      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer((_) async => null);

      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      await handler.handleBackfillRequest(request);

      // Should send a deleted response
      final captured = verify(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).captured;

      expect(captured.length, 1);
      final response = captured[0] as SyncMessage;
      expect(
        response,
        isA<SyncBackfillResponse>()
            .having((r) => r.hostId, 'hostId', aliceHostId)
            .having((r) => r.counter, 'counter', 3)
            .having((r) => r.deleted, 'deleted', true),
      );
    });

    test('re-sends entry via normal sync when entry exists', () async {
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenAnswer(
        (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
      );

      final journalEntry = _createJournalEntry(
        entryId,
        vectorClock: const VectorClock({aliceHostId: 3}),
      );
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer((_) async => journalEntry);

      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      await handler.handleBackfillRequest(request);

      final captured = verify(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).captured;

      expect(captured.length, 1);

      // Should send the journal entity
      expect(captured[0], isA<SyncJournalEntity>());
      final syncEntity = captured[0] as SyncJournalEntity;
      expect(syncEntity.id, entryId);
      expect(syncEntity.status, SyncEntryStatus.update);
    });

    test(
      'sends only unresolvable when exact own counter VC is behind',
      () async {
        // Entry VC is {'test-host': 1} but we request counter=3 for our own
        // host (aliceHostId). VC doesn't contain aliceHostId at all, so this
        // mapping is permanently wrong → send unresolvable.
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
        );

        final journalEntry = _createJournalEntry(entryId);
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer((_) async => journalEntry);

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;

        expect(captured.length, 1);
        expect(
          captured[0],
          isA<SyncBackfillResponse>()
              .having((r) => r.hostId, 'hostId', aliceHostId)
              .having((r) => r.counter, 'counter', 3)
              .having((r) => r.deleted, 'deleted', false)
              .having((r) => r.unresolvable, 'unresolvable', true),
        );
      },
    );

    test(
      'sends unresolvable when the own payload VC regresses between the '
      'exact-row check and the per-type send',
      () async {
        // The exact-row check reads the payload once and the per-type path
        // reads it again; a local write can land between the two awaits. When
        // the second read no longer covers our own counter, the mapping is
        // permanently wrong, so the answer must still be unresolvable — never
        // a hint that points the requester at a payload lacking the counter.
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 3),
          ],
          requesterId: requesterId,
        );
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
        );
        final reads = [
          _createJournalEntry(
            entryId,
            vectorClock: const VectorClock({aliceHostId: 3}),
          ),
          _createJournalEntry(
            entryId,
            vectorClock: const VectorClock({aliceHostId: 2}),
          ),
        ];
        var read = 0;
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer((_) async => reads[math.min(read++, reads.length - 1)]);
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;
        expect(captured, hasLength(1));
        final payloads = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(payloads, [isA<SyncJournalEntity>()]);
        expect(
          captured.single,
          isA<SyncBackfillResponse>()
              .having((r) => r.hostId, 'hostId', aliceHostId)
              .having((r) => r.counter, 'counter', 3)
              .having((r) => r.unresolvable, 'unresolvable', true)
              .having((r) => r.payloadId, 'payloadId', isNull),
        );
      },
    );

    test('sends hint when own counter VC is ahead (superseded)', () async {
      // Entry VC is {aliceHostId: 10} and we request counter=3 for our own
      // host. VC is ahead (10 >= 3), so this is a legitimate supersession
      // → send a hint so the receiver can map counter 3 → this entry.
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenAnswer(
        (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
      );

      final journalEntry = _createJournalEntry(
        entryId,
        vectorClock: const VectorClock({aliceHostId: 10}),
      );
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer((_) async => journalEntry);

      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      await handler.handleBackfillRequest(request);

      final captured = verify(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).captured;

      expect(captured.length, 2);
      expect(captured[0], isA<SyncJournalEntity>());
      expect(
        captured[1],
        isA<SyncBackfillResponse>()
            .having((r) => r.hostId, 'hostId', aliceHostId)
            .having((r) => r.counter, 'counter', 3)
            .having((r) => r.deleted, 'deleted', false)
            .having((r) => r.unresolvable, 'unresolvable', isNull)
            .having((r) => r.payloadId, 'payloadId', entryId)
            .having(
              (r) => r.payloadType,
              'payloadType',
              SyncSequencePayloadType.journalEntity,
            ),
      );
    });

    test(
      'own-host entry with null payload VC sends only unresolvable because '
      'the payload cannot prove the exact mapping',
      () async {
        // The journal entity exists but has no vector clock. It cannot prove
        // the requested counter, so the exact-row guard rejects it before the
        // resend path and emits only the originator-authoritative burn marker.
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
        );

        // Entry exists locally but carries NO vector clock.
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer((_) async => _createJournalEntryWithoutVC(entryId));

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured.cast<SyncMessage>();

        expect(captured, hasLength(1));
        expect(
          captured.single,
          isA<SyncBackfillResponse>()
              .having((r) => r.hostId, 'hostId', aliceHostId)
              .having((r) => r.counter, 'counter', 3)
              .having((r) => r.deleted, 'deleted', false)
              .having((r) => r.unresolvable, 'unresolvable', true)
              .having(
                (r) => r.payloadType,
                'payloadType',
                SyncSequencePayloadType.journalEntity,
              ),
        );
        expect(captured.whereType<SyncJournalEntity>(), isEmpty);

        // The unresolvable path also terminalizes our own counter locally.
        verify(
          () => mockSequenceService.markOwnCounterUnresolvable(
            hostId: aliceHostId,
            counter: 3,
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ).called(1);
      },
    );

    test(
      'own-host exact row with stale VC sends unresolvable — does NOT '
      'fall back to covering. Stale here means our authoritative '
      "sequence-log row exists but the payload's current VC has "
      'regressed below the requested counter, so the row is orphaned. '
      'Covering by a later (necessarily different) entity would silently '
      "mis-attribute its payload to this counter on the requester's "
      'side — the only safe answer from the originator is unresolvable.',
      () async {
        const coveringEntryId = 'covering-entry-id';
        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).thenAnswer(
          (_) async => _createLogItem(aliceHostId, 3, entryId: entryId),
        );

        // Covering stub retained to prove the handler does NOT consult it
        // for own-host misses.
        when(
          () => mockSequenceService.getNearestCoveringEntry(aliceHostId, 4),
        ).thenAnswer(
          (_) async => _createLogItem(
            aliceHostId,
            10,
            entryId: coveringEntryId,
            originatingHostId: aliceHostId,
          ),
        );

        // Exact row's payload has a stale VC ({alice: 0}) that does not
        // cover counter 3.
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer((_) async => _createJournalEntry(entryId));

        when(
          () =>
              mockJournalDb.journalEntityByIdIncludingDeleted(coveringEntryId),
        ).thenAnswer(
          (_) async => _createJournalEntry(
            coveringEntryId,
            vectorClock: const VectorClock({aliceHostId: 10}),
          ),
        );

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;

        expect(captured.length, 1);
        expect(
          captured.single,
          isA<SyncBackfillResponse>()
              .having((r) => r.hostId, 'hostId', aliceHostId)
              .having((r) => r.counter, 'counter', 3)
              .having((r) => r.unresolvable, 'unresolvable', true),
        );
        expect(
          captured.whereType<SyncJournalEntity>(),
          isEmpty,
          reason: 'No covering payload must be sent for own-host stale rows',
        );
      },
    );

    test('handles errors gracefully', () async {
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenThrow(Exception('Database error'));

      // Should not throw
      await handler.handleBackfillRequest(request);

      // Should log the exception
      verify(
        () => mockLogging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });

    test('skips entries within cooldown period', () async {
      final fixedNow = DateTime(2026, 5, 25, 9);
      // Pre-populate the cooldown cache with a response from one minute ago —
      // squarely inside the cooldown window under the fixed clock.
      handler.recentlyResponded['$aliceHostId:3'] = fixedNow.subtract(
        const Duration(minutes: 1),
      );

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      await withClock(
        Clock.fixed(fixedNow),
        () => handler.handleBackfillRequest(request),
      );

      // Should not call any sequence log or outbox methods
      verifyNever(
        () => mockSequenceService.getEntryByHostAndCounter(any(), any()),
      );
      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });

    test('records response in cooldown cache after responding', () async {
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 3),
        ],
        requesterId: requesterId,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenAnswer((_) async => null);
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      await handler.handleBackfillRequest(request);

      // Verify the response was recorded in the cooldown cache
      expect(
        handler.recentlyResponded.containsKey('$aliceHostId:3'),
        isTrue,
      );
    });

    test('stops processing when rate limit is reached', () async {
      // Use a handler with zero cooldown so cooldowns don't interfere
      handler =
          BackfillResponseHandler(
              journalDb: mockJournalDb,
              sequenceLogService: mockSequenceService,
              outboxService: mockOutboxService,
              loggingService: mockLogging,
              vectorClockService: mockVcService,
              responseCooldown: Duration.zero,
            )
            // Set window to now so the rate window is still active
            ..windowStart = DateTime(2026, 5, 25, 9)
            ..responsesInWindow =
                SyncTuning.backfillResponseRateLimit; // At the limit

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 1),
          BackfillRequestEntry(hostId: aliceHostId, counter: 2),
        ],
        requesterId: requesterId,
      );

      await withClock(
        Clock.fixed(DateTime(2026, 5, 25, 9)),
        () => handler.handleBackfillRequest(request),
      );

      // Should be rate limited - no processing
      verifyNever(
        () => mockSequenceService.getEntryByHostAndCounter(any(), any()),
      );
    });

    test(
      'rate limit window resets after backfillResponseRateWindow elapses',
      () async {
        final windowStart = DateTime(2026, 5, 25, 9);
        final afterWindow = windowStart.add(
          SyncTuning.backfillResponseRateWindow + const Duration(seconds: 1),
        );
        handler =
            BackfillResponseHandler(
                journalDb: mockJournalDb,
                sequenceLogService: mockSequenceService,
                outboxService: mockOutboxService,
                loggingService: mockLogging,
                vectorClockService: mockVcService,
                responseCooldown: Duration.zero,
              )
              // Saturated window armed in the past...
              ..windowStart = windowStart
              ..responsesInWindow = SyncTuning.backfillResponseRateLimit;

        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: bobHostId, counter: 1),
          ],
          requesterId: requesterId,
        );
        when(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 1),
        ).thenAnswer((_) async => null);
        when(
          () => mockSequenceService.getNearestCoveringEntry(bobHostId, 1),
        ).thenAnswer((_) async => null);
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        // ...but the clock has moved past the window: processing resumes.
        await withClock(
          Clock.fixed(afterWindow),
          () => handler.handleBackfillRequest(request),
        );

        verify(
          () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 1),
        ).called(1);
        // The bookkeeping restarted: a fresh window at the new instant.
        expect(handler.windowStart, afterWindow);
      },
    );

    test('cleans expired cooldown entries at batch start', () async {
      final now = DateTime(2026, 5, 25, 9);

      // Add an entry that's already expired (well past 5-minute cooldown)
      handler.recentlyResponded['$aliceHostId:99'] = now.subtract(
        const Duration(hours: 2),
      );
      // Add a non-expired entry (within 5-minute cooldown)
      handler.recentlyResponded['$bobHostId:5'] = now.subtract(
        const Duration(minutes: 2),
      );

      // Request for a different counter so processing is independent
      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: bobHostId, counter: 10),
        ],
        requesterId: requesterId,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(bobHostId, 10),
      ).thenAnswer((_) async => null);

      await withClock(
        Clock.fixed(now),
        () => handler.handleBackfillRequest(request),
      );

      // Expired entry should be cleaned
      expect(
        handler.recentlyResponded.containsKey('$aliceHostId:99'),
        isFalse,
      );
      // Non-expired entry should remain
      expect(
        handler.recentlyResponded.containsKey('$bobHostId:5'),
        isTrue,
      );
    });

    test(
      'an entry aged exactly the cooldown duration is no longer skipped',
      () async {
        final fixedNow = DateTime(2026, 5, 25, 9);
        // Exactly at the boundary: difference == cooldown fails the
        // strictly-less-than check, so the entry must be processed again
        // (and swept by the batch-start cleanup).
        handler.recentlyResponded['$aliceHostId:3'] = fixedNow.subtract(
          SyncTuning.backfillResponseCooldown,
        );

        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 3),
          ],
          requesterId: requesterId,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).thenAnswer((_) async => null);
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await withClock(
          Clock.fixed(fixedNow),
          () => handler.handleBackfillRequest(request),
        );

        verify(
          () => mockOutboxService.enqueueMessageOrThrow(
            const SyncMessage.backfillResponse(
              hostId: aliceHostId,
              counter: 3,
              deleted: false,
              unresolvable: true,
            ),
          ),
        ).called(1);
        // The boundary-aged entry was replaced by a fresh cooldown stamp.
        expect(handler.recentlyResponded['$aliceHostId:3'], fixedNow);
      },
    );
  });

  group('resendOwnCounterZero', () {
    test('a host an older build created resends its own counter 0 write, '
        'which no peer would ever request', () async {
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 0),
      ).thenAnswer(
        (_) async => _createLogItem(aliceHostId, 0, entryId: entryId),
      );
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer(
        (_) async => _createJournalEntry(
          entryId,
          vectorClock: const VectorClock({aliceHostId: 0}),
        ),
      );
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      expect(await handler.resendOwnCounterZero(), isTrue);

      final sent =
          verify(
                () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
              ).captured.single
              as SyncJournalEntity;
      expect(sent.id, entryId);
      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });

    test('a resend the outbox cannot queue throws, so it is tried again at '
        'the next start', () async {
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 0),
      ).thenAnswer(
        (_) async => _createLogItem(aliceHostId, 0, entryId: entryId),
      );
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer(
        (_) async => _createJournalEntry(
          entryId,
          vectorClock: const VectorClock({aliceHostId: 0}),
        ),
      );
      when(
        () => mockOutboxService.enqueueMessageOrThrow(any()),
      ).thenThrow(StateError('outbox closed'));

      await expectLater(handler.resendOwnCounterZero(), throwsStateError);
    });

    test('a host a later build created has no counter 0, and sends nothing '
        '— in particular no burn of a counter it never issued', () async {
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 0),
      ).thenAnswer((_) async => null);

      expect(await handler.resendOwnCounterZero(), isFalse);

      verifyNever(() => mockOutboxService.enqueueMessage(any()));
      verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));
      verifyNever(
        () => mockSequenceService.markOwnCounterUnresolvable(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });

    test('a device without a host id yet sends nothing', () async {
      when(() => mockVcService.getHost()).thenAnswer((_) async => null);

      expect(await handler.resendOwnCounterZero(), isFalse);

      verifyNever(
        () => mockSequenceService.getEntryByHostAndCounter(any(), any()),
      );
    });
  });

  group('resendBurnedOwnCountersCarried (ADR 0131)', () {
    Stream<List<({String id, Map<String, int>? vectorClock})>> pages(
      List<({String id, Map<String, int>? vectorClock})> rows,
    ) => Stream.value(rows);

    setUp(() {
      when(
        () => mockSequenceService.rebindBurnedOwnCounter(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => mockJournalDb.streamEntryLinksWithVectorClock(),
      ).thenAnswer((_) => pages(const []));
    });

    test('resends and rebinds a burned own counter a journal entry carries '
        'exactly, and leaves the rest burned', () async {
      when(
        () => mockSequenceService.burnedOwnCountersWithoutPayload(aliceHostId),
      ).thenAnswer((_) async => {3, 5});
      when(() => mockJournalDb.streamEntriesWithVectorClock()).thenAnswer(
        (_) => pages([
          (id: entryId, vectorClock: {aliceHostId: 3, 'other': 1}),
          (id: 'later', vectorClock: {aliceHostId: 6}),
          (id: 'clockless', vectorClock: null),
        ]),
      );
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer(
        (_) async => _createJournalEntry(
          entryId,
          vectorClock: const VectorClock({aliceHostId: 3, 'other': 1}),
        ),
      );

      expect(await handler.resendBurnedOwnCountersCarried(), 1);

      final sent =
          verify(
                () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
              ).captured.single
              as SyncJournalEntity;
      expect(sent.id, entryId);
      verify(
        () => mockSequenceService.rebindBurnedOwnCounter(
          hostId: aliceHostId,
          counter: 3,
          entryId: entryId,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).called(1);
      verify(() => mockJournalDb.streamEntryLinksWithVectorClock()).called(1);
    });

    test('a counter an entry link carries is resent as the link', () async {
      when(
        () => mockSequenceService.burnedOwnCountersWithoutPayload(aliceHostId),
      ).thenAnswer((_) async => {4});
      when(
        () => mockJournalDb.streamEntriesWithVectorClock(),
      ).thenAnswer((_) => pages(const []));
      when(() => mockJournalDb.streamEntryLinksWithVectorClock()).thenAnswer(
        (_) => pages([
          (id: 'link-1', vectorClock: {aliceHostId: 4}),
        ]),
      );
      when(() => mockJournalDb.entryLinkById('link-1')).thenAnswer(
        (_) async => EntryLink.basic(
          id: 'link-1',
          fromId: 'a',
          toId: 'b',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: const VectorClock({aliceHostId: 4}),
        ),
      );

      expect(await handler.resendBurnedOwnCountersCarried(), 1);

      verify(
        () => mockSequenceService.rebindBurnedOwnCounter(
          hostId: aliceHostId,
          counter: 4,
          entryId: 'link-1',
          payloadType: SyncSequencePayloadType.entryLink,
        ),
      ).called(1);
    });

    test('with no burned own counter, nothing is read or sent', () async {
      when(
        () => mockSequenceService.burnedOwnCountersWithoutPayload(aliceHostId),
      ).thenAnswer((_) async => <int>{});

      expect(await handler.resendBurnedOwnCountersCarried(), 0);

      verifyNever(() => mockJournalDb.streamEntriesWithVectorClock());
    });

    test('a device without a host id yet resends nothing', () async {
      when(() => mockVcService.getHost()).thenAnswer((_) async => null);

      expect(await handler.resendBurnedOwnCountersCarried(), 0);

      verifyNever(
        () => mockSequenceService.burnedOwnCountersWithoutPayload(any()),
      );
    });
  });

  test('a counter-0 write of an agent payload throws until the agent store '
      'is attached, so the startup step tries again', () async {
    final unattached = BackfillResponseHandler(
      journalDb: mockJournalDb,
      sequenceLogService: mockSequenceService,
      outboxService: mockOutboxService,
      loggingService: mockLogging,
      vectorClockService: mockVcService,
    );
    when(
      () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 0),
    ).thenAnswer(
      (_) async => _createLogItem(
        aliceHostId,
        0,
        entryId: 'agent-1',
        payloadType: SyncSequencePayloadType.agentEntity,
      ),
    );

    await expectLater(unattached.resendOwnCounterZero(), throwsStateError);
  });

  group('handleBackfillResponse', () {
    test('delegates to sequenceLogService for deleted response', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 3,
        deleted: true,
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: true,
          unresolvable: false,
          entryId: null,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).thenAnswer((_) async {});

      await handler.handleBackfillResponse(response);

      verify(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: true,
          unresolvable: false,
          entryId: null,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).called(1);
    });

    test('stores hint and verifies entry when it exists locally', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 3,
        deleted: false,
        entryId: entryId,
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: false,
          unresolvable: false,
          entryId: entryId,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).thenAnswer((_) async {});

      // Entry exists locally
      final journalEntry = _createJournalEntry(entryId);
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer((_) async => journalEntry);

      when(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: aliceHostId,
          counter: 3,
          entryId: entryId,
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).thenAnswer((_) async => true);

      await handler.handleBackfillResponse(response);

      // Should store the hint
      verify(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: false,
          unresolvable: false,
          entryId: entryId,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).called(1);

      // Should verify and mark as backfilled
      verify(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: aliceHostId,
          counter: 3,
          entryId: entryId,
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).called(1);
    });

    test(
      'stores hint but skips verification when entry not found locally',
      () async {
        const response = SyncBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: false,
          entryId: entryId,
        );

        when(
          () => mockSequenceService.handleBackfillResponse(
            hostId: aliceHostId,
            counter: 3,
            deleted: false,
            unresolvable: false,
            entryId: entryId,
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ).thenAnswer((_) async {});

        // Entry does NOT exist locally
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer((_) async => null);

        await handler.handleBackfillResponse(response);

        // Should store the hint
        verify(
          () => mockSequenceService.handleBackfillResponse(
            hostId: aliceHostId,
            counter: 3,
            deleted: false,
            unresolvable: false,
            entryId: entryId,
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ).called(1);

        // Should NOT try to verify (entry not found)
        verifyNever(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            entryVectorClock: any(named: 'entryVectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        );
      },
    );

    test('skips verification when response has no entryId', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 3,
        deleted: false,
        // No entryId
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: false,
          unresolvable: false,
          entryId: null,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).thenAnswer((_) async {});

      await handler.handleBackfillResponse(response);

      // Should store the hint
      verify(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: false,
          unresolvable: false,
          entryId: null,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).called(1);

      // Should NOT try to verify (no entryId)
      verifyNever(() => mockJournalDb.journalEntityByIdIncludingDeleted(any()));
    });

    test('skips verification when entry has null vectorClock', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 3,
        deleted: false,
        entryId: entryId,
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 3,
          deleted: false,
          unresolvable: false,
          entryId: entryId,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).thenAnswer((_) async {});

      // Entry exists but has null vectorClock
      final journalEntry = _createJournalEntryWithoutVC(entryId);
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer((_) async => journalEntry);

      await handler.handleBackfillResponse(response);

      // Should NOT try to verify (no VC)
      verifyNever(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });

    test('handles errors gracefully', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 3,
        deleted: true,
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenThrow(Exception('Database error'));

      // Should not throw
      await handler.handleBackfillResponse(response);

      // Should log the exception
      verify(
        () => mockLogging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });
  });

  group('handleBackfillRequest - EntryLink', () {
    test('sends deleted response when entry link was deleted', () async {
      final logItem = _createLogItem(
        aliceHostId,
        10,
        entryId: 'deleted-link-id',
        payloadType: SyncSequencePayloadType.entryLink,
      );

      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 10,
        logItem: logItem,
      );

      when(
        () => mockJournalDb.entryLinkById('deleted-link-id'),
      ).thenAnswer((_) async => null);

      const request = SyncBackfillRequest(
        entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 10)],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      verify(
        () => mockOutboxService.enqueueMessage(
          any(
            that: isA<SyncBackfillResponse>()
                .having((r) => r.hostId, 'hostId', aliceHostId)
                .having((r) => r.counter, 'counter', 10)
                .having((r) => r.deleted, 'deleted', true)
                .having(
                  (r) => r.payloadType,
                  'payloadType',
                  SyncSequencePayloadType.entryLink,
                ),
          ),
        ),
      ).called(1);
    });

    test('re-sends entry link when it exists', () async {
      final logItem = _createLogItem(
        aliceHostId,
        20,
        entryId: 'existing-link-id',
        originatingHostId: aliceHostId,
        payloadType: SyncSequencePayloadType.entryLink,
      );

      final link = _createEntryLink(
        'existing-link-id',
        vectorClock: const VectorClock({aliceHostId: 20}),
      );

      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 20,
        logItem: logItem,
      );

      when(
        () => mockJournalDb.entryLinkById('existing-link-id'),
      ).thenAnswer((_) async => link);

      const request = SyncBackfillRequest(
        entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 20)],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      final captured = verify(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).captured;

      expect(captured.length, 1);
      expect(captured[0], isA<SyncEntryLink>());
    });

    test(
      'sends only unresolvable for entry link when exact own counter VC is behind',
      () async {
        // Link VC is {'test-host': 1} — doesn't contain aliceHostId at all.
        // Since aliceHostId is our own host, this is permanently wrong.
        final logItem = _createLogItem(
          aliceHostId,
          20,
          entryId: 'existing-link-id',
          originatingHostId: aliceHostId,
          payloadType: SyncSequencePayloadType.entryLink,
        );

        final link = _createEntryLink('existing-link-id');

        _stubRequestLookup(
          mockSequenceService,
          mockOutboxService,
          hostId: aliceHostId,
          counter: 20,
          logItem: logItem,
        );

        when(
          () => mockJournalDb.entryLinkById('existing-link-id'),
        ).thenAnswer((_) async => link);

        const request = SyncBackfillRequest(
          entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 20)],
          requesterId: requesterId,
        );

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;

        expect(captured.length, 1);
        expect(
          captured[0],
          isA<SyncBackfillResponse>()
              .having((r) => r.deleted, 'deleted', false)
              .having((r) => r.unresolvable, 'unresolvable', true),
        );
      },
    );

    test(
      'sends hint for entry link when own counter VC is ahead',
      () async {
        // Link VC is {aliceHostId: 50} — ahead of counter 20 → legitimate
        // supersession, send a hint.
        final logItem = _createLogItem(
          aliceHostId,
          20,
          entryId: 'existing-link-id',
          originatingHostId: aliceHostId,
          payloadType: SyncSequencePayloadType.entryLink,
        );

        final link = _createEntryLink(
          'existing-link-id',
          vectorClock: const VectorClock({aliceHostId: 50}),
        );

        _stubRequestLookup(
          mockSequenceService,
          mockOutboxService,
          hostId: aliceHostId,
          counter: 20,
          logItem: logItem,
        );

        when(
          () => mockJournalDb.entryLinkById('existing-link-id'),
        ).thenAnswer((_) async => link);

        const request = SyncBackfillRequest(
          entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 20)],
          requesterId: requesterId,
        );

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;

        expect(captured.length, 2);
        expect(captured[0], isA<SyncEntryLink>());
        expect(
          captured[1],
          isA<SyncBackfillResponse>()
              .having((r) => r.deleted, 'deleted', false)
              .having((r) => r.unresolvable, 'unresolvable', isNull)
              .having((r) => r.payloadId, 'payloadId', 'existing-link-id')
              .having(
                (r) => r.payloadType,
                'payloadType',
                SyncSequencePayloadType.entryLink,
              ),
        );
      },
    );
  });

  group('handleBackfillResponse - EntryLink', () {
    test(
      'verifies entry link and marks backfilled when link exists locally',
      () async {
        const response = SyncBackfillResponse(
          hostId: aliceHostId,
          counter: 30,
          deleted: false,
          payloadType: SyncSequencePayloadType.entryLink,
          payloadId: 'local-link-id',
        );

        final link = _createEntryLink('local-link-id');

        when(
          () => mockSequenceService.handleBackfillResponse(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            deleted: any(named: 'deleted'),
            unresolvable: any(named: 'unresolvable'),
            entryId: any(named: 'entryId'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async {});

        when(
          () => mockJournalDb.entryLinkById('local-link-id'),
        ).thenAnswer((_) async => link);

        when(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            entryVectorClock: any(named: 'entryVectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async => true);

        await handler.handleBackfillResponse(response);

        verify(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: aliceHostId,
            counter: 30,
            entryId: 'local-link-id',
            entryVectorClock: any(named: 'entryVectorClock'),
            payloadType: SyncSequencePayloadType.entryLink,
          ),
        ).called(1);
      },
    );

    test('stores hint when entry link not found locally', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 40,
        deleted: false,
        payloadType: SyncSequencePayloadType.entryLink,
        payloadId: 'missing-link-id',
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => mockJournalDb.entryLinkById('missing-link-id'),
      ).thenAnswer((_) async => null);

      await handler.handleBackfillResponse(response);

      // Should store the hint
      verify(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 40,
          deleted: false,
          unresolvable: false,
          entryId: 'missing-link-id',
          payloadType: SyncSequencePayloadType.entryLink,
        ),
      ).called(1);

      // Should NOT call verifyAndMarkBackfilled since link not found
      verifyNever(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });

    test('skips verification when entry link has null vectorClock', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 50,
        deleted: false,
        payloadType: SyncSequencePayloadType.entryLink,
        payloadId: 'link-no-vc',
      );

      final link = _createEntryLinkWithoutVC('link-no-vc');

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => mockJournalDb.entryLinkById('link-no-vc'),
      ).thenAnswer((_) async => link);

      await handler.handleBackfillResponse(response);

      // Should NOT call verifyAndMarkBackfilled since VC is null
      verifyNever(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });
  });

  group('handleBackfillRequest - AgentEntity', () {
    test('re-sends agent entity and hint when counter not in VC', () async {
      const agentEntityId = 'agent-entity-id';

      final logItem = _createLogItem(
        aliceHostId,
        10,
        entryId: agentEntityId,
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.agentEntity,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 10),
      ).thenAnswer((_) async => logItem);

      final agentEntity = makeTestIdentity(
        id: agentEntityId,
        vectorClock: const VectorClock({
          'alice-host-uuid': 15, // Counter 10 is not in VC (superseded)
        }),
      );

      when(
        () => mockAgentRepository.getEntityIncludingDeleted(agentEntityId),
      ).thenAnswer((_) async => agentEntity);

      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 10),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      final captured = verify(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).captured;

      expect(captured.length, 2);
      expect(captured[0], isA<SyncAgentEntity>());
      expect(
        captured[1],
        isA<SyncBackfillResponse>()
            .having((r) => r.deleted, 'deleted', false)
            .having((r) => r.payloadId, 'payloadId', agentEntityId)
            .having(
              (r) => r.payloadType,
              'payloadType',
              SyncSequencePayloadType.agentEntity,
            ),
      );
    });

    test(
      'sends only unresolvable for agent entity when exact own counter VC is behind',
      () async {
        const agentEntityId = 'agent-entity-id';

        final logItem = _createLogItem(
          aliceHostId,
          10,
          entryId: agentEntityId,
          originatingHostId: aliceHostId,
          payloadType: SyncSequencePayloadType.agentEntity,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 10),
        ).thenAnswer((_) async => logItem);

        final agentEntity = makeTestIdentity(
          id: agentEntityId,
          vectorClock: const VectorClock({'other-host': 1}),
        );

        when(
          () => mockAgentRepository.getEntityIncludingDeleted(agentEntityId),
        ).thenAnswer((_) async => agentEntity);

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 10),
          ],
          requesterId: requesterId,
        );

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;

        expect(captured.length, 1);
        expect(
          captured[0],
          isA<SyncBackfillResponse>()
              .having((r) => r.deleted, 'deleted', false)
              .having((r) => r.unresolvable, 'unresolvable', true)
              .having(
                (r) => r.payloadType,
                'payloadType',
                SyncSequencePayloadType.agentEntity,
              ),
        );
      },
    );

    test(
      'answers with the tombstone of a removed agent entity, not "deleted" '
      '(AgentReplication.tla: BackfillServesTombstones)',
      () async {
        // The responder read the entity with `getEntity`, which hides a
        // tombstone, and answered `deleted`: a requester that lost the
        // removal settled the gap with nothing applied and kept the entity.
        const agentEntityId = 'removed-agent-entity';
        _stubRequestLookup(
          mockSequenceService,
          mockOutboxService,
          hostId: aliceHostId,
          counter: 20,
          logItem: _createLogItem(
            aliceHostId,
            20,
            entryId: agentEntityId,
            originatingHostId: bobHostId,
            payloadType: SyncSequencePayloadType.agentEntity,
          ),
        );
        final tombstone = makeTestIdentity(
          id: agentEntityId,
          vectorClock: const VectorClock({aliceHostId: 20}),
        ).copyWith(deletedAt: DateTime(2026, 9, 25, 9));
        when(
          () => mockAgentRepository.getEntity(agentEntityId),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getEntityIncludingDeleted(agentEntityId),
        ).thenAnswer((_) async => tombstone);

        await handler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 20)],
            requesterId: requesterId,
          ),
        );

        final captured = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(
          captured.whereType<SyncAgentEntity>().single.agentEntity,
          tombstone,
        );
        expect(
          captured.whereType<SyncBackfillResponse>().where((r) => r.deleted),
          isEmpty,
        );
      },
    );

    test('sends deleted response when agent entity not found', () async {
      final logItem = _createLogItem(
        aliceHostId,
        10,
        entryId: 'missing-agent-id',
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.agentEntity,
      );

      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 10,
        logItem: logItem,
      );

      when(
        () => mockAgentRepository.getEntityIncludingDeleted('missing-agent-id'),
      ).thenAnswer((_) async => null);

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 10),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      verify(
        () => mockOutboxService.enqueueMessage(
          any<SyncMessage>(
            that: isA<SyncBackfillResponse>()
                .having((r) => r.deleted, 'deleted', true)
                .having(
                  (r) => r.payloadType,
                  'payloadType',
                  SyncSequencePayloadType.agentEntity,
                ),
          ),
        ),
      ).called(1);
    });

    test(
      'an agent this device deleted is answered with its kept destroyed '
      'identity, not as deleted, so a peer that missed the destroy stops it',
      () async {
        final logItem = _createLogItem(
          aliceHostId,
          10,
          entryId: 'deleted-agent',
          originatingHostId: aliceHostId,
          payloadType: SyncSequencePayloadType.agentEntity,
        );
        _stubRequestLookup(
          mockSequenceService,
          mockOutboxService,
          hostId: aliceHostId,
          counter: 10,
          logItem: logItem,
        );
        when(
          () => mockAgentRepository.getEntityIncludingDeleted('deleted-agent'),
        ).thenAnswer((_) async => null);
        final destroyed = AgentDomainEntity.agent(
          id: 'deleted-agent',
          agentId: 'deleted-agent',
          kind: 'task_agent',
          displayName: 'Gone',
          lifecycle: AgentLifecycle.destroyed,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'state-1',
          config: const AgentConfig(),
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: const VectorClock({aliceHostId: 10}),
        );
        when(
          () => mockAgentRepository.deletedAgentIdentity('deleted-agent'),
        ).thenAnswer((_) async => destroyed);

        await handler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 10)],
            requesterId: requesterId,
          ),
        );

        verify(
          () => mockOutboxService.enqueueMessage(
            any<SyncMessage>(
              that: isA<SyncAgentEntity>().having(
                (m) => m.agentEntity,
                'agentEntity',
                destroyed,
              ),
            ),
          ),
        ).called(1);
        verifyNever(
          () => mockOutboxService.enqueueMessage(
            any<SyncMessage>(
              that: isA<SyncBackfillResponse>().having(
                (r) => r.deleted,
                'deleted',
                true,
              ),
            ),
          ),
        );
      },
    );

    test('skips backfill when agentRepository is null', () async {
      handler.agentRepository = null;

      final logItem = _createLogItem(
        aliceHostId,
        10,
        entryId: 'some-agent-id',
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.agentEntity,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 10),
      ).thenAnswer((_) async => logItem);

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 10),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      // Should not enqueue anything since there's no agent repository
      verifyNever(() => mockOutboxService.enqueueMessage(any()));

      // Logging now goes through DomainLogger (not injected in tests)
    });
  });

  group('handleBackfillRequest - AgentLink', () {
    test('re-sends agent link and hint when counter not in VC', () async {
      const agentLinkId = 'agent-link-id';

      final logItem = _createLogItem(
        aliceHostId,
        20,
        entryId: agentLinkId,
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.agentLink,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 20),
      ).thenAnswer((_) async => logItem);

      final agentLink = makeTestBasicLink(
        id: agentLinkId,
        vectorClock: const VectorClock({
          'alice-host-uuid': 25, // Counter 20 is not in VC (superseded)
        }),
      );

      when(
        () => mockAgentRepository.getLinkByIdIncludingDeleted(agentLinkId),
      ).thenAnswer((_) async => agentLink);

      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 20),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      final captured = verify(
        () => mockOutboxService.enqueueMessage(captureAny()),
      ).captured;

      expect(captured.length, 2);
      expect(captured[0], isA<SyncAgentLink>());
      expect(
        captured[1],
        isA<SyncBackfillResponse>()
            .having((r) => r.deleted, 'deleted', false)
            .having((r) => r.payloadId, 'payloadId', agentLinkId)
            .having(
              (r) => r.payloadType,
              'payloadType',
              SyncSequencePayloadType.agentLink,
            ),
      );
    });

    test(
      'answers with the tombstone of a removed agent link, not "deleted" '
      '(AgentLinks.tla: BackfillServesTombstones)',
      () async {
        // A requester that lost the removal would otherwise settle the gap
        // with nothing applied and keep the live link for good.
        const agentLinkId = 'removed-link-id';
        _stubRequestLookup(
          mockSequenceService,
          mockOutboxService,
          hostId: aliceHostId,
          counter: 20,
          logItem: _createLogItem(
            aliceHostId,
            20,
            entryId: agentLinkId,
            originatingHostId: bobHostId,
            payloadType: SyncSequencePayloadType.agentLink,
          ),
        );
        final tombstone = makeTestBasicLink(
          id: agentLinkId,
          vectorClock: const VectorClock({'alice-host-uuid': 20}),
        ).softDeleted(DateTime(2026, 9, 24, 9));
        when(
          () => mockAgentRepository.getLinkById(agentLinkId),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getLinkByIdIncludingDeleted(agentLinkId),
        ).thenAnswer((_) async => tombstone);

        await handler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 20)],
            requesterId: requesterId,
          ),
        );

        final captured = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(
          captured.whereType<SyncAgentLink>().single.agentLink,
          tombstone,
        );
        expect(
          captured.whereType<SyncBackfillResponse>().where((r) => r.deleted),
          isEmpty,
        );
      },
    );

    test('sends deleted response when agent link not found', () async {
      final logItem = _createLogItem(
        aliceHostId,
        20,
        entryId: 'missing-link-id',
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.agentLink,
      );

      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 20,
        logItem: logItem,
      );

      when(
        () =>
            mockAgentRepository.getLinkByIdIncludingDeleted('missing-link-id'),
      ).thenAnswer((_) async => null);

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 20),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      verify(
        () => mockOutboxService.enqueueMessage(
          any<SyncMessage>(
            that: isA<SyncBackfillResponse>()
                .having((r) => r.deleted, 'deleted', true)
                .having(
                  (r) => r.payloadType,
                  'payloadType',
                  SyncSequencePayloadType.agentLink,
                ),
          ),
        ),
      ).called(1);
    });

    test('skips backfill when agentRepository is null', () async {
      handler.agentRepository = null;

      final logItem = _createLogItem(
        aliceHostId,
        20,
        entryId: 'some-link-id',
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.agentLink,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 20),
      ).thenAnswer((_) async => logItem);

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 20),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      verifyNever(() => mockOutboxService.enqueueMessage(any()));

      // Logging now goes through DomainLogger (not injected in tests)
    });
  });

  group('handleBackfillResponse - AgentEntity', () {
    test(
      'verifies a removed agent entity against its tombstone and marks it '
      'backfilled (AgentReplication.tla: BackfillServesTombstones)',
      () async {
        const response = SyncBackfillResponse(
          hostId: aliceHostId,
          counter: 20,
          deleted: false,
          payloadType: SyncSequencePayloadType.agentEntity,
          payloadId: 'removed-agent-entity',
        );
        when(
          () => mockSequenceService.handleBackfillResponse(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            deleted: any(named: 'deleted'),
            unresolvable: any(named: 'unresolvable'),
            entryId: any(named: 'entryId'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async {});
        final tombstone = makeTestIdentity(
          id: 'removed-agent-entity',
          vectorClock: const VectorClock({aliceHostId: 20}),
        ).copyWith(deletedAt: DateTime(2026, 9, 25, 9));
        when(
          () => mockAgentRepository.getEntity('removed-agent-entity'),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getEntityIncludingDeleted(
            'removed-agent-entity',
          ),
        ).thenAnswer((_) async => tombstone);
        when(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            entryVectorClock: any(named: 'entryVectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async => true);

        await handler.handleBackfillResponse(response);

        verify(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: aliceHostId,
            counter: 20,
            entryId: 'removed-agent-entity',
            entryVectorClock: tombstone.vectorClock!,
            payloadType: SyncSequencePayloadType.agentEntity,
          ),
        ).called(1);
      },
    );

    test('verifies agent entity and marks backfilled when found', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 10,
        deleted: false,
        payloadType: SyncSequencePayloadType.agentEntity,
        payloadId: 'agent-entity-id',
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});

      final agentEntity = makeTestIdentity(
        id: 'agent-entity-id',
        vectorClock: const VectorClock({'test-host': 1}),
      );

      when(
        () => mockAgentRepository.getEntityIncludingDeleted('agent-entity-id'),
      ).thenAnswer((_) async => agentEntity);

      when(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async => true);

      await handler.handleBackfillResponse(response);

      verify(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: aliceHostId,
          counter: 10,
          entryId: 'agent-entity-id',
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: SyncSequencePayloadType.agentEntity,
        ),
      ).called(1);
    });
  });

  group('handleBackfillResponse - AgentLink', () {
    test(
      'verifies a removed agent link against its tombstone and marks it '
      'backfilled (AgentLinks.tla: BackfillServesTombstones)',
      () async {
        const response = SyncBackfillResponse(
          hostId: aliceHostId,
          counter: 20,
          deleted: false,
          payloadType: SyncSequencePayloadType.agentLink,
          payloadId: 'removed-link-id',
        );
        when(
          () => mockSequenceService.handleBackfillResponse(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            deleted: any(named: 'deleted'),
            unresolvable: any(named: 'unresolvable'),
            entryId: any(named: 'entryId'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async {});
        final tombstone = makeTestBasicLink(
          id: 'removed-link-id',
          vectorClock: const VectorClock({aliceHostId: 20}),
        ).softDeleted(DateTime(2026, 9, 24, 9));
        when(
          () => mockAgentRepository.getLinkById('removed-link-id'),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getLinkByIdIncludingDeleted(
            'removed-link-id',
          ),
        ).thenAnswer((_) async => tombstone);
        when(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            entryVectorClock: any(named: 'entryVectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async => true);

        await handler.handleBackfillResponse(response);

        verify(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: aliceHostId,
            counter: 20,
            entryId: 'removed-link-id',
            entryVectorClock: tombstone.vectorClock!,
            payloadType: SyncSequencePayloadType.agentLink,
          ),
        ).called(1);
      },
    );

    test('verifies agent link and marks backfilled when found', () async {
      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 20,
        deleted: false,
        payloadType: SyncSequencePayloadType.agentLink,
        payloadId: 'agent-link-id',
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});

      final agentLink = makeTestBasicLink(
        id: 'agent-link-id',
        vectorClock: const VectorClock({'test-host': 1}),
      );

      when(
        () => mockAgentRepository.getLinkByIdIncludingDeleted('agent-link-id'),
      ).thenAnswer((_) async => agentLink);

      when(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async => true);

      await handler.handleBackfillResponse(response);

      verify(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: aliceHostId,
          counter: 20,
          entryId: 'agent-link-id',
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: SyncSequencePayloadType.agentLink,
        ),
      ).called(1);
    });

    test('skips verify when agentRepository is null', () async {
      handler.agentRepository = null;

      const response = SyncBackfillResponse(
        hostId: aliceHostId,
        counter: 20,
        deleted: false,
        payloadType: SyncSequencePayloadType.agentLink,
        payloadId: 'agent-link-id',
      );

      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});

      await handler.handleBackfillResponse(response);

      // Should NOT call verifyAndMarkBackfilled since repo is null
      verifyNever(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });
  });

  group('handleBackfillRequest - ConsumptionEvent', () {
    const eventId = 'consumption-event-id';
    late MockConsumptionRepository mockConsumptionRepository;

    setUp(() {
      mockConsumptionRepository = MockConsumptionRepository();
      handler.consumptionRepository = mockConsumptionRepository;
    });

    test(
      're-sends consumption event and hint when counter not in VC',
      () async {
        final logItem = _createLogItem(
          aliceHostId,
          30,
          entryId: eventId,
          originatingHostId: bobHostId,
          payloadType: SyncSequencePayloadType.consumptionEvent,
        );

        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 30),
        ).thenAnswer((_) async => logItem);

        // Counter 30 is not in the VC (superseded by 35).
        const eventVc = VectorClock({'alice-host-uuid': 35});
        final consumptionEvent = makeConsumptionEvent(
          id: eventId,
          vectorClock: eventVc,
        );

        // The handler first verifies the exact row's payload VC via the
        // repository's clock lookup, then loads the full event for re-send.
        when(
          () => mockConsumptionRepository.getVectorClock(eventId),
        ).thenAnswer((_) async => eventVc);
        when(
          () => mockConsumptionRepository.getEvent(eventId),
        ).thenAnswer((_) async => consumptionEvent);

        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        const request = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: aliceHostId, counter: 30),
          ],
          requesterId: requesterId,
        );

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;

        expect(captured.length, 2);
        expect(
          captured[0],
          isA<SyncConsumptionEvent>()
              .having((m) => m.event.id, 'event.id', eventId)
              .having(
                (m) => m.originatingHostId,
                'originatingHostId',
                bobHostId,
              ),
        );
        expect(
          captured[1],
          isA<SyncBackfillResponse>()
              .having((r) => r.deleted, 'deleted', false)
              .having((r) => r.payloadId, 'payloadId', eventId)
              .having(
                (r) => r.payloadType,
                'payloadType',
                SyncSequencePayloadType.consumptionEvent,
              ),
        );
      },
    );

    test('sends deleted response when consumption event not found', () async {
      const missingId = 'missing-event-id';
      final logItem = _createLogItem(
        aliceHostId,
        30,
        entryId: missingId,
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.consumptionEvent,
      );

      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 30,
        logItem: logItem,
      );

      when(
        () => mockConsumptionRepository.getVectorClock(missingId),
      ).thenAnswer((_) async => null);
      when(
        () => mockConsumptionRepository.getEvent(missingId),
      ).thenAnswer((_) async => null);

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 30),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      verify(
        () => mockOutboxService.enqueueMessage(
          any<SyncMessage>(
            that: isA<SyncBackfillResponse>()
                .having((r) => r.deleted, 'deleted', true)
                .having(
                  (r) => r.payloadType,
                  'payloadType',
                  SyncSequencePayloadType.consumptionEvent,
                ),
          ),
        ),
      ).called(1);
    });

    test('skips backfill when consumptionRepository is null', () async {
      handler.consumptionRepository = null;

      final logItem = _createLogItem(
        aliceHostId,
        30,
        entryId: 'some-event-id',
        originatingHostId: bobHostId,
        payloadType: SyncSequencePayloadType.consumptionEvent,
      );

      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 30),
      ).thenAnswer((_) async => logItem);

      const request = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: aliceHostId, counter: 30),
        ],
        requesterId: requesterId,
      );

      await handler.handleBackfillRequest(request);

      // Should not enqueue anything since there's no consumption repository
      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });
  });

  group('handleBackfillRequest - EntityDefinition', () {
    const definitionId = 'category-id';

    test(
      're-sends the current definition, naming the original host, and a '
      'hint when its joined clock carries a later counter',
      () async {
        final logItem = _createLogItem(
          aliceHostId,
          30,
          entryId: definitionId,
          originatingHostId: bobHostId,
          payloadType: SyncSequencePayloadType.entityDefinition,
        );
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 30),
        ).thenAnswer((_) async => logItem);
        // Counter 30 was superseded by 35, and the stored version joined
        // another host's concurrent one.
        final definition = _definition(
          definitionId,
          vectorClock: const VectorClock({
            'alice-host-uuid': 35,
            'bob-host-uuid': 2,
          }),
        );
        when(
          () => mockJournalDb.definitionById(definitionId),
        ).thenAnswer((_) async => definition);
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});

        await handler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 30)],
            requesterId: requesterId,
          ),
        );

        final captured = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(captured, hasLength(2));
        expect(
          captured[0],
          isA<SyncEntityDefinition>()
              .having((m) => m.entityDefinition, 'entityDefinition', definition)
              .having(
                (m) => m.originatingHostId,
                'originatingHostId',
                bobHostId,
              ),
        );
        expect(
          captured[1],
          isA<SyncBackfillResponse>()
              .having((r) => r.deleted, 'deleted', false)
              .having((r) => r.payloadId, 'payloadId', definitionId)
              .having(
                (r) => r.payloadType,
                'payloadType',
                SyncSequencePayloadType.entityDefinition,
              ),
        );
      },
    );

    test('answers deleted when no table holds the definition', () async {
      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 30,
        logItem: _createLogItem(
          aliceHostId,
          30,
          entryId: definitionId,
          originatingHostId: bobHostId,
          payloadType: SyncSequencePayloadType.entityDefinition,
        ),
      );
      when(
        () => mockJournalDb.definitionById(definitionId),
      ).thenAnswer((_) async => null);

      await handler.handleBackfillRequest(
        const SyncBackfillRequest(
          entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 30)],
          requesterId: requesterId,
        ),
      );

      verify(
        () => mockOutboxService.enqueueMessage(
          any<SyncMessage>(
            that: isA<SyncBackfillResponse>()
                .having((r) => r.deleted, 'deleted', true)
                .having(
                  (r) => r.payloadType,
                  'payloadType',
                  SyncSequencePayloadType.entityDefinition,
                ),
          ),
        ),
      ).called(1);
    });
  });

  group('handleBackfillResponse - EntityDefinition', () {
    const definitionId = 'category-id';

    setUp(() {
      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async => true);
    });

    test('verifies the stored definition and marks it backfilled', () async {
      const storedClock = VectorClock({'alice-host-uuid': 31});
      when(
        () => mockJournalDb.definitionById(definitionId),
      ).thenAnswer(
        (_) async => _definition(definitionId, vectorClock: storedClock),
      );

      await handler.handleBackfillResponse(
        const SyncBackfillResponse(
          hostId: aliceHostId,
          counter: 30,
          deleted: false,
          payloadType: SyncSequencePayloadType.entityDefinition,
          payloadId: definitionId,
        ),
      );

      verify(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: aliceHostId,
          counter: 30,
          entryId: definitionId,
          entryVectorClock: storedClock,
          payloadType: SyncSequencePayloadType.entityDefinition,
        ),
      ).called(1);
    });
  });

  group('embedding vectors (ADR 0150)', () {
    const registerId = 'entry-1|m';
    late MockEmbeddingVectorsSync vectors;

    setUp(() {
      vectors = MockEmbeddingVectorsSync();
      handler.embeddingVectors = vectors;
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 30),
      ).thenAnswer(
        (_) async => _createLogItem(
          aliceHostId,
          30,
          entryId: registerId,
          originatingHostId: bobHostId,
          payloadType: SyncSequencePayloadType.embeddingVectors,
        ),
      );
    });

    const request = SyncBackfillRequest(
      entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 30)],
      requesterId: requesterId,
    );

    test(
      'a request is answered with the version held now, its attachment '
      'written afresh, and a hint when its clock moved past the counter',
      () async {
        final message = EmbeddingVectorsSync.messageFor(
          const EmbeddingRegister(
            entityId: 'entry-1',
            modelId: 'm',
            entityType: 'task',
            contentHash: 'h',
            vectorClock: VectorClock({'alice-host-uuid': 35}),
            originatingHostId: 'alice-host-uuid',
          ),
          jsonPath: '/embedding_vectors/entry-1/m/alice-host-uuid-35.json',
        );
        when(
          () => vectors.prepareResend(registerId),
        ).thenAnswer((_) async => message);
        when(() => vectors.heldVersion(registerId)).thenAnswer(
          (_) async => embeddingRegisterOf(message),
        );

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(captured.first, message);
        expect(
          captured.whereType<SyncBackfillResponse>().single.payloadType,
          SyncSequencePayloadType.embeddingVectors,
        );
        expect(handler.embeddingVectors, vectors);
      },
    );

    test('without the vectors register nothing is answered', () async {
      handler.embeddingVectors = null;

      await handler.handleBackfillRequest(request);

      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });
  });

  group('AI configurations (ADR 0136)', () {
    const configId = 'profile-id';
    late MockAiConfigRepository mockAiConfigRepository;

    setUp(() {
      mockAiConfigRepository = MockAiConfigRepository();
      handler.aiConfigRepository = mockAiConfigRepository;
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});
    });

    SyncSequenceLogItem logItem() => _createLogItem(
      aliceHostId,
      30,
      entryId: configId,
      originatingHostId: bobHostId,
      payloadType: SyncSequencePayloadType.aiConfig,
    );

    const request = SyncBackfillRequest(
      entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 30)],
      requesterId: requesterId,
    );

    test(
      'a request is answered with the version held now, naming the '
      'original host, and a hint when its clock moved past the counter',
      () async {
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 30),
        ).thenAnswer((_) async => logItem());
        // Counter 30 was superseded by 35, and the held clock joined another
        // host's version.
        final held = _heldAiConfig(
          configId,
          vectorClock: const VectorClock({
            'alice-host-uuid': 35,
            'bob-host-uuid': 2,
          }),
        );
        when(
          () => mockAiConfigRepository.heldVersion(configId),
        ).thenAnswer((_) async => held);

        await handler.handleBackfillRequest(request);

        final captured = verify(
          () => mockOutboxService.enqueueMessage(captureAny()),
        ).captured;
        expect(captured, hasLength(2));
        expect(
          captured[0],
          isA<SyncAiConfig>()
              .having((m) => m.aiConfig, 'aiConfig', held.config)
              .having((m) => m.versionStamp, 'versionStamp', 1)
              .having((m) => m.vectorClock, 'vectorClock', held.vectorClock)
              .having(
                (m) => m.originatingHostId,
                'originatingHostId',
                bobHostId,
              ),
        );
        expect(
          captured[1],
          isA<SyncBackfillResponse>()
              .having((r) => r.payloadId, 'payloadId', configId)
              .having(
                (r) => r.payloadType,
                'payloadType',
                SyncSequencePayloadType.aiConfig,
              ),
        );
      },
    );

    test('a hard deletion held is sent as the answer', () async {
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 30),
      ).thenAnswer((_) async => logItem());
      when(() => mockAiConfigRepository.heldVersion(configId)).thenAnswer(
        (_) async => const AiConfigResend(
          id: configId,
          stamp: 9,
          vectorClock: VectorClock({'alice-host-uuid': 30}),
        ),
      );

      await handler.handleBackfillRequest(request);

      verify(
        () => mockOutboxService.enqueueMessage(
          any<SyncMessage>(
            that: isA<SyncAiConfigDelete>()
                .having((m) => m.id, 'id', configId)
                .having((m) => m.hardDelete, 'hardDelete', true)
                .having((m) => m.versionStamp, 'versionStamp', 9),
          ),
        ),
      ).called(1);
    });

    test('nothing held is answered deleted', () async {
      _stubRequestLookup(
        mockSequenceService,
        mockOutboxService,
        hostId: aliceHostId,
        counter: 30,
        logItem: logItem(),
      );
      when(
        () => mockAiConfigRepository.heldVersion(configId),
      ).thenAnswer((_) async => null);

      await handler.handleBackfillRequest(request);

      verify(
        () => mockOutboxService.enqueueMessage(
          any<SyncMessage>(
            that: isA<SyncBackfillResponse>()
                .having((r) => r.deleted, 'deleted', true)
                .having(
                  (r) => r.payloadType,
                  'payloadType',
                  SyncSequencePayloadType.aiConfig,
                ),
          ),
        ),
      ).called(1);
    });

    test('without the repository nothing is answered', () async {
      handler.aiConfigRepository = null;
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 30),
      ).thenAnswer((_) async => logItem());

      await handler.handleBackfillRequest(request);

      verifyNever(() => mockOutboxService.enqueueMessage(any()));
    });

    test('a response is verified against the clock held and marked '
        'backfilled', () async {
      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async => true);
      const heldClock = VectorClock({'alice-host-uuid': 31});
      when(
        () => mockAiConfigRepository.heldVersion(configId),
      ).thenAnswer(
        (_) async => _heldAiConfig(configId, vectorClock: heldClock),
      );

      await handler.handleBackfillResponse(
        const SyncBackfillResponse(
          hostId: aliceHostId,
          counter: 30,
          deleted: false,
          payloadType: SyncSequencePayloadType.aiConfig,
          payloadId: configId,
        ),
      );

      verify(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: aliceHostId,
          counter: 30,
          entryId: configId,
          entryVectorClock: heldClock,
          payloadType: SyncSequencePayloadType.aiConfig,
        ),
      ).called(1);
    });
  });

  group('handleBackfillResponse - ConsumptionEvent', () {
    const eventId = 'consumption-event-id';
    const response = SyncBackfillResponse(
      hostId: aliceHostId,
      counter: 30,
      deleted: false,
      payloadType: SyncSequencePayloadType.consumptionEvent,
      payloadId: eventId,
    );
    late MockConsumptionRepository mockConsumptionRepository;

    setUp(() {
      mockConsumptionRepository = MockConsumptionRepository();
      handler.consumptionRepository = mockConsumptionRepository;
      when(
        () => mockSequenceService.handleBackfillResponse(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          deleted: any(named: 'deleted'),
          unresolvable: any(named: 'unresolvable'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((_) async {});
    });

    test(
      'verifies consumption event and marks backfilled when found',
      () async {
        const eventVc = VectorClock({'test-host': 1});
        when(
          () => mockConsumptionRepository.getEvent(eventId),
        ).thenAnswer(
          (_) async => makeConsumptionEvent(id: eventId, vectorClock: eventVc),
        );

        when(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            entryVectorClock: any(named: 'entryVectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async => true);

        await handler.handleBackfillResponse(response);

        verify(
          () => mockSequenceService.verifyAndMarkBackfilled(
            hostId: aliceHostId,
            counter: 30,
            entryId: eventId,
            entryVectorClock: eventVc,
            payloadType: SyncSequencePayloadType.consumptionEvent,
          ),
        ).called(1);
      },
    );

    test('skips verify when consumptionRepository is null', () async {
      handler.consumptionRepository = null;

      await handler.handleBackfillResponse(response);

      // The hint is still stored for when the payload arrives …
      verify(
        () => mockSequenceService.handleBackfillResponse(
          hostId: aliceHostId,
          counter: 30,
          deleted: false,
          unresolvable: false,
          entryId: eventId,
          payloadType: SyncSequencePayloadType.consumptionEvent,
        ),
      ).called(1);
      // … but nothing can be verified without a repository.
      verifyNever(
        () => mockSequenceService.verifyAndMarkBackfilled(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          entryVectorClock: any(named: 'entryVectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // Tests merged from backfill_response_handler_generated_test.dart
  // ---------------------------------------------------------------------------
  group('BackfillResponseHandler generated tests', () {
    // Same values as aliceHostId / bobHostId used elsewhere in the suite.
    const ownHostId = 'alice-host-uuid';
    const foreignHostId = 'bob-host-uuid';

    setUpAll(() {
      registerFallbackValue(DateTime(2024));
    });

    group('BackfillResponseHandler generated decisions', () {
      glados.Glados(
        glados.any.generatedBackfillResponseScenario,
        glados.ExploreConfig(numRuns: 160),
      ).test(
        'matches the generated single-request payload model',
        (scenario) async {
          final bench = _GeneratedBackfillResponseBench.create(
            ownHostId: ownHostId,
          );
          final hostId = scenario.hostId(
            ownHostId: ownHostId,
            foreignHostId: foreignHostId,
          );

          switch (scenario.logEntryShape) {
            case _GeneratedLogEntryShape.absent:
              when(
                () => bench.sequenceService.getEntryByHostAndCounter(
                  hostId,
                  scenario.requestedCounter,
                ),
              ).thenAnswer((_) async => null);
            case _GeneratedLogEntryShape.withoutEntryId:
              when(
                () => bench.sequenceService.getEntryByHostAndCounter(
                  hostId,
                  scenario.requestedCounter,
                ),
              ).thenAnswer(
                (_) async => _createLogItemSrc(
                  hostId,
                  scenario.requestedCounter,
                  payloadType: scenario.payloadType,
                ),
              );
            case _GeneratedLogEntryShape.withEntryId:
              when(
                () => bench.sequenceService.getEntryByHostAndCounter(
                  hostId,
                  scenario.requestedCounter,
                ),
              ).thenAnswer(
                (_) async => _createLogItemSrc(
                  hostId,
                  scenario.requestedCounter,
                  entryId: scenario.payloadId,
                  payloadType: scenario.payloadType,
                ),
              );
              _stubPayload(bench, scenario, hostId);
          }

          await bench.handler.handleBackfillRequest(
            SyncBackfillRequest(
              entries: [
                BackfillRequestEntry(
                  hostId: hostId,
                  counter: scenario.requestedCounter,
                ),
              ],
              requesterId: requesterId,
            ),
          );

          _expectMessages(
            bench.sentMessages,
            scenario.expectedMessages,
            hostId: hostId,
            counter: scenario.requestedCounter,
            payloadType: scenario.payloadType,
            payloadId: scenario.payloadId,
            expectedUnresolvablePayloadType:
                scenario.expectedUnresolvableResponsePayloadType,
          );

          if (scenario.expectsOwnUnresolvableWrite) {
            expect(bench.markedOwnUnresolvable, [
              (
                hostId: hostId,
                counter: scenario.requestedCounter,
                payloadType: scenario.expectedOwnUnresolvablePayloadType,
              ),
            ]);
          } else {
            expect(bench.markedOwnUnresolvable, isEmpty);
          }
        },
        tags: 'glados',
      );
    });

    group('BackfillResponseHandler generated batch behavior', () {
      glados.Glados(
        glados.any.generatedBackfillBatchScenario,
        glados.ExploreConfig(numRuns: 160),
      ).test(
        'matches the generated batch model for dedupe, cooldown, and rate limit',
        (scenario) async {
          final bench = _GeneratedBackfillResponseBench.create(
            ownHostId: ownHostId,
          );
          final sharedHost = scenario.sharedHostId(
            ownHostId: ownHostId,
            foreignHostId: foreignHostId,
          );
          final sharedClock = VectorClock({
            sharedHost: _GeneratedBackfillBatchScenario.sharedHighCounter,
          });

          bench.handler
            ..windowStart = DateTime(9999)
            ..responsesInWindow =
                SyncTuning.backfillResponseRateLimit - scenario.responseSlots;

          for (final key in scenario.initialCooldownKeys(
            ownHostId: ownHostId,
            foreignHostId: foreignHostId,
          )) {
            bench.handler.recentlyResponded[key] = DateTime(9999);
          }

          for (final counter in [
            _GeneratedBackfillBatchScenario.sharedLowCounter,
            _GeneratedBackfillBatchScenario.sharedHighCounter,
          ]) {
            when(
              () => bench.sequenceService.getEntryByHostAndCounter(
                sharedHost,
                counter,
              ),
            ).thenAnswer(
              (_) async => _createLogItemSrc(
                sharedHost,
                counter,
                entryId: scenario.payloadId,
                payloadType: scenario.payloadType,
              ),
            );
          }
          when(
            () => bench.sequenceService.getEntryByHostAndCounter(
              ownHostId,
              _GeneratedBackfillBatchScenario.ownMissCounter,
            ),
          ).thenAnswer((_) async => null);
          when(
            () => bench.sequenceService.getEntryByHostAndCounter(
              foreignHostId,
              _GeneratedBackfillBatchScenario.foreignMissCounter,
            ),
          ).thenAnswer((_) async => null);
          _stubPayloadByType(
            bench,
            payloadType: scenario.payloadType,
            payloadId: scenario.payloadId,
            vectorClock: sharedClock,
          );

          await bench.handler.handleBackfillRequest(
            SyncBackfillRequest(
              entries: scenario.requestEntries(
                ownHostId: ownHostId,
                foreignHostId: foreignHostId,
              ),
              requesterId: requesterId,
            ),
          );

          final expected = scenario.expectedOutcome(
            ownHostId: ownHostId,
            foreignHostId: foreignHostId,
          );

          _expectBatchMessages(bench.sentMessages, expected.messages);
          expect(bench.markedOwnUnresolvable, expected.markedOwnUnresolvable);
          expect(
            bench.handler.recentlyResponded.keys.toSet(),
            expected.cooldownKeys,
          );
          expect(
            bench.handler.responsesInWindow,
            SyncTuning.backfillResponseRateLimit -
                scenario.responseSlots +
                expected.responses,
          );
        },
        tags: 'glados',
      );
    });

    group('BackfillResponseHandler generated response verification', () {
      glados.Glados(
        glados.any.generatedHandleBackfillResponseScenario,
        glados.ExploreConfig(numRuns: 160),
      ).test(
        'matches the generated receive-side verification model',
        (scenario) async {
          final bench = _GeneratedBackfillResponseBench.create(
            ownHostId: ownHostId,
          );

          if (!scenario.agentRepositoryAvailable) {
            bench.handler.agentRepository = null;
          }

          _stubVerificationPayload(bench, scenario, ownHostId);

          await bench.handler.handleBackfillResponse(
            scenario.response(ownHostId),
          );

          expect(bench.handledBackfillResponses, [
            (
              hostId: ownHostId,
              counter: _GeneratedHandleBackfillResponseScenario.counter,
              deleted:
                  scenario.responseKind ==
                  _GeneratedIncomingResponseKind.deleted,
              unresolvable:
                  scenario.responseKind ==
                  _GeneratedIncomingResponseKind.unresolvable,
              entryId: scenario.effectivePayloadId,
              payloadType: scenario.effectivePayloadType,
            ),
          ]);

          if (scenario.expectsVerification) {
            expect(bench.verifiedBackfills, hasLength(1));
            final verified = bench.verifiedBackfills.single;
            expect(verified.hostId, ownHostId);
            expect(
              verified.counter,
              _GeneratedHandleBackfillResponseScenario.counter,
            );
            expect(verified.entryId, scenario.effectivePayloadId);
            expect(verified.payloadType, scenario.effectivePayloadType);
            expect(
              verified.entryVectorClock.vclock,
              scenario.vectorClockFor(ownHostId)?.vclock,
            );
          } else {
            expect(bench.verifiedBackfills, isEmpty);
          }
        },
        tags: 'glados',
      );
    });
  });

  group('settleOwnCounter', () {
    // The own row as the sequence log currently holds it. Binding moves it to
    // `received`, as the real guarded write does.
    SyncSequenceLogItem? ownRow;
    const request = SyncBackfillRequest(
      entries: [BackfillRequestEntry(hostId: aliceHostId, counter: 3)],
      requesterId: requesterId,
    );

    setUp(() {
      ownRow = null;
      when(
        () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
      ).thenAnswer((_) async => ownRow);
      when(
        () => mockSequenceService.bindOwnCounter(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenAnswer((invocation) async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: invocation.namedArguments[#entryId] as String,
          payloadType:
              invocation.namedArguments[#payloadType]
                  as SyncSequencePayloadType,
        );
        return true;
      });
      when(
        () => mockOutboxService.enqueueMessage(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockOutboxService.enqueueMessageOrThrow(any()),
      ).thenAnswer((_) async {});
    });

    void stubPending({required bool pending, VcPayloadRef? payload}) {
      when(
        () => mockVcService.isPending(hostId: aliceHostId, counter: 3),
      ).thenReturn(pending);
      when(
        () => mockVcService.pendingPayload(hostId: aliceHostId, counter: 3),
      ).thenReturn(payload);
    }

    void stubJournalPayload(int? ownCounter) {
      when(
        () => mockJournalDb.journalEntityByIdIncludingDeleted('entry-3'),
      ).thenAnswer(
        (_) async => ownCounter == null
            ? null
            : _createJournalEntry(
                'entry-3',
                vectorClock: VectorClock({aliceHostId: ownCounter}),
              ),
      );
    }

    // Settlement resends durably: a swallowed failure would let it bind.
    void verifyPayloadResent() => verify(
      () => mockOutboxService.enqueueMessageOrThrow(
        any(
          that: isA<SyncJournalEntity>().having((m) => m.id, 'id', 'entry-3'),
        ),
      ),
    ).called(1);

    void verifyNothingBurned() {
      verifyNever(
        () => mockOutboxService.enqueueMessageOrThrow(
          any(
            that: isA<SyncBackfillResponse>().having(
              (m) => m.unresolvable,
              'unresolvable',
              isTrue,
            ),
          ),
        ),
      );
      verifyNever(
        () => mockSequenceService.markOwnCounterUnresolvable(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    }

    test(
      'regression: best-effort batch resend cannot satisfy durable settlement',
      () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: false);
        stubJournalPayload(3);
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 2),
        ).thenAnswer(
          (_) async => _createLogItem(aliceHostId, 2, entryId: 'entry-3'),
        );
        // Production enqueueMessage logs and returns normally on an outbox error.
        // The durable API reports the same outage instead.
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async => throw StateError('outbox locked'));
        await handler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [
              BackfillRequestEntry(hostId: aliceHostId, counter: 2),
              BackfillRequestEntry(hostId: aliceHostId, counter: 3),
            ],
            requesterId: requesterId,
          ),
        );
        expect(
          ownRow!.status,
          SyncSequenceStatus.reserved.index,
          reason:
              'No payload enqueue succeeded, so counter 3 must stay retryable',
        );
        verifyPayloadResent();
        verifyNothingBurned();
        expect(handler.recentlyResponded, isNot(contains('$aliceHostId:3')));
      },
    );

    test(
      'regression: an older batch resend cannot satisfy a newer settlement',
      () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: false);
        stubJournalPayload(2);
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 2),
        ).thenAnswer(
          (_) async => _createLogItem(aliceHostId, 2, entryId: 'entry-3'),
        );
        when(
          () => mockOutboxService.enqueueMessage(any()),
        ).thenAnswer((_) async {
          // The first answer queued version 2; a later write commits version 3
          // before the next counter is settled in the same request batch.
          stubJournalPayload(3);
        });

        await handler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [
              BackfillRequestEntry(hostId: aliceHostId, counter: 2),
              BackfillRequestEntry(hostId: aliceHostId, counter: 3),
            ],
            requesterId: requesterId,
          ),
        );

        verifyInOrder([
          () => mockOutboxService.enqueueMessageOrThrow(
            any(
              that: isA<SyncJournalEntity>().having(
                (message) => message.vectorClock?.vclock[aliceHostId],
                'queued own counter',
                3,
              ),
            ),
          ),
          () => mockSequenceService.bindOwnCounter(
            hostId: aliceHostId,
            counter: 3,
            entryId: 'entry-3',
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ]);
        verifyNothingBurned();
      },
    );

    test(
      'regression: migration between intent reads preserves the saved payload',
      () async {
        stubPending(pending: false);
        stubJournalPayload(3);
        // The sequence lookup has already returned null when the fallback lookup
        // runs. Startup migrates the intent into the log and removes the fallback
        // before that second read completes.
        when(
          () => mockVcService.unrecordedReservation(
            hostId: aliceHostId,
            counter: 3,
          ),
        ).thenAnswer((_) async {
          ownRow = _createLogItem(
            aliceHostId,
            3,
            entryId: 'entry-3',
            status: SyncSequenceStatus.reserved,
          );
          return null;
        });
        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );
        expect(outcome, OwnCounterSettlement.bound);
        expect(ownRow!.status, SyncSequenceStatus.received.index);
        verifyPayloadResent();
        verifyNothingBurned();
      },
    );

    for (final status in [
      SyncSequenceStatus.received,
      SyncSequenceStatus.reserved,
    ]) {
      test(
        'regression: migration preserves a ${status.name} row without a payload name',
        () async {
          stubPending(pending: false);
          when(
            () => mockVcService.unrecordedReservation(
              hostId: aliceHostId,
              counter: 3,
            ),
          ).thenAnswer((_) async {
            ownRow = _createLogItem(aliceHostId, 3, status: status);
            return null;
          });

          final outcome = await handler.settleOwnCounter(
            hostId: aliceHostId,
            counter: 3,
          );

          expect(
            outcome,
            status == SyncSequenceStatus.received
                ? OwnCounterSettlement.alreadySettled
                : OwnCounterSettlement.deferred,
          );
          verifyNothingBurned();
        },
      );
    }

    test(
      'regression: a failed migration recheck leaves the counter retryable',
      () async {
        when(
          () => mockVcService.unrecordedReservation(
            hostId: aliceHostId,
            counter: 3,
          ),
        ).thenAnswer((_) async {
          when(
            () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
          ).thenAnswer(
            (_) async => throw StateError('sequence log unavailable'),
          );
          return null;
        });

        await expectLater(
          handler.settleOwnCounter(hostId: aliceHostId, counter: 3),
          throwsStateError,
        );
        verifyNothingBurned();
      },
    );

    test(
      'regression: a request for a named reservation a crashed process left '
      'behind is answered with its landed payload instead of deferred forever',
      () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: false);
        stubJournalPayload(3);

        await handler.handleBackfillRequest(request);

        verify(
          () => mockSequenceService.bindOwnCounter(
            hostId: aliceHostId,
            counter: 3,
            entryId: 'entry-3',
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ).called(1);
        verifyPayloadResent();
        verifyNothingBurned();
      },
    );

    test(
      'regression: a request arriving while the write is in flight and its '
      'reserved-row insert failed is deferred, not burned',
      () async {
        // No row at all; the live reservation names its payload in memory,
        // and the payload has not landed yet.
        stubPending(
          pending: true,
          payload: (
            id: 'entry-3',
            type: SyncSequencePayloadType.journalEntity,
          ),
        );
        stubJournalPayload(null);

        await handler.handleBackfillRequest(request);

        verifyNever(() => mockOutboxService.enqueueMessage(any()));
        verifyNothingBurned();
        expect(handler.recentlyResponded, isEmpty);
      },
    );

    test(
      'regression: a release after the payload landed binds and resends the '
      'counter instead of burning it',
      () async {
        // A post-commit step threw, the outer scope released the counter:
        // the row is burnPending but names a payload that covers it.
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.burnPending,
        );
        stubPending(pending: false);
        stubJournalPayload(3);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.bound);
        verifyPayloadResent();
        verifyNothingBurned();
      },
    );

    test(
      'regression: a resend that cannot be queued leaves the counter '
      'unsettled — it is bound only after the payload is durably enqueued',
      () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: false);
        stubJournalPayload(3);
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async => throw StateError('outbox locked'));

        // Startup: the failure is contained per counter …
        when(
          () => mockSequenceService.settleableOwnCountersForHost(
            hostId: aliceHostId,
          ),
        ).thenAnswer((_) async => [3]);
        await handler.settleOrphanedOwnCounters();
        // … and a peer's request neither binds nor burns it either.
        await handler.handleBackfillRequest(request);

        verifyNever(
          () => mockSequenceService.bindOwnCounter(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            payloadType: any(named: 'payloadType'),
          ),
        );
        verifyNothingBurned();
        expect(ownRow!.status, SyncSequenceStatus.reserved.index);
        expect(handler.recentlyResponded, isEmpty);
        verify(
          () => mockLogging.error(
            LogDomain.sync,
            any<Object>(that: isA<StateError>()),
            message: any(named: 'message'),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'backfill.settle',
          ),
        ).called(2);

        // Once the outbox takes it, the next pass resends and then binds.
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        await handler.settleOrphanedOwnCounters();

        verifyInOrder([
          () => mockOutboxService.enqueueMessageOrThrow(
            any(that: isA<SyncJournalEntity>()),
          ),
          () => mockSequenceService.bindOwnCounter(
            hostId: aliceHostId,
            counter: 3,
            entryId: 'entry-3',
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ]);
      },
    );

    for (final (type, name) in [
      (SyncSequencePayloadType.notification, 'notification'),
      (SyncSequencePayloadType.notificationStateUpdate, 'notification state'),
      (SyncSequencePayloadType.consumptionEvent, 'consumption'),
      (SyncSequencePayloadType.embeddingVectors, 'embedding vectors'),
    ]) {
      test(
        'a $name payload is deferred while its store is not wired',
        () async {
          final unwired = BackfillResponseHandler(
            journalDb: mockJournalDb,
            sequenceLogService: mockSequenceService,
            outboxService: mockOutboxService,
            loggingService: mockLogging,
            vectorClockService: mockVcService,
          );
          ownRow = _createLogItem(
            aliceHostId,
            3,
            entryId: 'payload-3',
            status: SyncSequenceStatus.reserved,
            payloadType: type,
          );
          stubPending(pending: false);

          final outcome = await unwired.settleOwnCounter(
            hostId: aliceHostId,
            counter: 3,
          );

          expect(outcome, OwnCounterSettlement.deferred);
          verifyNothingBurned();
        },
      );
    }

    test(
      'a failed settlement retry after wiring a store is logged, not thrown',
      () async {
        final unwired = BackfillResponseHandler(
          journalDb: mockJournalDb,
          sequenceLogService: mockSequenceService,
          outboxService: mockOutboxService,
          loggingService: mockLogging,
          vectorClockService: mockVcService,
        );
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'agent-3',
          status: SyncSequenceStatus.reserved,
          payloadType: SyncSequencePayloadType.agentEntity,
        );
        stubPending(pending: false);
        var calls = 0;
        when(
          () => mockSequenceService.settleableOwnCountersForHost(
            hostId: aliceHostId,
          ),
        ).thenAnswer((_) async {
          if (calls++ == 0) return [3];
          throw StateError('sequence log unreadable');
        });
        await unwired.settleOrphanedOwnCounters();

        unwired.agentRepository = mockAgentRepository;
        await pumpEventQueue();

        verify(
          () => mockLogging.error(
            LogDomain.sync,
            any<Object>(that: isA<StateError>()),
            message: 'own counter settlement retry failed',
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'backfill.settle',
          ),
        ).called(1);
      },
    );

    test(
      'a durable resend that binds the counter is not enqueued again',
      () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: false);
        stubJournalPayload(3);
        // Production's durable enqueue records the sent entry before returning.
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {
          ownRow = _createLogItem(aliceHostId, 3, entryId: 'entry-3');
        });
        when(
          () => mockSequenceService.bindOwnCounter(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer(
          (_) async => ownRow!.status != SyncSequenceStatus.received.index,
        );

        await handler.handleBackfillRequest(request);

        verify(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 3),
        ).called(2);
        verifyPayloadResent();
        verifyNever(
          () => mockOutboxService.enqueueMessage(
            any(that: isA<SyncJournalEntity>()),
          ),
        );
        verifyNothingBurned();
        expect(handler.recentlyResponded, contains('$aliceHostId:3'));
      },
    );

    test(
      'a live reservation whose payload has already landed is answered '
      'right away from the in-memory intent',
      () async {
        stubPending(
          pending: true,
          payload: (
            id: 'entry-3',
            type: SyncSequencePayloadType.journalEntity,
          ),
        );
        stubJournalPayload(5);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.bound);
        verifyPayloadResent();
      },
    );

    test('a named orphan whose payload never landed is burned', () async {
      ownRow = _createLogItem(
        aliceHostId,
        3,
        entryId: 'entry-3',
        status: SyncSequenceStatus.reserved,
      );
      stubPending(pending: false);
      stubJournalPayload(2);

      final outcome = await handler.settleOwnCounter(
        hostId: aliceHostId,
        counter: 3,
      );

      expect(outcome, OwnCounterSettlement.burned);
      verify(
        () => mockOutboxService.enqueueMessageOrThrow(
          const SyncMessage.backfillResponse(
            hostId: aliceHostId,
            counter: 3,
            deleted: false,
            unresolvable: true,
            payloadType: SyncSequencePayloadType.journalEntity,
          ),
        ),
      ).called(1);
      verify(
        () => mockSequenceService.markOwnCounterUnresolvable(
          hostId: aliceHostId,
          counter: 3,
          payloadType: SyncSequencePayloadType.journalEntity,
        ),
      ).called(1);
      verifyNever(
        () => mockSequenceService.bindOwnCounter(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });

    test(
      'a live reservation whose payload has not landed is deferred',
      () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: true);
        stubJournalPayload(2);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.deferred);
        verifyNothingBurned();
      },
    );

    test(
      'an unnamed orphaned reservation cannot be proven either way and is '
      'deferred',
      () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: false);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.deferred);
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      },
    );

    for (final settled in [
      SyncSequenceStatus.received,
      SyncSequenceStatus.burned,
    ]) {
      test('a ${settled.name} row is left alone', () async {
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: settled,
        );
        stubPending(pending: false);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.alreadySettled);
        verifyNever(() => mockOutboxService.enqueueMessage(any()));
      });
    }

    test(
      'an own counter whose write removed an agent entity is bound and its '
      'tombstone resent, not burned',
      () async {
        // The removal's own clock read through `getEntity` came back as no
        // row, so the counter it reserved could not be proven and was given
        // up although the removal had landed.
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'removed-3',
          status: SyncSequenceStatus.reserved,
          payloadType: SyncSequencePayloadType.agentEntity,
        );
        stubPending(pending: false);
        final tombstone = makeTestIdentity(
          id: 'removed-3',
          vectorClock: const VectorClock({aliceHostId: 3}),
        ).copyWith(deletedAt: DateTime(2026, 9, 25, 9));
        when(
          () => mockAgentRepository.getEntity('removed-3'),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getEntityIncludingDeleted('removed-3'),
        ).thenAnswer((_) async => tombstone);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.bound);
        verify(
          () => mockOutboxService.enqueueMessageOrThrow(
            any(
              that: isA<SyncAgentEntity>().having(
                (m) => m.agentEntity,
                'agentEntity',
                tombstone,
              ),
            ),
          ),
        ).called(1);
        verifyNothingBurned();
      },
    );

    test(
      'an agent payload is deferred until the agent store is wired, and '
      'wiring it settles the orphans that waited for it',
      () async {
        final unwired = BackfillResponseHandler(
          journalDb: mockJournalDb,
          sequenceLogService: mockSequenceService,
          outboxService: mockOutboxService,
          loggingService: mockLogging,
          vectorClockService: mockVcService,
        );
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'agent-3',
          status: SyncSequenceStatus.reserved,
          payloadType: SyncSequencePayloadType.agentEntity,
        );
        stubPending(pending: false);
        when(
          () => mockSequenceService.settleableOwnCountersForHost(
            hostId: aliceHostId,
          ),
        ).thenAnswer((_) async => [3]);

        await unwired.settleOrphanedOwnCounters();

        // Absent store is not absent payload: nothing burned.
        verifyNothingBurned();
        verifyNever(
          () => mockSequenceService.bindOwnCounter(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
            entryId: any(named: 'entryId'),
            payloadType: any(named: 'payloadType'),
          ),
        );

        final agent = makeTestIdentity(
          id: 'agent-3',
          vectorClock: const VectorClock({aliceHostId: 3}),
        );
        when(
          () => mockAgentRepository.getEntityIncludingDeleted('agent-3'),
        ).thenAnswer((_) async => agent);

        unwired.agentRepository = mockAgentRepository;
        await pumpEventQueue();

        verify(
          () => mockSequenceService.bindOwnCounter(
            hostId: aliceHostId,
            counter: 3,
            entryId: 'agent-3',
            payloadType: SyncSequencePayloadType.agentEntity,
          ),
        ).called(1);
        verify(
          () => mockOutboxService.enqueueMessageOrThrow(
            any(that: isA<SyncAgentEntity>()),
          ),
        ).called(1);
      },
    );

    group('a reservation recorded only in the settings database', () {
      void stubFallback(VcPayloadRef? payload) => when(
        () => mockVcService.unrecordedReservation(
          hostId: aliceHostId,
          counter: 3,
        ),
      ).thenAnswer((_) async => (payload: payload));

      test(
        'regression: a request for it is answered with its landed payload '
        'instead of burned, although the sequence log has no row',
        () async {
          // The reserved-row insert failed, the write landed, the process
          // died: no row, nothing pending — only the settings record.
          stubPending(pending: false);
          stubFallback((
            id: 'entry-3',
            type: SyncSequencePayloadType.journalEntity,
          ));
          stubJournalPayload(3);

          await handler.handleBackfillRequest(request);

          verify(
            () => mockSequenceService.bindOwnCounter(
              hostId: aliceHostId,
              counter: 3,
              entryId: 'entry-3',
              payloadType: SyncSequencePayloadType.journalEntity,
            ),
          ).called(1);
          verifyPayloadResent();
          verifyNothingBurned();
        },
      );

      test('is burned when its payload never landed', () async {
        stubPending(pending: false);
        stubFallback((
          id: 'entry-3',
          type: SyncSequencePayloadType.journalEntity,
        ));
        stubJournalPayload(null);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.burned);
      });

      test('is deferred when it names no payload', () async {
        stubPending(pending: false);
        stubFallback(null);

        final outcome = await handler.settleOwnCounter(
          hostId: aliceHostId,
          counter: 3,
        );

        expect(outcome, OwnCounterSettlement.deferred);
        verifyNothingBurned();
      });
    });

    test(
      'startup settlement keeps going past a counter that fails and logs it',
      () async {
        when(
          () => mockSequenceService.settleableOwnCountersForHost(
            hostId: aliceHostId,
          ),
        ).thenAnswer((_) async => [2, 3]);
        when(
          () => mockSequenceService.getEntryByHostAndCounter(aliceHostId, 2),
        ).thenAnswer((_) async => throw StateError('row unreadable'));
        ownRow = _createLogItem(
          aliceHostId,
          3,
          entryId: 'entry-3',
          status: SyncSequenceStatus.reserved,
        );
        stubPending(pending: false);
        stubJournalPayload(3);

        await handler.settleOrphanedOwnCounters();

        verify(
          () => mockLogging.error(
            LogDomain.sync,
            any<Object>(that: isA<StateError>()),
            message: any(named: 'message', that: contains('counter=2')),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'backfill.settle',
          ),
        ).called(1);
        verifyPayloadResent();
        verify(
          () => mockLogging.log(
            LogDomain.sync,
            any<String>(
              that: allOf(contains('attempted=2'), contains('bound=1')),
            ),
            subDomain: 'backfill.settle',
          ),
        ).called(1);
      },
    );
  });

  _registerModelConformance();

  // The handler on the real sequence log and journal: requests are answered
  // from rows `recordReceivedEntry` wrote, checked against the journal's own
  // vector clocks, and the answer is what reaches the outbox.
  group('on a real sequence log and journal', () {
    const me = 'me-host';
    const bob = 'bob-host';
    late SyncDatabase syncDb;
    late JournalDb journal;
    late SyncSequenceLogService sequence;
    late BackfillResponseHandler realHandler;
    late List<SyncMessage> sent;
    late StreamController<SyncMessage> sentSignal;
    late MockVectorClockService vc;

    setUp(() {
      SharedPreferences.setMockInitialValues({'backfill_enabled': true});
      syncDb = SyncDatabase(inMemoryDatabase: true, background: false);
      journal = JournalDb(inMemoryDatabase: true);
      addTearDown(syncDb.close);
      addTearDown(journal.close);
      vc = MockVectorClockService();
      when(() => vc.initialized).thenAnswer(Future<void>.value);
      when(vc.getHost).thenAnswer((_) async => me);
      when(
        () => vc.isPending(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
        ),
      ).thenReturn(false);
      when(
        () => vc.pendingPayload(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
        ),
      ).thenReturn(null);
      when(
        () => vc.unrecordedReservation(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
        ),
      ).thenAnswer((_) async => null);
      final log = MockDomainLogger();
      when(
        () => log.log(
          any<LogDomain>(),
          any<String>(),
          subDomain: any(named: 'subDomain'),
        ),
      ).thenReturn(null);
      when(
        () => log.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
          message: any(named: 'message'),
        ),
      ).thenReturn(null);
      sequence = SyncSequenceLogService(
        syncDatabase: syncDb,
        vectorClockService: vc,
        loggingService: log,
      );
      sent = [];
      sentSignal = StreamController<SyncMessage>.broadcast(sync: true);
      addTearDown(sentSignal.close);
      void record(Invocation invocation) {
        final message = invocation.positionalArguments.single as SyncMessage;
        sent.add(message);
        sentSignal.add(message);
      }

      final outbox = MockOutboxService();
      when(
        () => outbox.enqueueMessage(any()),
      ).thenAnswer((invocation) async => record(invocation));
      when(
        () => outbox.enqueueMessageOrThrow(any()),
      ).thenAnswer((invocation) async => record(invocation));
      realHandler = BackfillResponseHandler(
        journalDb: journal,
        sequenceLogService: sequence,
        outboxService: outbox,
        loggingService: log,
        vectorClockService: vc,
        responseCooldown: Duration.zero,
      );
    });

    /// Stores [id] in the journal under [stored], and records it as received
    /// from bob under [recordedAs].
    Future<void> holds(
      String id, {
      required VectorClock stored,
      required VectorClock recordedAs,
    }) async {
      await journal.updateJournalEntity(
        testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(id: id, vectorClock: stored),
        ),
      );
      await sequence.recordReceivedEntry(
        entryId: id,
        vectorClock: recordedAs,
        originatingHostId: bob,
      );
    }

    List<SyncBackfillResponse> answersFor(int counter, {String host = bob}) => [
      for (final message in sent)
        if (message case SyncBackfillResponse(
          hostId: final h,
          counter: final c,
        ) when h == host && c == counter)
          message,
    ];

    /// Completes once this device's row for [counter] is bound to
    /// [entryId] as received — read from the database as it changes.
    Future<void> settles(int counter, String entryId) =>
        (syncDb.select(syncDb.syncSequenceLog)..where(
              (t) => t.hostId.equals(me) & t.counter.equals(counter),
            ))
            .watchSingleOrNull()
            .firstWhere(
              (row) =>
                  row?.entryId == entryId &&
                  row?.status == SyncSequenceStatus.received.index,
            );

    test(
      'an own counter whose reservation was released before its payload '
      'was bound is resent from that payload, not called unresolvable',
      () async {
        // A named release: the row records the payload it was reserved for,
        // and the reservation is no longer pending. Settlement, not a burn,
        // is what it is owed — resend, then bind.
        await syncDb.markReservedSequenceCounterBurnPending(
          hostId: me,
          counter: 4,
          entryId: 'own-entry',
          payloadType: SyncSequencePayloadType.journalEntity,
        );
        await journal.updateJournalEntity(
          testTextEntry.copyWith(
            meta: testTextEntry.meta.copyWith(
              id: 'own-entry',
              vectorClock: const VectorClock({me: 4}),
            ),
          ),
        );

        await realHandler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: me, counter: 4)],
            requesterId: 'carol-host',
          ),
        );

        expect(
          [
            for (final m in sent)
              if (m case SyncJournalEntity(:final id)) id,
          ],
          ['own-entry'],
        );
        expect(
          answersFor(4, host: me).where((a) => a.unresolvable ?? false),
          isEmpty,
        );
        // Bound, not merely answered: a row left burnPending is settled
        // again on every request.
        final row = await sequence.getEntryByHostAndCounter(me, 4);
        expect(row?.entryId, 'own-entry');
        expect(row?.status, SyncSequenceStatus.received.index);
      },
    );

    test('an own counter waiting for its store is settled once the store '
        'is attached, without waiting for the next start', () async {
      final device = AgentTestDevice(me);
      addTearDown(device.close);
      await device.repository.upsertEntity(
        makeTestIdentity(
          id: 'own-agent',
          vectorClock: const VectorClock({me: 6}),
        ),
      );
      await syncDb.markReservedSequenceCounterBurnPending(
        hostId: me,
        counter: 6,
        entryId: 'own-agent',
        payloadType: SyncSequencePayloadType.agentEntity,
      );

      // The agent store is not wired yet: nothing can be resent.
      await realHandler.settleOrphanedOwnCounters();
      expect(sent.whereType<SyncAgentEntity>(), isEmpty);

      final settled = settles(6, 'own-agent');
      realHandler.agentRepository = device.repository;
      await settled;

      expect(
        [
          for (final m in sent)
            if (m case SyncAgentEntity(:final agentEntity)) agentEntity?.id,
        ],
        ['own-agent'],
      );
      final row = await sequence.getEntryByHostAndCounter(me, 6);
      expect(row?.payloadType, SyncSequencePayloadType.agentEntity.index);
    });

    test(
      'own counters burned as non-events are resent wherever the entry '
      'carrying them sits — past the first page of the journal too',
      () async {
        JournalEntity entry(String id, VectorClock clock) =>
            testTextEntry.copyWith(
              meta: testTextEntry.meta.copyWith(id: id, vectorClock: clock),
            );
        await journal.transaction(() async {
          // A full first page of 1,000, so the second carrier is on page two.
          for (var i = 0; i < 1000; i++) {
            await journal.updateJournalEntity(
              entry(
                'm-${i.toString().padLeft(4, '0')}',
                const VectorClock({'alice-host': 1}),
              ),
            );
          }
          await journal.updateJournalEntity(
            entry('a-carrier', const VectorClock({me: 5})),
          );
          await journal.updateJournalEntity(
            entry('z-carrier', const VectorClock({me: 7})),
          );
        });
        for (final counter in [5, 7]) {
          await sequence.markOwnCounterUnresolvable(
            hostId: me,
            counter: counter,
          );
        }

        expect(await realHandler.resendBurnedOwnCountersCarried(), 2);

        expect(
          [
            for (final m in sent)
              if (m case SyncJournalEntity(:final id)) id,
          ],
          containsAll(<String>['a-carrier', 'z-carrier']),
        );
        expect(
          (await sequence.getEntryByHostAndCounter(me, 7))?.entryId,
          'z-carrier',
        );
      },
    );

    group("a relayed counter whose exact row its payload's clock no longer "
        'covers', () {
      test('is answered from the next entry that does cover it', () async {
        // bob's counter 3 was entry X, but X now carries a clock without it.
        await holds(
          'entry-x',
          stored: const VectorClock({'alice-host': 1}),
          recordedAs: const VectorClock({bob: 3}),
        );
        // bob's counter 5 is entry Y, whose clock covers 3 as well.
        await holds(
          'entry-y',
          stored: const VectorClock({bob: 5}),
          recordedAs: const VectorClock({bob: 5}),
        );

        await realHandler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: bob, counter: 3)],
            requesterId: 'carol-host',
          ),
        );

        // The requester may not hold entry-y: the entry goes out, then the
        // hint that maps bob's counter 3 to it.
        final journalAt = sent.indexWhere(
          (m) => m is SyncJournalEntity && m.id == 'entry-y',
        );
        final hintAt = sent.indexWhere(
          (m) =>
              m is SyncBackfillResponse &&
              m.hostId == bob &&
              m.counter == 3 &&
              m.payloadId == 'entry-y',
        );
        expect(journalAt, isNonNegative);
        expect(hintAt, greaterThan(journalAt));
      });

      test('is not answered at all when no later entry covers it', () async {
        await holds(
          'entry-x',
          stored: const VectorClock({'alice-host': 1}),
          recordedAs: const VectorClock({bob: 3}),
        );

        await realHandler.handleBackfillRequest(
          const SyncBackfillRequest(
            entries: [BackfillRequestEntry(hostId: bob, counter: 3)],
            requesterId: 'carol-host',
          ),
        );

        // Neither the stale entry-x nor a hint for it.
        expect(sent, isEmpty);
      });
    });
  });
}

SyncSequenceLogItem _createLogItem(
  String hostId,
  int counter, {
  String? entryId,
  String? originatingHostId,
  SyncSequenceStatus status = SyncSequenceStatus.received,
  SyncSequencePayloadType payloadType = SyncSequencePayloadType.journalEntity,
}) {
  return SyncSequenceLogItem(
    hostId: hostId,
    counter: counter,
    entryId: entryId,
    payloadType: payloadType.index,
    originatingHostId: originatingHostId,
    status: status.index,
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    requestCount: 0,
  );
}

JournalEntity _createJournalEntry(
  String id, {
  VectorClock? vectorClock,
}) {
  return JournalEntity.journalEntry(
    meta: Metadata(
      id: id,
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
      dateFrom: DateTime(2024),
      dateTo: DateTime(2024),
      vectorClock: vectorClock ?? const VectorClock({'test-host': 1}),
    ),
    entryText: const EntryText(plainText: 'Test entry'),
  );
}

JournalEntity _createJournalEntryWithoutVC(String id) {
  return JournalEntity.journalEntry(
    meta: Metadata(
      id: id,
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
      dateFrom: DateTime(2024),
      dateTo: DateTime(2024),
      // vectorClock is null
    ),
    entryText: const EntryText(plainText: 'Test entry'),
  );
}

EntryLink _createEntryLink(
  String id, {
  VectorClock? vectorClock,
}) {
  return EntryLink.basic(
    id: id,
    fromId: 'from-entry',
    toId: 'to-entry',
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    vectorClock: vectorClock ?? const VectorClock({'test-host': 1}),
  );
}

EntryLink _createEntryLinkWithoutVC(String id) {
  return EntryLink.basic(
    id: id,
    fromId: 'from-entry',
    toId: 'to-entry',
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    vectorClock: null,
  );
}

// ---------------------------------------------------------------------------
// Helper functions moved from backfill_response_handler_generated_test.dart
// (renamed with Src suffix to avoid conflicts with existing helpers above)
// ---------------------------------------------------------------------------

String _cooldownKey(String hostId, int counter) => '$hostId:$counter';

SyncSequenceLogItem _createLogItemSrc(
  String hostId,
  int counter, {
  required SyncSequencePayloadType payloadType,
  String? entryId,
}) {
  return SyncSequenceLogItem(
    hostId: hostId,
    counter: counter,
    entryId: entryId,
    payloadType: payloadType.index,
    originatingHostId: hostId,
    status: SyncSequenceStatus.received.index,
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    requestCount: 0,
  );
}

JournalEntity _createJournalEntrySrc(
  String id, {
  required VectorClock? vectorClock,
}) {
  return JournalEntity.journalEntry(
    meta: Metadata(
      id: id,
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
      dateFrom: DateTime(2024),
      dateTo: DateTime(2024),
      vectorClock: vectorClock,
    ),
    entryText: const EntryText(plainText: 'Test entry'),
  );
}

EntryLink _createEntryLinkSrc(
  String id, {
  required VectorClock? vectorClock,
}) {
  return EntryLink.basic(
    id: id,
    fromId: 'from-entry',
    toId: 'to-entry',
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    vectorClock: vectorClock,
  );
}

NotificationEntity _createNotification(
  String id, {
  required VectorClock vectorClock,
}) {
  final timestamp = DateTime(2024);
  return NotificationEntity.taskSuggestion(
    meta: NotificationMeta(
      id: id,
      createdAt: timestamp,
      updatedAt: timestamp,
      scheduledFor: timestamp,
      seenAt: timestamp,
      vectorClock: vectorClock,
      originatingHostId: 'host',
    ),
    linkedTaskId: 'task-$id',
    suggestionCount: 1,
    title: 'Generated notification',
    body: 'Generated body',
  );
}

void _stubPayload(
  _GeneratedBackfillResponseBench bench,
  _GeneratedBackfillResponseScenario scenario,
  String hostId,
) {
  _stubPayloadByType(
    bench,
    payloadType: scenario.payloadType,
    payloadId: scenario.payloadId,
    vectorClock: scenario.vectorClockFor(hostId),
  );
}

void _stubPayloadByType(
  _GeneratedBackfillResponseBench bench, {
  required SyncSequencePayloadType payloadType,
  required String payloadId,
  required VectorClock? vectorClock,
}) {
  switch (payloadType) {
    case SyncSequencePayloadType.journalEntity:
      when(
        () => bench.journalDb.journalEntityByIdIncludingDeleted(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : _createJournalEntrySrc(payloadId, vectorClock: vectorClock),
      );
    case SyncSequencePayloadType.entryLink:
      when(
        () => bench.journalDb.entryLinkById(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : _createEntryLinkSrc(payloadId, vectorClock: vectorClock),
      );
    case SyncSequencePayloadType.agentEntity:
      when(
        () => bench.agentRepository.getEntityIncludingDeleted(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : makeTestIdentity(
                id: payloadId,
                vectorClock: vectorClock,
              ),
      );
    case SyncSequencePayloadType.agentLink:
      when(
        () => bench.agentRepository.getLinkByIdIncludingDeleted(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : makeTestBasicLink(
                id: payloadId,
                vectorClock: vectorClock,
              ),
      );
    case SyncSequencePayloadType.notification:
    case SyncSequencePayloadType.notificationStateUpdate:
      when(
        () => bench.notificationsDb.notificationById(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : _createNotification(payloadId, vectorClock: vectorClock),
      );
    case SyncSequencePayloadType.consumptionEvent:
      when(
        () => bench.consumptionRepository.getEvent(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : makeConsumptionEvent(id: payloadId, vectorClock: vectorClock),
      );
    case SyncSequencePayloadType.entityDefinition:
      when(
        () => bench.journalDb.definitionById(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : _definition(payloadId, vectorClock: vectorClock),
      );
    case SyncSequencePayloadType.aiConfig:
      when(
        () => bench.aiConfigRepository.heldVersion(payloadId),
      ).thenAnswer(
        (_) async => vectorClock == null
            ? null
            : _heldAiConfig(payloadId, vectorClock: vectorClock),
      );
    case SyncSequencePayloadType.embeddingVectors:
      final held = vectorClock == null
          ? null
          : _heldVectors(payloadId, vectorClock: vectorClock);
      when(
        () => bench.embeddingVectors.heldVersion(payloadId),
      ).thenAnswer((_) async => held);
      when(
        () => bench.embeddingVectors.prepareResend(payloadId),
      ).thenAnswer(
        (_) async => held?.vectorClock == null
            ? null
            : EmbeddingVectorsSync.messageFor(held!),
      );
  }
}

void _stubVerificationPayload(
  _GeneratedBackfillResponseBench bench,
  _GeneratedHandleBackfillResponseScenario scenario,
  String hostId,
) {
  final payloadId = scenario.effectivePayloadId;
  if (payloadId == null || !scenario.canLoadPayload) {
    return;
  }

  final vectorClock = scenario.vectorClockFor(hostId);

  switch (scenario.effectivePayloadType) {
    case SyncSequencePayloadType.journalEntity:
      when(
        () => bench.journalDb.journalEntityByIdIncludingDeleted(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? _createJournalEntrySrc(payloadId, vectorClock: vectorClock)
            : null,
      );
    case SyncSequencePayloadType.entryLink:
      when(
        () => bench.journalDb.entryLinkById(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? _createEntryLinkSrc(payloadId, vectorClock: vectorClock)
            : null,
      );
    case SyncSequencePayloadType.agentEntity:
      when(
        () => bench.agentRepository.getEntityIncludingDeleted(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? makeTestIdentity(id: payloadId, vectorClock: vectorClock)
            : null,
      );
    case SyncSequencePayloadType.agentLink:
      when(
        () => bench.agentRepository.getLinkByIdIncludingDeleted(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? makeTestBasicLink(id: payloadId, vectorClock: vectorClock)
            : null,
      );
    case SyncSequencePayloadType.notification:
    case SyncSequencePayloadType.notificationStateUpdate:
      when(
        () => bench.notificationsDb.notificationById(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? _createNotification(payloadId, vectorClock: vectorClock!)
            : null,
      );
    case SyncSequencePayloadType.consumptionEvent:
      when(
        () => bench.consumptionRepository.getEvent(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? makeConsumptionEvent(id: payloadId, vectorClock: vectorClock)
            : null,
      );
    case SyncSequencePayloadType.entityDefinition:
      when(
        () => bench.journalDb.definitionById(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? _definition(payloadId, vectorClock: vectorClock)
            : null,
      );
    case SyncSequencePayloadType.aiConfig:
      when(
        () => bench.aiConfigRepository.heldVersion(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? _heldAiConfig(payloadId, vectorClock: vectorClock)
            : null,
      );
    case SyncSequencePayloadType.embeddingVectors:
      when(
        () => bench.embeddingVectors.heldVersion(payloadId),
      ).thenAnswer(
        (_) async => scenario.payloadExists
            ? _heldVectors(payloadId, vectorClock: vectorClock)
            : null,
      );
  }
}

void _expectMessages(
  List<SyncMessage> actual,
  List<_ExpectedMessageKind> expected, {
  required String hostId,
  required int counter,
  required SyncSequencePayloadType payloadType,
  required String payloadId,
  required SyncSequencePayloadType? expectedUnresolvablePayloadType,
}) {
  expect(actual, hasLength(expected.length));
  for (var index = 0; index < expected.length; index++) {
    final message = actual[index];
    switch (expected[index]) {
      case _ExpectedMessageKind.payload:
        _expectPayloadMessage(message, payloadType, payloadId);
      case _ExpectedMessageKind.deleted:
        expect(message, isA<SyncBackfillResponse>());
        final response = message as SyncBackfillResponse;
        expect(response.hostId, hostId);
        expect(response.counter, counter);
        expect(response.deleted, isTrue);
        expect(response.payloadType, payloadType);
      case _ExpectedMessageKind.unresolvable:
        expect(message, isA<SyncBackfillResponse>());
        final response = message as SyncBackfillResponse;
        expect(response.hostId, hostId);
        expect(response.counter, counter);
        expect(response.deleted, isFalse);
        expect(response.unresolvable, isTrue);
        expect(response.payloadType, expectedUnresolvablePayloadType);
      case _ExpectedMessageKind.hint:
        expect(message, isA<SyncBackfillResponse>());
        final response = message as SyncBackfillResponse;
        expect(response.hostId, hostId);
        expect(response.counter, counter);
        expect(response.deleted, isFalse);
        expect(response.unresolvable, isNull);
        expect(
          response.entryId,
          payloadType == SyncSequencePayloadType.journalEntity
              ? payloadId
              : isNull,
        );
        expect(response.payloadId, payloadId);
        expect(response.payloadType, payloadType);
    }
  }
}

void _expectBatchMessages(
  List<SyncMessage> actual,
  List<_ExpectedBatchMessage> expected,
) {
  expect(actual, hasLength(expected.length));
  for (var index = 0; index < expected.length; index++) {
    final message = actual[index];
    final expectedMessage = expected[index];

    switch (expectedMessage.kind) {
      case _ExpectedMessageKind.payload:
        _expectPayloadMessage(
          message,
          expectedMessage.payloadType!,
          expectedMessage.payloadId!,
        );
      case _ExpectedMessageKind.hint:
        expect(message, isA<SyncBackfillResponse>());
        final response = message as SyncBackfillResponse;
        expect(response.hostId, expectedMessage.hostId);
        expect(response.counter, expectedMessage.counter);
        expect(response.deleted, isFalse);
        expect(response.unresolvable, isNull);
        expect(response.payloadType, expectedMessage.payloadType);
        expect(response.payloadId, expectedMessage.payloadId);
        expect(
          response.entryId,
          expectedMessage.payloadType == SyncSequencePayloadType.journalEntity
              ? expectedMessage.payloadId
              : isNull,
        );
      case _ExpectedMessageKind.unresolvable:
        expect(message, isA<SyncBackfillResponse>());
        final response = message as SyncBackfillResponse;
        expect(response.hostId, expectedMessage.hostId);
        expect(response.counter, expectedMessage.counter);
        expect(response.deleted, isFalse);
        expect(response.unresolvable, isTrue);
        expect(response.payloadType, expectedMessage.payloadType);
      case _ExpectedMessageKind.deleted:
        fail('Batch generated model does not emit deleted expectations');
    }
  }
}

void _expectPayloadMessage(
  SyncMessage message,
  SyncSequencePayloadType payloadType,
  String payloadId,
) {
  switch (payloadType) {
    case SyncSequencePayloadType.journalEntity:
      expect(message, isA<SyncJournalEntity>());
      final journalEntity = message as SyncJournalEntity;
      expect(journalEntity.id, payloadId);
      expect(journalEntity.status, SyncEntryStatus.update);
    case SyncSequencePayloadType.entryLink:
      expect(message, isA<SyncEntryLink>());
      final entryLink = message as SyncEntryLink;
      expect(entryLink.entryLink.id, payloadId);
      expect(entryLink.status, SyncEntryStatus.update);
    case SyncSequencePayloadType.agentEntity:
      expect(message, isA<SyncAgentEntity>());
      final agentEntity = message as SyncAgentEntity;
      expect(agentEntity.agentEntity?.id, payloadId);
      expect(agentEntity.status, SyncEntryStatus.update);
    case SyncSequencePayloadType.agentLink:
      expect(message, isA<SyncAgentLink>());
      final agentLink = message as SyncAgentLink;
      expect(agentLink.agentLink?.id, payloadId);
      expect(agentLink.status, SyncEntryStatus.update);
    case SyncSequencePayloadType.notification:
      expect(message, isA<SyncNotification>());
      final notification = message as SyncNotification;
      expect(notification.id, payloadId);
      expect(notification.jsonPath, '/notifications/$payloadId.json');
    case SyncSequencePayloadType.notificationStateUpdate:
      expect(message, isA<SyncNotificationStateUpdate>());
      final stateUpdate = message as SyncNotificationStateUpdate;
      expect(stateUpdate.id, payloadId);
    case SyncSequencePayloadType.consumptionEvent:
      expect(message, isA<SyncConsumptionEvent>());
      final consumptionEvent = message as SyncConsumptionEvent;
      expect(consumptionEvent.event.id, payloadId);
      expect(consumptionEvent.status, SyncEntryStatus.update);
    case SyncSequencePayloadType.entityDefinition:
      expect(message, isA<SyncEntityDefinition>());
      final definition = message as SyncEntityDefinition;
      expect(definition.entityDefinition.id, payloadId);
      expect(definition.status, SyncEntryStatus.update);
    case SyncSequencePayloadType.aiConfig:
      expect(message, isA<SyncAiConfig>());
      final config = message as SyncAiConfig;
      expect(config.aiConfig.id, payloadId);
      expect(config.status, SyncEntryStatus.update);
    case SyncSequencePayloadType.embeddingVectors:
      // The bench's held version names [payloadId] as its entity; the
      // register id appends the model.
      expect(message, isA<SyncEmbeddingVectors>());
      expect((message as SyncEmbeddingVectors).entityId, payloadId);
  }
}

/// A tombstone of the vectors register [id] held at [vectorClock], standing
/// in for any embedding-vectors version.
EmbeddingRegister _heldVectors(String id, {VectorClock? vectorClock}) =>
    EmbeddingRegister(
      entityId: id,
      modelId: 'm',
      entityType: 'task',
      contentHash: '',
      vectorClock: vectorClock,
      deleted: true,
      originatingHostId: 'host',
    );

/// An inference profile held under [id] at stamp 1 and [vectorClock],
/// standing in for any AI configuration version.
AiConfigResend _heldAiConfig(String id, {VectorClock? vectorClock}) =>
    AiConfigResend(
      id: id,
      config: AiConfig.inferenceProfile(
        id: id,
        name: 'Profile',
        createdAt: DateTime(2026, 10, 11),
        thinkingModelId: 'model-1',
      ),
      stamp: 1,
      vectorClock: vectorClock,
    );

/// A category under [id] and [vectorClock], standing in for any definition.
EntityDefinition _definition(String id, {VectorClock? vectorClock}) =>
    categoryMindfulness.copyWith(id: id, vectorClock: vectorClock);
