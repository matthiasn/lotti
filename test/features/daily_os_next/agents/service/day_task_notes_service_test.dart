import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_task_notes_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_task_notes_writer.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/real_journal_persistence.dart';
import '../../../../mocks/mocks.dart';
import '../../../agents/test_data/entity_factories.dart';

final _day = DateTime(2026, 6, 8);
final _nextMorning = DateTime(2026, 6, 9, 6);

Metadata _meta(
  String id,
  DateTime from, {
  int minutes = 0,
  String? categoryId = 'ops',
  bool private = false,
}) => Metadata(
  id: id,
  createdAt: from,
  updatedAt: from,
  dateFrom: from,
  dateTo: from.add(Duration(minutes: minutes)),
  categoryId: categoryId,
  private: private,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final bench = RealJournalPersistence();
  late AgentDatabase agentDb;
  late AgentRepository agents;
  late MockAgentSyncService sync;
  late MockChecklistRepository checklists;
  late MockDomainLogger logger;
  late DayTaskNotesService service;

  /// What the writer was asked, call by call.
  late List<List<DayTaskFacts>> asked;
  late Set<String> optedOut;
  late bool hasModel;
  late Future<Map<String, String>> Function(List<DayTaskFacts> tasks) answer;
  var links = 0;

  setUp(() async {
    await bench.setUp();
    agentDb = AgentDatabase(inMemoryDatabase: true, background: false);
    agents = AgentRepository(agentDb);
    sync = MockAgentSyncService();
    checklists = MockChecklistRepository();
    logger = MockDomainLogger();
    when(() => sync.upsertEntity(any())).thenAnswer(
      (call) => agents.upsertEntity(
        call.positionalArguments.single as AgentDomainEntity,
      ),
    );
    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async => const []);
    asked = [];
    optedOut = {};
    hasModel = true;
    links = 0;
    answer = (tasks) async => {
      for (final task in tasks) task.taskId: 'Did ${task.title}.',
    };
    service = DayTaskNotesService(
      db: bench.journalDb,
      agents: agents,
      sync: sync,
      checklists: checklists,
      allowsAutomaticInference: (taskId) async => !optedOut.contains(taskId),
      writer: () async => hasModel
          ? (List<DayTaskFacts> tasks) {
              asked.add(tasks);
              return answer(tasks);
            }
          : null,
      logger: logger,
    );
    await agents.upsertEntity(
      makeTestIdentity(id: 'daily_os_planner', agentId: 'daily_os_planner'),
    );
  });

  tearDown(() async {
    await agentDb.close();
    await bench.tearDown();
  });

  Future<void> save(JournalEntity entity) =>
      bench.journalDb.updateJournalEntity(entity);

  Future<void> link(String from, String to) => bench.journalDb.upsertEntryLink(
    EntryLink.basic(
      id: 'link-${links++}',
      fromId: from,
      toId: to,
      createdAt: _day,
      updatedAt: _day,
      vectorClock: null,
    ),
  );

  Future<void> saveTask(
    String id, {
    bool private = false,
    String? categoryId = 'ops',
    TaskStatus? status,
  }) => save(
    JournalEntity.task(
      meta: _meta(
        id,
        DateTime(2026, 6),
        categoryId: categoryId,
        private: private,
      ),
      data: TestTaskFactory.create(id: id, title: id).data.copyWith(
        status:
            status ??
            TaskStatus.inProgress(
              id: 's',
              createdAt: DateTime(2026, 6),
              utcOffset: 0,
            ),
      ),
    ),
  );

  /// Time tracked on [taskId], with what was written into it.
  Future<void> track(
    String taskId,
    String id, {
    DateTime? from,
    int minutes = 60,
    String text = '',
    bool private = false,
  }) async {
    await save(
      JournalEntity.journalEntry(
        meta: _meta(
          id,
          from ?? _day.add(const Duration(hours: 9)),
          minutes: minutes,
          private: private,
        ),
        entryText: EntryText(plainText: text),
      ),
    );
    await link(taskId, id);
  }

  Future<void> record(
    String parentId,
    String id, {
    required String transcript,
    String? text,
    DateTime? at,
    List<TranscriptCorrection>? corrections,
  }) async {
    final from = at ?? _day.add(const Duration(hours: 10));
    await save(
      JournalEntity.journalAudio(
        meta: _meta(id, from),
        data: AudioData(
          dateFrom: from,
          dateTo: from,
          audioFile: '$id.m4a',
          audioDirectory: '/audio/',
          duration: const Duration(minutes: 1),
          transcripts: [
            AudioTranscript(
              created: from,
              library: 'test',
              model: 'test',
              detectedLanguage: 'en',
              transcript: transcript,
              corrections: corrections,
            ),
          ],
        ),
        entryText: text == null ? null : EntryText(plainText: text),
      ),
    );
    await link(parentId, id);
  }

  Future<Map<String, String>> ensure({DateTime? now, DateTime? day}) =>
      withClock(
        Clock.fixed(now ?? _nextMorning),
        () => service.ensure(day ?? _day),
      );

  Future<DayTaskNotesEntity?> entity() async =>
      await agents.getEntity('day_task_notes:dayplan-2026-06-08')
          as DayTaskNotesEntity?;

  test(
    'writes a line for each task of the day and stores them as one',
    () async {
      await saveTask('feeder');
      await saveTask('census');
      await track('feeder', 'e1', text: 'the hinge was rusted');
      await track('census', 'e2', minutes: 90, text: 'counted 412');

      expect(await ensure(), {
        'feeder': 'Did feeder.',
        'census': 'Did census.',
      });

      // One call, the task with the most time first.
      expect(asked.single.map((t) => (t.taskId, t.minutes, t.words.single)), [
        ('census', 90, 'counted 412'),
        ('feeder', 60, 'the hinge was rusted'),
      ]);
      final stored = (await entity())!;
      expect(stored.agentId, 'daily_os_planner');
      expect(stored.dayId, 'dayplan-2026-06-08');
      expect(stored.lines, {'census': 'Did census.', 'feeder': 'Did feeder.'});
      expect(stored.updatedAt, _nextMorning);
      expect(await service.stored(_day), stored.lines);
    },
  );

  test('asks about a task once, even when it had no line for it', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'hm');
    answer = (tasks) async => {'feeder': ''};

    expect(await ensure(), isEmpty);
    expect(await ensure(), isEmpty);

    expect(asked, hasLength(1));
    expect((await entity())!.lines, {'feeder': ''});
  });

  test('a task that is missing later is added, the others stay', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    await ensure();
    await saveTask('census');
    await track('census', 'e2', text: 'counted 412');
    final later = DateTime(2026, 6, 20);

    expect(await ensure(now: later), {
      'feeder': 'Did feeder.',
      'census': 'Did census.',
    });

    expect(asked.last.map((t) => t.taskId), ['census']);
    final stored = (await entity())!;
    expect(stored.createdAt, _nextMorning);
    expect(stored.updatedAt, later);
  });

  test('what another device wrote meanwhile is kept', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    answer = (tasks) async {
      await agents.upsertEntity(
        makeTestDayTaskNotes(
          dayId: 'dayplan-2026-06-08',
          lines: {'feeder': 'From the phone.', 'census': 'Counted.'},
        ),
      );
      return {'feeder': 'From here.'};
    };

    expect(await ensure(), {
      'feeder': 'From the phone.',
      'census': 'Counted.',
    });
  });

  test('two readers of a day share one call', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    final gate = Completer<Map<String, String>>();
    answer = (_) => gate.future;

    final both = [ensure(), ensure()];
    gate.complete({'feeder': 'Replaced the hinge.'});

    expect(await Future.wait(both), [
      {'feeder': 'Replaced the hinge.'},
      {'feeder': 'Replaced the hinge.'},
    ]);
    expect(asked, hasLength(1));
  });

  test('today is not over, so nothing is written for it', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');

    expect(await ensure(now: DateTime(2026, 6, 8, 23, 59)), isEmpty);
    expect(asked, isEmpty);
    expect(await ensure(now: DateTime(2026, 6, 9)), isNotEmpty);
  });

  test('sends only where the category allows automatic inference', () async {
    await saveTask('feeder');
    await saveTask('diary');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    await track('diary', 'e2', text: 'nobody should read this');
    optedOut = {'diary'};

    await ensure();

    expect(asked.single.map((t) => t.taskId), ['feeder']);
    // Not recorded: it gets its line once the category allows it.
    expect((await entity())!.lines.keys, ['feeder']);
    optedOut = {};
    expect(await ensure(), contains('diary'));
  });

  test('a planner kept to some categories reads no other', () async {
    await agents.upsertEntity(
      makeTestIdentity(
        id: 'daily_os_planner',
        agentId: 'daily_os_planner',
        allowedCategoryIds: {'research'},
      ),
    );
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');

    expect(await ensure(), isEmpty);
    expect(asked, isEmpty);
  });

  test('a task switched off while its facts are read is not sent, and gets '
      'its line once it is on again', () async {
    await saveTask('feeder');
    await saveTask('census');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    await track('census', 'e2', text: 'counted 412');
    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async {
      optedOut = {'feeder'};
      return const [];
    });
    expect(await ensure(), {'census': 'Did census.'});
    expect(asked.single.map((t) => t.taskId), ['census']);

    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async => const []);
    optedOut = {};
    expect(await ensure(), {
      'census': 'Did census.',
      'feeder': 'Did feeder.',
    });
  });

  test('a paused or stopped planner makes no call', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    for (final lifecycle in [
      AgentLifecycle.dormant,
      AgentLifecycle.destroyed,
    ]) {
      await agents.upsertEntity(
        makeTestIdentity(
          id: 'daily_os_planner',
          agentId: 'daily_os_planner',
          lifecycle: lifecycle,
        ),
      );
      expect(await ensure(), isEmpty, reason: '$lifecycle');
    }
    expect(asked, isEmpty);
  });

  test('without a planner or without a model it waits', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    hasModel = false;
    expect(await ensure(), isEmpty);
    hasModel = true;
    await agents.upsertEntity(
      makeTestIdentity(
        id: 'daily_os_planner',
        agentId: 'daily_os_planner',
      ).copyWith(deletedAt: _day),
    );
    expect(await ensure(), isEmpty);

    expect(asked, isEmpty);
    expect(await entity(), isNull);
    verifyNever(() => logger.error(any(), any()));
  });

  test('a failed call is logged and tried again next time', () async {
    await saveTask('feeder');
    await track('feeder', 'e1', text: 'the hinge was rusted');
    answer = (_) async => throw const DayTaskNotesException('no call');

    expect(await ensure(), isEmpty);
    expect(await entity(), isNull);
    verify(
      () => logger.error(
        any(),
        any(that: isA<DayTaskNotesException>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'DayTaskNotesService',
        message: any(named: 'message'),
      ),
    ).called(1);

    answer = (_) async => {'feeder': 'Replaced the hinge.'};
    expect(await ensure(), {'feeder': 'Replaced the hinge.'});
  });

  group('what is read about a task', () {
    Future<DayTaskFacts?> facts() async {
      await ensure();
      return asked.firstOrNull?.singleOrNull;
    }

    test('the words of that day, earliest first, from the task and its time '
        'entries', () async {
      await saveTask('feeder');
      await track('feeder', 'e1', text: 'started on the hinge');
      await record('feeder', 'r1', transcript: 'it is rusted through');
      await record(
        'e1',
        'r2',
        transcript: 'raw words',
        text: 'ordered a new one',
        at: DateTime(2026, 6, 8, 11),
      );
      await record(
        'feeder',
        'later',
        transcript: 'the day after',
        at: DateTime(2026, 6, 9, 1),
      );

      expect((await facts())!.words, [
        'started on the hinge',
        'it is rusted through',
        'ordered a new one',
      ]);
    });

    test('items checked off and a status closed that day', () async {
      await saveTask(
        'feeder',
        status: TaskStatus.done(
          id: 's',
          createdAt: DateTime(2026, 6, 8, 17),
          utcOffset: 0,
        ),
      );
      await track('feeder', 'e1');
      JournalEntity item(
        String title,
        DateTime? checkedAt, {
        bool isChecked = true,
        bool private = false,
      }) => JournalEntity.checklistItem(
        meta: _meta(title, _day, private: private),
        data: ChecklistItemData(
          title: title,
          isChecked: isChecked,
          linkedChecklists: const [],
          checkedAt: checkedAt,
        ),
      );
      when(
        () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
      ).thenAnswer(
        (_) async => [
          item('order the hinge', DateTime(2026, 6, 8, 12)),
          item('the day before', DateTime(2026, 6, 7, 12)),
          item('never', null),
          item('unchecked again', DateTime(2026, 6, 8), isChecked: false),
          item('secret', DateTime(2026, 6, 8), private: true),
        ].cast<ChecklistItem>(),
      );

      final found = (await facts())!;
      expect(found.checkedOff, ['order the hinge']);
      expect(found.closedAs, 'DONE');
      expect(found.words, isEmpty);
    });

    test(
      'a task closed another day, with no word, is not asked about',
      () async {
        await saveTask(
          'feeder',
          status: TaskStatus.done(
            id: 's',
            createdAt: DateTime(2026, 6, 10),
            utcOffset: 0,
          ),
        );
        await track('feeder', 'e1');

        expect(await facts(), isNull);
        expect(await entity(), isNull);
      },
    );

    test('a private note stays out of a task that is not private', () async {
      await saveTask('feeder');
      await track('feeder', 'e1', text: 'in the open');
      await track(
        'feeder',
        'e2',
        from: DateTime(2026, 6, 8, 14),
        text: 'between us',
        private: true,
      );

      expect((await facts())!.words, ['in the open']);
    });

    test('a private task reads its private notes', () async {
      await saveTask('feeder', private: true);
      await track('feeder', 'e1', text: 'between us', private: true);

      expect((await facts())!.words, ['between us']);
    });

    test('a recording with open corrections keeps its task waiting', () async {
      await saveTask('feeder');
      await track('feeder', 'e1', text: 'started on the hinge');
      await record(
        'feeder',
        'r1',
        transcript: 'the henge is rusted',
        corrections: const [
          TranscriptCorrection(
            id: 'c1',
            heard: 'henge',
            term: 'hinge',
            offsets: [4],
          ),
        ],
      );

      expect(await facts(), isNull);
      expect(await entity(), isNull);
    });

    test('long texts are cut, and a task gets a share, not the day', () async {
      await saveTask('feeder');
      for (var i = 0; i < 5; i++) {
        await track(
          'feeder',
          'e$i',
          from: DateTime(2026, 6, 8, 9 + i),
          text: '$i' * 4000,
        );
      }

      final words = (await facts())!.words;
      expect(words.first, hasLength(DayTaskNotesService.maxCharsPerText));
      expect(
        words.join(),
        hasLength(DayTaskNotesService.maxCharsPerTask),
      );
    });

    test('two timers at once are one', () async {
      await saveTask('feeder');
      await track('feeder', 'e1', text: 'one');
      await track('feeder', 'e2', text: 'two');

      expect((await facts())!.minutes, 60);
    });
  });

  test('asks about the tasks with the most time when there are many', () async {
    for (var i = 0; i < DayTaskNotesService.maxTasks + 2; i++) {
      await saveTask('task-$i');
      await track('task-$i', 'e$i', minutes: 5 + i, text: 'word');
    }

    await ensure();

    expect(asked.single, hasLength(DayTaskNotesService.maxTasks));
    expect(asked.single.map((t) => t.taskId), isNot(contains('task-0')));
  });
}
