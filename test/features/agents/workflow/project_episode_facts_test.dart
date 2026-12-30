import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/workflow/project_episode_facts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

final _start = DateTime(2026, 3, 2);

const _ask =
    'The project is over: pass `episode` with this report, told from these '
    'facts and in the language of the report.\n';

Metadata _meta(
  String id,
  DateTime from, {
  DateTime? to,
  bool private = false,
}) => Metadata(
  id: id,
  createdAt: from,
  updatedAt: from,
  dateFrom: from,
  dateTo: to ?? from,
  private: private,
);

JournalEntity _project(
  ProjectStatus status, {
  List<ProjectStatus> before = const [],
  bool private = false,
}) => JournalEntity.project(
  meta: _meta('waddle', _start, private: private),
  data: ProjectData(
    title: 'Project Waddle',
    status: status,
    statusHistory: before,
    dateFrom: _start,
    dateTo: _start,
  ),
);

ProjectStatus _completed(DateTime at) =>
    ProjectStatus.completed(id: 'c', createdAt: at, utcOffset: 0);

Task _task(String id, {bool private = false}) => Task(
  meta: _meta(id, _start, private: private),
  data: TaskData(
    title: id,
    status: TaskStatus.open(id: 's', createdAt: _start, utcOffset: 0),
    dateFrom: _start,
    dateTo: _start,
    statusHistory: const [],
  ),
);

JournalEntity _event(
  String id,
  DateTime from, {
  DateTime? to,
  EventStatus status = EventStatus.completed,
  bool private = false,
  EventModelConsent? consent,
}) => JournalEntity.event(
  meta: _meta(id, from, to: to, private: private),
  data: EventData(
    title: 'Event $id',
    status: status,
    stars: 0,
    modelConsent: consent,
  ),
);

JournalEntity _time(String id, DateTime from, DateTime to) =>
    JournalEntity.journalEntry(meta: _meta(id, from, to: to));

RelationshipEntry _person(String id, String name, {bool private = false}) =>
    JournalEntity.relationship(
      meta: _meta(id, _start, private: private),
      data: RelationshipData(
        title: name,
        status: RelationshipStatus.active(
          id: 's-$id',
          createdAt: _start,
          utcOffset: 0,
        ),
      ),
    ) as RelationshipEntry;

EntryLink _link(String from, String to) => EntryLink.basic(
  id: '$from-$to',
  fromId: from,
  toId: to,
  createdAt: _start,
  updatedAt: _start,
  vectorClock: null,
);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockJournalRepository journal;
  late MockAgentRepository agents;
  late List<String> errors;
  late List<JournalEntity> tasks;
  late Map<String, List<JournalEntity>> onTasks;
  late List<JournalEntity> events;
  late List<RelationshipEntry> people;
  late List<EntryLink> withPeople;
  late Map<String, String> lines;
  late Map<String, List<JournalEntity>> onEvents;
  late bool eventFromTask;
  late List<EntryLink> onProject;
  late Map<String, String> projectOfEvent;

  setUp(() {
    journal = MockJournalRepository();
    agents = MockAgentRepository();
    errors = [];
    tasks = [_task('rocket')];
    onTasks = {};
    events = [];
    people = [];
    withPeople = [];
    lines = {};
    onEvents = {};
    eventFromTask = false;
    onProject = [];
    projectOfEvent = {};
    when(
      () => journal.getProjectsOfEvents(any()),
    ).thenAnswer((_) async => projectOfEvent);
    when(
      () => journal.getBulkLinkedEntitiesIncludingPrivate(any()),
    ).thenAnswer((_) async => onEvents);
    when(
      () => journal.getLinkedEntities(linkedTo: 'waddle'),
    ).thenAnswer((_) async => tasks);
    when(() => journal.getBulkLinkedEntities(any())).thenAnswer(
      (it) async => {
        for (final id in it.positionalArguments.single as Set<String>)
          id: ?onTasks[id],
      },
    );
    when(
      () => journal.getTypedLinksForTaskIds(
        any(),
        linkTypes: any(named: 'linkTypes'),
      ),
    ).thenAnswer(
      (it) async =>
          (it.namedArguments[#linkTypes] as Set<String>).contains('BasicLink')
          ? [
              if ((it.positionalArguments.single as Set<String>).contains(
                'rocket',
              )) ...[
                for (final event in events)
                  if (eventFromTask)
                    _link('rocket', event.meta.id)
                  else
                    _link(event.meta.id, 'rocket'),
                // The task's own links come along.
                _link('rocket', 'note'),
              ],
              if ((it.positionalArguments.single as Set<String>).contains(
                'waddle',
              ))
                ...onProject,
            ]
          : withPeople,
    );
    when(() => journal.getJournalEntitiesByIds(any())).thenAnswer(
      (it) async => [
        for (final event in events)
          if ((it.positionalArguments.single as Iterable<String>).contains(
            event.meta.id,
          ))
            event,
      ],
    );
    when(() => journal.getRelationships()).thenAnswer((_) async => people);
    when(
      () => agents.getLinksToMultiple(any(), type: AgentLinkTypes.agentEvent),
    ).thenAnswer(
      (_) async => {
        for (final id in lines.keys)
          id: [
            AgentLink.agentEvent(
              id: 'l-$id',
              fromId: 'agent-$id',
              toId: id,
              createdAt: _start,
              updatedAt: _start,
              vectorClock: null,
            ),
          ],
      },
    );
    when(
      () => agents.getLatestReportsByAgentIds(any(), AgentReportScopes.current),
    ).thenAnswer(
      (_) async => {
        for (final MapEntry(:key, :value) in lines.entries)
          'agent-$key': AgentDomainEntity.agentReport(
            id: 'r-$key',
            agentId: 'agent-$key',
            scope: AgentReportScopes.current,
            createdAt: _start,
            vectorClock: null,
            oneLiner: value,
          ) as AgentReportEntity,
      },
    );
  });

  Future<String> render(JournalEntity project) => withClock(
    Clock.fixed(DateTime(2026, 12, 20)),
    () => ProjectEpisodeFacts(
      agents: agents,
      journal: journal,
      logError: (message, {error, stackTrace}) => errors.add(message),
    ).render(project),
  );

  test(
    'tells when it was, how long it took, and what happened with whom',
    () async {
      onTasks['rocket'] = [
        _time('a', DateTime(2026, 3, 4, 9), DateTime(2026, 3, 4, 11)),
        // Runs beside the first one: an hour counts once.
        _time('b', DateTime(2026, 3, 4, 10), DateTime(2026, 3, 4, 12, 30)),
        _time('c', DateTime(2026, 5, 13, 8), DateTime(2026, 5, 13, 9)),
        _time('note', DateTime(2026, 6), DateTime(2026, 6)),
      ];
      events = [
        _event('liftoff', DateTime(2026, 5, 13), to: DateTime(2026, 5, 15)),
        _event(
          'rehearsal',
          DateTime(2026, 4, 11, 14),
          to: DateTime(2026, 4, 11, 18, 30),
        ),
        _event('off', DateTime(2026, 4), status: EventStatus.cancelled),
        _event('party', DateTime(2027), status: EventStatus.planned),
        // Waits for the user's yes.
        _event(
          'held',
          DateTime(2026, 4, 20),
          consent: EventModelConsent.asked,
        ),
      ];
      people = [
        _person('pebble', 'Pebble'),
        _person('flaps', 'Sir Flaps-a-Lot'),
      ];
      withPeople = [
        _link('flaps', 'rehearsal'),
        _link('pebble', 'rehearsal'),
      ];
      lines = {'rehearsal': 'The hatch stuck twice.', 'liftoff': ' '};

      expect(await render(_project(_completed(DateTime(2026, 5, 20)))), '''
### How it went

- **Started**: Monday 2026-03-02
- **Ended**: Wednesday 2026-05-20
- **Time tracked**: 4.5 hours, between Wednesday 2026-03-04 and Wednesday 2026-05-13
- **Events**:
  - Saturday 2026-04-11 14:00 → 18:30: Event rehearsal — with Pebble, Sir Flaps-a-Lot — The hatch stuck twice.
  - Wednesday 2026-05-13 → Thursday 2026-05-14: Event liftoff

$_ask''');
    },
  );

  test('says no more than there is', () async {
    tasks = [];
    expect(await render(_project(_completed(DateTime(2026, 5, 20)))), '''
### How it went

- **Started**: Monday 2026-03-02
- **Ended**: Wednesday 2026-05-20

$_ask''');
  });

  test('starts with the first tracked day when that was before', () async {
    onTasks['rocket'] = [
      _time('a', DateTime(2026, 2, 27, 9), DateTime(2026, 2, 27, 11)),
    ];
    expect(
      await render(_project(_completed(DateTime(2026, 5, 20)))),
      contains('**Started**: Friday 2026-02-27'),
    );
  });

  test('one without tasks tells the events it is linked with, and starts with '
      'the first when that was before', () async {
    tasks = [];
    events = [
      _event('summit', DateTime(2025, 7, 13)),
      _event('elsewhere', DateTime(2025, 7, 14)),
    ];
    onProject = [_link('waddle', 'summit')];
    projectOfEvent = {'summit': 'waddle'};
    expect(await render(_project(_completed(DateTime(2026, 5, 20)))), '''
### How it went

- **Started**: Sunday 2025-07-13
- **Ended**: Wednesday 2026-05-20
- **Events**:
  - Sunday 2025-07-13: Event summit

$_ask''');
  });

  test('an event linked with the project and a task of it is told once, and '
      'one that is in another project not at all', () async {
    events = [
      _event('both', DateTime(2026, 5, 13)),
      _event('other', DateTime(2026, 5, 14)),
    ];
    onProject = [_link('waddle', 'both')];
    projectOfEvent = {'both': 'waddle', 'other': 'ice-shelf'};
    final text = await render(_project(_completed(DateTime(2026, 5, 20))));
    expect('Event both'.allMatches(text), hasLength(1));
    expect(text, isNot(contains('Event other')));
  });

  test('a private event stays out of a project that is not', () async {
    tasks = [];
    events = [_event('secret', DateTime(2025, 7, 13), private: true)];
    onProject = [_link('waddle', 'secret')];
    projectOfEvent = {'secret': 'waddle'};
    final open = await render(_project(_completed(DateTime(2026, 5, 20))));
    expect(open, isNot(contains('Event secret')));
    // Nor does its date show.
    expect(open, contains('**Started**: Monday 2026-03-02'));
    expect(
      await render(
        _project(_completed(DateTime(2026, 5, 20)), private: true),
      ),
      contains('Event secret'),
    );
  });

  test('an event added from the task is one of its events', () async {
    eventFromTask = true;
    events = [_event('liftoff', DateTime(2026, 5, 13))];
    expect(
      await render(_project(_completed(DateTime(2026, 5, 20)))),
      contains('  - Wednesday 2026-05-13: Event liftoff\n'),
    );
  });

  test('a night is not two days, and midnight not the next one', () async {
    events = [
      _event(
        'party',
        DateTime(2026, 5, 9, 20),
        to: DateTime(2026, 5, 10, 2, 30),
      ),
      _event('fair', DateTime(2026, 5, 16), to: DateTime(2026, 5, 17)),
    ];
    final text = await render(_project(_completed(DateTime(2026, 5, 20))));
    expect(
      text,
      contains('Saturday 2026-05-09 20:00 → Sunday 2026-05-10 02:30: '),
    );
    expect(text, contains('  - Saturday 2026-05-16: Event fair\n'));
  });

  test('a project archived later ended when it was completed', () async {
    final archived = ProjectStatus.archived(
      id: 'a',
      createdAt: DateTime(2026, 9),
      utcOffset: 0,
    );
    expect(
      await render(
        _project(archived, before: [_completed(DateTime(2026, 5, 20))]),
      ),
      contains('**Ended**: Wednesday 2026-05-20'),
    );
    expect(
      await render(_project(archived)),
      contains('**Ended**: Tuesday 2026-09-01'),
    );
    // Taken up again after it was completed: that was not the end.
    expect(
      await render(
        _project(
          archived,
          before: [
            _completed(DateTime(2026, 5, 20)),
            ProjectStatus.active(
              id: 'b',
              createdAt: DateTime(2026, 6),
              utcOffset: 0,
            ),
          ],
        ),
      ),
      contains('**Ended**: Tuesday 2026-09-01'),
    );
  });

  test('nothing is read while the project runs', () async {
    expect(
      await render(
        _project(
          ProjectStatus.active(id: 'a', createdAt: _start, utcOffset: 0),
        ),
      ),
      isEmpty,
    );
    verifyNever(
      () => journal.getLinkedEntities(linkedTo: any(named: 'linkedTo')),
    );
  });

  test(
    'what is private stays out, unless the project is private too',
    () async {
      events = [
        _event('open', DateTime(2026, 4)),
        _event('secret', DateTime(2026, 4, 2), private: true),
      ];
      people = [_person('pebble', 'Pebble', private: true)];
      withPeople = [_link('pebble', 'open')];
      onTasks['rocket'] = [
        JournalEntity.journalEntry(
          meta: _meta(
            'hidden',
            DateTime(2026, 4, 3, 9),
            to: DateTime(2026, 4, 3, 11),
            private: true,
          ),
        ),
      ];
      // Its agent knew who was there.
      lines = {'open': 'A night with P.'};
      final completed = _completed(DateTime(2026, 5, 20));

      final shared = await render(_project(completed));
      expect(shared, contains('Event open'));
      expect(shared, isNot(contains('secret')));
      expect(shared, isNot(contains('Pebble')));
      expect(shared, isNot(contains('A night with P.')));
      expect(shared, isNot(contains('Time tracked')));

      final private = await render(_project(completed, private: true));
      expect(private, contains('Event open — with Pebble — A night with P.'));
      expect(private, contains('**Time tracked**: 2.0 hours'));
      expect(private, contains('Event secret'));

      tasks = [_task('rocket', private: true)];
      expect(await render(_project(completed)), isNot(contains('Events')));
    },
  );

  test('the line of an event with something private in it stays out', () async {
    events = [_event('open', DateTime(2026, 4))];
    lines = {'open': 'What the note said.'};
    final completed = _completed(DateTime(2026, 5, 20));
    expect(
      await render(_project(completed)),
      contains('Event open — What the note said.'),
    );

    onEvents['open'] = [
      JournalEntity.journalEntry(meta: _meta('n', _start, private: true)),
    ];
    expect(await render(_project(completed)), contains('Event open\n'));
    // Somebody who is hidden right now cannot be checked.
    onEvents = {};
    withPeople = [_link('gone', 'open')];
    expect(await render(_project(completed)), contains('Event open\n'));
  });

  test(
    'a long project names its first forty events and counts the rest',
    () async {
      events = [
        for (var i = 0; i < 43; i++) _event('$i', DateTime(2026, 3, 3 + i)),
      ];
      final text = await render(_project(_completed(DateTime(2026, 5, 20))));
      expect(text, contains('Event 39\n  - and 3 more\n'));
      expect(text, isNot(contains('Event 40')));
    },
  );

  test('a failed read is logged and leaves the wake its other facts', () async {
    when(
      () => journal.getLinkedEntities(linkedTo: 'waddle'),
    ).thenThrow(StateError('closed'));
    expect(await render(_project(_completed(DateTime(2026, 5, 20)))), isEmpty);
    expect(errors, ['failed to read what a finished project was']);
  });
}
