import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_queue.dart';
import 'package:lotti/features/events/ui/widgets/event_consent_card.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../agents/ui/ai_summary_card/test_bench.dart';
import '../../../categories/test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final asked = testRehearsalEvent.copyWith(
    meta: testRehearsalEvent.meta.copyWith(categoryId: 'trips'),
    data: testRehearsalEvent.data.copyWith(
      modelConsent: EventModelConsent.asked,
    ),
  );
  final eventId = asked.meta.id;
  late MockJournalRepository journal;
  late MockEventAgentService agents;
  late MockAgentTemplateService templates;
  late RecordingBackfillQueue backfill;
  late MockEntitiesCacheService cache;
  late bool stores;

  /// What was stored, in order.
  late List<EventModelConsent?> stored;

  setUp(() async {
    journal = MockJournalRepository();
    agents = MockEventAgentService();
    templates = MockAgentTemplateService();
    backfill = RecordingBackfillQueue();
    cache = MockEntitiesCacheService();
    stores = true;
    stored = [];
    await setUpTestGetIt(
      additionalSetup: () =>
          getIt.registerSingleton<EntitiesCacheService>(cache),
    );
    when(() => journal.changeEventData(eventId, any())).thenAnswer((it) async {
      if (!stores) return false;
      final change =
          it.positionalArguments[1]
              as EventData? Function(
                EventData,
              );
      final next = change(asked.data);
      if (next != null) stored.add(next.modelConsent);
      return true;
    });
    when(
      () => agents.getEventAgentForEvent(eventId),
    ).thenAnswer((_) async => null);
    when(
      () => agents.createEventAgent(
        eventId: any(named: 'eventId'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
      ),
    ).thenAnswer((_) async {
      // Only once the yes is stored: the agent reads the event at once.
      expect(stored, [null]);
      return makeTestIdentity(kind: 'event_agent');
    });
  });
  tearDown(tearDownTestGetIt);

  /// The event has the agent an older version of Lotti gave it.
  void stubAgent() => when(
    () => agents.getEventAgentForEvent(eventId),
  ).thenAnswer((_) async => makeTestIdentity(kind: 'event_agent'));

  Future<void> pump(
    WidgetTester tester, {
    EventModelConsent consent = EventModelConsent.asked,
    String? templateId = 'tpl-event',
    int photoCount = 3,
    ValueNotifier<bool>? isShown,
  }) async {
    when(() => cache.getCategoryById('trips')).thenReturn(
      CategoryTestUtils.createTestCategory(
        id: 'trips',
        name: 'Trips',
      ).copyWith(defaultEventTemplateId: templateId),
    );
    final db = MockJournalDb();
    when(() => db.journalEntityById(eventId)).thenAnswer((_) async => asked);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ValueListenableBuilder(
          valueListenable: isShown ?? ValueNotifier(true),
          builder: (_, shown, _) => shown
              ? EventConsentCard(
                  event: asked.copyWith(
                    data: asked.data.copyWith(modelConsent: consent),
                  ),
                  photoCount: photoCount,
                )
              : const SizedBox(),
        ),
        overrides: [
          journalRepositoryProvider.overrideWithValue(journal),
          journalDbProvider.overrideWithValue(db),
          eventAgentServiceProvider.overrideWithValue(agents),
          agentTemplateServiceProvider.overrideWithValue(templates),
          entitiesCacheServiceProvider.overrideWithValue(cache),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          inferenceBackfillQueueProvider.overrideWith(() => backfill),
        ],
      ),
    );
    await tester.pump();
  }

  void verifyNoAgent() => verifyNever(
    () => agents.createEventAgent(
      eventId: any(named: 'eventId'),
      templateId: any(named: 'templateId'),
      profileId: any(named: 'profileId'),
      allowedCategoryIds: any(named: 'allowedCategoryIds'),
    ),
  );

  testWidgets('says what goes to the agent, and a yes gives the event that of '
      'its category', (tester) async {
    await pump(tester);
    expect(find.text('Let an agent read this event?'), findsOneWidget);
    expect(
      find.text(
        'It gets the name, your notes, the place, who was there and 3 photos. '
        'That includes voice notes, tasks and whatever else you add later, and '
        'your other agents can read it too. With a cloud model, all of it goes '
        'to the provider.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Yes, let it read'));
    await tester.pumpAndSettle();
    verify(
      () => agents.createEventAgent(
        eventId: eventId,
        templateId: 'tpl-event',
        profileId: any(named: 'profileId'),
        allowedCategoryIds: {'trips'},
      ),
    ).called(1);
    expect(stored, [null]);
    expect(backfill.caughtUp, [eventId]);
  });

  testWidgets('says nothing of photos when there are none', (tester) async {
    await pump(tester, photoCount: 0);
    expect(find.textContaining('photo'), findsNothing);
  });

  testWidgets('not now is stored, and starts nothing', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(stored, [EventModelConsent.declined]);
    verifyNoAgent();
    expect(backfill.caughtUp, isEmpty);
  });

  testWidgets('after a not now it is a quiet line that can still be '
      'answered', (tester) async {
    await pump(tester, consent: EventModelConsent.declined);
    expect(find.text('No agent on this event'), findsOneWidget);
    expect(find.text('Not now'), findsNothing);
    await tester.tap(find.text('Let an agent read it'));
    await tester.pumpAndSettle();
    expect(stored, [null]);
    expect(backfill.caughtUp, [eventId]);
  });

  testWidgets('without an agent of the category the user picks one, and until '
      'then nothing is stored', (tester) async {
    when(
      () => templates.listTemplatesForCategory('trips'),
    ).thenAnswer((_) async => []);
    when(() => templates.listTemplates()).thenAnswer((_) async => []);
    await pump(tester, templateId: null);
    await tester.tap(find.text('Yes, let it read'));
    await tester.pumpAndSettle();
    verify(() => templates.listTemplatesForCategory('trips')).called(1);
    expect(stored, isEmpty);
    verifyNoAgent();
  });

  testWidgets('an answer that is not stored starts nothing, and can be given '
      'again', (tester) async {
    stores = false;
    await pump(tester);
    for (final answer in ['Yes, let it read', 'Not now']) {
      await tester.tap(find.text(answer));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SnackBar), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(find.byType(EventConsentCard)),
      ).removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }
    verifyNoAgent();
    expect(backfill.caughtUp, isEmpty);
    stores = true;
    await tester.tap(find.text('Yes, let it read'));
    await tester.pumpAndSettle();
    expect(stored, [null]);
  });

  for (final templateId in ['tpl-event', null]) {
    testWidgets('an agent it has already is kept, with $templateId as that of '
        'its category', (tester) async {
      stubAgent();
      await pump(tester, templateId: templateId);
      await tester.tap(find.text('Yes, let it read'));
      await tester.pumpAndSettle();
      expect(stored, [null]);
      verifyNoAgent();
      expect(backfill.caughtUp, [eventId]);
    });
  }

  testWidgets('says when the agent could not be made, also when the card is '
      'gone by then', (tester) async {
    final creation = Completer<AgentIdentityEntity>();
    when(
      () => agents.createEventAgent(
        eventId: any(named: 'eventId'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
      ),
    ).thenAnswer((_) => creation.future);
    final isShown = ValueNotifier(true);
    addTearDown(isShown.dispose);
    await pump(tester, isShown: isShown);
    await tester.tap(find.text('Yes, let it read'));
    await tester.pump();
    // As on the event page, once the yes is stored.
    isShown.value = false;
    await tester.pump();
    expect(find.byType(EventConsentCard), findsNothing);
    creation.completeError(StateError('template is gone'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('template is gone'), findsOneWidget);
    expect(backfill.caughtUp, isEmpty);
  });
}
