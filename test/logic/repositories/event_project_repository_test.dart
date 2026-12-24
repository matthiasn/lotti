import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/logic/repositories/event_project_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_event_lookup.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/projects/test_utils.dart';
import '../../helpers/fallbacks.dart';
import '../../helpers/real_journal_persistence.dart';
import '../../helpers/service_overrides.dart';
import '../../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final bench = RealJournalPersistence();
  final at = DateTime(2026, 5, 13);
  late EventProjectRepository repository;

  Future<void> save(JournalEntity entity) =>
      bench.journalDb.updateJournalEntity(entity);

  Future<void> link(String from, String to, {DateTime? updatedAt}) =>
      bench.journalDb.upsertEntryLink(
        EntryLink.basic(
          id: '$from-$to',
          fromId: from,
          toId: to,
          createdAt: at,
          updatedAt: updatedAt ?? at,
          vectorClock: null,
        ),
      );

  /// What the event is linked with now, as `from-to`.
  Future<Set<String>> live() async => {
    for (final link in await bench.journalDb.typedLinksForTaskIds(
      {
        'liftoff',
      },
      types: {'BasicLink'},
    ))
      '${link.fromId}-${link.toId}',
  };

  setUp(() async {
    await bench.setUp();
    repository = EventProjectRepository(
      journalDb: bench.journalDb,
      journalRepository: bench.journalRepository(),
      persistenceLogic: bench.persistenceLogic,
    );
    await save(
      JournalEntity.event(
        meta: Metadata(
          id: 'liftoff',
          createdAt: at,
          updatedAt: at,
          dateFrom: at,
          dateTo: at,
        ),
        data: const EventData(
          title: 'Liftoff',
          status: EventStatus.completed,
          stars: 0,
        ),
      ),
    );
    await save(makeTestProject(id: 'waddle', categoryId: 'colony'));
    await save(makeTestProject(id: 'shelf', categoryId: 'expeditions'));
  });

  tearDown(bench.tearDown);

  test(
    'puts an event into a project, into another one, and into none',
    () async {
      expect(await repository.getProjectOf('liftoff'), isNull);

      expect(await repository.setProjectOf('liftoff', 'waddle'), isTrue);
      expect(await live(), {'waddle-liftoff'});
      expect((await repository.getProjectOf('liftoff'))?.meta.id, 'waddle');

      // The same one again changes nothing, and is not a failure.
      expect(await repository.setProjectOf('liftoff', 'waddle'), isTrue);
      expect(await live(), {'waddle-liftoff'});

      expect(await repository.setProjectOf('liftoff', 'shelf'), isTrue);
      expect(await live(), {'shelf-liftoff'});

      expect(await repository.setProjectOf('liftoff', null), isTrue);
      expect(await live(), isEmpty);
      expect(await repository.getProjectOf('liftoff'), isNull);
    },
  );

  test(
    'removes every other project, and nothing else that is linked',
    () async {
      await save(
        JournalEntity.journalEntry(
          meta: Metadata(
            id: 'note',
            createdAt: at,
            updatedAt: at,
            dateFrom: at,
            dateTo: at,
          ),
        ),
      );
      await link('liftoff', 'note');
      await link('waddle', 'liftoff');
      await link('liftoff', 'shelf');

      expect(await repository.setProjectOf('liftoff', null), isTrue);
      expect(await live(), {'liftoff-note'});
    },
  );

  test('keeps the project it has when the new link is not stored', () async {
    await link('waddle', 'liftoff');
    final persistence = MockPersistenceLogic();
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => false);

    expect(
      await EventProjectRepository(
        journalDb: bench.journalDb,
        journalRepository: bench.journalRepository(),
        persistenceLogic: persistence,
      ).setProjectOf('liftoff', 'shelf'),
      isFalse,
    );
    expect(await live(), {'waddle-liftoff'});
  });

  test('says so when an old link could not be removed', () async {
    await link('waddle', 'liftoff');
    final journal = MockJournalRepository();
    when(
      () => journal.removeTypedLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
        linkType: any(named: 'linkType'),
      ),
    ).thenAnswer((_) async => 0);

    expect(
      await EventProjectRepository(
        journalDb: bench.journalDb,
        journalRepository: journal,
        persistenceLogic: bench.persistenceLogic,
      ).setProjectOf('liftoff', null),
      isFalse,
    );
  });

  test('a private project is neither named nor offered while private entries '
      'are hidden', () async {
    final secret = makeTestProject(id: 'secret');
    await save(secret.copyWith(meta: secret.meta.copyWith(private: true)));
    await link('secret', 'liftoff');
    Future<void> showPrivate(bool status) => bench.journalDb.upsertConfigFlag(
      ConfigFlag(name: privateFlag, description: '', status: status),
    );

    await showPrivate(false);
    expect(await repository.getProjectOf('liftoff'), isNull);
    expect(
      (await repository.getChoices(null)).map((p) => p.meta.id),
      isNot(contains('secret')),
    );
    // The reader still knows it, for those who may name it.
    expect(
      await projectsOfEvents({'liftoff'}, journalDb: bench.journalDb),
      {'liftoff': 'secret'},
    );

    await showPrivate(true);
    expect((await repository.getProjectOf('liftoff'))?.meta.id, 'secret');
  });

  test('is there for the app, and the journal tells the same of many '
      'events', () async {
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        journalDbProvider.overrideWithValue(bench.journalDb),
        journalRepositoryProvider.overrideWithValue(bench.journalRepository()),
        persistenceLogicProvider.overrideWithValue(bench.persistenceLogic),
      ]),
    );
    addTearDown(container.dispose);

    final provided = container.read(eventProjectRepositoryProvider);
    expect(await provided.setProjectOf('liftoff', 'waddle'), isTrue);
    expect(
      await bench.journalRepository().getProjectsOfEvents({'liftoff', 'none'}),
      {'liftoff': 'waddle'},
    );
  });

  test('offers the projects of the category first', () async {
    Future<List<String>> choices(String? categoryId) async => [
      for (final project in await repository.getChoices(categoryId))
        project.meta.id,
    ];
    expect((await choices('colony')).first, 'waddle');
    expect((await choices('expeditions')).first, 'shelf');
    expect(await choices(null), unorderedEquals(['waddle', 'shelf']));
  });
}
