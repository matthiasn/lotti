import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/features/agents/service/project_creation.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../projects/test_utils.dart';

void main() {
  late MockPersistenceLogic persistence;
  late MockProjectRepository repository;
  late MockAgentTemplateService templates;
  late MockProjectAgentService agents;
  late MockEntitiesCacheService cache;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    persistence = MockPersistenceLogic();
    repository = MockProjectRepository();
    templates = MockAgentTemplateService();
    agents = MockProjectAgentService();
    cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(() => templates.listTemplates()).thenAnswer((_) async => []);
    when(
      () => templates.listTemplatesForCategory(any()),
    ).thenAnswer((_) async => []);
    when(
      () => persistence.createMetadata(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        categoryId: any(named: 'categoryId'),
        private: any(named: 'private'),
      ),
    ).thenAnswer(
      (invocation) async => Metadata(
        id: 'new-project',
        createdAt: DateTime(2026, 12, 10),
        updatedAt: DateTime(2026, 12, 10),
        dateFrom: DateTime(2026, 12, 10),
        dateTo: DateTime(2026, 12, 10),
        categoryId: invocation.namedArguments[#categoryId] as String?,
        private: invocation.namedArguments[#private] as bool?,
      ),
    );
    await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<PersistenceLogic>(persistence)
          ..registerSingleton<EntitiesCacheService>(cache);
      },
    );
  });
  tearDown(tearDownTestGetIt);

  /// Runs [createProjectWithAgent] from a button, since it takes a ref.
  Future<ProjectEntry?> create(
    WidgetTester tester, {
    bool isPrivate = false,
    String? categoryId = 'cat-1',
  }) async {
    ProjectEntry? result;
    var done = false;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () async {
              result = await createProjectWithAgent(
                ref,
                title: 'Gamma',
                categoryId: categoryId,
                isPrivate: isPrivate,
              );
              done = true;
            },
            child: const Text('go'),
          ),
        ),
        overrides: <Override>[
          ...withServiceOverrides([
            entitiesCacheServiceProvider.overrideWithValue(cache),
            projectRepositoryProvider.overrideWithValue(repository),
            agentTemplateServiceProvider.overrideWithValue(templates),
            projectAgentServiceProvider.overrideWithValue(agents),
          ]),
        ],
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(done, isTrue);
    return result;
  }

  void stubWrite(ProjectEntry? result) => when(
    () => repository.createProject(project: any(named: 'project')),
  ).thenAnswer((_) async => result);

  ProjectEntry written() =>
      verify(
            () =>
                repository.createProject(project: captureAny(named: 'project')),
          ).captured.single
          as ProjectEntry;

  testWidgets('writes an open project with the title, in the category', (
    tester,
  ) async {
    stubWrite(makeTestProject(id: 'new-project'));

    final created = await create(tester);

    expect(created?.meta.id, 'new-project');
    final project = written();
    expect(project.data.title, 'Gamma');
    expect(project.meta.categoryId, 'cat-1');
    expect(project.meta.private, isNull);
    expect(project.data.status, isA<ProjectOpen>());
  });

  testWidgets('a private task gets a private project, the only kind the '
      'picker lists and a link accepts', (tester) async {
    stubWrite(makeTestProject(id: 'new-project'));

    await create(tester, isPrivate: true);

    expect(written().meta.private, isTrue);
  });

  testWidgets('a refused write resolves to null and provisions no agent', (
    tester,
  ) async {
    stubWrite(null);

    expect(await create(tester), isNull);
    verifyNever(() => templates.listTemplates());
  });
}
