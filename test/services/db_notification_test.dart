// ignore_for_file: cascade_invocations

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/services/db_notification.dart';

import '../test_utils/fake_time.dart';

/// Test constants to avoid magic numbers and improve maintainability
class _TestConstants {
  // Timing constants (in milliseconds)
  static const int regularTimerDelay = 100;
  static const int syncTimerDelay = 1000;

  // Test data constants
  static const String testId1 = 'id1';
  static const String testId2 = 'id2';
  static const String testId3 = 'id3';
  static const String syncId1 = 'sync_id1';
  static const String syncId2 = 'sync_id2';
  static const String regularId1 = 'regular_1';
  static const String regularId2 = 'regular_2';
  static const String regularId3 = 'regular_3';
  static const String patternId1 = 'r1';
  static const String patternId2 = 'r2';
  static const String patternSyncId1 = 's1';
  static const String patternSyncId2 = 's2';

  // Test set sizes
  static const int largeSetSize = 1000;
  static const int rapidNotificationCount = 10;

  // Expected values
  static const String habitCompletionValue = 'HABIT_COMPLETION';
  static const String textEntryValue = 'TEXT_ENTRY';
  static const String taskValue = 'TASK';
  static const String surveyValue = 'SURVEY';
  static const String eventValue = 'EVENT';
  static const String audioValue = 'AUDIO';
  static const String imageValue = 'IMAGE';
  static const String workoutValue = 'WORKOUT';
  static const String aiResponseValue = 'AI_RESPONSE';
}

/// Helper class for common test operations
class _TestHelpers {
  /// Creates a test subscription and tracks emitted values
  static StreamSubscription<Set<String>> createTestSubscription(
    UpdateNotifications notifications,
    List<Set<String>> emittedValues,
  ) {
    return notifications.updateStream.listen(emittedValues.add);
  }

  /// Creates a large test set with specified size
  static Set<String> createLargeTestSet(int size) {
    return <String>{for (int i = 0; i < size; i++) 'id_$i'};
  }

  /// Creates a set with duplicate elements for testing deduplication
  static Set<String> createDuplicateTestSet() {
    return <String>{}..addAll([
      _TestConstants.testId1,
      _TestConstants.testId1,
      _TestConstants.testId2,
    ]);
  }
}

enum _GeneratedNotificationKind {
  local,
  sync,
  uiOnly,
  emptyLocal,
  emptySync,
  emptyUiOnly,
}

class _GeneratedNotificationOperation {
  const new({
    required this.kind,
    required this.seed,
  });

  final _GeneratedNotificationKind kind;
  final int seed;

  bool get isLocal => kind == _GeneratedNotificationKind.local;

  bool get isSync => kind == _GeneratedNotificationKind.sync;

  bool get isUiOnly => kind == _GeneratedNotificationKind.uiOnly;

  Set<String> get ids {
    if (kind == _GeneratedNotificationKind.emptyLocal ||
        kind == _GeneratedNotificationKind.emptySync ||
        kind == _GeneratedNotificationKind.emptyUiOnly) {
      return const {};
    }

    return {
      'generated-${seed % 7}',
      if (seed.isEven) 'generated-${(seed + 1) % 7}',
    };
  }

  void apply(UpdateNotifications notifications) {
    switch (kind) {
      case _GeneratedNotificationKind.local:
      case _GeneratedNotificationKind.emptyLocal:
        notifications.notify(ids);
      case _GeneratedNotificationKind.sync:
      case _GeneratedNotificationKind.emptySync:
        notifications.notify(ids, fromSync: true);
      case _GeneratedNotificationKind.uiOnly:
      case _GeneratedNotificationKind.emptyUiOnly:
        notifications.notifyUiOnly(ids);
    }
  }

  @override
  String toString() {
    return '_GeneratedNotificationOperation(kind: $kind, ids: $ids)';
  }
}

class _GeneratedNotificationScenario {
  const new({required this.operations});

  final List<_GeneratedNotificationOperation> operations;

  Set<String> get localIds => _idsWhere((operation) => operation.isLocal);

  Set<String> get syncIds => _idsWhere((operation) => operation.isSync);

  Set<String> get uiOnlyIds => _idsWhere((operation) => operation.isUiOnly);

  Set<String> get allIds => {...localIds, ...syncIds, ...uiOnlyIds};

  int get expectedAllEmissionCount =>
      (localIds.isEmpty ? 0 : 1) +
      (syncIds.isEmpty ? 0 : 1) +
      (uiOnlyIds.isEmpty ? 0 : 1);

  int get expectedLocalEmissionCount => localIds.isEmpty ? 0 : 1;

  Set<String> _idsWhere(
    bool Function(_GeneratedNotificationOperation operation) predicate,
  ) {
    return {
      for (final operation in operations)
        if (predicate(operation)) ...operation.ids,
    };
  }

  @override
  String toString() {
    return '_GeneratedNotificationScenario(operations: $operations)';
  }
}

extension _AnyGeneratedNotificationScenario on glados.Any {
  glados.Generator<_GeneratedNotificationKind> get notificationKind =>
      glados.AnyUtils(this).choose(_GeneratedNotificationKind.values);

  glados.Generator<_GeneratedNotificationOperation> get notificationOperation =>
      glados.CombinableAny(this).combine2(
        notificationKind,
        glados.IntAnys(this).intInRange(0, 10000),
        (
          _GeneratedNotificationKind kind,
          int seed,
        ) => _GeneratedNotificationOperation(
          kind: kind,
          seed: seed,
        ),
      );

  glados.Generator<_GeneratedNotificationScenario> get notificationScenario =>
      glados.ListAnys(this)
          .listWithLengthInRange(0, 12, notificationOperation)
          .map(
            (operations) => _GeneratedNotificationScenario(
              operations: operations,
            ),
          );
}

void main() {
  group('UpdateNotifications', () {
    late UpdateNotifications updateNotifications;

    setUp(() {
      updateNotifications = UpdateNotifications();
    });

    tearDown(() async {
      // Always safe to call dispose - it's idempotent
      await updateNotifications.dispose();
    });

    group('Initial State', () {
      test('exposes broadcast streams that have emitted nothing yet', () {
        fakeAsync((async) {
          expect(updateNotifications.updateStream.isBroadcast, isTrue);
          expect(updateNotifications.localUpdateStream.isBroadcast, isTrue);

          final events = <Set<String>>[];
          updateNotifications.updateStream.listen(events.add);
          async.flushMicrotasks();

          // Nothing has been notified yet: subscribing emits no events.
          expect(events, isEmpty);
        });
      });
    });

    group('Stream Behavior', () {
      test('should emit notifications when notify is called', () {
        fakeAsync((async) {
          final affectedIds = {
            _TestConstants.testId1,
            _TestConstants.testId2,
            _TestConstants.testId3,
          };
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          updateNotifications.notify(affectedIds);

          // Regular timer is 100ms.
          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(emittedIds.first, equals(affectedIds));

          unawaited(subscription.cancel());
        });
      });

      test('should batch multiple notifications within timer window', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Send multiple notifications to test batching
          updateNotifications
            ..notify({_TestConstants.testId1})
            ..notify({_TestConstants.testId2})
            ..notify({_TestConstants.testId3});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(
            emittedIds.first,
            equals({
              _TestConstants.testId1,
              _TestConstants.testId2,
              _TestConstants.testId3,
            }),
          );

          unawaited(subscription.cancel());
        });
      });

      test('should emit separate notifications after timer window', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          updateNotifications.notify({_TestConstants.testId1});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          updateNotifications.notify({_TestConstants.testId2});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(2));
          expect(emittedIds[0], equals({_TestConstants.testId1}));
          expect(emittedIds[1], equals({_TestConstants.testId2}));

          unawaited(subscription.cancel());
        });
      });
    });

    group('Sync Notifications', () {
      test('should handle sync notifications with longer delay', () {
        fakeAsync((async) {
          final affectedIds = {_TestConstants.syncId1, _TestConstants.syncId2};
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          updateNotifications.notify(affectedIds, fromSync: true);

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.syncTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(emittedIds.first, equals(affectedIds));

          unawaited(subscription.cancel());
        });
      });

      test('should batch sync notifications separately', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Send regular and sync notifications to test separate batching
          updateNotifications
            ..notify({_TestConstants.testId1}) // Regular notification
            ..notify({
              _TestConstants.syncId1,
            }, fromSync: true); // Sync notification

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );
          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.syncTimerDelay),
          );

          expect(emittedIds.length, equals(2));
          expect(emittedIds[0], equals({_TestConstants.testId1}));
          expect(emittedIds[1], equals({_TestConstants.syncId1}));

          unawaited(subscription.cancel());
        });
      });
    });

    group('Edge Cases', () {
      test('should not emit empty set notifications', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          updateNotifications.notify({});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(0));

          unawaited(subscription.cancel());
        });
      });

      test('should handle duplicate IDs in notifications', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          final duplicateSet = _TestHelpers.createDuplicateTestSet();
          updateNotifications.notify(duplicateSet);

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(
            emittedIds.first,
            equals({_TestConstants.testId1, _TestConstants.testId2}),
          ); // Duplicates removed

          unawaited(subscription.cancel());
        });
      });

      test('should handle very large sets', () {
        fakeAsync((async) {
          final largeSet = _TestHelpers.createLargeTestSet(
            _TestConstants.largeSetSize,
          );

          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          updateNotifications.notify(largeSet);

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(emittedIds.first.length, equals(_TestConstants.largeSetSize));

          unawaited(subscription.cancel());
        });
      });

      test('should handle null or invalid inputs gracefully', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Test with null-like empty set (already covered by empty set test)
          updateNotifications.notify(<String>{});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(0));

          unawaited(subscription.cancel());
        });
      });
    });

    group('Multiple Subscribers', () {
      test('should broadcast to multiple subscribers', () {
        fakeAsync((async) {
          final emittedIds1 = <Set<String>>[];
          final emittedIds2 = <Set<String>>[];

          final subscription1 = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds1,
          );
          final subscription2 = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds2,
          );

          updateNotifications.notify({
            _TestConstants.testId1,
            _TestConstants.testId2,
          });

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds1.length, equals(1));
          expect(emittedIds2.length, equals(1));
          expect(
            emittedIds1.first,
            equals({_TestConstants.testId1, _TestConstants.testId2}),
          );
          expect(
            emittedIds2.first,
            equals({_TestConstants.testId1, _TestConstants.testId2}),
          );

          unawaited(subscription1.cancel());
          unawaited(subscription2.cancel());
        });
      });

      test('should handle subscriber cancellation gracefully', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Cancel subscription before notification
          unawaited(subscription.cancel());

          updateNotifications.notify({_TestConstants.testId1});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          // Should not emit to cancelled subscription
          expect(emittedIds.length, equals(0));
        });
      });
    });

    group('Timer Management', () {
      test('should reset timer after emission', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          updateNotifications.notify({_TestConstants.testId1});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          updateNotifications.notify({_TestConstants.testId2});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(2));
          expect(emittedIds[0], equals({_TestConstants.testId1}));
          expect(emittedIds[1], equals({_TestConstants.testId2}));

          unawaited(subscription.cancel());
        });
      });

      test('should handle rapid notifications', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Send notifications rapidly
          for (var i = 0; i < _TestConstants.rapidNotificationCount; i++) {
            updateNotifications.notify({'id_$i'});
          }

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(
            emittedIds.first.length,
            equals(_TestConstants.rapidNotificationCount),
          );

          unawaited(subscription.cancel());
        });
      });

      test('should handle subscription cancellation before timer triggers', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          updateNotifications.notify({_TestConstants.testId1});

          // Cancel subscription before timer triggers
          unawaited(subscription.cancel());

          // Advance beyond the timer to ensure no late emissions
          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay * 2),
          );

          // Should not emit to cancelled subscription
          expect(emittedIds.length, equals(0));
        });
      });
    });

    group('Constants', () {
      test('should have correct notification constants', () {
        expect(
          habitCompletionNotification,
          equals(_TestConstants.habitCompletionValue),
        );
        expect(textEntryNotification, equals(_TestConstants.textEntryValue));
        expect(taskNotification, equals(_TestConstants.taskValue));
        expect(surveyNotification, equals(_TestConstants.surveyValue));
        expect(eventNotification, equals(_TestConstants.eventValue));
        expect(audioNotification, equals(_TestConstants.audioValue));
        expect(imageNotification, equals(_TestConstants.imageValue));
        expect(workoutNotification, equals(_TestConstants.workoutValue));
        expect(aiResponseNotification, equals(_TestConstants.aiResponseValue));
      });
    });

    group('Integration Scenarios', () {
      test('should handle mixed regular and sync notifications', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Regular notifications - testing batching
          updateNotifications
            ..notify({_TestConstants.regularId1})
            ..notify({_TestConstants.regularId2})
            // Sync notifications - testing separate batching
            ..notify({_TestConstants.syncId1}, fromSync: true)
            ..notify({_TestConstants.syncId2}, fromSync: true)
            // More regular notifications - testing continued batching
            ..notify({_TestConstants.regularId3});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );
          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.syncTimerDelay),
          );

          expect(emittedIds.length, equals(2));
          expect(
            emittedIds[0],
            equals({
              _TestConstants.regularId1,
              _TestConstants.regularId2,
              _TestConstants.regularId3,
            }),
          );
          expect(
            emittedIds[1],
            equals({_TestConstants.syncId1, _TestConstants.syncId2}),
          );

          unawaited(subscription.cancel());
        });
      });

      glados.Glados(
        glados.any.notificationScenario,
        glados.ExploreConfig(numRuns: 160),
      ).test(
        'batches generated local, sync, and UI-only notifications by stream',
        (scenario) {
          fakeAsync((async) {
            final emittedAll = <Set<String>>[];
            final emittedLocal = <Set<String>>[];

            final allSubscription = updateNotifications.updateStream.listen(
              emittedAll.add,
            );
            final localSubscription = updateNotifications.localUpdateStream
                .listen(emittedLocal.add);

            for (final operation in scenario.operations) {
              operation.apply(updateNotifications);
            }

            async.elapseAndFlush(
              const Duration(milliseconds: _TestConstants.regularTimerDelay),
            );
            async.elapseAndFlush(
              const Duration(
                milliseconds:
                    _TestConstants.syncTimerDelay -
                    _TestConstants.regularTimerDelay,
              ),
            );

            expect(
              emittedAll.length,
              scenario.expectedAllEmissionCount,
              reason: '$scenario',
            );
            expect(
              emittedAll.expand((ids) => ids).toSet(),
              scenario.allIds,
              reason: '$scenario',
            );
            expect(
              emittedLocal.length,
              scenario.expectedLocalEmissionCount,
              reason: '$scenario',
            );
            expect(
              emittedLocal.expand((ids) => ids).toSet(),
              scenario.localIds,
              reason: '$scenario',
            );

            unawaited(allSubscription.cancel());
            unawaited(localSubscription.cancel());
          });
        },
        tags: 'glados',
      );

      test('should handle complex notification patterns', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Pattern: regular -> sync -> regular -> sync
          updateNotifications
            ..notify({_TestConstants.patternId1})
            ..notify({_TestConstants.patternId2})
            ..notify({_TestConstants.patternSyncId1}, fromSync: true)
            ..notify({_TestConstants.patternSyncId2}, fromSync: true);

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );
          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.syncTimerDelay),
          );

          expect(emittedIds.length, equals(2));
          expect(
            emittedIds[0],
            equals({_TestConstants.patternId1, _TestConstants.patternId2}),
          );
          expect(
            emittedIds[1],
            equals({
              _TestConstants.patternSyncId1,
              _TestConstants.patternSyncId2,
            }),
          );

          unawaited(subscription.cancel());
        });
      });
    });

    group('Error Scenarios', () {
      test('should handle concurrent access safely', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Simulate concurrent notifications
          updateNotifications
            ..notify({_TestConstants.testId1})
            ..notify({_TestConstants.testId2})
            ..notify({_TestConstants.testId3});

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(
            emittedIds.first,
            equals({
              _TestConstants.testId1,
              _TestConstants.testId2,
              _TestConstants.testId3,
            }),
          );

          unawaited(subscription.cancel());
        });
      });

      test('should handle memory pressure scenarios', () {
        fakeAsync((async) {
          final emittedIds = <Set<String>>[];

          final subscription = _TestHelpers.createTestSubscription(
            updateNotifications,
            emittedIds,
          );

          // Create many notifications to test memory handling
          for (var i = 0; i < 100; i++) {
            updateNotifications.notify({'memory_test_$i'});
          }

          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          expect(emittedIds.length, equals(1));
          expect(emittedIds.first.length, equals(100));

          unawaited(subscription.cancel());
        });
      });
    });

    group('Disposal Safety', () {
      test('dispose should be idempotent', () async {
        // First disposal
        await updateNotifications.dispose();

        // Second disposal should not throw
        await expectLater(
          updateNotifications.dispose(),
          completes,
        );
      });

      test('notify after dispose should be no-op', () async {
        final emittedIds = <Set<String>>[];

        final subscription = _TestHelpers.createTestSubscription(
          updateNotifications,
          emittedIds,
        );

        // Dispose the notifications before entering fake time
        await updateNotifications.dispose();

        fakeAsync((async) {
          // Try to notify after disposal
          updateNotifications.notify({_TestConstants.testId1});

          // Advance time to simulate missed timer (should not emit)
          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.regularTimerDelay),
          );

          // Should not emit anything
          expect(emittedIds.length, equals(0));
        });

        // Clean up subscription outside fake time
        await subscription.cancel();
      });

      test('notify with sync flag after dispose should be no-op', () async {
        final emittedIds = <Set<String>>[];

        final subscription = _TestHelpers.createTestSubscription(
          updateNotifications,
          emittedIds,
        );

        // Dispose the notifications before entering fake time
        await updateNotifications.dispose();

        fakeAsync((async) {
          // Try to notify with sync flag after disposal
          updateNotifications.notify({_TestConstants.syncId1}, fromSync: true);

          // Advance time; no emissions should occur
          async.elapseAndFlush(
            const Duration(milliseconds: _TestConstants.syncTimerDelay),
          );

          // Should not emit anything
          expect(emittedIds.length, equals(0));
        });

        // Clean up subscription outside fake time
        await subscription.cancel();
      });

      test('dispose cancels every timer and closes every stream', () {
        fakeAsync((async) {
          final updateEmissions = <Set<String>>[];
          final localEmissions = <Set<String>>[];
          final syncEmissions = <Set<String>>[];
          var updateDone = false;
          var localDone = false;
          var syncDone = false;
          updateNotifications.updateStream.listen(
            updateEmissions.add,
            onDone: () => updateDone = true,
          );
          updateNotifications.localUpdateStream.listen(
            localEmissions.add,
            onDone: () => localDone = true,
          );
          updateNotifications.syncUpdateStream.listen(
            syncEmissions.add,
            onDone: () => syncDone = true,
          );

          // Arm all three debounce timers, then dispose before any can fire.
          updateNotifications
            ..notify({_TestConstants.testId1})
            ..notify({_TestConstants.syncId1}, fromSync: true)
            ..notifyUiOnly({_TestConstants.testId2});
          expect(async.nonPeriodicTimerCount, 3);

          unawaited(updateNotifications.dispose());
          async.flushMicrotasks();

          expect(async.nonPeriodicTimerCount, 0);
          expect(updateDone, isTrue);
          expect(localDone, isTrue);
          expect(syncDone, isTrue);

          updateNotifications
            ..notify({_TestConstants.testId3})
            ..notify({_TestConstants.syncId2}, fromSync: true)
            ..notifyUiOnly({_TestConstants.regularId1});
          async.elapse(const Duration(seconds: 2));

          expect(async.nonPeriodicTimerCount, 0);
          expect(updateEmissions, isEmpty);
          expect(localEmissions, isEmpty);
          expect(syncEmissions, isEmpty);
        });
      });
    });
  });

  group('localUpdateStream', () {
    test('emits for local notifications', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final localEmitted = <Set<String>>[];
        updateNotifications.localUpdateStream.listen(localEmitted.add);

        updateNotifications.notify({'local-1'});
        async.elapse(
          const Duration(milliseconds: _TestConstants.regularTimerDelay),
        );

        expect(localEmitted, hasLength(1));
        expect(localEmitted.first, contains('local-1'));

        unawaited(updateNotifications.dispose());
      });
    });

    test('does NOT emit for sync-originated notifications', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final localEmitted = <Set<String>>[];
        final allEmitted = <Set<String>>[];
        updateNotifications.localUpdateStream.listen(localEmitted.add);
        updateNotifications.updateStream.listen(allEmitted.add);

        updateNotifications.notify({'sync-1'}, fromSync: true);
        async.elapse(
          const Duration(milliseconds: _TestConstants.syncTimerDelay),
        );

        // updateStream receives sync notifications.
        expect(allEmitted, hasLength(1));
        expect(allEmitted.first, contains('sync-1'));

        // localUpdateStream must NOT receive sync notifications.
        expect(localEmitted, isEmpty);

        unawaited(updateNotifications.dispose());
      });
    });

    test('closed on dispose', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        var done = false;
        updateNotifications.localUpdateStream.listen(
          (_) {},
          onDone: () => done = true,
        );

        unawaited(updateNotifications.dispose());
        async.flushMicrotasks();

        expect(done, isTrue);
      });
    });
  });

  group('syncUpdateStream', () {
    test('emits for sync-originated notifications', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final syncEmitted = <Set<String>>[];
        updateNotifications.syncUpdateStream.listen(syncEmitted.add);

        updateNotifications.notify({'sync-1', 'sync-2'}, fromSync: true);
        async.elapse(
          const Duration(milliseconds: _TestConstants.syncTimerDelay),
        );

        expect(syncEmitted, hasLength(1));
        expect(syncEmitted.first, containsAll(['sync-1', 'sync-2']));

        unawaited(updateNotifications.dispose());
      });
    });

    test('does NOT emit for locally-originated notifications', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final syncEmitted = <Set<String>>[];
        updateNotifications.syncUpdateStream.listen(syncEmitted.add);

        updateNotifications.notify({'local-1'});
        async.elapse(
          const Duration(milliseconds: _TestConstants.regularTimerDelay),
        );

        // Local notifications must never reach the sync stream — the
        // dispatcher uses this as its safety boundary against re-running
        // inference on every keystroke / UI refresh.
        expect(syncEmitted, isEmpty);

        unawaited(updateNotifications.dispose());
      });
    });

    test('does NOT emit for notifyUiOnly notifications', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final syncEmitted = <Set<String>>[];
        updateNotifications.syncUpdateStream.listen(syncEmitted.add);

        updateNotifications.notifyUiOnly({'agent-ui-refresh'});
        async.elapse(const Duration(milliseconds: 200));

        expect(syncEmitted, isEmpty);

        unawaited(updateNotifications.dispose());
      });
    });

    test('emits the same batch as updateStream for sync notifications', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final syncEmitted = <Set<String>>[];
        final allEmitted = <Set<String>>[];
        updateNotifications.syncUpdateStream.listen(syncEmitted.add);
        updateNotifications.updateStream.listen(allEmitted.add);

        updateNotifications.notify({'a', 'b'}, fromSync: true);
        async.elapse(
          const Duration(milliseconds: _TestConstants.syncTimerDelay),
        );

        expect(syncEmitted, hasLength(1));
        expect(allEmitted, hasLength(1));
        expect(syncEmitted.first, allEmitted.first);

        unawaited(updateNotifications.dispose());
      });
    });

    test('closed on dispose', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        var done = false;
        updateNotifications.syncUpdateStream.listen(
          (_) {},
          onDone: () => done = true,
        );

        unawaited(updateNotifications.dispose());
        async.flushMicrotasks();

        expect(done, isTrue);
      });
    });
  });

  group('notifyUiOnly', () {
    test('emits to updateStream but not localUpdateStream', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final localEmitted = <Set<String>>[];
        final allEmitted = <Set<String>>[];
        updateNotifications.localUpdateStream.listen(localEmitted.add);
        updateNotifications.updateStream.listen(allEmitted.add);

        updateNotifications.notifyUiOnly({'agent-1', 'task-1'});
        async.elapse(const Duration(milliseconds: 150));

        expect(allEmitted, hasLength(1));
        expect(allEmitted.first, containsAll(['agent-1', 'task-1']));
        expect(localEmitted, isEmpty);

        unawaited(updateNotifications.dispose());
      });
    });

    test('batches multiple calls within debounce window', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final allEmitted = <Set<String>>[];
        updateNotifications.updateStream.listen(allEmitted.add);

        updateNotifications.notifyUiOnly({'id-1'});
        async.elapse(const Duration(milliseconds: 50));
        updateNotifications.notifyUiOnly({'id-2'});
        async.elapse(const Duration(milliseconds: 100));

        expect(allEmitted, hasLength(1));
        expect(allEmitted.first, containsAll(['id-1', 'id-2']));

        unawaited(updateNotifications.dispose());
      });
    });

    test('is a no-op after dispose', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final allEmitted = <Set<String>>[];
        updateNotifications.updateStream.listen(allEmitted.add);

        unawaited(updateNotifications.dispose());
        async.flushMicrotasks();

        updateNotifications.notifyUiOnly({'should-not-emit'});
        async.elapse(const Duration(milliseconds: 200));

        expect(allEmitted, isEmpty);
      });
    });

    test('does not interfere with local notify buffer', () {
      fakeAsync((async) {
        final updateNotifications = UpdateNotifications();
        final localEmitted = <Set<String>>[];
        final allEmitted = <Set<String>>[];
        updateNotifications.localUpdateStream.listen(localEmitted.add);
        updateNotifications.updateStream.listen(allEmitted.add);

        updateNotifications.notify({'local-1'});
        updateNotifications.notifyUiOnly({'ui-only-1'});
        async.elapse(const Duration(milliseconds: 150));

        // Both appear on updateStream (possibly in separate batches).
        final allIds = allEmitted.expand((s) => s).toSet();
        expect(allIds, containsAll(['local-1', 'ui-only-1']));

        // Only local notification appears on localUpdateStream.
        final localIds = localEmitted.expand((s) => s).toSet();
        expect(localIds, contains('local-1'));
        expect(localIds, isNot(contains('ui-only-1')));

        unawaited(updateNotifications.dispose());
      });
    });
  });

  group("an agent's write on the local stream", () {
    void inAgentRun(void Function() body) =>
        runZoned(body, zoneValues: {agentExecutionZoneKey: true});

    late UpdateNotifications notifications;
    late List<Set<String>> local;
    late List<Set<String>> all;

    void emitted(void Function() announce) {
      fakeAsync((async) {
        notifications = UpdateNotifications();
        local = [];
        all = [];
        notifications.localUpdateStream.listen(local.add);
        notifications.updateStream.listen(all.add);
        announce();
        async.elapse(const Duration(milliseconds: 100));
        notifications.dispose();
        async.flushMicrotasks();
      });
    }

    test('is marked there, and plain for the UI', () {
      emitted(() => inAgentRun(() => notifications.notify({'task-1'})));

      expect(local, [
        {'task-1', agentWriteNotification('task-1')},
      ]);
      expect(all, [
        {'task-1'},
      ]);
    });

    for (final agentFirst in [true, false]) {
      test('is not marked where the user changed the same entity in the batch '
          '(agent first: $agentFirst)', () {
        emitted(() {
          void agent() =>
              inAgentRun(() => notifications.notify({'task-1', 'entry-1'}));
          void user() => notifications.notify({'task-1', 'image-1'});
          if (agentFirst) {
            agent();
            user();
          } else {
            user();
            agent();
          }
        });

        expect(local, [
          {'task-1', 'entry-1', 'image-1', agentWriteNotification('entry-1')},
        ]);
      });
    }

    test('is marked again in the batch after a change by the user', () {
      fakeAsync((async) {
        final notifications = UpdateNotifications();
        final local = <Set<String>>[];
        notifications.localUpdateStream.listen(local.add);

        notifications.notify({'task-1'});
        async.elapse(const Duration(milliseconds: 100));
        inAgentRun(() => notifications.notify({'task-1'}));
        async.elapse(const Duration(milliseconds: 100));

        expect(local, [
          {'task-1'},
          {'task-1', agentWriteNotification('task-1')},
        ]);
        notifications.dispose();
        async.flushMicrotasks();
      });
    });
  });

  group('isAgentExecution zone utility', () {
    test('returns false outside agent execution zone', () {
      expect(isAgentExecution, isFalse);
    });

    test('returns true inside agent execution zone', () {
      late bool captured;
      runZoned(
        () {
          captured = isAgentExecution;
        },
        zoneValues: {agentExecutionZoneKey: true},
      );
      expect(captured, isTrue);
    });

    test('returns false when zone key is set to non-true value', () {
      late bool captured;
      runZoned(
        () {
          captured = isAgentExecution;
        },
        zoneValues: {agentExecutionZoneKey: 'yes'},
      );
      expect(captured, isFalse);
    });

    test('returns false when zone key is set to false', () {
      late bool captured;
      runZoned(
        () {
          captured = isAgentExecution;
        },
        zoneValues: {agentExecutionZoneKey: false},
      );
      expect(captured, isFalse);
    });

    test('nested zones inherit the agent execution flag', () {
      late bool outerCapture;
      late bool innerCapture;
      runZoned(
        () {
          outerCapture = isAgentExecution;
          runZoned(
            () {
              innerCapture = isAgentExecution;
            },
          );
        },
        zoneValues: {agentExecutionZoneKey: true},
      );
      expect(outerCapture, isTrue);
      expect(innerCapture, isTrue);
    });
  });

  group('propagated notification helpers', () {
    test('propagatedNotification wraps tokens with the expected prefix', () {
      const inner = 'task-123';
      final wrapped = propagatedNotification(inner);

      expect(wrapped, '${propagatedNotificationPrefix}task-123');
      expect(wrapped.startsWith(propagatedNotificationPrefix), isTrue);
    });
  });
}
