import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/checklist/services/correction_capture_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';

void main() {
  late CorrectionCaptureService service;
  late MockCategoryRepository mockCategoryRepository;
  late MockDomainLogger mockLogger;

  final testCategory = CategoryDefinition(
    id: 'category-1',
    name: 'Test Category',
    createdAt: DateTime(2025),
    updatedAt: DateTime(2025),
    vectorClock: null,
    private: false,
    active: true,
    color: '#FF0000',
    correctionExamples: [],
  );

  final categoryWithExamples = testCategory.copyWith(
    id: 'category-2',
    correctionExamples: [
      ChecklistCorrectionExample(
        before: 'existing before',
        after: 'existing after',
        capturedAt: DateTime(2025),
      ),
    ],
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    mockCategoryRepository = MockCategoryRepository();
    mockLogger = MockDomainLogger();
    service = CorrectionCaptureService(
      categoryRepository: mockCategoryRepository,
      domainLogger: mockLogger,
    );
  });

  // Keep the auto-disposed notifier alive as the undo listener does.
  ProviderContainer makeRepoContainer() {
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        categoryRepositoryProvider.overrideWithValue(mockCategoryRepository),
        domainLoggerProvider.overrideWithValue(mockLogger),
      ]),
    );
    addTearDown(container.dispose);
    container.listen(correctionCaptureProvider, (_, _) {});
    return container;
  }

  PendingCorrection pendingCorrection() => PendingCorrection(
    before: 'test flight',
    after: 'TestFlight',
    createdAt: DateTime(2025, 1, 15, 10),
  );

  const tick = Duration(milliseconds: 1);

  group('CorrectionCaptureService', () {
    group('captureCorrection', () {
      test('returns noCategory when categoryId is null', () async {
        final result = await service.captureCorrection(
          categoryId: null,
          beforeText: 'before',
          afterText: 'after',
        );

        expect(result, equals(CorrectionCaptureResult.noCategory));
        verifyNever(() => mockCategoryRepository.getCategoryById(any()));
      });

      test(
        'returns noChange when texts are identical after normalization',
        () async {
          final result = await service.captureCorrection(
            categoryId: 'category-1',
            beforeText: '  hello  world  ',
            afterText: 'hello world',
          );

          expect(result, equals(CorrectionCaptureResult.noChange));
          verifyNever(() => mockCategoryRepository.getCategoryById(any()));
        },
      );

      test(
        'returns trivialChange for case-only changes on short texts',
        () async {
          final result = await service.captureCorrection(
            categoryId: 'category-1',
            beforeText: 'AB',
            afterText: 'ab',
          );

          expect(result, equals(CorrectionCaptureResult.trivialChange));
          verifyNever(() => mockCategoryRepository.getCategoryById(any()));
        },
      );

      test('returns categoryNotFound when category does not exist', () async {
        when(
          () => mockCategoryRepository.getCategoryById('category-1'),
        ).thenAnswer((_) async => null);

        final result = await service.captureCorrection(
          categoryId: 'category-1',
          beforeText: 'before text',
          afterText: 'after text',
        );

        expect(result, equals(CorrectionCaptureResult.categoryNotFound));
      });

      test('a normalized duplicate leaves the current edit and its deadline intact', () {
        fakeAsync((async) {
          when(
            () =>
                mockCategoryRepository.getCategoryById(categoryWithExamples.id),
          ).thenAnswer((_) async => categoryWithExamples);
          when(
            () => mockCategoryRepository.updateCategory(any()),
          ).thenAnswer((_) async => categoryWithExamples);

          final container = makeRepoContainer();
          final capture = container.read(correctionCaptureServiceProvider);
          final events = <PendingCorrection?>[];
          container.listen(
            correctionCaptureProvider,
            (_, next) => events.add(next),
          );
          final results = <CorrectionCaptureResult>[];

          capture
              .captureCorrection(
                categoryId: categoryWithExamples.id,
                beforeText: '  test   flight ',
                afterText: ' TestFlight ',
              )
              .then(results.add);
          async.elapse(kCorrectionSaveDelay - tick);
          expect(events.single!.before, 'test flight');
          expect(events.single!.after, 'TestFlight');

          capture
              .captureCorrection(
                categoryId: categoryWithExamples.id,
                beforeText: ' existing   before ',
                afterText: ' existing   after ',
              )
              .then(results.add);
          async.flushMicrotasks();
          expect(results, [
            CorrectionCaptureResult.pending,
            CorrectionCaptureResult.duplicate,
          ]);
          expect(events, hasLength(1));
          verifyNever(() => mockCategoryRepository.updateCategory(any()));

          async.elapse(tick);
          expect(events, [isA<PendingCorrection>(), isNull]);
          final saved =
              verify(
                    () => mockCategoryRepository.updateCategory(captureAny()),
                  ).captured.single
                  as CategoryDefinition;
          expect(saved.id, categoryWithExamples.id);
          expect(saved.correctionExamples!.last.after, 'TestFlight');
        });
      });

      test('does not set pending when no notifier provided', () {
        fakeAsync((async) {
          when(
            () => mockCategoryRepository.getCategoryById('category-1'),
          ).thenAnswer((_) async => testCategory);

          // Service without notifier (created manually in setUp).
          CorrectionCaptureResult? result;
          service
              .captureCorrection(
                categoryId: 'category-1',
                beforeText: 'test flight',
                afterText: 'TestFlight',
              )
              .then((r) => result = r);
          async.flushMicrotasks();

          // Still classified as pending — the correction is valid; the only
          // side effect (notifier.setPending) is simply skipped because there
          // is no notifier.
          expect(result, equals(CorrectionCaptureResult.pending));

          // Invariant: with no notifier, NO save timer is ever started, so
          // elapsing well past the save delay must not reach the repository.
          async
            ..elapse(kCorrectionSaveDelay + const Duration(seconds: 1))
            ..flushMicrotasks();
          verifyNever(() => mockCategoryRepository.updateCategory(any()));
        });
      });

      for (final (before, after) in [('ios', 'iOS'), ('AB', 'AC')]) {
        test('keeps a meaningful short edit from $before to $after', () async {
          when(
            () => mockCategoryRepository.getCategoryById(testCategory.id),
          ).thenAnswer((_) async => testCategory);

          final result = await service.captureCorrection(
            categoryId: testCategory.id,
            beforeText: before,
            afterText: after,
          );

          expect(result, CorrectionCaptureResult.pending);
        });
      }
    });
  });

  group('PendingCorrection', () {
    test('identical edits remain distinct when tracked together', () {
      final first = pendingCorrection();
      final second = pendingCorrection();
      final edits = {first, second};

      expect(first.id, isNot(second.id));
      expect(edits, hasLength(2));
      expect(edits.remove(first), isTrue);
      expect(edits.single, same(second));
    });

    test('remainingTime returns the exact remaining duration', () {
      // Pin the wall clock 2 s after creation so the 5 s save delay leaves
      // exactly 3 s — deterministic, no real-clock variance
      // (fake-time policy).
      final createdAt = DateTime(2025, 1, 1, 12);
      final pending = PendingCorrection(
        before: 'before',
        after: 'after',
        createdAt: createdAt,
      );

      final remaining = withClock(
        Clock.fixed(DateTime(2025, 1, 1, 12, 0, 2)),
        () => pending.remainingTime,
      );
      expect(remaining, equals(const Duration(seconds: 3)));
    });

    test('remainingTime returns zero when expired', () {
      // Pin the wall clock 10 s after creation — past the 5 s save delay.
      final createdAt = DateTime(2025, 1, 1, 12);
      final pending = PendingCorrection(
        before: 'before',
        after: 'after',
        createdAt: createdAt,
      );

      final remaining = withClock(
        Clock.fixed(DateTime(2025, 1, 1, 12, 0, 10)),
        () => pending.remainingTime,
      );
      expect(remaining, equals(Duration.zero));
    });
  });

  group('CorrectionCaptureNotifier', () {
    test('undo just before the deadline cancels the save exactly once', () {
      fakeAsync((async) {
        final container = makeRepoContainer();
        final notifier = container.read(correctionCaptureProvider.notifier);
        final pending = pendingCorrection();
        var saves = 0;

        expect(container.read(correctionCaptureProvider), isNull);
        expect(notifier.cancel(), isFalse);
        notifier.setPending(
          pending: pending,
          onSave: () async {
            saves++;
          },
        );
        async.elapse(kCorrectionSaveDelay - tick);
        expect(container.read(correctionCaptureProvider), same(pending));
        expect(notifier.cancel(), isTrue);
        expect(container.read(correctionCaptureProvider), isNull);
        expect(notifier.cancel(), isFalse);

        async.elapse(kCorrectionSaveDelay);
        expect(saves, 0);
      });
    });

    test('disposal releases the active timer and prevents saving', () {
      fakeAsync((async) {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        var saves = 0;
        try {
          container.listen(correctionCaptureProvider, (_, _) {});
          container
              .read(correctionCaptureProvider.notifier)
              .setPending(
                pending: pendingCorrection(),
                onSave: () async {
                  saves++;
                },
              );
          async.elapse(kCorrectionSaveDelay - tick);
          expect(async.nonPeriodicTimerCount, 1);
        } finally {
          container.dispose();
        }
        expect(async.nonPeriodicTimerCount, 0);
        async.elapse(kCorrectionSaveDelay);
        expect(saves, 0);
      });
    });

    test('rescheduling the same edit gives it a fresh undo window', () {
      fakeAsync((async) {
        final container = makeRepoContainer();
        final notifier = container.read(correctionCaptureProvider.notifier);
        final pending = pendingCorrection();
        final saves = <String>[];

        // Reusing the edit means the state equality check alone cannot
        // suppress a stale timer. Only the replacement callback may run.
        notifier.setPending(
          pending: pending,
          onSave: () async => saves.add('original'),
        );
        async.elapse(kCorrectionSaveDelay - tick);
        notifier.setPending(
          pending: pending,
          onSave: () async => saves.add('replacement'),
        );
        async.elapse(kCorrectionSaveDelay - tick);
        expect(saves, isEmpty);
        expect(container.read(correctionCaptureProvider), same(pending));

        async.elapse(tick);
        expect(saves, ['replacement']);
        expect(container.read(correctionCaptureProvider), isNull);
      });
    });
  });

  group('correctionCaptureServiceProvider', () {
    test('wires the overridden category repository into the service', () async {
      final repo = MockCategoryRepository();
      when(() => repo.getCategoryById('missing')).thenAnswer((_) async => null);

      final container = ProviderContainer(
        overrides: withServiceOverrides([
          categoryRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      addTearDown(container.dispose);

      final service = container.read(correctionCaptureServiceProvider);

      // The capture call must route through the injected repository — the
      // null lookup result surfaces as categoryNotFound.
      final result = await service.captureCorrection(
        categoryId: 'missing',
        beforeText: 'test flight',
        afterText: 'TestFlight',
      );
      expect(result, CorrectionCaptureResult.categoryNotFound);
      verify(() => repo.getCategoryById('missing')).called(1);
    });
  });

  group('CorrectionCaptureNotifier – timer fires and clears state', () {
    test('keeps the edit pending until the save finishes', () {
      fakeAsync((async) {
        final container = makeRepoContainer();
        final pending = pendingCorrection();
        final save = Completer<void>();
        var attempts = 0;
        container
            .read(correctionCaptureProvider.notifier)
            .setPending(
              pending: pending,
              onSave: () {
                attempts++;
                return save.future;
              },
            );

        async.elapse(kCorrectionSaveDelay - tick);
        expect(attempts, 0);
        async.elapse(tick);
        expect(attempts, 1);
        expect(container.read(correctionCaptureProvider), same(pending));

        save.complete();
        async.flushMicrotasks();
        expect(container.read(correctionCaptureProvider), isNull);
        async.elapse(kCorrectionSaveDelay);
        expect(attempts, 1);
      });
    });

    test('logs the callback failure and clears the pending edit', () {
      fakeAsync((async) {
        final container = makeRepoContainer();
        final failure = Exception('save failed');
        final pending = pendingCorrection();
        container
            .read(correctionCaptureProvider.notifier)
            .setPending(
              pending: pending,
              onSave: () async => throw failure,
            );
        expect(container.read(correctionCaptureProvider), same(pending));

        async.elapse(kCorrectionSaveDelay);
        expect(container.read(correctionCaptureProvider), isNull);
        verify(
          () => mockLogger.error(
            LogDomain.tasks,
            failure,
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'CorrectionCaptureService',
            message: 'Correction capture: timer callback failed',
          ),
        ).called(1);
      });
    });
  });

  group('delayed persistence', () {
    final start = DateTime(2026, 2, 3, 14, 30);
    late CategoryDefinition? currentCategory;

    setUp(() {
      currentCategory = testCategory;
      when(
        () => mockCategoryRepository.getCategoryById(testCategory.id),
      ).thenAnswer((_) async => currentCategory);
      when(
        () => mockCategoryRepository.updateCategory(any()),
      ).thenAnswer(
        (call) async => call.positionalArguments.single as CategoryDefinition,
      );
    });

    ProviderContainer startCapture(FakeAsync async) {
      final container = makeRepoContainer();
      container
          .read(correctionCaptureServiceProvider)
          .captureCorrection(
            categoryId: testCategory.id,
            beforeText: '  test   flight ',
            afterText: ' TestFlight  ',
          );
      async.flushMicrotasks();
      final pending = container.read(correctionCaptureProvider)!;
      expect(pending.before, 'test flight');
      expect(pending.after, 'TestFlight');
      expect(pending.createdAt, start);
      verify(() => mockCategoryRepository.getCategoryById(testCategory.id))
          .called(1);
      verifyNever(() => mockCategoryRepository.updateCategory(any()));
      return container;
    }

    CategoryDefinition savedCategory() =>
        verify(
              () => mockCategoryRepository.updateCategory(captureAny()),
            ).captured.single
            as CategoryDefinition;

    test('saves the normalized pair once at the deadline', () {
      fakeAsync((async) {
        final container = startCapture(async);
        async.elapse(kCorrectionSaveDelay - tick);
        expect(container.read(correctionCaptureProvider)!.remainingTime, tick);
        verifyNever(() => mockCategoryRepository.updateCategory(any()));

        async.elapse(tick);
        expect(container.read(correctionCaptureProvider), isNull);
        expect(
          savedCategory(),
          testCategory.copyWith(
            correctionExamples: [
              ChecklistCorrectionExample(
                before: 'test flight',
                after: 'TestFlight',
                capturedAt: start.add(kCorrectionSaveDelay),
              ),
            ],
          ),
        );
        async.elapse(kCorrectionSaveDelay);
        verifyNever(() => mockCategoryRepository.updateCategory(any()));
      }, initialTime: start);
    });

    for (final (reason, latest) in [
      ('category not found', null),
      (
        'duplicate',
        testCategory.copyWith(
          correctionExamples: [
            ChecklistCorrectionExample(
              before: 'test flight',
              after: 'TestFlight',
              capturedAt: start,
            ),
          ],
        ),
      ),
    ]) {
      test('rechecks the category and aborts the save on $reason', () {
        fakeAsync((async) {
          final container = startCapture(async);
          currentCategory = latest;
          async.elapse(kCorrectionSaveDelay);

          verify(() => mockCategoryRepository.getCategoryById(testCategory.id))
              .called(1);
          verify(
            () => mockLogger.log(
              LogDomain.tasks,
              'Correction capture: save aborted ($reason)',
              subDomain: 'CorrectionCaptureService',
            ),
          ).called(1);
          verifyNever(() => mockCategoryRepository.updateCategory(any()));
          expect(container.read(correctionCaptureProvider), isNull);
        }, initialTime: start);
      });
    }

    test('reports a rejected write without reporting a successful save', () {
      fakeAsync((async) {
        final write = Completer<CategoryDefinition>();
        final failure = Exception('DB write failed');
        when(
          () => mockCategoryRepository.updateCategory(any()),
        ).thenAnswer((_) => write.future);

        final container = startCapture(async);
        async.elapse(kCorrectionSaveDelay);
        verify(() => mockCategoryRepository.updateCategory(any())).called(1);
        expect(container.read(correctionCaptureProvider), isNotNull);

        write.completeError(failure);
        async.flushMicrotasks();
        expect(container.read(correctionCaptureProvider), isNull);
        verify(
          () => mockLogger.error(
            LogDomain.tasks,
            failure,
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'CorrectionCaptureService',
            message: 'Correction capture: save failed',
          ),
        ).called(1);
        verifyNever(
          () => mockLogger.log(
            LogDomain.tasks,
            'Correction capture: saved to category ${testCategory.id}',
            subDomain: 'CorrectionCaptureService',
          ),
        );
      }, initialTime: start);
    });

    test('preserves a concurrent rename and partially matching examples', () {
      fakeAsync((async) {
        startCapture(async);
        final latest = testCategory.copyWith(
          name: 'Renamed during undo',
          correctionExamples: const [
            ChecklistCorrectionExample(
              before: 'test flight',
              after: 'Test flight',
            ),
            ChecklistCorrectionExample(
              before: 'testflight',
              after: 'TestFlight',
            ),
          ],
        );
        currentCategory = latest;
        async.elapse(kCorrectionSaveDelay);

        expect(
          savedCategory(),
          latest.copyWith(
            correctionExamples: [
              ...latest.correctionExamples!,
              ChecklistCorrectionExample(
                before: 'test flight',
                after: 'TestFlight',
                capturedAt: start.add(kCorrectionSaveDelay),
              ),
            ],
          ),
        );
      }, initialTime: start);
    });

    test('a later edit replaces the first and gets its own deadline', () {
      fakeAsync((async) {
        final container = startCapture(async);
        async.elapse(kCorrectionSaveDelay - tick);
        container
            .read(correctionCaptureServiceProvider)
            .captureCorrection(
              categoryId: testCategory.id,
              beforeText: 'second before',
              afterText: 'second after',
            );
        async.flushMicrotasks();
        final second = container.read(correctionCaptureProvider)!;
        expect(second.before, 'second before');
        expect(second.after, 'second after');

        async.elapse(kCorrectionSaveDelay - tick);
        expect(container.read(correctionCaptureProvider), same(second));
        verifyNever(() => mockCategoryRepository.updateCategory(any()));

        async.elapse(tick);
        expect(container.read(correctionCaptureProvider), isNull);
        final saved = savedCategory();
        expect(saved.correctionExamples!.single.before, 'second before');
        expect(saved.correctionExamples!.single.after, 'second after');
      }, initialTime: start);
    });
  });

  glados.Glados<String>(
    glados.any.letterOrDigits,
    glados.ExploreConfig(numRuns: 120),
  ).test('only a complete, ordered pair is a duplicate', (seed) {
    final before = 'abc$seed';
    final after = 'xyz$seed';
    final category = testCategory.copyWith(
      correctionExamples: [
        ChecklistCorrectionExample(before: before, after: after),
      ],
    );
    when(
      () => mockCategoryRepository.getCategoryById(category.id),
    ).thenAnswer((_) async => category);

    // Keep the property synchronous so Glados can replay a failing input.
    fakeAsync((async) {
      for (final (from, to, expected) in [
        (before, after, CorrectionCaptureResult.duplicate),
        (after, before, CorrectionCaptureResult.pending),
        (before, 'other$seed', CorrectionCaptureResult.pending),
        ('other$seed', after, CorrectionCaptureResult.pending),
      ]) {
        CorrectionCaptureResult? actual;
        service
            .captureCorrection(
              categoryId: category.id,
              beforeText: from,
              afterText: to,
            )
            .then((result) => actual = result);
        async.flushMicrotasks();
        expect(
          actual,
          expected,
          reason: 'stored "$before" → "$after", edited "$from" → "$to"',
        );
      }
      verifyNever(() => mockCategoryRepository.updateCategory(any()));
    });
  }, tags: 'glados');
}
