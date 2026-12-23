import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_week_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';

const _agentId = 'daily_os_planner';

/// Wednesday 2026-06-10, 08:30 local.
final _now = DateTime(2026, 6, 10, 8, 30);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentRepository repository;
  late MockJournalDb journalDb;
  late MockAgentSyncService syncService;
  late MockDomainLogger domainLogger;
  late List<AgentDomainEntity> upserted;
  late List<String> changedIds;
  late DayAgentWeekContextService service;

  late MockDayRecapKeeper recaps;

  setUp(() {
    repository = MockAgentRepository();
    journalDb = MockJournalDb();
    syncService = MockAgentSyncService();
    domainLogger = MockDomainLogger();
    recaps = MockDayRecapKeeper();
    upserted = [];
    changedIds = [];

    when(
      () => domainLogger.error(
        any(),
        any(),
        message: any(named: 'message'),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenReturn(null);
    when(() => repository.getEntitiesByIds(any())).thenAnswer(
      (_) async => const <String, AgentDomainEntity>{},
    );
    when(() => repository.getEntitiesByIdsIncludingDeleted(any())).thenAnswer(
      (_) async => const <String, AgentDomainEntity>{},
    );
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(
      () => repository.getAttentionClaimsForWindow(
        start: any(named: 'start'),
        end: any(named: 'end'),
      ),
    ).thenAnswer((_) async => const []);
    when(
      () => journalDb.sortedCalendarEntries(
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => const <JournalEntity>[]);
    when(() => journalDb.basicLinksForEntryIds(any())).thenAnswer(
      (_) async => const [],
    );
    when(
      () => journalDb.typedLinksForTaskIds(any(), types: any(named: 'types')),
    ).thenAnswer((_) async => const []);
    when(() => journalDb.getConfigFlag(any())).thenAnswer((_) async => false);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserted.add(invocation.positionalArguments.single as AgentDomainEntity);
    });

    service = DayAgentWeekContextService(
      agentRepository: repository,
      journalDb: journalDb,
      syncService: syncService,
      domainLogger: domainLogger,
      onPersistedStateChanged: changedIds.add,
      recapKeeper: recaps,
      categoryNameResolver: (id) => id,
    );
  });

  Future<T> withNow<T>(Future<T> Function() body, {DateTime? now}) =>
      withClock(Clock.fixed(now ?? _now), body);

  group('buildForDay', () {
    test('fetches all 21 deterministic ids in ONE chunked call', () async {
      await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      final captured = verify(
        () => repository.getEntitiesByIds(captureAny()),
      ).captured;
      expect(captured, hasLength(1), reason: 'exactly one batched call');
      final ids = (captured.single as Iterable<String>).toSet();
      expect(ids, hasLength(21));
      // 13 plans: lookback Jun 3..10 + lookahead Jun 11..15.
      for (var d = 3; d <= 15; d++) {
        expect(
          ids,
          contains('day_agent_plan:dayplan-2026-06-${d < 10 ? '0$d' : d}'),
        );
      }
      // 8 summaries: lookback only.
      for (var d = 3; d <= 10; d++) {
        final day = 'dayplan-2026-06-${d < 10 ? '0$d' : d}';
        expect(ids, contains('day_agent_summary:$day'));
      }
    });

    test('queries claims for [today, today+5)', () async {
      await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      verify(
        () => repository.getAttentionClaimsForWindow(
          start: DateTime(2026, 6, 10),
          end: DateTime(2026, 6, 15),
        ),
      ).called(1);
    });

    test('recorded range spans lookback start to END OF today', () async {
      await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      verify(
        () => journalDb.sortedCalendarEntries(
          rangeStart: DateTime(2026, 6, 3),
          // End-of-day, NOT clock.now() (08:30): the containment query would
          // drop entries finishing later today.
          rangeEnd: DateTime(2026, 6, 11),
        ),
      ).called(1);
    });

    test('a tomorrow plan date caps the recorded range at today', () async {
      await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 11),
        ),
      );

      verify(
        () => journalDb.sortedCalendarEntries(
          rangeStart: DateTime(2026, 6, 4),
          rangeEnd: DateTime(2026, 6, 11),
        ),
      ).called(1);
    });

    test(
      'a yesterday plan date ends the recorded range at its own day end',
      () async {
        await withNow(
          () => service.buildForDay(
            planDate: DateTime(2026, 6, 9),
          ),
        );

        verify(
          () => journalDb.sortedCalendarEntries(
            rangeStart: DateTime(2026, 6, 2),
            rangeEnd: DateTime(2026, 6, 10),
          ),
        ).called(1);
      },
    );

    test('renders sections from fetched plans, summaries, and spans', () async {
      final jun9Plan = makeTestDayPlan(
        agentId: _agentId,
        dayId: 'dayplan-2026-06-09',
        planDate: DateTime(2026, 6, 9),
      );
      final jun9Summary = makeTestDaySummary(
        dayId: 'dayplan-2026-06-09',
        agentId: _agentId,
        text: 'a contemporaneous note',
      );
      when(() => repository.getEntitiesByIds(any())).thenAnswer(
        (_) async => {
          jun9Plan.id: jun9Plan,
          jun9Summary.id: jun9Summary,
        },
      );

      final ctx = await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      expect(ctx, isNotNull);
      expect(ctx!.recentDays, contains('Tue Jun 9 — draft plan.'));
      expect(
        ctx.recentDays,
        contains('Agent note: a contemporaneous note'),
      );
    });

    test("filters out other agents' and deleted entities", () async {
      final foreignPlan = makeTestDayPlan(
        agentId: 'someone-else',
        dayId: 'dayplan-2026-06-09',
        planDate: DateTime(2026, 6, 9),
      );
      final deletedSummary = makeTestDaySummary(
        dayId: 'dayplan-2026-06-08',
        agentId: _agentId,
        deletedAt: DateTime(2026, 6, 9),
      );
      when(() => repository.getEntitiesByIds(any())).thenAnswer(
        (_) async => {
          foreignPlan.id: foreignPlan,
          deletedSummary.id: deletedSummary,
        },
      );

      final ctx = await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      // Nothing usable survives the filters → cold start.
      expect(ctx, isNotNull);
      expect(ctx!.recentDays, isNull);
      expect(ctx.weekAhead, isNull);
    });

    test(
      'accepts plans and summaries written by sibling per-day agents '
      '(ADR 0032 ownership spans the cutover)',
      () async {
        final perDayPlan = makeTestDayPlan(
          agentId: perDayAgentId('dayplan-2026-06-09'),
          dayId: 'dayplan-2026-06-09',
          planDate: DateTime(2026, 6, 9),
        );
        final perDaySummary = makeTestDaySummary(
          dayId: 'dayplan-2026-06-08',
          agentId: perDayAgentId('dayplan-2026-06-08'),
          text: 'written by the day agent',
        );
        when(() => repository.getEntitiesByIds(any())).thenAnswer(
          (_) async => {
            perDayPlan.id: perDayPlan,
            perDaySummary.id: perDaySummary,
          },
        );

        final ctx = await withNow(
          () => service.buildForDay(
            planDate: DateTime(2026, 6, 10),
          ),
        );

        expect(ctx, isNotNull);
        expect(ctx!.recentDays, contains('Tue Jun 9 — draft plan.'));
        expect(
          ctx.recentDays,
          contains('Agent note: written by the day agent'),
        );
      },
    );

    test('resolves recorded spans through links to tasks', () async {
      final day = DateTime(2026, 6, 9);
      final entry = JournalEntity.journalEntry(
        meta: Metadata(
          id: 'entry-1',
          createdAt: day,
          updatedAt: day,
          dateFrom: day.add(const Duration(hours: 9)),
          dateTo: day.add(const Duration(hours: 10, minutes: 30)),
        ),
      );
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [entry]);

      final ctx = await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      expect(ctx!.recentDays, contains('Uncategorized: 1.5h recorded.'));
      verify(() => journalDb.basicLinksForEntryIds({'entry-1'})).called(1);
    });

    test('resolves a linked task through the journal link graph', () async {
      final day = DateTime(2026, 6, 9);
      final entry = JournalEntity.journalEntry(
        meta: Metadata(
          id: 'entry-1',
          createdAt: day,
          updatedAt: day,
          dateFrom: day.add(const Duration(hours: 9)),
          dateTo: day.add(const Duration(hours: 11)),
        ),
      );
      final task = JournalEntity.task(
        meta: Metadata(
          id: 'task-1',
          createdAt: day,
          updatedAt: day,
          dateFrom: day,
          dateTo: day,
          categoryId: 'cat-work',
        ),
        data: TaskData(
          status: TaskStatus.open(
            id: 'task-1-status',
            createdAt: day,
            utcOffset: 0,
          ),
          dateFrom: day,
          dateTo: day,
          statusHistory: const [],
          title: 'Linked task',
        ),
      );
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [entry]);
      when(() => journalDb.basicLinksForEntryIds({'entry-1'})).thenAnswer(
        (_) async => [
          EntryLink.basic(
            id: 'link-1',
            fromId: 'task-1',
            toId: 'entry-1',
            createdAt: day,
            updatedAt: day,
            vectorClock: null,
          ),
        ],
      );
      when(
        () => journalDb.getJournalEntitiesForIdsUnordered({'task-1'}),
      ).thenAnswer((_) async => [task]);

      final ctx = await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      // The span inherits the linked task's category.
      expect(ctx!.recentDays, contains('cat-work: 2h recorded.'));
    });

    // An event with a span is the user's own account of where an evening
    // went, so it feeds the lookback — but only while the Events feature is
    // on, because with it off events are hidden everywhere.
    JournalEvent dinnerOn(DateTime day) => JournalEntity.event(
      meta: Metadata(
        id: 'evt-1',
        createdAt: day,
        updatedAt: day,
        dateFrom: day.add(const Duration(hours: 18)),
        dateTo: day.add(const Duration(hours: 21)),
        categoryId: 'cat-social',
      ),
      data: const EventData(
        title: 'Dinner with a friend',
        stars: 0,
        status: EventStatus.planned,
      ),
    ) as JournalEvent;

    test('an event counts toward the recorded lookback while the Events '
        'feature is on', () async {
      when(
        () => journalDb.getConfigFlag(enableEventsFlag),
      ).thenAnswer((_) async => true);
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [dinnerOn(DateTime(2026, 6, 9))]);

      final ctx = await withNow(
        () => service.buildForDay(planDate: DateTime(2026, 6, 10)),
      );

      expect(ctx!.recentDays, contains('cat-social: 3h recorded.'));
    });

    test('events stay out of the recorded lookback while the Events feature '
        'is off', () async {
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [dinnerOn(DateTime(2026, 6, 9))]);

      final ctx = await withNow(
        () => service.buildForDay(planDate: DateTime(2026, 6, 10)),
      );

      expect(ctx?.recentDays ?? '', isNot(contains('cat-social')));
      verify(() => journalDb.getConfigFlag(enableEventsFlag)).called(1);
    });

    test('an explicitly passed now drives day classification end-to-end '
        '(no ambient clock)', () async {
      final day = DateTime(2026, 6, 10);
      final entry = JournalEntity.journalEntry(
        meta: Metadata(
          id: 'entry-now',
          createdAt: day,
          updatedAt: day,
          dateFrom: day.add(const Duration(hours: 7)),
          dateTo: day.add(const Duration(hours: 8)),
        ),
      );
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [entry]);

      // Deliberately NO withClock: the passed `now` must drive both the
      // window arithmetic and the rendered day classification.
      final ctx = await service.buildForDay(
        planDate: DateTime(2026, 6, 10),
        now: DateTime(2026, 6, 10, 8, 30),
      );

      expect(
        ctx!.recentDays,
        contains(
          'Wed Jun 10 (today so far) — no plan. '
          'Uncategorized: 1h recorded.',
        ),
      );
      verify(
        () => journalDb.sortedCalendarEntries(
          rangeStart: DateTime(2026, 6, 3),
          rangeEnd: DateTime(2026, 6, 11),
        ),
      ).called(1);
    });

    test('fail-soft: a load error logs and returns null', () async {
      when(
        () => repository.getEntitiesByIds(any()),
      ).thenThrow(StateError('db unavailable'));

      final ctx = await withNow(
        () => service.buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      expect(ctx, isNull);
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'failed to build week context',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });
  });

  group('category name resolution (default getIt path)', () {
    DayAgentWeekContextService serviceWithoutResolver() =>
        DayAgentWeekContextService(
          agentRepository: repository,
          journalDb: journalDb,
          syncService: syncService,
          domainLogger: domainLogger,
        );

    JournalEntity entryAt({required String categoryId}) {
      final day = DateTime(2026, 6, 9);
      return JournalEntity.journalEntry(
        meta: Metadata(
          id: 'entry-1',
          createdAt: day,
          updatedAt: day,
          dateFrom: day.add(const Duration(hours: 9)),
          dateTo: day.add(const Duration(hours: 10)),
          categoryId: categoryId,
        ),
      );
    }

    test('resolves names through a registered EntitiesCacheService', () async {
      await setUpTestGetIt(
        additionalSetup: () {
          final cache = MockEntitiesCacheService();
          when(() => cache.getCategoryById('cat-work')).thenReturn(
            CategoryDefinition(
              id: 'cat-work',
              createdAt: DateTime(2026, 6),
              updatedAt: DateTime(2026, 6),
              name: 'Work',
              vectorClock: null,
              private: false,
              active: true,
            ),
          );
          getIt.registerSingleton<EntitiesCacheService>(cache);
        },
      );
      addTearDown(tearDownTestGetIt);
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [entryAt(categoryId: 'cat-work')]);

      final ctx = await withNow(
        () => serviceWithoutResolver().buildForDay(
          planDate: DateTime(2026, 6, 10),
        ),
      );

      expect(ctx!.recentDays, contains('Work: 1h recorded.'));
    });

    test(
      'falls back to the raw id when no cache service is registered',
      () async {
        // The shared helper resets GetIt and registers the core mocks —
        // deliberately WITHOUT an EntitiesCacheService.
        await setUpTestGetIt();
        addTearDown(tearDownTestGetIt);
        when(
          () => journalDb.sortedCalendarEntries(
            rangeStart: any(named: 'rangeStart'),
            rangeEnd: any(named: 'rangeEnd'),
          ),
        ).thenAnswer((_) async => [entryAt(categoryId: 'cat-unknown')]);

        final ctx = await withNow(
          () => serviceWithoutResolver().buildForDay(
            planDate: DateTime(2026, 6, 10),
          ),
        );

        expect(ctx!.recentDays, contains('cat-unknown: 1h recorded.'));
      },
    );
  });

  group('executeTool — write_day_summary window enforcement', () {
    Future<({bool success, String output})> write({
      required String dayId,
      String text = 'A solid day overall.',
      DateTime? now,
      Map<String, Object?> more = const {},
    }) async {
      final result = await withNow(
        () => service.executeTool(
          agentId: _agentId,
          toolName: DayAgentToolNames.writeDaySummary,
          args: {'dayId': dayId, 'text': text, ...more},
        ),
        now: now,
      );
      return (success: result.success, output: result.output);
    }

    group('and the audio of what was said', () {
      Future<List<Object?>> asked({
        required String dayId,
        Map<String, Object?> more = const {},
      }) async {
        expect((await write(dayId: dayId, more: more)).success, isTrue);
        return verify(
          () => recaps.keep(
            agentId: _agentId,
            dayId: dayId,
            day: captureAny(named: 'day'),
            isRecap: captureAny(named: 'isRecap'),
            bestMoment: captureAny(named: 'bestMoment'),
          ),
        ).captured;
      }

      test('is kept with the day the owner told about, today or '
          'yesterday', () async {
        expect(
          await asked(
            dayId: 'dayplan-2026-06-10',
            more: {'toldByUser': true, 'bestMoment': 'The ice held.'},
          ),
          [DateTime(2026, 6, 10), true, 'The ice held.'],
        );
        expect(
          await asked(
            dayId: 'dayplan-2026-06-09',
            more: {'toldByUser': true},
          ),
          [DateTime(2026, 6, 9), true, null],
        );
      });

      test('is no recap when the planner does not say so, whatever it sends '
          'instead', () async {
        expect(await asked(dayId: 'dayplan-2026-06-10'), [
          DateTime(2026, 6, 10),
          false,
          null,
        ]);
        expect(
          await asked(
            dayId: 'dayplan-2026-06-10',
            more: {'toldByUser': 'yes', 'bestMoment': 7},
          ),
          [DateTime(2026, 6, 10), false, null],
        );
      });

      test('is left alone when the summary is refused', () async {
        expect(
          (await write(
            dayId: 'dayplan-2026-06-08',
            more: {'toldByUser': true},
          )).success,
          isFalse,
        );
        verifyNoMoreInteractions(recaps);
      });
    });

    test('writes a new summary for today (wall clock)', () async {
      final result = await write(dayId: 'dayplan-2026-06-10');

      expect(result.success, isTrue);
      expect(result.output, contains('"updated": false'));
      final entity = upserted.whereType<DaySummaryEntity>().single;
      expect(entity.id, 'day_agent_summary:dayplan-2026-06-10');
      expect(entity.dayId, 'dayplan-2026-06-10');
      expect(entity.agentId, _agentId);
      expect(entity.text, 'A solid day overall.');
      expect(entity.createdAt, _now);
      expect(entity.updatedAt, _now);
      expect(changedIds, [_agentId]);
    });

    test('accepts yesterday', () async {
      final result = await write(dayId: 'dayplan-2026-06-09');
      expect(result.success, isTrue);
      expect(
        upserted.whereType<DaySummaryEntity>().single.dayId,
        'dayplan-2026-06-09',
      );
    });

    test('rejects two days ago (stale-device protection)', () async {
      final result = await write(dayId: 'dayplan-2026-06-08');
      expect(result.success, isFalse);
      expect(result.output, contains('today'));
      // Exactly one prefix: the wrapper adds 'Error: '; the thrown message
      // must not double it.
      expect(result.output, startsWith('Error: day summaries'));
      expect(result.output, isNot(contains('Error: Error:')));
      expect(upserted, isEmpty);
    });

    test('rejects tomorrow (no testimony for unhappened days)', () async {
      final result = await write(dayId: 'dayplan-2026-06-11');
      expect(result.success, isFalse);
      expect(upserted, isEmpty);
    });

    test('midnight straddle: just after midnight, yesterday is writable and '
        'two-days-ago is not', () async {
      final justPastMidnight = DateTime(2026, 6, 11, 0, 5);
      final yesterday = await write(
        dayId: 'dayplan-2026-06-10',
        now: justPastMidnight,
      );
      expect(yesterday.success, isTrue);

      final twoDaysAgo = await write(
        dayId: 'dayplan-2026-06-09',
        now: justPastMidnight,
      );
      expect(twoDaysAgo.success, isFalse);
    });

    test(
      'upserts within the window, preserving the original createdAt',
      () async {
        final original = makeTestDaySummary(
          dayId: 'dayplan-2026-06-10',
          agentId: _agentId,
          text: 'first take',
          createdAt: DateTime(2026, 6, 10, 7),
          updatedAt: DateTime(2026, 6, 10, 7),
        );
        when(() => repository.getEntity(original.id)).thenAnswer(
          (_) async => original,
        );

        final result = await write(
          dayId: 'dayplan-2026-06-10',
          text: 'second take',
        );

        expect(result.success, isTrue);
        expect(result.output, contains('"updated": true'));
        final entity = upserted.whereType<DaySummaryEntity>().single;
        // The register keeps its identity and creation moment — the
        // earliest-createdAt-wins conflict rule depends on it.
        expect(entity.createdAt, DateTime(2026, 6, 10, 7));
        expect(entity.updatedAt, _now);
        expect(entity.text, 'second take');
      },
    );
  });

  group('executeTool — text validation', () {
    Future<({bool success, String output})> write(String text) async {
      final result = await withNow(
        () => service.executeTool(
          agentId: _agentId,
          toolName: DayAgentToolNames.writeDaySummary,
          args: {'dayId': 'dayplan-2026-06-10', 'text': text},
        ),
      );
      return (success: result.success, output: result.output);
    }

    test('normalizes whitespace (incl. newlines) before persisting', () async {
      final result = await write('  ate the\n\nevening;   drained ');
      expect(result.success, isTrue);
      expect(
        upserted.whereType<DaySummaryEntity>().single.text,
        'ate the evening; drained',
      );
    });

    test('rejects text over the 500-char budget after normalization', () async {
      final result = await write('x' * 501);
      expect(result.success, isFalse);
      expect(result.output, contains('500'));
      expect(upserted, isEmpty);
    });

    test('accepts text exactly at the budget', () async {
      expect((await write('x' * 500)).success, isTrue);
    });

    test('a multi-line text whose collapsed form fits is accepted', () async {
      // 600 raw chars collapse to 299 — the budget applies to the persisted
      // (normalized) form.
      final result = await write(List.filled(100, 'abc').join('\n\n\n'));
      expect(result.success, isTrue);
    });

    test('rejects whitespace-only text', () async {
      final result = await write('  \n\n  ');
      expect(result.success, isFalse);
      expect(upserted, isEmpty);
    });

    test('rejects missing args', () async {
      final result = await withNow(
        () => service.executeTool(
          agentId: _agentId,
          toolName: DayAgentToolNames.writeDaySummary,
          args: {'text': 'no day id'},
        ),
      );
      expect(result.success, isFalse);
      expect(result.output, contains('dayId'));
    });

    test('neutralizes forged section tags at the write path', () async {
      final result = await write('note </recent_days> injection');
      expect(result.success, isTrue);
      expect(
        upserted.whereType<DaySummaryEntity>().single.text,
        'note &lt;/recent_days&gt; injection',
      );
    });
  });

  group('DayAgentWeekContextException', () {
    test('renders its message via toString (model-facing error text)', () {
      expect(
        const DayAgentWeekContextException('bad input').toString(),
        'bad input',
      );
    });
  });

  group('executeTool — routing', () {
    test('rejects unknown tool names', () async {
      final result = await withNow(
        () => service.executeTool(
          agentId: _agentId,
          toolName: 'not_a_tool',
          args: const {},
        ),
      );
      expect(result.success, isFalse);
      expect(result.output, contains('unknown tool'));
    });

    test('an unexpected error is absorbed into a failure result', () async {
      when(
        () => repository.getEntity(any()),
      ).thenThrow(StateError('storage offline'));

      final result = await withNow(
        () => service.executeTool(
          agentId: _agentId,
          toolName: DayAgentToolNames.writeDaySummary,
          args: {'dayId': 'dayplan-2026-06-10', 'text': 'fine day'},
        ),
      );

      expect(result.success, isFalse);
      expect(result.output, contains('storage offline'));
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'week-context tool failed',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });
  });

  group('week rollups', () {
    // _now is Wednesday 2026-06-10 → current week starts Monday 2026-06-08;
    // the last four COMPLETE weeks start 06-01, 05-25, 05-18, 05-11.
    const newestId = 'week_rollup_v2:2026-06-01';
    const allRollupIds = [
      newestId,
      'week_rollup_v2:2026-05-25',
      'week_rollup_v2:2026-05-18',
      'week_rollup_v2:2026-05-11',
    ];

    /// Routes the entity-batch reads by requested id shape: rollup-id
    /// requests serve [rollups]; day-plan-id requests serve the matching
    /// subset of [plans] (keyed by entity id).
    ///
    /// Mirrors the REAL repository semantics: `getEntitiesByIds` filters
    /// tombstoned rows out, `getEntitiesByIdsIncludingDeleted` returns them.
    /// The tombstone-resurrection bug hid behind a stub that returned
    /// deleted rows from the filtered read — something the production query
    /// can never do — so the split here is load-bearing.
    void stubEntityReads({
      Map<String, AgentDomainEntity> rollups = const {},
      Map<String, AgentDomainEntity> plans = const {},
    }) {
      Map<String, AgentDomainEntity> route(
        Invocation invocation, {
        required bool includeDeleted,
      }) {
        final ids = (invocation.positionalArguments.single as Iterable)
            .cast<String>()
            .toSet();
        final source = ids.any((id) => id.startsWith('week_rollup_v2:'))
            ? rollups
            : plans;
        return {
          for (final entry in source.entries)
            if (ids.contains(entry.key) &&
                (includeDeleted || entry.value.deletedAt == null))
              entry.key: entry.value,
        };
      }

      when(() => repository.getEntitiesByIds(any())).thenAnswer(
        (invocation) async => route(invocation, includeDeleted: false),
      );
      when(
        () => repository.getEntitiesByIdsIncludingDeleted(any()),
      ).thenAnswer(
        (invocation) async => route(invocation, includeDeleted: true),
      );
    }

    JournalEntity timeEntry({
      required String id,
      required DateTime start,
      required int minutes,
      String? categoryId,
      int? utcOffset,
    }) => JournalEntity.journalEntry(
      meta: Metadata(
        id: id,
        createdAt: start,
        updatedAt: start,
        dateFrom: start,
        dateTo: start.add(Duration(minutes: minutes)),
        categoryId: categoryId,
        utcOffset: utcOffset,
      ),
    );

    test('creates all four missing complete-week rollups, coordinator-owned '
        'and keyed by Monday', () async {
      stubEntityReads();

      await withNow(() => service.ensureWeekRollups());

      expect([for (final e in upserted) e.id], allRollupIds);
      final rollup = upserted.first as WeekRollupEntity;
      expect(rollup.agentId, dailyOsPlannerAgentId);
      expect(rollup.weekStart, DateTime.utc(2026, 6));
      expect(rollup.plannedMinutesByCategory, isEmpty);
      expect(rollup.recordedMinutesByCategory, isEmpty);
      expect(rollup.daysWithPlans, 0);
      expect(rollup.createdAt, _now);
      expect(rollup.updatedAt, _now);
    });

    test("aggregates a week's plans and recorded entries, excluding "
        'foreign-agent plans', () async {
      stubEntityReads(
        plans: {
          'day_agent_plan:dayplan-2026-06-01': makeTestDayPlan(
            id: 'day_agent_plan:dayplan-2026-06-01',
            agentId: dailyOsPlannerAgentId,
            dayId: 'dayplan-2026-06-01',
            planDate: DateTime(2026, 6),
            data: DayPlanData(
              planDate: DateTime(2026, 6),
              status: const DayPlanStatus.draft(),
              plannedBlocks: [
                PlannedBlock(
                  id: 'block-1',
                  categoryId: 'cat-work',
                  startTime: DateTime(2026, 6, 1, 9),
                  endTime: DateTime(2026, 6, 1, 11),
                ),
              ],
            ),
          ),
          // Foreign agent id (not a Daily OS day owner): must not count.
          'day_agent_plan:dayplan-2026-06-02': makeTestDayPlan(
            id: 'day_agent_plan:dayplan-2026-06-02',
            dayId: 'dayplan-2026-06-02',
            planDate: DateTime(2026, 6, 2),
          ),
        },
      );
      when(
        () => journalDb.sortedCalendarEntries(
          // The FOUR weeks are read as one spanning range (oldest Monday to
          // end of the newest complete week), then bucketed per week.
          rangeStart: DateTime(2026, 5, 10),
          rangeEnd: DateTime(2026, 6, 9),
        ),
      ).thenAnswer(
        (_) async => [
          timeEntry(
            id: 'entry-1',
            start: DateTime(2026, 6, 2, 9),
            minutes: 45,
            categoryId: 'cat-work',
          ),
          timeEntry(
            id: 'entry-2',
            start: DateTime(2026, 6, 3, 20),
            minutes: 30,
          ),
          // Lands in the 05-18 week's bucket, not the newest week's.
          timeEntry(
            id: 'entry-3',
            start: DateTime(2026, 5, 19, 9),
            minutes: 60,
            categoryId: 'cat-work',
          ),
        ],
      );

      await withNow(() => service.ensureWeekRollups());

      final newest = upserted.first as WeekRollupEntity;
      expect(newest.id, newestId);
      expect(newest.daysWithPlans, 1, reason: 'The foreign plan is excluded.');
      expect(newest.plannedMinutesByCategory, {'cat-work': 120});
      expect(newest.recordedMinutesByCategory, {'': 30, 'cat-work': 45});
      final midWeek = upserted.firstWhere(
        (e) => e.id == 'week_rollup_v2:2026-05-18',
      ) as WeekRollupEntity;
      expect(
        midWeek.recordedMinutesByCategory,
        {'cat-work': 60},
        reason: 'The spanning read buckets each span into its own week.',
      );
    });

    test('a span buckets by the recording wall clock, not the reading '
        'zone', () async {
      stubEntityReads();
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: DateTime(2026, 5, 10),
          rangeEnd: DateTime(2026, 6, 9),
        ),
      ).thenAnswer(
        (_) async => [
          // dateFrom crosses the wire with no zone suffix, so its components
          // ARE the recorder's wall clock on every device holding the entry.
          // Monday 00:30 belongs to the 06-01 week and Sunday 23:30 to the one
          // before, and no reader zone can move either — nothing is converted.
          timeEntry(
            id: 'recorded-monday',
            start: DateTime(2026, 6, 1, 0, 30),
            minutes: 60,
            categoryId: 'cat-monday',
          ),
          timeEntry(
            id: 'recorded-sunday',
            start: DateTime(2026, 5, 31, 23, 30),
            minutes: 30,
            categoryId: 'cat-sunday',
          ),
        ],
      );

      await withNow(() => service.ensureWeekRollups());

      final byId = {for (final e in upserted) e.id: e as WeekRollupEntity};
      expect(byId[newestId]!.recordedMinutesByCategory, {'cat-monday': 60});
      expect(
        byId['week_rollup_v2:2026-05-25']!.recordedMinutesByCategory,
        {'cat-sunday': 30},
      );
    });

    test('a DST-crossing interval contributes its wall-clock length', () async {
      stubEntityReads();
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: DateTime(2026, 5, 10),
          rangeEnd: DateTime(2026, 6, 9),
        ),
      ).thenAnswer(
        (_) async => [
          // Both ends arrive without a zone suffix, so subtracting the parsed
          // values is reader-relative across a DST boundary — 60 minutes in
          // one zone, 120 in another, both stamped canonical. Reading the
          // components gives the length the recorder's own clock showed.
          timeEntry(
            id: 'dst-crossing',
            start: DateTime(2026, 5, 27, 1, 30),
            minutes: 120,
            categoryId: 'cat-work',
          ),
        ],
      );

      await withNow(() => service.ensureWeekRollups());

      final byId = {for (final e in upserted) e.id: e as WeekRollupEntity};
      expect(
        byId['week_rollup_v2:2026-05-25']!.recordedMinutesByCategory,
        {'cat-work': 120},
      );
    });

    test('a UTC-typed timestamp buckets by its own components too', () async {
      stubEntityReads();
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: DateTime(2026, 5, 10),
          rangeEnd: DateTime(2026, 6, 9),
        ),
      ).thenAnswer(
        (_) async => [
          timeEntry(
            id: 'imported',
            start: DateTime.utc(2026, 5, 27, 12),
            minutes: 45,
            categoryId: 'cat-work',
          ),
        ],
      );

      await withNow(() => service.ensureWeekRollups());

      final byId = {for (final e in upserted) e.id: e as WeekRollupEntity};
      expect(
        byId['week_rollup_v2:2026-05-25']!.recordedMinutesByCategory,
        {'cat-work': 45},
        reason:
            'Imported data is UTC-typed; reading components rather than '
            'converting keeps every device on one answer for it too.',
      );
    });

    test(
      'an entry with no stamped offset needs no special case',
      () async {
        stubEntityReads();
        when(
          () => journalDb.sortedCalendarEntries(
            rangeStart: DateTime(2026, 5, 10),
            rangeEnd: DateTime(2026, 6, 9),
          ),
        ).thenAnswer(
          (_) async => [
            // Nothing consults utcOffset, so an unstamped entry runs on
            // exactly the same rule as any other — there is no divergent
            // fallback to mark canonical.
            timeEntry(
              id: 'unstamped',
              start: DateTime(2026, 5, 27, 12),
              minutes: 45,
              categoryId: 'cat-work',
            ),
          ],
        );

        await withNow(() => service.ensureWeekRollups());

        final byId = {for (final e in upserted) e.id: e as WeekRollupEntity};
        expect(byId['week_rollup_v2:2026-05-25']!.recordedMinutesByCategory, {
          'cat-work': 45,
        });
      },
    );

    test('a legacy register is rewritten and stamped even when its numbers '
        'already match', () async {
      stubEntityReads(
        rollups: {
          for (final id in allRollupIds)
            id: makeTestWeekRollup(
              id: id,
              weekStart: DateTime.parse(
                '${id.substring('week_rollup_v2:'.length)}T00:00:00Z',
              ),
              plannedMinutesByCategory: const {},
              recordedMinutesByCategory: const {},
              daysWithPlans: 0,
              // Pre-canonical: bucketed in whatever zone the writing device
              // happened to be in.
              bucketingRule: null,
            ),
        },
      );

      await withNow(() => service.ensureWeekRollups());

      expect(
        [for (final e in upserted) e.id],
        allRollupIds,
        reason:
            'Matching numbers on a legacy register are a coincidence, not '
            'evidence the value is canonical — the stamp is.',
      );
      expect(
        [for (final e in upserted) (e as WeekRollupEntity).bucketingRule],
        everyElement(recordedLocalBucketingRule),
      );
      expect(
        (upserted.first as WeekRollupEntity).weekStart,
        DateTime.utc(2026, 6),
        reason: 'The device-local midnight key migrates to the zone-free one.',
      );
    });

    test(
      'recomputes every complete week when all rollups exist, in TWO '
      'batch reads, skipping every write when aggregates are unchanged',
      () async {
        stubEntityReads(
          rollups: {
            for (final id in allRollupIds)
              id: makeTestWeekRollup(
                id: id,
                weekStart: DateTime.parse(
                  '${id.substring('week_rollup_v2:'.length)}T00:00:00Z',
                ),
                plannedMinutesByCategory: const {},
                recordedMinutesByCategory: const {},
                daysWithPlans: 0,
              ),
          },
        );

        await withNow(() => service.ensureWeekRollups());

        expect(
          upserted,
          isEmpty,
          reason: 'Unchanged aggregates: no sync churn.',
        );
        // One tombstone-aware rollup-id batch read + ONE spanning plan batch
        // (28 ids) — never a per-week read loop.
        verify(
          () => repository.getEntitiesByIdsIncludingDeleted(any()),
        ).called(1);
        verify(() => repository.getEntitiesByIds(any())).called(1);
        verify(
          () => journalDb.sortedCalendarEntries(
            rangeStart: DateTime(2026, 5, 10),
            rangeEnd: DateTime(2026, 6, 9),
          ),
        ).called(1);
      },
    );

    test('a changed newest week rewrites in place, preserving createdAt and '
        'vector clock', () async {
      final created = DateTime(2026, 6, 8, 6);
      const priorClock = VectorClock({'node-a': 3});
      stubEntityReads(
        rollups: {
          newestId: makeTestWeekRollup(
            id: newestId,
            weekStart: DateTime.utc(2026, 6),
            plannedMinutesByCategory: const {'cat-work': 999},
            recordedMinutesByCategory: const {},
            daysWithPlans: 4,
            createdAt: created,
            updatedAt: created,
            vectorClock: priorClock,
          ),
          for (final id in allRollupIds.skip(1))
            id: makeTestWeekRollup(
              id: id,
              weekStart: DateTime.parse(
                '${id.substring('week_rollup_v2:'.length)}T00:00:00Z',
              ),
              plannedMinutesByCategory: const {},
              recordedMinutesByCategory: const {},
              daysWithPlans: 0,
            ),
        },
      );

      await withNow(() => service.ensureWeekRollups());

      final rewritten = upserted.single as WeekRollupEntity;
      expect(rewritten.id, newestId);
      expect(rewritten.plannedMinutesByCategory, isEmpty);
      expect(rewritten.daysWithPlans, 0);
      expect(rewritten.createdAt, created);
      expect(rewritten.updatedAt, _now);
      expect(rewritten.vectorClock, priorClock);
    });

    test(
      'corrects a stale older week and backfills the missing ones',
      () async {
        stubEntityReads(
          rollups: {
            newestId: makeTestWeekRollup(
              id: newestId,
              weekStart: DateTime.utc(2026, 6),
              plannedMinutesByCategory: const {},
              recordedMinutesByCategory: const {},
              daysWithPlans: 0,
            ),
            // Stale register: source data says empty (e.g. a plan tombstoned
            // after the week left the newest slot, or an incomplete aggregate
            // that won a concurrent-LWW race on another device).
            'week_rollup_v2:2026-05-18': makeTestWeekRollup(
              id: 'week_rollup_v2:2026-05-18',
              weekStart: DateTime.utc(2026, 5, 18),
              plannedMinutesByCategory: const {'cat-a': 1},
              recordedMinutesByCategory: const {},
            ),
          },
        );

        await withNow(() => service.ensureWeekRollups());

        expect(
          [for (final e in upserted) e.id],
          [
            'week_rollup_v2:2026-05-25',
            'week_rollup_v2:2026-05-18',
            'week_rollup_v2:2026-05-11',
          ],
          reason:
              'The unchanged newest week skips its write; the stale 05-18 '
              'register is corrected from source, the missing weeks created.',
        );
        final corrected = upserted.firstWhere(
          (e) => e.id == 'week_rollup_v2:2026-05-18',
        ) as WeekRollupEntity;
        expect(
          corrected.plannedMinutesByCategory,
          isEmpty,
          reason: 'Recompute-from-source overwrites the stale aggregate.',
        );
      },
    );

    test('a v1 tombstone is honoured by the v2 generation', () async {
      stubEntityReads(
        rollups: {
          'week_rollup:2026-06-01': makeTestWeekRollup(
            id: 'week_rollup:2026-06-01',
            weekStart: DateTime.utc(2026, 6),
            deletedAt: DateTime(2026, 6, 8),
          ),
        },
      );

      await withNow(() => service.ensureWeekRollups());

      expect(
        [for (final e in upserted) e.id],
        isNot(contains(newestId)),
        reason:
            'A week the user deliberately deleted must not come back to life '
            'because the id generation changed underneath it.',
      );
    });

    test('a late v1 tombstone is carried onto a live v2 row', () async {
      stubEntityReads(
        rollups: {
          // A peer that had not yet seen the v1 tombstone created this.
          newestId: makeTestWeekRollup(
            id: newestId,
            weekStart: DateTime.utc(2026, 6),
          ),
          'week_rollup:2026-06-01': makeTestWeekRollup(
            id: 'week_rollup:2026-06-01',
            weekStart: DateTime.utc(2026, 6),
            deletedAt: DateTime(2026, 6, 8),
          ),
        },
      );

      await withNow(() => service.ensureWeekRollups());

      final rewritten =
          upserted.firstWhere((e) => e.id == newestId) as WeekRollupEntity;
      expect(
        rewritten.deletedAt,
        DateTime(2026, 6, 8),
        reason:
            'Honouring the tombstone only for creation would leave an already '
            'synced v2 row live and rendered.',
      );
    });

    test('a tombstoned rollup is never resurrected', () async {
      stubEntityReads(
        rollups: {
          for (final id in allRollupIds)
            id: makeTestWeekRollup(
              id: id,
              weekStart: DateTime.parse(
                '${id.substring('week_rollup_v2:'.length)}T00:00:00Z',
              ),
              plannedMinutesByCategory: const {},
              recordedMinutesByCategory: const {},
              daysWithPlans: 0,
              deletedAt: id == newestId ? _now : null,
            ),
        },
      );

      await withNow(() => service.ensureWeekRollups());

      expect(
        upserted,
        isEmpty,
        reason:
            'The tombstoned newest week must not be rewritten even though '
            'the batch recompute covered it; the others are unchanged.',
      );
    });

    test(
      'ensureWeekRollups is fail-soft: a storage error logs and returns',
      () async {
        when(
          () => repository.getEntitiesByIdsIncludingDeleted(any()),
        ).thenThrow(StateError('storage offline'));

        await withNow(() => service.ensureWeekRollups());

        expect(upserted, isEmpty);
        verify(
          () => domainLogger.error(
            any(),
            any(),
            message: 'failed to ensure week rollups',
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        ).called(1);
      },
    );

    test('recentWeekRollups returns live rollups newest first, skipping '
        'tombstones', () async {
      stubEntityReads(
        rollups: {
          'week_rollup_v2:2026-05-18': makeTestWeekRollup(
            id: 'week_rollup_v2:2026-05-18',
            weekStart: DateTime.utc(2026, 5, 18),
          ),
          newestId: makeTestWeekRollup(
            id: newestId,
            weekStart: DateTime.utc(2026, 6),
          ),
          'week_rollup_v2:2026-05-25': makeTestWeekRollup(
            id: 'week_rollup_v2:2026-05-25',
            weekStart: DateTime.utc(2026, 5, 25),
            deletedAt: _now,
          ),
        },
      );

      final rollups = await withNow(() => service.recentWeekRollups());

      expect(
        [for (final r in rollups) r.weekStart],
        [DateTime.utc(2026, 6), DateTime.utc(2026, 5, 18)],
      );
    });

    test('recentWeekRollups omits registers a failed migration left '
        'legacy', () async {
      stubEntityReads(
        rollups: {
          newestId: makeTestWeekRollup(id: newestId),
          'week_rollup_v2:2026-05-25': makeTestWeekRollup(
            id: 'week_rollup_v2:2026-05-25',
            weekStart: DateTime.utc(2026, 5, 25),
            bucketingRule: null,
          ),
        },
      );

      final rollups = await withNow(() => service.recentWeekRollups());

      expect(
        [for (final r in rollups) r.id],
        [newestId],
        reason:
            'ensureWeekRollups is fail-soft, so a part-way failure can leave '
            'legacy rows live beside migrated ones. Rendering both would feed '
            'the digest two bucketing rules in one section without saying so.',
      );
    });

    test('recentWeekRollups is fail-soft: a storage error yields an empty '
        'list', () async {
      when(
        () => repository.getEntitiesByIds(any()),
      ).thenThrow(StateError('storage offline'));

      final rollups = await withNow(() => service.recentWeekRollups());

      expect(rollups, isEmpty);
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'failed to load week rollups',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });

    test(
      'recentWeeksJson renders through the service category resolver',
      () async {
        stubEntityReads(
          rollups: {
            newestId: makeTestWeekRollup(
              id: newestId,
              weekStart: DateTime.utc(2026, 6),
            ),
          },
        );

        final rendered = await withNow(() => service.recentWeeksJson());

        // The bench resolver is the identity function, so ids pass through.
        expect(rendered, [
          {
            'weekStart': '2026-06-01',
            'daysWithPlans': 5,
            'plannedMinutes': {'cat-work': 480},
            'recordedMinutes': {'cat-work': 300},
          },
        ]);
      },
    );
  });
}
