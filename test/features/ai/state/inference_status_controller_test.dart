import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/utils/cache_extension.dart';

import 'inference_status_controller_test_helpers.dart';

void main() {
  late ProviderContainer container;
  final subscriptions = <void Function()>[];

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    // Cancel all subscriptions first
    for (final unsubscribe in subscriptions) {
      unsubscribe();
    }
    subscriptions.clear();
    container.dispose();
  });

  group('InferenceStatusController', () {
    const testId = 'test-id';
    // ignore: deprecated_member_use_from_same_package
    const testAiResponseType = AiResponseType.taskSummary;

    test('initial state is idle', () {
      final state = container.read(
        inferenceStatusControllerProvider((
          id: testId,
          aiResponseType: testAiResponseType,
        )),
      );
      expect(state, equals(InferenceStatus.idle));
    });

    test('setStatus updates the state correctly', () {
      final controller =
          container.read(
              inferenceStatusControllerProvider((
                id: testId,
                aiResponseType: testAiResponseType,
              )).notifier,
            )
            // Test setting to running
            ..setStatus(InferenceStatus.running);
      expect(
        container.read(
          inferenceStatusControllerProvider((
            id: testId,
            aiResponseType: testAiResponseType,
          )),
        ),
        equals(InferenceStatus.running),
      );

      // Test setting to error
      controller.setStatus(InferenceStatus.error);
      expect(
        container.read(
          inferenceStatusControllerProvider((
            id: testId,
            aiResponseType: testAiResponseType,
          )),
        ),
        equals(InferenceStatus.error),
      );

      // Test setting back to idle
      controller.setStatus(InferenceStatus.idle);
      expect(
        container.read(
          inferenceStatusControllerProvider((
            id: testId,
            aiResponseType: testAiResponseType,
          )),
        ),
        equals(InferenceStatus.idle),
      );
    });

    test('different instances maintain separate states', () {
      const testId2 = 'test-id-2';
      // ignore: deprecated_member_use_from_same_package
      const testAiResponseType2 = AiResponseType.taskSummary;

      final controller1 = container.read(
        inferenceStatusControllerProvider((
          id: testId,
          aiResponseType: testAiResponseType,
        )).notifier,
      );

      final controller2 = container.read(
        inferenceStatusControllerProvider((
          id: testId2,
          aiResponseType: testAiResponseType2,
        )).notifier,
      );

      // Set different states for each controller
      controller1.setStatus(InferenceStatus.running);
      controller2.setStatus(InferenceStatus.error);

      // Verify states are independent
      expect(
        container.read(
          inferenceStatusControllerProvider((
            id: testId,
            aiResponseType: testAiResponseType,
          )),
        ),
        equals(InferenceStatus.running),
      );

      expect(
        container.read(
          inferenceStatusControllerProvider((
            id: testId2,
            aiResponseType: testAiResponseType2,
          )),
        ),
        equals(InferenceStatus.error),
      );
    });

    test('state changes are properly notified', () {
      final states = <InferenceStatus>[];

      final unsubscribe = container.listen(
        inferenceStatusControllerProvider((
          id: testId,
          aiResponseType: testAiResponseType,
        )),
        (previous, next) => states.add(next),
        fireImmediately: true,
      );
      subscriptions.add(unsubscribe.close);

      container.read(
          inferenceStatusControllerProvider((
            id: testId,
            aiResponseType: testAiResponseType,
          )).notifier,
        )
        ..setStatus(InferenceStatus.running)
        ..setStatus(InferenceStatus.error)
        ..setStatus(InferenceStatus.idle);

      expect(
        states,
        equals([
          InferenceStatus.idle,
          InferenceStatus.running,
          InferenceStatus.error,
          InferenceStatus.idle,
        ]),
      );
    });

    group('counted runs', () {
      const key = (
        id: testId,
        aiResponseType: AiResponseType.audioTranscription,
      );

      test('a short run ending beside a long one keeps the status running', () {
        final status =
            container.read(inferenceStatusControllerProvider(key).notifier)
              ..begin() // long recording
              ..begin() // short recording
              ..end(InferenceStatus.idle); // short one finishes first
        expect(
          container.read(inferenceStatusControllerProvider(key)),
          InferenceStatus.running,
        );

        status.end(InferenceStatus.idle); // long one finishes
        expect(
          container.read(inferenceStatusControllerProvider(key)),
          InferenceStatus.idle,
        );
      });

      test('the last run to end sets its outcome', () {
        container.read(inferenceStatusControllerProvider(key).notifier)
          ..begin()
          ..begin()
          ..end(InferenceStatus.idle)
          ..end(InferenceStatus.error);
        expect(
          container.read(inferenceStatusControllerProvider(key)),
          InferenceStatus.error,
        );
      });

      test('an end without a begin still settles the status', () {
        container.read(inferenceStatusControllerProvider(key).notifier)
          ..setStatus(InferenceStatus.running)
          ..end(InferenceStatus.idle);
        expect(
          container.read(inferenceStatusControllerProvider(key)),
          InferenceStatus.idle,
        );
      });

      test('a run in flight outlives the cache with nobody watching', () {
        fakeAsync((async) {
          final fake = ProviderContainer();
          fake.read(inferenceStatusControllerProvider(key).notifier).begin();

          // Past the two-minute cache, with no listener at all.
          async
            ..elapse(inferenceStateCacheDuration * 3)
            ..flushMicrotasks();
          expect(
            fake.read(inferenceStatusControllerProvider(key)),
            InferenceStatus.running,
          );

          fake
              .read(inferenceStatusControllerProvider(key).notifier)
              .end(InferenceStatus.idle);
          expect(
            fake.read(inferenceStatusControllerProvider(key)),
            InferenceStatus.idle,
          );
          fake.dispose();
        });
      });
    });
  });

  group('InferenceRunningController', () {
    const testId = 'test-id';
    // ignore: deprecated_member_use_from_same_package
    const responseType1 = AiResponseType.taskSummary;
    // ignore: deprecated_member_use_from_same_package
    const responseType2 = AiResponseType.checklistUpdates;
    final responseTypes = {responseType1, responseType2};

    test('initial state is false when no inference is running', () {
      final state = container.read(
        inferenceRunningControllerProvider((
          id: testId,
          responseTypes: responseTypes,
        )),
      );
      expect(state, equals(false));
    });

    test('returns true when any inference is running', () {
      // Set the first inference type to running
      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType1,
            )).notifier,
          )
          .setStatus(InferenceStatus.running);

      // Check that the running controller returns true
      expect(
        container.read(
          inferenceRunningControllerProvider((
            id: testId,
            responseTypes: responseTypes,
          )),
        ),
        equals(true),
      );

      // Set both to idle
      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType1,
            )).notifier,
          )
          .setStatus(InferenceStatus.idle);

      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType2,
            )).notifier,
          )
          .setStatus(InferenceStatus.idle);

      // Check that the running controller returns false
      expect(
        container.read(
          inferenceRunningControllerProvider((
            id: testId,
            responseTypes: responseTypes,
          )),
        ),
        equals(false),
      );

      // Set the second inference type to running
      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType2,
            )).notifier,
          )
          .setStatus(InferenceStatus.running);

      // Check that the running controller returns true
      expect(
        container.read(
          inferenceRunningControllerProvider((
            id: testId,
            responseTypes: responseTypes,
          )),
        ),
        equals(true),
      );
    });

    test('responds to changes in inference status', () {
      final states = <bool>[];

      final unsubscribe = container.listen(
        inferenceRunningControllerProvider((
          id: testId,
          responseTypes: responseTypes,
        )),
        (previous, next) => states.add(next),
        fireImmediately: true,
      );
      subscriptions.add(unsubscribe.close);

      // Initially all inferences are idle
      expect(states, equals([false]));

      // Set first inference to running
      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType1,
            )).notifier,
          )
          .setStatus(InferenceStatus.running);

      // Allow the provider to update
      // Need to explicitly read the value to trigger the update
      container.read(
        inferenceRunningControllerProvider((
          id: testId,
          responseTypes: responseTypes,
        )),
      );

      expect(states, equals([false, true]));

      // Set second inference to running as well
      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType2,
            )).notifier,
          )
          .setStatus(InferenceStatus.running);

      // Need to explicitly read the value to trigger the update
      container.read(
        inferenceRunningControllerProvider((
          id: testId,
          responseTypes: responseTypes,
        )),
      );

      // Should still be true, but no new notification since the value didn't change
      expect(states, equals([false, true]));

      // Set first inference back to idle
      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType1,
            )).notifier,
          )
          .setStatus(InferenceStatus.idle);

      // Need to explicitly read the value to trigger the update
      container.read(
        inferenceRunningControllerProvider((
          id: testId,
          responseTypes: responseTypes,
        )),
      );

      // Should still be true because the second inference is still running
      expect(states, equals([false, true]));

      // Set second inference back to idle
      container
          .read(
            inferenceStatusControllerProvider((
              id: testId,
              aiResponseType: responseType2,
            )).notifier,
          )
          .setStatus(InferenceStatus.idle);

      // Need to explicitly read the value to trigger the update
      container.read(
        inferenceRunningControllerProvider((
          id: testId,
          responseTypes: responseTypes,
        )),
      );

      // Now should be false
      expect(states, equals([false, true, false]));
    });

    test('works with empty response types set', () {
      final emptyResponseTypes = <AiResponseType>{};

      final state = container.read(
        inferenceRunningControllerProvider((
          id: testId,
          responseTypes: emptyResponseTypes,
        )),
      );

      expect(state, equals(false));
    });

    glados.Glados(
      glados.any.inferenceScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test('matches generated multi-response running semantics', (scenario) {
      final generatedContainer = ProviderContainer();
      final expectedById = <String, Map<AiResponseType, InferenceStatus>>{};
      final watchedId = generatedInferenceId(
        GeneratedInferenceIdSlot.primary,
      );
      final watchedResponseTypes = scenario.responseTypes;

      try {
        for (final operation in scenario.operations) {
          generatedContainer
              .read(
                inferenceStatusControllerProvider((
                  id: operation.id,
                  aiResponseType: operation.responseType,
                )).notifier,
              )
              .setStatus(operation.status);

          expectedById.putIfAbsent(
            operation.id,
            () => <AiResponseType, InferenceStatus>{},
          )[operation.responseType] = operation.status;

          final expectedRunning = watchedResponseTypes.any((responseType) {
            final status =
                expectedById[watchedId]?[responseType] ?? InferenceStatus.idle;
            return status == InferenceStatus.running;
          });

          expect(
            generatedContainer.read(
              inferenceRunningControllerProvider((
                id: watchedId,
                responseTypes: watchedResponseTypes,
              )),
            ),
            expectedRunning,
            reason: '$scenario after $operation',
          );
          expect(
            generatedContainer.read(
              inferenceStatusControllerProvider((
                id: operation.id,
                aiResponseType: operation.responseType,
              )),
            ),
            operation.status,
            reason: '$scenario after $operation',
          );
        }

        if (scenario.operations.isEmpty) {
          expect(
            generatedContainer.read(
              inferenceRunningControllerProvider((
                id: watchedId,
                responseTypes: watchedResponseTypes,
              )),
            ),
            isFalse,
            reason: '$scenario has no status updates',
          );
        }
      } finally {
        generatedContainer.dispose();
      }
    }, tags: 'glados');
  });
}
