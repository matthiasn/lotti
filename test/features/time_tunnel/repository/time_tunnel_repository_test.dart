import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/design_system/theme/accent_hue_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/social_post_fixtures.dart';
import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../categories/test_utils.dart';
import '../../events/post_event_fixtures.dart';
import '../test_utils.dart';

final _today = DateTime(2026, 12, 21, 15);
final _now = DateTime(2026, 12, 22);

Metadata _meta(
  String id,
  DateTime from, {
  DateTime? to,
  String? categoryId,
  bool private = false,
  MemoryMark? mark,
}) => Metadata(
  id: id,
  createdAt: from,
  updatedAt: from,
  dateFrom: from,
  dateTo: to ?? from,
  categoryId: categoryId,
  private: private,
  memoryMark: mark,
);

JournalEntity _project(
  String id,
  DateTime createdAt, {
  String? categoryId,
  ProjectStatus? status,
  List<ProjectStatus> history = const [],
  MemoryMark? mark,
}) => JournalEntity.project(
  meta: _meta(id, createdAt, categoryId: categoryId, mark: mark),
  data: ProjectData(
    title: 'Project $id',
    status:
        status ??
        ProjectStatus.open(id: 's-$id', createdAt: createdAt, utcOffset: 0),
    statusHistory: history,
    dateFrom: createdAt,
    dateTo: createdAt,
  ),
);

JournalEntity _task(String id) => JournalEntity.task(
  meta: _meta(id, DateTime(2026, 2, 3)),
  data: TaskData(
    title: 'Task $id',
    status: TaskStatus.open(
      id: 's-$id',
      createdAt: DateTime(2026, 2, 3),
      utcOffset: 0,
    ),
    statusHistory: const [],
    dateFrom: DateTime(2026, 2, 3),
    dateTo: DateTime(2026, 2, 3),
  ),
);

JournalEntity _event(
  String id,
  DateTime at, {
  EventStatus status = EventStatus.completed,
  String? categoryId,
  bool private = false,
  MemoryMark? mark,
  String? cover,
  double stars = 0,
  EventNovelty? novelty,
}) => JournalEntity.event(
  meta: _meta(id, at, categoryId: categoryId, private: private, mark: mark),
  data: EventData(
    title: 'Event $id',
    stars: stars,
    novelty: novelty,
    status: status,
    coverArtId: cover,
  ),
);

JournalEntity _person(String id) => JournalEntity.relationship(
  meta: _meta(id, DateTime(2024, 5)),
  data: RelationshipData(
    title: 'Penguin $id',
    status: RelationshipStatus.active(
      id: 's-$id',
      createdAt: DateTime(2024, 5),
      utcOffset: 0,
    ),
  ),
);

JournalEntity _checkIn(String id, String personId, DateTime at) =>
    JournalEntity.checkIn(
      meta: _meta(id, at),
      data: CheckInData(
        relationshipId: personId,
        interactionType: CheckInInteractionType.call,
      ),
    );

JournalEntity _time(String id, DateTime from, DateTime to) =>
    JournalEntity.journalEntry(meta: _meta(id, from, to: to));

AgentReportEntity _report(
  String agentId, {
  String? oneLiner,
  String? tldr,
  String? episode,
}) => AgentDomainEntity.agentReport(
  id: 'report-$agentId',
  agentId: agentId,
  scope: AgentReportScopes.current,
  createdAt: DateTime(2026, 12),
  vectorClock: null,
  oneLiner: oneLiner,
  tldr: tldr,
  episode: episode,
) as AgentReportEntity;

Geolocation _located(DateTime at, double latitude) => Geolocation(
  createdAt: at,
  latitude: latitude,
  longitude: 30,
  geohashString: '',
);

int _plus(int a, int b) => a + b;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final bench = RealJournalPersistence();
  late MockAgentRepository agents;
  late bool showPrivate;
  late TimeTunnelRepository repository;
  var linkCount = 0;

  Future<void> save(JournalEntity entity) =>
      bench.journalDb.updateJournalEntity(entity);

  Future<void> link(
    String fromId,
    String toId, {
    String type = 'basic',
    DateTime? linkedAt,
  }) {
    final id = 'link-${linkCount++}';
    final at = linkedAt ?? DateTime(2026, 6);
    return bench.journalDb.upsertEntryLink(switch (type) {
      'project' => EntryLink.project(
        id: id,
        fromId: fromId,
        toId: toId,
        createdAt: at,
        updatedAt: at,
        vectorClock: null,
      ),
      'person' => EntryLink.relationship(
        id: id,
        fromId: fromId,
        toId: toId,
        createdAt: at,
        updatedAt: at,
        vectorClock: null,
      ),
      _ => EntryLink.basic(
        id: id,
        fromId: fromId,
        toId: toId,
        createdAt: at,
        updatedAt: at,
        vectorClock: null,
      ),
    });
  }

  void stubReports({
    Map<String, String> eventAgents = const {},
    Map<String, String> projectAgents = const {},
    Map<String, AgentReportEntity> reports = const {},
  }) {
    Map<String, List<AgentLink>> links(
      Map<String, String> agentByEntry,
      AgentLink Function(String agentId, String entryId) build,
    ) => {
      for (final entry in agentByEntry.entries)
        entry.key: [build(entry.value, entry.key)],
      // An entry the agent database knows, with no agent on it.
      'nobody': const [],
    };
    when(
      () => agents.getLinksToMultiple(any(), type: AgentLinkTypes.agentEvent),
    ).thenAnswer(
      (_) async => links(
        eventAgents,
        (agentId, entryId) => AgentLink.agentEvent(
          id: 'l-$entryId',
          fromId: agentId,
          toId: entryId,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
          vectorClock: null,
        ),
      ),
    );
    when(
      () => agents.getLinksToMultiple(any(), type: AgentLinkTypes.agentProject),
    ).thenAnswer(
      (_) async => links(
        projectAgents,
        (agentId, entryId) => AgentLink.agentProject(
          id: 'l-$entryId',
          fromId: agentId,
          toId: entryId,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
          vectorClock: null,
        ),
      ),
    );
    when(
      () => agents.getLatestReportsByAgentIds(any(), AgentReportScopes.current),
    ).thenAnswer((_) async => reports);
  }

  setUp(() async {
    await bench.setUp();
    agents = MockAgentRepository();
    when(
      () => agents.getLinksToMultiple(any(), type: any(named: 'type')),
    ).thenAnswer((_) async => {});
    when(
      () => agents.getEntitiesByIds(any()),
    ).thenAnswer((_) async => {});
    showPrivate = false;
    linkCount = 0;
    stubReports();
    repository = TimeTunnelRepository(
      journalDb: bench.journalDb,
      agentRepository: agents,
      persistenceLogic: bench.persistenceLogic,
      showPrivate: () => showPrivate,
    );
  });

  tearDown(bench.tearDown);

  TunnelProjectSource project(TunnelSources sources, String id) =>
      sources.projects.singleWhere((p) => p.id == id);
  TunnelEventSource event(TunnelSources sources, String id) =>
      sources.events.singleWhere((e) => e.id == id);

  test('holds what took place up to today', () {
    bool holds(DateTime at, {EventStatus status = EventStatus.completed}) =>
        tunnelHolds(_event('e', at, status: status) as JournalEvent, _today);
    expect(holds(DateTime(2026, 12, 21, 23)), isTrue);
    expect(holds(DateTime(2026, 12, 22)), isFalse);
    expect(holds(DateTime(2025, 12, 23)), isTrue);
    expect(holds(DateTime(2014, 5, 22)), isTrue);
    expect(
      holds(DateTime(2026, 6), status: EventStatus.cancelled),
      isFalse,
    );
  });

  test('an empty database gives an empty year ending tomorrow', () async {
    final sources = await repository.load(_today);
    expect(sources.now, _now);
    expect(sources.projects, isEmpty);
    expect(sources.people, isEmpty);
    expect(sources.events, isEmpty);
    expect(sources.marks, isEmpty);
    // Nothing to look up, so the agent reports are never asked for.
    verifyNever(() => agents.getLatestReportsByAgentIds(any(), any()));
  });

  group('projects', () {
    test('take colour and kind from their category', () async {
      final db = bench.journalDb;
      await db.upsertCategoryDefinition(
        CategoryTestUtils.createTestCategory(
          id: 'colony',
          name: 'Colony',
          color: '#7FA8FF',
        ),
      );
      await db.upsertCategoryDefinition(
        CategoryTestUtils.createTestCategory(
          id: 'expeditions',
          name: 'Expeditions',
          color: '#F27DB5',
          icon: CategoryIcon.travel,
        ),
      );
      await db.upsertCategoryDefinition(
        CategoryTestUtils.createTestCategory(
          id: 'flights',
          name: 'Flights',
          icon: CategoryIcon.airplane,
        ),
      );
      await save(
        _project('waddle', DateTime(2026, 2, 2), categoryId: 'colony'),
      );
      await save(
        _project('ice-shelf', DateTime(2026, 10), categoryId: 'expeditions'),
      );
      await save(_project('air', DateTime(2026, 9), categoryId: 'flights'));
      await save(_project('loose', DateTime(2026, 8)));

      final sources = await repository.load(_today);

      final waddle = project(sources, 'waddle');
      expect(waddle.title, 'Project waddle');
      expect(waddle.color, const Color(0xFF7FA8FF));
      expect(waddle.isTrip, isFalse);
      expect(waddle.categoryId, 'colony');
      expect(waddle.createdAt, DateTime(2026, 2, 2));
      expect(waddle.endedAt, isNull);
      expect(waddle.completed, isFalse);
      expect(waddle.weekSeconds, List.filled(52, 0));
      expect(project(sources, 'ice-shelf').isTrip, isTrue);
      expect(project(sources, 'ice-shelf').color, const Color(0xFFF27DB5));
      expect(project(sources, 'air').isTrip, isTrue);
      expect(
        project(sources, 'loose').color,
        colorFromCssHex(defaultCategoryColorHex),
      );
      expect(project(sources, 'loose').isTrip, isFalse);
    });

    test('end when they are completed or archived', () async {
      final done = ProjectStatus.completed(
        id: 'done',
        createdAt: DateTime(2026, 5, 14),
        utcOffset: 0,
      );
      final archived = ProjectStatus.archived(
        id: 'archived',
        createdAt: DateTime(2026, 9),
        utcOffset: 0,
      );
      await save(_project('finished', DateTime(2026, 2), status: done));
      await save(
        _project(
          'finished-then-archived',
          DateTime(2026, 2),
          status: archived,
          history: [done],
        ),
      );
      await save(_project('shelved', DateTime(2026, 2), status: archived));
      await save(
        _project(
          'taken-up-again',
          DateTime(2026, 2),
          status: archived,
          history: [
            done,
            ProjectStatus.active(
              id: 'again',
              createdAt: DateTime(2026, 6),
              utcOffset: 0,
            ),
          ],
        ),
      );

      final sources = await repository.load(_today);

      expect(project(sources, 'finished').endedAt, DateTime(2026, 5, 14));
      expect(project(sources, 'finished').completed, isTrue);
      // Archived after it was completed: it ended when it was completed.
      final both = project(sources, 'finished-then-archived');
      expect(both.endedAt, DateTime(2026, 5, 14));
      expect(both.completed, isTrue);
      expect(project(sources, 'shelved').endedAt, DateTime(2026, 9));
      expect(project(sources, 'shelved').completed, isFalse);
      // It ran on after it was completed, so that was not the end.
      expect(project(sources, 'taken-up-again').endedAt, DateTime(2026, 9));
      expect(project(sources, 'taken-up-again').completed, isFalse);
    });

    test('get the time recorded on their tasks, week by week', () async {
      await save(_project('waddle', DateTime(2026, 2, 2)));
      await save(_project('ice-shelf', DateTime(2026, 10)));
      for (final id in ['task-a', 'task-b', 'task-loose']) {
        await save(_task(id));
      }
      await link('waddle', 'task-a', type: 'project');
      await link('ice-shelf', 'task-b', type: 'project');
      await save(
        _time('t1', DateTime(2026, 12, 21, 10), DateTime(2026, 12, 21, 12)),
      );
      await save(
        _time('t2', DateTime(2026, 12, 9, 9), DateTime(2026, 12, 9, 10)),
      );
      await save(
        _time('t3', DateTime(2026, 12, 10, 9), DateTime(2026, 12, 10, 10)),
      );
      await save(
        _time('t4', DateTime(2026, 12, 11, 9), DateTime(2026, 12, 11, 10)),
      );
      await save(
        _time('t5', DateTime(2026, 12, 12, 9), DateTime(2026, 12, 12, 10)),
      );
      await link('task-a', 't1');
      await link('task-a', 't2');
      // Linked from two tasks: counts once, for the first task by id.
      await link('task-b', 't3');
      await link('task-a', 't3');
      // A task in no project, and an entry on no task at all.
      await link('task-loose', 't4');

      final sources = await repository.load(_today);

      final waddle = project(sources, 'waddle').weekSeconds;
      expect(waddle[0], 2 * 3600);
      expect(waddle[1], 2 * 3600);
      expect(waddle.skip(2), everyElement(0));
      expect(project(sources, 'ice-shelf').weekSeconds, everyElement(0));
    });

    test('take time only from a project task, whatever else links to the '
        'entry', () async {
      // Regression: the first link source by id won, so an event linked to
      // the same entry could push the project task out and lose the time.
      await save(_project('waddle', DateTime(2026, 2, 2)));
      await save(_task('task-z'));
      await link('waddle', 'task-z', type: 'project');
      await save(_event('a-meeting', DateTime(2026, 12, 21)));
      await save(_task('a-loose-task'));
      await save(
        _time('t1', DateTime(2026, 12, 21, 10), DateTime(2026, 12, 21, 12)),
      );
      // Both sort before the project task.
      await link('a-meeting', 't1');
      await link('a-loose-task', 't1');
      await link('task-z', 't1');

      final sources = await repository.load(_today);
      expect(project(sources, 'waddle').weekSeconds.first, 2 * 3600);
    });

    test('take no time from a private task while private entries are '
        'hidden', () async {
      await save(_project('waddle', DateTime(2026, 2, 2)));
      await save(
        JournalEntity.task(
          meta: _meta('task-secret', DateTime(2026, 2, 3), private: true),
          data: (_task('task-secret') as Task).data,
        ),
      );
      await link('waddle', 'task-secret', type: 'project');
      await save(
        _time('t1', DateTime(2026, 12, 21, 10), DateTime(2026, 12, 21, 12)),
      );
      await link('task-secret', 't1');

      Future<void> showPrivateEntries({required bool value}) =>
          bench.journalDb.upsertConfigFlag(
            ConfigFlag(
              name: privateFlag,
              description: 'Show private entries?',
              status: value,
            ),
          );

      await showPrivateEntries(value: false);
      final hidden = await repository.load(_today);
      expect(project(hidden, 'waddle').weekSeconds, everyElement(0));

      await showPrivateEntries(value: true);
      final shown = await repository.load(_today);
      expect(project(shown, 'waddle').weekSeconds.first, 2 * 3600);
    });

    test('carry the one-liner and summary of their agent', () async {
      await save(_project('waddle', DateTime(2026, 2, 2)));
      await save(_project('silent', DateTime(2026, 2, 2)));
      await save(_project('blank', DateTime(2026, 2, 2)));
      stubReports(
        projectAgents: {
          'waddle': 'agent-w',
          'silent': 'agent-s',
          'blank': 'agent-b',
        },
        reports: {
          'agent-w': _report(
            'agent-w',
            oneLiner: '  Launched a week late. ',
            tldr: 'Fifteen weeks to lift-off.',
            episode: ' ',
          ),
          'agent-b': _report('agent-b', oneLiner: '   ', tldr: ''),
        },
      );

      final sources = await repository.load(_today);

      expect(project(sources, 'waddle').oneLiner, 'Launched a week late.');
      expect(project(sources, 'waddle').summary, 'Fifteen weeks to lift-off.');
      // An agent that has not reported yet, and a report with no text.
      expect(project(sources, 'silent').oneLiner, isNull);
      expect(project(sources, 'blank').oneLiner, isNull);
      expect(project(sources, 'blank').summary, isNull);
    });
  });

  group('events', () {
    test('are the ones of the year that took place', () async {
      await save(_event('liftoff', DateTime(2026, 5, 13)));
      await save(
        _event('planned', DateTime(2026, 12, 20), status: EventStatus.planned),
      );
      await save(
        _event('called-off', DateTime(2026, 6), status: EventStatus.cancelled),
      );
      await save(
        _event('missed', DateTime(2026, 6), status: EventStatus.missed),
      );
      await save(_event('last-year', DateTime(2025, 6)));
      await save(_event('next-week', DateTime(2026, 12, 29)));
      await save(_event('secret', DateTime(2026, 7), private: true));

      final sources = await repository.load(_today);
      expect(sources.events.map((e) => e.id), ['planned', 'liftoff']);

      showPrivate = true;
      final withPrivate = await repository.load(_today);
      expect(withPrivate.events.map((e) => e.id), [
        'planned',
        'secret',
        'liftoff',
      ]);
    });

    test('know their project, people, media and agent text', () async {
      await bench.journalDb.upsertCategoryDefinition(
        CategoryTestUtils.createTestCategory(
          id: 'colony',
          name: 'Colony',
          color: '#7FA8FF',
        ),
      );
      await save(_project('waddle', DateTime(2026, 2, 2)));
      await save(_task('task-a'));
      await link('waddle', 'task-a', type: 'project');
      await save(_person('flaps'));
      await save(_person('pebble'));
      await save(
        _event('liftoff', DateTime(2026, 5, 13), categoryId: 'colony'),
      );
      await save(_event('quiet', DateTime(2026, 6)));
      await save(
        testImageEntry.copyWith(meta: _meta('photo', DateTime(2026, 5, 13))),
      );
      await save(
        testAudioEntry.copyWith(meta: _meta('memo', DateTime(2026, 5, 13))),
      );
      await link('liftoff', 'task-a');
      await link('liftoff', 'photo');
      await link('liftoff', 'memo');
      await link('pebble', 'liftoff', type: 'person');
      await link('flaps', 'liftoff', type: 'person');
      // A person on a task is not a person at an event.
      await link('pebble', 'task-a', type: 'person');
      stubReports(
        eventAgents: {'liftoff': 'agent-l'},
        reports: {
          'agent-l': _report(
            'agent-l',
            oneLiner: 'Every pod reached the cold ring.',
            tldr: 'All pods are home.',
            episode: ' A Wednesday in May. The hatch stuck twice. ',
          ),
        },
      );

      final sources = await repository.load(_today);

      final liftoff = event(sources, 'liftoff');
      expect(liftoff.title, 'Event liftoff');
      expect(liftoff.at, DateTime(2026, 5, 13));
      expect(liftoff.projectId, 'waddle');
      expect(liftoff.categoryId, 'colony');
      expect(liftoff.color, const Color(0xFF7FA8FF));
      expect(liftoff.personIds, ['flaps', 'pebble']);
      expect(liftoff.mediaCount, 2);
      expect(liftoff.oneLiner, 'Every pod reached the cold ring.');
      // The paragraph written to be read again, before the short recap.
      expect(liftoff.summary, 'A Wednesday in May. The hatch stuck twice.');
      expect(liftoff.isSummaryByAgent, isTrue);
      // The card shows the one line when there is no more, and it is as much
      // the agent's.
      stubReports(
        eventAgents: {'liftoff': 'agent-l'},
        reports: {'agent-l': _report('agent-l', oneLiner: 'All pods home.')},
      );
      final short = event(await repository.load(_today), 'liftoff');
      expect(short.summary, isNull);
      expect(short.isSummaryByAgent, isTrue);
      final quiet = event(sources, 'quiet');
      expect(quiet.projectId, isNull);
      expect(quiet.color, isNull);
      expect(quiet.personIds, isEmpty);
      expect(quiet.mediaCount, 0);
      expect(quiet.oneLiner, isNull);
    });

    test('know where they were by what was recorded there', () async {
      final start = DateTime(2026, 5, 13, 9);
      final after = DateTime(2026, 5, 13, 22);
      await save(
        _event('liftoff', start).copyWith(
          meta: _meta('liftoff', start, to: DateTime(2026, 5, 13, 17)),
        ),
      );
      await save(_event('unknown', start));
      for (final (id, at, latitude) in [
        ('at-home', after, 1.0),
        ('there', DateTime(2026, 5, 13, 12), 2.0),
        ('there-first', DateTime(2026, 5, 13, 10), 3.0),
      ]) {
        await save(
          testImageEntry.copyWith(
            meta: _meta(id, at),
            geolocation: _located(at, latitude),
          ),
        );
        await link('liftoff', id);
        await link('unknown', id);
      }

      final sources = await repository.load(_today);
      expect(
        [for (final it in event(sources, 'liftoff').places) it.latitude],
        [3, 2],
      );
      expect(event(sources, 'unknown').places, isEmpty);
    });

    group('project', () {
      final day = DateTime(2026, 5, 13);

      Future<String?> projectOf() async =>
          event(await repository.load(_today), 'liftoff').projectId;

      setUp(() async {
        await save(_project('waddle', DateTime(2026, 2, 2)));
        await save(_project('ice-shelf', DateTime(2026, 12)));
        await save(_event('liftoff', day));
      });

      test('is the one it is linked with, from either side', () async {
        await link('ice-shelf', 'liftoff');
        expect(await projectOf(), 'ice-shelf');
      });

      test('begins with the first of its events that took place, in any '
          'year', () async {
        await save(
          _event('off', DateTime(2020), status: EventStatus.cancelled),
        );
        await save(_event('summit', DateTime(2024, 7, 13)));
        for (final id in ['off', 'liftoff', 'summit']) {
          await link('ice-shelf', id);
        }
        final sources = await repository.load(_today);
        expect(project(sources, 'ice-shelf').start, DateTime(2024, 7, 13));
        expect(project(sources, 'waddle').start, DateTime(2026, 2, 2));
      });

      test('its own wins over the one of a task', () async {
        await save(_task('task-a'));
        await link('waddle', 'task-a', type: 'project');
        await link('liftoff', 'task-a');
        expect(await projectOf(), 'waddle');
        await link('liftoff', 'ice-shelf');
        expect(await projectOf(), 'ice-shelf');
      });

      for (final (first, second) in [
        ('waddle', 'ice-shelf'),
        ('ice-shelf', 'waddle'),
      ]) {
        test('of two the link updated last counts, $first linked first, '
            'then the greatest id', () async {
          await link(first, 'liftoff', linkedAt: DateTime(2026, 6, 2));
          await link(second, 'liftoff', linkedAt: DateTime(2026, 6));
          expect(await projectOf(), first);
          // The same moment: `link-1` is greater than `link-0`.
          final tied = (await bench.journalDb.entryLinkById('link-1'))!;
          await bench.journalDb.upsertEntryLink(
            tied.copyWith(updatedAt: DateTime(2026, 6, 2)),
          );
          expect(await projectOf(), second);
        });
      }

      test('one that is private falls back to the one of a task while private '
          'entries are hidden', () async {
        final secret = _project('secret', DateTime(2026, 2, 2));
        await save(
          secret.copyWith(meta: secret.meta.copyWith(private: true)),
        );
        await link('secret', 'liftoff');
        await bench.journalDb.upsertConfigFlag(
          const ConfigFlag(name: privateFlag, description: '', status: false),
        );
        expect(await projectOf(), isNull);
        await save(_task('task-a'));
        await link('waddle', 'task-a', type: 'project');
        await link('liftoff', 'task-a');
        expect(await projectOf(), 'waddle');
        // Another device put it into one that can be seen, before.
        await link('ice-shelf', 'liftoff', linkedAt: DateTime(2026, 5, 20));
        expect(await projectOf(), 'waddle');
      });
    });

    group('photo', () {
      final day = DateTime(2026, 5, 13);

      Future<String> photo(
        String id, {
        bool onDevice = true,
        bool private = false,
      }) async {
        final image = testImageEntry.copyWith(
          meta: _meta(id, day, private: private),
          data: testImageEntry.data.copyWith(
            imageDirectory: '/images/',
            imageFile: '$id.jpg',
          ),
        );
        await save(image);
        final file = File(getFullImagePath(image));
        if (onDevice) {
          await file.create(recursive: true);
          addTearDown(file.delete);
        }
        return file.path;
      }

      Future<String?> shown() async =>
          event(await repository.load(_today), 'liftoff').photoPath;

      test('is the one linked first, or the one the owner picked', () async {
        await save(_event('liftoff', day));
        final late = await photo('a-late');
        final first = await photo('b-first');
        await link('liftoff', 'a-late', linkedAt: DateTime(2026, 7));
        await link('liftoff', 'b-first', linkedAt: DateTime(2026, 6));
        expect(await shown(), first);

        await save(_event('dinner', day, cover: 'a-late'));
        await link('dinner', 'a-late', linkedAt: DateTime(2026, 7));
        await link('dinner', 'b-first', linkedAt: DateTime(2026, 6));
        final sources = await repository.load(_today);
        expect(event(sources, 'dinner').photoPath, late);
      });

      test('is left out until its file is on this device', () async {
        await save(_event('liftoff', day));
        await photo('missing', onDevice: false);
        await link('liftoff', 'missing');
        expect(await shown(), isNull);

        // The tunnel knows what it waits for, and where that will be.
        final waiting = event(await repository.load(_today), 'liftoff');
        final awaited = waiting.awaitedPhoto!;
        expect(awaited.id, 'missing');
        final file = File(awaited.path);
        await file.create(recursive: true);
        addTearDown(file.delete);
        expect(await shown(), awaited.path);
        final there = event(await repository.load(_today), 'liftoff');
        expect(there.awaitedPhoto, isNull);
      });

      test('that is private shows only with private entries', () async {
        await save(_event('liftoff', day));
        final path = await photo('secret', private: true);
        await link('liftoff', 'secret');
        Future<void> showPrivateEntries({required bool status}) =>
            bench.journalDb.upsertConfigFlag(
              ConfigFlag(
                name: privateFlag,
                description: 'Show private entries?',
                status: status,
              ),
            );
        await showPrivateEntries(status: false);
        expect(await shown(), isNull);

        await showPrivateEntries(status: true);
        showPrivate = true;
        expect(await shown(), path);
      });
    });
  });

  test('an event nobody summarized shows what the user wrote on it', () async {
    final at = DateTime(2026, 6, 6);
    await save(
      _event('noted', at).copyWith(
        entryText: const EntryText(
          plainText: ' We danced until the ice sang. ',
        ),
      ),
    );
    await save(_event('bare', at));
    final sources = await repository.load(_today);
    String? summary(String id) =>
        sources.events.singleWhere((event) => event.id == id).summary;
    expect(summary('noted'), 'We danced until the ice sang.');
    expect(sources.events.any((event) => event.isSummaryByAgent), isFalse);
    expect(summary('bare'), isNull);
  });

  test('imported posts are there with their photo, private ones only when '
      'shown', () async {
    final at = DateTime(2026, 6, 5, 18);
    final day = _meta('photo', at);
    final image = testImageEntry.copyWith(
      meta: day,
      data: testImageEntry.data.copyWith(
        imageDirectory: '/images/',
        imageFile: 'photo.jpg',
      ),
    );
    final file = File(getFullImagePath(image))..createSync(recursive: true);
    addTearDown(file.delete);
    final post = socialPostEntry(
      id: 'skating',
      at: at,
      data: const SocialPostData(
        platform: SocialPlatform.instagram,
        mediaIds: ['photo'],
      ),
    );
    final secret = socialPostEntry(id: 'secret', at: at);
    await save(image);
    await save(post);
    await save(secret.copyWith(meta: secret.meta.copyWith(private: true)));
    await save(socialPostEntry(id: 'older', at: DateTime(2012, 3, 15)));
    await link('skating', 'photo');

    final it = (await repository.load(_today)).checkIns.single;
    expect(it.id, 'skating');
    expect(it.photoPath, file.path);
    expect(it.checkIn.name, 'Instagram');
    showPrivate = true;
    expect(
      (await repository.load(_today)).checkIns.map((it) => it.id),
      unorderedEquals(['skating', 'secret']),
    );
    // They are where the tunnel begins, and no reason to look back on a month.
    expect((await repository.life(_today)).first, DateTime(2012, 3, 15));
    expect(
      await repository.holdsMemories(DateTime(2026, 6), DateTime(2026, 7)),
      isFalse,
    );
  });

  group('a post in an event', () {
    late Set<String> before;

    Future<TunnelSources> load() => repository.load(_today);
    Future<Set<String>> posts() async => {
      for (final it in (await load()).checkIns) it.id,
    };

    setUp(() async {
      final at = DateTime(2026, 6, 5, 18);
      await save(nuukPost(at: at));
      await save(nuukPost(id: 'other-post', at: at, hasPlace: false));
      before = await posts();
    });

    test('is part of the event and not on its own', () async {
      expect(before, {'nuuk-post', 'other-post'});
      final until = DateTime(2026, 6, 8);
      final trip = _event('trip', DateTime(2026, 6, 4)) as JournalEvent;
      await save(trip.copyWith(meta: trip.meta.copyWith(dateTo: until)));
      await link('trip', 'nuuk-post');
      expect(await posts(), {'other-post'});
      final event = (await load()).events.single;
      expect(event.until, until);
      expect(event.postPlaces!.single.latitude, 64.18);
      // Its words are something to look at around the event.
      expect(event.hasAround, isTrue);

      // One that does not say where it is from is still a post.
      await link('trip', 'other-post');
      expect((await load()).events.single.postPlaces, hasLength(1));
      expect(await posts(), isEmpty);
    });

    test('is on its own again once the event is gone', () async {
      final trip = _event('trip', DateTime(2026, 6, 4));
      await save(trip);
      await link('trip', 'nuuk-post');
      expect(await posts(), {'other-post'});
      await save(
        trip.copyWith(
          meta: trip.meta.copyWith(
            deletedAt: DateTime(2026, 6, 9),
            updatedAt: DateTime(2026, 6, 9),
            vectorClock: const VectorClock({'a': 1}),
          ),
        ),
      );
      expect(await posts(), before);
    });

    test('is on its own while its event is private and hidden, and next to '
        'one that never took place', () async {
      await save(_event('secret', DateTime(2026, 6, 4), private: true));
      await save(
        _event(
          'cancelled',
          DateTime(2026, 6, 4),
          status: EventStatus.cancelled,
        ),
      );
      await link('secret', 'nuuk-post');
      await link('cancelled', 'other-post');
      expect(await posts(), before);
      showPrivate = true;
      expect(await posts(), {'other-post'});
    });

    test('an event without one says so', () async {
      await save(_event('feast', DateTime(2026, 6, 4)));
      expect((await load()).events.single.postPlaces, isNull);
    });
  });

  test('a month holds memories when something took place or was said in '
      'it', () async {
    Future<bool> holds(int month) => repository.holdsMemories(
      DateTime(2026, month),
      DateTime(2026, month + 1),
    );
    await save(_person('pebble'));
    await save(_event('feast', DateTime(2026, 6, 30, 23)));
    await save(
      _event('off', DateTime(2026, 7, 4), status: EventStatus.cancelled),
    );
    await save(
      _checkIn('call', 'pebble', DateTime(2026, 8, 15)).copyWith(
        entryText: const EntryText(plainText: 'Pebble has a new sled.'),
      ),
    );
    // The app summed up a day in October nobody said anything about.
    when(() => agents.getEntitiesByIds(any())).thenAnswer((it) async {
      final ids = it.positionalArguments.single as Iterable<String>;
      const dayId = 'dayplan-2026-10-15';
      const id = 'day_agent_summary:$dayId';
      return {
        if (ids.contains(id))
          id: AgentDomainEntity.daySummary(
            id: id,
            agentId: 'planner',
            dayId: dayId,
            text: 'Three blocks of sled repairs.',
            createdAt: DateTime(2026, 10, 15),
            updatedAt: DateTime(2026, 10, 15),
            vectorClock: null,
          ),
      };
    });
    // Only ticked off, which says nothing.
    await save(_checkIn('tick', 'pebble', DateTime(2026, 9, 15)));
    expect(await holds(5), isFalse);
    expect(await holds(6), isTrue);
    // It was called off.
    expect(await holds(7), isFalse);
    expect(await holds(8), isTrue);
    expect(await holds(9), isFalse);
    expect(await holds(10), isFalse);
  });

  test('people carry how things are with them, as their agent keeps '
      'it', () async {
    await save(_person('pebble'));
    await save(_person('flaps'));
    final agent = relationshipAgentIdFor('pebble');
    stubReports(
      reports: {
        agent: _report(agent, oneLiner: ' Sings with you. ', tldr: 'A duet.'),
      },
    );
    final sources = await repository.load(_today);
    final pebble = sources.people.singleWhere((p) => p.id == 'pebble');
    expect(pebble.oneLiner, 'Sings with you.');
    expect(pebble.summary, 'A duet.');
    final flaps = sources.people.singleWhere((p) => p.id == 'flaps');
    expect(flaps.oneLiner, isNull);
    expect(flaps.summary, isNull);
  });

  test('people carry their check-ins and a colour of their own', () async {
    await save(_person('pebble'));
    await save(_person('flaps'));
    await save(_checkIn('c1', 'pebble', DateTime(2026, 8, 15)));
    await save(_checkIn('c2', 'pebble', DateTime(2026, 3, 14)));
    await save(_checkIn('c3', 'flaps', DateTime(2026, 9, 5)));

    final sources = await repository.load(_today);

    final pebble = sources.people.singleWhere((p) => p.id == 'pebble');
    expect(pebble.name, 'Penguin pebble');
    expect(pebble.checkIns, [DateTime(2026, 8, 15), DateTime(2026, 3, 14)]);
    expect(pebble.color, PersonaAccentHues.forId('pebble', Brightness.dark));
    final flaps = sources.people.singleWhere((p) => p.id == 'flaps');
    expect(flaps.checkIns, [DateTime(2026, 9, 5)]);
  });

  group('categories', () {
    Future<void> category(
      String id,
      int day, {
      bool private = false,
      int? place,
    }) => bench.journalDb.upsertCategoryDefinition(
      CategoryTestUtils.createTestCategory(
        id: id,
        name: id,
        createdAt: DateTime(2024, 1, day),
        private: private,
      ).copyWith(tunnelPlace: place),
    );
    Future<Map<String, int?>> stored() async => {
      for (final c in await bench.journalDb.getAllCategoriesIncludingPrivate())
        c.id: c.tunnelPlace,
    };

    test('get a place once and keep it, hidden ones included', () async {
      await category('colony', 1);
      await category('secret', 2, private: true);
      await category('habitat', 3);
      await bench.journalDb.upsertConfigFlag(
        const ConfigFlag(
          name: privateFlag,
          description: 'Show private entries?',
          status: false,
        ),
      );

      final sources = await repository.load(_today);
      expect(
        {for (final c in sources.categories) c.id: c.place},
        {'colony': 0, 'habitat': 2},
      );
      expect(await stored(), {'colony': 0, 'secret': 1, 'habitat': 2});

      // An older category that arrives later moves nobody.
      await category('ancient', 1);
      final before = await bench.journalDb.getCategoryById('colony');
      await repository.load(_today);
      expect(await stored(), {
        'colony': 0,
        'secret': 1,
        'habitat': 2,
        'ancient': 3,
      });
      // One that has its place is not written again.
      expect(await bench.journalDb.getCategoryById('colony'), before);
    });

    test('an edit made elsewhere meanwhile stays the newer one', () async {
      await category('colony', 1);
      final before = await bench.journalDb.getCategoryById('colony');
      await repository.load(_today);
      final after = await bench.journalDb.getCategoryById('colony');
      expect(after!.tunnelPlace, 0);
      expect(
        after.updatedAt.difference(before!.updatedAt),
        lessThan(const Duration(seconds: 1)),
      );
      expect(after.copyWith(tunnelPlace: null).name, before.name);
    });

    test('get their place on what is stored by the time it is saved', () async {
      final persistence = MockPersistenceLogic();
      when(
        () => persistence.updateCategory(any(), any()),
      ).thenAnswer((_) async => true);
      await category('colony', 1);
      await TimeTunnelRepository(
        journalDb: bench.journalDb,
        agentRepository: agents,
        persistenceLogic: persistence,
        showPrivate: () => true,
      ).load(_today);
      final change =
          verify(
                () => persistence.updateCategory('colony', captureAny()),
              ).captured.single
              as CategoryDefinition? Function(CategoryDefinition);

      final renamed = CategoryTestUtils.createTestCategory(
        id: 'colony',
        name: 'Renamed elsewhere',
      );
      expect(change(renamed), renamed.copyWith(tunnelPlace: 0));
      // One that got a place meanwhile keeps it.
      expect(change(renamed.copyWith(tunnelPlace: 7)), isNull);
    });

    test('show at once in a place they got meanwhile', () async {
      final persistence = MockPersistenceLogic();
      await category('colony', 1);
      when(() => persistence.updateCategory('colony', any())).thenAnswer((
        call,
      ) async {
        final change =
            call.positionalArguments[1]
                as CategoryDefinition? Function(CategoryDefinition);
        final stored = CategoryTestUtils.createTestCategory(
          id: 'colony',
        ).copyWith(tunnelPlace: 7);
        return change(stored) != null;
      });
      final sources = await TimeTunnelRepository(
        journalDb: bench.journalDb,
        agentRepository: agents,
        persistenceLogic: persistence,
        showPrivate: () => true,
      ).load(_today);
      expect(sources.categories.single.place, 7);
    });

    test('count all their time, on a project or not', () async {
      await category('colony', 1);
      await save(_project('waddle', DateTime(2026, 2), categoryId: 'colony'));
      final task = _task('task-a');
      await save(task.copyWith(meta: task.meta.copyWith(categoryId: 'colony')));
      await link('waddle', 'task-a', type: 'project');
      final day = DateTime(2026, 12, 20);
      JournalEntity time(String id, int from, int to, {String? categoryId}) =>
          JournalEntity.journalEntry(
            meta: _meta(
              id,
              day.add(Duration(hours: from)),
              to: day.add(Duration(hours: to)),
              categoryId: categoryId,
            ),
          );
      await save(time('on-task', 8, 10));
      await link('task-a', 'on-task');
      await save(time('loose', 12, 15, categoryId: 'colony'));
      await save(time('nowhere', 16, 17));

      final sources = await repository.load(_today);
      expect(sources.categories.single.weekSeconds.first, 5 * 3600);
      expect(sources.projects.single.weekSeconds.first, 2 * 3600);
    });
  });

  group('the years before', () {
    test('hold what is theirs, and nothing twice', () async {
      // On this day the last year begins an hour before midnight in Europe:
      // the clocks changed later that autumn than the one before.
      final today = DateTime(2027, 10, 29);
      final edge = DateTime(2027, 10, 30).subtract(const Duration(days: 364));
      final day = DateTime(2026, 10, 30);
      final all = [
        for (var i = -30; i < 30; i++) edge.add(Duration(hours: i)),
      ];
      for (final (i, at) in all.indexed) {
        await save(_event('event-$i', at));
        await save(_time('time-$i', at, at.add(const Duration(minutes: 20))));
      }
      final last = await repository.load(today);
      final before = await repository.load(today, yearsBack: 1);
      final further = await repository.load(today, yearsBack: 2);

      expect(last.now, DateTime(2027, 10, 30));
      expect(before.now, edge);
      expect([for (final it in last.events) it.at], all.reversed.take(30));
      expect([for (final it in before.events) it.at], all.reversed.skip(30));
      expect(further.events, isEmpty);

      // A day counts in full, in one of them.
      final days = [...last.daySeconds.keys, ...before.daySeconds.keys];
      expect(days.toSet(), hasLength(days.length));
      expect(days, contains(day));
      final year = buildTunnelYears([last, before], lifeWeeks: 104);
      expect({
        for (final it in year.moments) it.id,
      }, hasLength(60));
      expect(
        year.daySeconds.values.expand((it) => it.values).fold(0, _plus),
        60 * 20 * 60,
      );
      expect(further.daySeconds, isEmpty);
    });

    test('go back to the first entry, private ones only when shown', () async {
      await save(_event('first', DateTime(2021, 5, 6), private: true));
      await save(_event('second', DateTime(2023, 5, 6)));
      await save(_event('ahead', DateTime(2027, 5, 6)));
      expect(
        (await repository.life(_today)).first,
        DateTime(2023, 5, 6),
      );
      showPrivate = true;
      final life = await repository.life(_today);
      expect(life.first, DateTime(2021, 5, 6));
      expect(life.years, [2023, 2021]);
    });
  });

  group('a day', () {
    final day = DateTime(2026, 12, 20);
    DateTime at(int hour) => day.add(Duration(hours: hour));
    JournalEntity task(String id, {String? categoryId, int month = 2}) {
      final task = _task(id);
      return task.copyWith(
        meta: task.meta.copyWith(
          categoryId: categoryId,
          dateFrom: DateTime(2026, month),
        ),
      );
    }

    JournalEntity note(
      String id,
      int from,
      int to, {
      String? text,
      String? categoryId,
    }) => JournalEntity.journalEntry(
      meta: _meta(id, at(from), to: at(to), categoryId: categoryId),
      entryText: text == null ? null : EntryText(plainText: text),
    );

    test('has its time by category, parallel timers counted once', () async {
      await save(note('a', 8, 10, categoryId: 'colony'));
      await save(note('b', 9, 11, categoryId: 'colony'));
      await save(note('c', 9, 10));
      // Over midnight: one hour here, two there.
      await save(note('d', 23, 26, categoryId: 'choir'));

      final sources = await repository.load(_today);
      expect(sources.daySeconds, {
        day: {'colony': 3 * 3600, null: 3600, 'choir': 3600},
        DateTime(2026, 12, 21): {'choir': 2 * 3600},
      });
      expect(buildTunnelYear(sources).daySeconds, sources.daySeconds);
    });

    test('counts for its month by category, without private time', () async {
      await bench.journalDb.upsertConfigFlag(
        const ConfigFlag(name: privateFlag, description: '', status: true),
      );
      await save(note('a', 8, 10, categoryId: 'colony'));
      await save(note('b', 9, 11, categoryId: 'colony'));
      await save(note('loose', 9, 10));
      await save(
        JournalEntity.journalEntry(
          meta: _meta(
            'hidden',
            at(12),
            to: at(20),
            categoryId: 'colony',
            private: true,
          ),
        ),
      );
      // The hour after midnight is January's.
      await save(note('eve', 11 * 24 + 23, 12 * 24 + 1, categoryId: 'choir'));

      expect(await repository.loadOpenTime(DateTime(2026, 12)), {
        'colony': 3 * 3600,
        'choir': 3600,
      });
      expect(await repository.loadOpenTime(DateTime(2026, 11)), isEmpty);
    });

    test('says what its time was tracked on, the most first', () async {
      await save(task('old', categoryId: 'colony'));
      await save(task('new', categoryId: 'choir', month: 5));
      await save(task('newest', month: 9));
      await save(note('one', 8, 9));
      await save(note('two', 10, 12));
      // At the same time as part of the second, so it adds one hour.
      await save(note('three', 11, 13));
      // On three tasks: the newest that has a category counts, as for the time.
      for (final id in ['one', 'two', 'three']) {
        await link('old', id);
        await link('new', id);
        await link('newest', id);
      }
      await save(note('soup', 23, 26, text: ' Soup for twelve\nwith krill'));
      await save(note('silent', 13, 18));

      expect(await repository.loadDay(day), [
        (
          id: 'new',
          title: 'Task new',
          categoryId: 'choir',
          isTask: true,
          seconds: 4 * 3600,
        ),
        (
          id: 'soup',
          title: 'Soup for twelve',
          categoryId: null,
          isTask: false,
          seconds: 3600,
        ),
      ]);
      expect(
        (await repository.loadDay(DateTime(2026, 12, 21))).single.seconds,
        2 * 3600,
      );
      expect(await repository.loadDay(DateTime(2026, 12, 19)), isEmpty);
    });
  });

  test('an event brings its closed report, how deep it went, and whose words '
      'its summary is', () async {
    final bare = _event('bare', DateTime(2026, 4, 13));
    final deep = _event('deep', DateTime(2026, 5, 13)) as JournalEvent;
    await save(bare);
    await save(
      deep.copyWith(data: deep.data.copyWith(intensity: EventIntensity.deep)),
    );
    await save(
      taskDocumentVersionEntry(
        id: 'v1',
        documentId: 'report',
        markdown: 'We lined up on the ice.',
      ),
    );
    await save(
      taskDocumentEntry(
        id: 'report',
        clock: const {'a': 1},
        current: taskDocumentRef(1, id: 'v1'),
        closings: [
          TaskDocumentClosing(
            versionId: 'v1',
            title: 'Launch log',
            closedAt: DateTime(2026, 5, 14),
          ),
        ],
      ),
    );
    await link('deep', 'report');
    final moments = {
      for (final moment in buildTunnelYear(
        await repository.load(_today),
      ).moments)
        moment.id: moment,
    };
    expect(moments['deep']!.weight, closeTo(0.9, 1e-12));
    expect(moments['deep']!.report?.text, 'We lined up on the ice.');
    expect(
      moments['deep']!.about.first.filter,
      const TunnelFilter(TunnelFilterKind.event, 'deep'),
    );
    // Nothing was ever told about this one, so there is nothing around it to go to.
    expect(moments['bare']!.report, isNull);
    expect(moments['bare']!.about, isEmpty);

    final around = await repository.loadAround('deep');
    expect(around!.sources.single.id, 'report');
  });

  test('an event brings how new and how liked it was', () async {
    await save(
      _event(
        'great',
        DateTime(2026, 5, 13),
        stars: 5,
        novelty: EventNovelty.routine,
      ),
    );
    await save(
      _event(
        'messy',
        DateTime(2026, 6, 13),
        stars: 1,
        novelty: EventNovelty.firstTime,
      ),
    );
    final year = buildTunnelYear(await repository.load(_today));
    (double, double) of(String id) {
      final moment = year.moments.singleWhere((m) => m.id == id);
      return (moment.weight, moment.glow);
    }

    expect(of('great'), (0.2, 1.0));
    expect(of('messy'), (1.0, 0.6));
  });

  group('marks', () {
    test('are read from the events and projects that carry one', () async {
      await save(
        _event('liftoff', DateTime(2026, 5, 13), mark: MemoryMark.mattered),
      );
      await save(_event('snow', DateTime(2026, 11, 29)));
      await save(
        _project('waddle', DateTime(2026, 2, 2), mark: MemoryMark.quiet),
      );

      final sources = await repository.load(_today);

      expect(sources.marks, {
        'liftoff': TunnelMark.mattered,
        'waddle': TunnelMark.quiet,
      });
    });

    test('a mark is saved on the entry and read back', () async {
      await save(_event('liftoff', DateTime(2026, 5, 13)));

      expect(await repository.setMark('liftoff', TunnelMark.mattered), isTrue);
      final stored = await bench.journalDb.journalEntityById('liftoff');
      expect(stored!.meta.memoryMark, MemoryMark.mattered);
      // The rest of the entry is as it was.
      expect((stored as JournalEvent).data.title, 'Event liftoff');
      expect(stored.meta.dateFrom, DateTime(2026, 5, 13));
      expect((await repository.load(_today)).marks, {
        'liftoff': TunnelMark.mattered,
      });

      expect(await repository.setMark('liftoff', TunnelMark.quiet), isTrue);
      expect((await repository.load(_today)).marks, {
        'liftoff': TunnelMark.quiet,
      });

      expect(await repository.setMark('liftoff', TunnelMark.none), isTrue);
      expect((await repository.load(_today)).marks, isEmpty);
      final cleared = await bench.journalDb.journalEntityById('liftoff');
      expect(cleared!.meta.memoryMark, isNull);
    });

    test('the mark goes on the entry as it is stored at the write', () async {
      // Regression: the mark was written on a copy read before an await, so
      // an edit landing in between was replaced by the older copy.
      final persistence = MockPersistenceLogic();
      when(
        () => persistence.updateEntity(any(), any()),
      ).thenAnswer((_) async => true);
      final marking = TimeTunnelRepository(
        journalDb: bench.journalDb,
        agentRepository: agents,
        persistenceLogic: persistence,
        showPrivate: () => false,
      );

      expect(await marking.setMark('liftoff', TunnelMark.mattered), isTrue);
      final change =
          verify(
                () => persistence.updateEntity('liftoff', captureAny()),
              ).captured.single
              as JournalEntity? Function(JournalEntity);

      // Whatever the stored entry holds by then, only the mark changes.
      final edited = _event('liftoff', DateTime(2026, 5, 14), categoryId: 'c');
      expect(
        change(edited),
        edited.copyWith(
          meta: edited.meta.copyWith(memoryMark: MemoryMark.mattered),
        ),
      );
      // Nothing else of the persistence layer is used for a mark.
      verifyNever(() => persistence.updateDbEntity(any()));
    });

    test('another best moment goes on the recording, and on nothing '
        'else', () async {
      const chosen = AudioHighlight(
        source: AudioHighlightSource.user,
        quote: 'It snowed.',
      );
      final recording = penguinRecording(
        'said',
        DateTime(2026, 5, 14),
        'It snowed. We stayed.',
        quote: 'We stayed.',
      );
      await save(recording);

      expect(await repository.setHighlight('said', chosen), isTrue);
      final stored =
          await bench.journalDb.journalEntityById('said') as JournalAudio?;
      expect(stored!.data, recording.data.copyWith(highlight: chosen));

      final event = _event('liftoff', DateTime(2026, 5, 13));
      await save(event);
      expect(await repository.setHighlight('liftoff', chosen), isFalse);
      expect(await bench.journalDb.journalEntityById('liftoff'), event);
      expect(await repository.setHighlight('gone', chosen), isFalse);
    });

    test('a mark on an entry that is gone is not saved', () async {
      expect(await repository.setMark('gone', TunnelMark.mattered), isFalse);
    });
  });

  test('reads a year with more events than one page', () async {
    for (var i = 0; i < 501; i++) {
      await save(
        _event('e${i.toString().padLeft(3, '0')}', DateTime(2026, 6, 1, 0, i)),
      );
    }

    final sources = await repository.load(_today);

    expect(sources.events, hasLength(501));
  });
}
