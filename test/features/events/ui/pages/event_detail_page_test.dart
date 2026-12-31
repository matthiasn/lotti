import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/ui/pages/event_detail_page.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_consent_card.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_picker.dart';
import 'package:lotti/features/events/ui/widgets/event_detail_view.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_gallery.dart';
import 'package:lotti/features/events/ui/widgets/event_report_section.dart';
import 'package:lotti/features/events/ui/widgets/event_share_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_star_rating.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_ai_responses_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_items.dart';
import 'package:lotti/features/journal/ui/widgets/entry_action_bar.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/state/entry_people_providers.dart';
import 'package:lotti/features/relationships/state/relationships_providers.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/ui/widgets/recording/glass_record_button.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/event_project_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/fake_linked_entries_controller.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../helpers/stub_audio_recorder_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../../widgets/map/map_test_utils.dart';
import '../../../agents/test_utils.dart';
import '../../../projects/test_utils.dart';
import '../../../relationships/helpers/test_people.dart';
import '../../event_report_fixtures.dart';

const _eventId = 'event-1';

/// Yields a null entry to exercise the page's loading / not-yet-resolved
/// branch. The resolved branch's data shaping (cover, timeline, tasks, summary)
/// is the pure `eventDetailDataFromEntities`, covered directly in
/// `event_view_mapping_test`; here we cover the page glue that wires it.
class _NullEntryController extends EntryController {
  @override
  Future<EntryState?> build() {
    state = const AsyncData(null);
    return SynchronousFuture(null);
  }
}

/// Fails to load the entry, to exercise the page's terminal-error branch.
class _ErrorEntryController extends EntryController {
  @override
  Future<EntryState?> build() {
    state = AsyncError(Exception('load failed'), StackTrace.current);
    return Future<EntryState?>.error(Exception('load failed'));
  }
}

/// Records the inline-edit mutations the page wires to, so we can assert the
/// page calls the controller (rather than bouncing to the old editor).
class _RecordingEntryController extends FakeEntryController {
  // ignore: use_super_parameters, parent uses a private `_entity` field
  new(JournalEvent entity, {this.deleted = true}) : super(entity);

  /// What [delete] answers: whether the deletion was stored.
  final bool deleted;

  final titles = <String>[];
  final ratings = <double>[];
  final novelties = <EventNovelty?>[];
  final categories = <String?>[];
  final statuses = <EventStatus>[];
  final covers = <String?>[];
  final languages = <String?>[];
  int deletes = 0;

  @override
  Future<bool> updateEventTitle(String title) async {
    titles.add(title);
    return true;
  }

  @override
  Future<bool> updateEventNovelty(EventNovelty? novelty) async {
    novelties.add(novelty);
    return true;
  }

  @override
  Future<bool> updateRating(double stars) async {
    ratings.add(stars);
    return true;
  }

  @override
  Future<bool> updateCategoryId(String? categoryId) async {
    categories.add(categoryId);
    return true;
  }

  @override
  Future<bool> updateEventStatus(EventStatus status) async {
    statuses.add(status);
    return true;
  }

  @override
  Future<bool> updateEventCover(String? imageId, {double? cropX}) async {
    covers.add(imageId);
    return true;
  }

  @override
  Future<bool> updateEventLanguage(String? languageCode) async {
    languages.add(languageCode);
    return true;
  }

  @override
  Future<bool> delete({required bool beamBack}) async {
    deletes++;
    return deleted;
  }
}

/// Serves a photo's linked AI responses without a database.
class _FixedAiResponses extends LinkedAiResponsesController {
  new(super.entryId, this.responses);

  final List<AiResponseEntry> responses;

  @override
  Future<List<AiResponseEntry>> build() async => responses;
}

JournalEvent _event([
  EventStatus status = EventStatus.completed,
  double stars = 5,
]) {
  final now = DateTime(2026, 5, 12);
  return JournalEvent(
    meta: Metadata(
      id: _eventId,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now,
      categoryId: 'cat-1',
    ),
    data: EventData(title: 'Launch Party', stars: stars, status: status),
    entryText: const EntryText(plainText: 'What a night.'),
  );
}

CategoryDefinition _category(String id, String name, String color) =>
    CategoryDefinition(
      id: id,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      name: name,
      vectorClock: null,
      private: false,
      active: true,
      color: color,
    );

void main() {
  late MockPersistenceLogic persistence;
  late MockNavService nav;
  late MockEventProjectRepository projects;

  setUpAll(() {
    registerFallbackValue(FakeTaskData());
    registerFallbackValue(const EntryText(plainText: ''));
  });

  // EntryController resolves several services through getIt at construction
  // time, so even the loading/error fakes need them registered.
  setUp(() async {
    persistence = MockPersistenceLogic();
    nav = MockNavService();
    final projectsTab = MockBeamerDelegate();
    when(() => nav.projectsDelegate).thenReturn(projectsTab);
    final route = ValueNotifier('/events/$_eventId');
    addTearDown(route.dispose);
    when(() => nav.activeRouteChanges).thenReturn(route);
    when(() => nav.activeRoute).thenReturn(route.value);
    when(() => nav.isDelegateAllowed(projectsTab)).thenReturn(true);
    projects = MockEventProjectRepository();
    when(() => projects.getProjectOf(any())).thenAnswer((_) async => null);
    await setUpTestGetIt(
      additionalSetup: () {
        final cache = MockEntitiesCacheService();
        when(() => cache.getCategoryById(any())).thenAnswer((invocation) {
          final id = invocation.positionalArguments.first as String?;
          return id == 'work'
              ? _category('work', 'Work', '#3B82F6')
              : _category('cat-1', 'Friends', '#E91E63');
        });
        when(
          () => cache.sortedCategories,
        ).thenReturn([_category('work', 'Work', '#3B82F6')]);
        when(
          () => persistence.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((_) async => null);
        getIt
          ..registerSingleton<EntitiesCacheService>(cache)
          ..registerSingleton<PersistenceLogic>(persistence)
          ..registerSingleton<EditorStateService>(MockEditorStateService())
          ..registerSingleton<Directory>(Directory.systemTemp);
      },
    );
  });

  tearDown(() async {
    beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  testWidgets('shows a loading indicator when no event is resolved', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget2(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider(
              _eventId,
            ).overrideWith(_NullEntryController.new),
          ]),
          child: const EventDetailPage(eventId: _eventId),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows an error glyph when the entry fails to load', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget2(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider(
              _eventId,
            ).overrideWith(_ErrorEntryController.new),
          ]),
          child: const EventDetailPage(eventId: _eventId),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.byIcon(LottiIcons.error), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  group('resolved event', () {
    Future<void> pumpResolved(
      WidgetTester tester, {
      required List<JournalEntity> linked,
      EntryController Function()? controllerBuilder,
      List<Override> extraOverrides = const [],
      Size size = const Size(500, 2400),
      bool hostScaffold = false,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const page = EventDetailPage(eventId: _eventId);
      // The scope wraps the whole app, as in production, so sheets pushed
      // onto the root navigator can read providers too. The page's action
      // bar watches the recorder, which no widget test can boot.
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider(_eventId).overrideWith(
              controllerBuilder ?? () => FakeEntryController(_event()),
            ),
            resolvedOutgoingLinkedEntriesProvider(
              _eventId,
            ).overrideWithValue(linked),
            audioRecorderControllerProvider.overrideWith(
              StubAudioRecorderController.new,
            ),
            eventProjectRepositoryProvider.overrideWithValue(projects),
            navServiceProvider.overrideWithValue(nav),
            ...extraOverrides,
          ]),
          child: makeTestableWidget2(
            // An outer Scaffold stands in for the app shell's, so a toast
            // that escaped to the root messenger would land on it — at the
            // window's bottom edge, under the bar.
            hostScaffold ? const Scaffold(body: page) : page,
            mediaQueryData: MediaQueryData(size: size),
          ),
        ),
      );
      await tester.pump();
      // The page opens once its reads are in; its own widgets read after that.
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 10));
    }

    testWidgets('maps the resolved event + links into the detail view', (
      tester,
    ) async {
      await pumpResolved(
        tester,
        linked: [testImageEntry, testTextEntry, testTask],
      );

      expect(find.byType(EventDetailView), findsOneWidget);
      expect(find.text('Launch Party'), findsOneWidget);
      // Category resolved via EntitiesCacheService renders in the hero.
      expect(find.text('Friends'), findsOneWidget);
      // The event's own note becomes the summary (no linked AI response).
      expect(find.textContaining('What a night.'), findsOneWidget);
      // Linked photo + note render as timeline entries; the task as a task.
      expect(find.text('Timeline'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
    });

    testWidgets('the default cover follows the links: an older photo linked '
        'later, or a second link to the cover, does not move it', (
      tester,
    ) async {
      // Imported into Lotti long ago, picked for this event after the cover.
      final reused = testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(
          id: 'img-reused',
          createdAt: DateTime(2020),
        ),
        data: testImageEntry.data.copyWith(imageFile: 'reused.jpg'),
      );
      final cover = testImageEntry.copyWith(
        data: testImageEntry.data.copyWith(imageFile: 'cover.jpg'),
      );
      EntryLink link(String id, String toId, DateTime at) => EntryLink.basic(
        id: id,
        fromId: _eventId,
        toId: toId,
        createdAt: at,
        updatedAt: at,
        vectorClock: null,
      );
      await pumpResolved(
        tester,
        linked: [reused, cover],
        extraOverrides: [
          linkedEntriesControllerProvider(_eventId).overrideWith(
            () => FakeLinkedEntriesController(
              id: _eventId,
              links: [
                // Linked again later; the first link is the one that counts.
                link('l3', testImageEntry.meta.id, DateTime(2026, 5, 25)),
                link('l1', testImageEntry.meta.id, DateTime(2026, 5, 10)),
                link('l2', 'img-reused', DateTime(2026, 5, 20)),
              ],
            ),
          ),
        ],
      );

      final hero = tester.widget<EventCoverImage>(
        find
            .descendant(
              of: find.byType(EventDetailView),
              matching: find.byType(EventCoverImage),
            )
            .first,
      );
      expect(
        (hero.image! as FileImage).file.path,
        endsWith('cover.jpg'),
      );
    });

    testWidgets('asks before an agent reads one made of a picked moment', (
      tester,
    ) async {
      final event = _event();
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => FakeEntryController(
          event.copyWith(
            data: event.data.copyWith(modelConsent: EventModelConsent.asked),
          ),
        ),
      );
      expect(find.byType(EventConsentCard), findsOneWidget);
      expect(find.byType(AssignAgentCta), findsNothing);
    });

    testWidgets('dates the event against the injected clock', (tester) async {
      // In a later year the May 2026 event carries its year; a wall-clock
      // read in 2026 would drop it.
      await withClock(Clock.fixed(DateTime(2030, 1, 5)), () async {
        await pumpResolved(tester, linked: const []);
      });

      final view = tester.widget<EventDetailView>(find.byType(EventDetailView));
      expect(view.data.card.dateLabel, 'May 2026');
    });

    testWidgets('renames inline through the controller (not the old editor)', (
      tester,
    ) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.text('Launch Party'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Launch Party v2');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(rec.titles, ['Launch Party v2']);
    });

    testWidgets('sets the rating inline through the controller', (
      tester,
    ) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.bySemanticsLabel('Rate 3 of 5 stars'));
      await tester.pump();

      expect(rec.ratings, [3.0]);
    });

    testWidgets('sets how new it was with one tap', (
      tester,
    ) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.text('First time'));
      await tester.pump();

      expect(rec.novelties, [EventNovelty.firstTime]);
    });

    testWidgets('opens in one step: it does not offer to add people while '
        'they are still being read', (tester) async {
      final people = Completer<List<RelationshipEntry>>();
      await pumpResolved(
        tester,
        linked: const [],
        extraOverrides: [
          peopleOnEntryProvider(
            _eventId,
          ).overrideWith((ref) => people.future),
        ],
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(EventDetailView), findsNothing);

      people.complete(const []);
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(EventDetailView), findsOneWidget);
    });

    testWidgets('a recap written again out of sight leaves the timeline where '
        'it is', (tester) async {
      const agentId = 'event-agent-1';
      var tldr = 'Short.';
      await pumpResolved(
        tester,
        size: const Size(500, 700),
        linked: [
          for (var i = 0; i < 20; i++)
            JournalEntity.journalEntry(
              meta: _event().meta.copyWith(id: 'note-$i'),
              entryText: EntryText(plainText: 'Note $i'),
            ),
        ],
        extraOverrides: [
          eventAgentProvider(_eventId).overrideWith(
            (ref) => makeTestIdentity(
              id: agentId,
              agentId: agentId,
              kind: 'event_agent',
            ),
          ),
          agentReportProvider(agentId).overrideWith(
            (ref) => makeTestReport(agentId: agentId, tldr: tldr),
          ),
        ],
      );
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      final card = find.byType(AgentCardShell, skipOffstage: false);
      expect(tester.getRect(card).bottom, lessThan(0));
      final before = (
        note: tester.getTopLeft(find.text('Note 19')).dy,
        offset: position.pixels,
        card: tester.getSize(card).height,
      );

      tldr = List.filled(30, 'The recap now says much more.').join(' ');
      ProviderScope.containerOf(
        tester.element(find.byType(EventDetailPage)),
      ).invalidate(agentReportProvider(agentId));
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          tester.getTopLeft(find.text('Note 19')).dy,
          closeTo(before.note, .1),
          reason: 'frame $frame',
        );
      }
      final growth = tester.getSize(card).height - before.card;
      expect(growth, greaterThan(20));
      expect(position.pixels, closeTo(before.offset + growth, .1));
    });

    group('event agent recap', () {
      const agentId = 'event-agent-1';
      List<Override> agentWithReport({String? oneLiner}) => [
        eventAgentProvider(_eventId).overrideWith(
          (ref) => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: 'event_agent',
          ),
        ),
        agentReportProvider(agentId).overrideWith(
          (ref) => makeTestReport(
            agentId: agentId,
            oneLiner: oneLiner,
            tldr: 'Everyone stayed until the last song.',
          ),
        ),
      ];

      testWidgets("the hero carries the recap's one-liner", (tester) async {
        await pumpResolved(
          tester,
          linked: const [],
          extraOverrides: agentWithReport(
            oneLiner: 'A rooftop night that ran past two.',
          ),
        );

        final hero = find.byType(FlexibleSpaceBar);
        expect(
          find.descendant(
            of: hero,
            matching: find.text('A rooftop night that ran past two.'),
          ),
          findsOneWidget,
        );
        // The TLDR reads on the page, on the agent's summary card under the
        // hero — not behind a link.
        expect(
          find.descendant(
            of: find.byType(AgentCardShell, skipOffstage: false),
            matching: find.textContaining(
              'Everyone stayed until the last song.',
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
        );
      });

      testWidgets('a recap without a one-liner adds no hero line', (
        tester,
      ) async {
        await pumpResolved(
          tester,
          linked: const [],
          extraOverrides: agentWithReport(),
        );

        final view = tester.widget<EventDetailView>(
          find.byType(EventDetailView),
        );
        expect(view.recapOneLiner, isNull);
      });

      testWidgets('no event agent means no hero line', (tester) async {
        await pumpResolved(
          tester,
          linked: const [],
          extraOverrides: [
            eventAgentProvider(_eventId).overrideWith((ref) => null),
          ],
        );

        final view = tester.widget<EventDetailView>(
          find.byType(EventDetailView),
        );
        expect(view.recapOneLiner, isNull);
      });
    });

    group('photo captions', () {
      final imageId = testImageEntry.meta.id;

      AiResponseEntry analysis({String? oneLiner}) {
        final response = TestAiResponseFactory.create(
          id: 'analysis-1',
          response: 'A long description of the photo.',
        );
        return response.copyWith(
          data: response.data.copyWith(oneLiner: oneLiner),
        );
      }

      testWidgets("a photo is captioned by its analysis's one-liner", (
        tester,
      ) async {
        await pumpResolved(
          tester,
          linked: [testImageEntry],
          extraOverrides: [
            linkedAiResponsesControllerProvider(imageId).overrideWith(
              () => _FixedAiResponses(imageId, [
                analysis(oneLiner: 'Two friends toasting at sunset.'),
              ]),
            ),
          ],
        );
        await tester.pump();

        final view = tester.widget<EventDetailView>(
          find.byType(EventDetailView),
        );
        expect(
          view.data.timeline.single.text,
          'Two friends toasting at sunset.',
        );
        expect(find.text('Two friends toasting at sunset.'), findsOneWidget);
        expect(find.text('test image entry text'), findsNothing);
      });

      testWidgets('a tap on the photo opens its whole analysis, and Open '
          "photo goes on to the photo's entry", (tester) async {
        final beamed = <String>[];
        beamToNamedOverride = beamed.add;
        await pumpResolved(
          tester,
          linked: [testImageEntry],
          extraOverrides: [
            linkedAiResponsesControllerProvider(imageId).overrideWith(
              () => _FixedAiResponses(imageId, [
                analysis(oneLiner: 'Two friends toasting at sunset.'),
              ]),
            ),
          ],
        );
        await tester.pump();

        await tester.tap(find.text('Two friends toasting at sunset.'));
        await tester.pumpAndSettle();

        expect(find.text('What the photo shows'), findsOneWidget);
        expect(
          tester.widget<AgentMarkdownView>(find.byType(AgentMarkdownView)).text,
          'A long description of the photo.',
        );
        expect(beamed, isEmpty);

        await tester.ensureVisible(find.text('Open photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open photo'));
        await tester.pumpAndSettle();

        expect(beamed, [
          '/events/$_eventId/entries/$imageId',
        ]);
      });

      testWidgets('a photo not analysed yet opens its entry straight away', (
        tester,
      ) async {
        final beamed = <String>[];
        beamToNamedOverride = beamed.add;
        await pumpResolved(
          tester,
          linked: [testImageEntry],
          extraOverrides: [
            linkedAiResponsesControllerProvider(
              imageId,
            ).overrideWith(() => _FixedAiResponses(imageId, const [])),
          ],
        );
        await tester.pump();

        await tester.tap(find.text('test image entry text'));
        await tester.pumpAndSettle();

        expect(find.text('What the photo shows'), findsNothing);
        expect(beamed, [
          '/events/$_eventId/entries/$imageId',
        ]);
      });

      testWidgets('without an analysis one-liner the note captions it', (
        tester,
      ) async {
        await pumpResolved(
          tester,
          linked: [testImageEntry],
          extraOverrides: [
            linkedAiResponsesControllerProvider(imageId).overrideWith(
              () => _FixedAiResponses(imageId, [analysis()]),
            ),
          ],
        );
        await tester.pump();

        final view = tester.widget<EventDetailView>(
          find.byType(EventDetailView),
        );
        expect(view.data.timeline.single.text, 'test image entry text');
      });
    });

    testWidgets("a voice memo carries its audio summary's one-liner", (
      tester,
    ) async {
      final audioId = testAudioEntry.meta.id;
      final summary = TestAiResponseFactory.create(
        id: 'summary-1',
        response: 'A long summary of the recording.',
        type: AiResponseType.audioSummary,
      );
      await pumpResolved(
        tester,
        linked: [testAudioEntry],
        extraOverrides: [
          linkedAiResponsesControllerProvider(audioId).overrideWith(
            () => _FixedAiResponses(audioId, [
              summary.copyWith(
                data: summary.data.copyWith(
                  oneLiner: 'The captain toasts the skaters.',
                ),
              ),
            ]),
          ),
        ],
      );
      await tester.pump();

      final view = tester.widget<EventDetailView>(
        find.byType(EventDetailView),
      );
      expect(
        view.data.timeline.single.summary,
        'The captain toasts the skaters.',
      );
      expect(find.text('The captain toasts the skaters.'), findsOneWidget);
    });

    testWidgets('tapping a timeline row opens its linked source entry', (
      tester,
    ) async {
      final beamed = <String>[];
      beamToNamedOverride = beamed.add;

      await pumpResolved(tester, linked: [testTextEntry]);

      await tester.tap(find.text('test entry text'));
      await tester.pump();

      expect(
        beamed,
        [
          '/events/$_eventId/entries/${testTextEntry.meta.id}',
        ],
      );
    });

    testWidgets('the category pill picks a category through the controller', (
      tester,
    ) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.text('Friends')); // category pill
      await tester.pumpAndSettle();
      await tester.tap(find.text('Work')); // a row from sortedCategories
      await tester.pumpAndSettle();

      expect(rec.categories, ['work']);
    });

    testWidgets('clearing the category through the picker', (tester) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.text('Friends'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear')); // the explicit "none" row
      await tester.pumpAndSettle();

      expect(rec.categories, [null]);
    });

    testWidgets('tapping the date opens the shared date-time editor', (
      tester,
    ) async {
      await pumpResolved(tester, linked: const []);
      await tester.tap(find.textContaining('May 2026')); // hero date line
      await tester.pumpAndSettle();
      expect(find.text('Date & Time'), findsOneWidget);
    });

    testWidgets('the language chip picks the language through the '
        'controller', (tester) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('German'));
      await tester.pumpAndSettle();

      expect(rec.languages, ['de']);
      expect(find.text('Swedish'), findsNothing, reason: 'the sheet closed');
    });

    testWidgets('the status pill sets a status through the controller', (
      tester,
    ) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.text('Completed')); // status pill
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelled')); // a status row
      await tester.pumpAndSettle();

      expect(rec.statuses, [EventStatus.cancelled]);
    });

    group('completing an event', () {
      late List<String> routes;
      late MockJournalRepository journal;

      setUpAll(
        () => registerFallbackValue((EventData data) => null as EventData?),
      );

      setUp(() {
        routes = [];
        journal = MockJournalRepository();
        beamToNamedOverride = routes.add;
        when(() => nav.currentPath).thenReturn('/events/$_eventId');
      });

      const nudge = 'It has no final report yet.';

      /// Picks Completed for a planned event and answers what was written.
      Future<EventData?> pickCompleted(
        WidgetTester tester, {
        TaskDocumentEntry? report,
        TaskDocumentEntry? hiddenReport,
        Override? reportOverride,
        TaskDocumentEntry? Function()? storedReport,
        bool stored = true,
      }) async {
        final before = _event(EventStatus.planned);
        EventData? written;
        when(() => journal.changeEventData(_eventId, any())).thenAnswer((
          call,
        ) async {
          final change =
              call.positionalArguments[1] as EventData? Function(EventData);
          written = change(before.data);
          return stored;
        });
        final documents = MockTaskDocumentRepository();
        when(
          () => documents.reportOf(_eventId),
        ).thenAnswer(
          (_) async =>
              storedReport == null ? report ?? hiddenReport : storedReport(),
        );
        await pumpResolved(
          tester,
          linked: const [],
          controllerBuilder: () => FakeEntryController(before),
          extraOverrides: [
            reportOverride ??
                eventReportProvider(_eventId).overrideWithValue(report),
            taskDocumentRepositoryProvider.overrideWithValue(documents),
            journalRepositoryProvider.overrideWithValue(journal),
          ],
        );
        await tester.tap(find.text('Planned'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Completed'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(written?.status, EventStatus.completed);
        return written;
      }

      testWidgets('needs no report: one is only suggested, and the suggestion '
          'can be waved off', (tester) async {
        final written = await pickCompleted(tester);

        expect(
          written,
          _event(EventStatus.planned).data.copyWith(
            status: EventStatus.completed,
          ),
        );
        expect(routes, isEmpty);
        expect(find.text(nudge), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(DesignSystemToast),
            matching: find.byIcon(LottiIcons.close),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(nudge), findsNothing);
        verify(() => journal.changeEventData(_eventId, any())).called(1);
      });

      testWidgets('leads to writing a report from the suggestion', (
        tester,
      ) async {
        await pickCompleted(tester);
        await tester.tap(find.text('Write report'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Edit the report'), findsOneWidget);
        expect(routes, isEmpty);
      });

      testWidgets(
        'leads on to a draft that was still loading, or arrived while '
        'the suggestion was on screen',
        (tester) async {
          final draft = eventReportDocument(eventReportVersion());
          for (final (stored, arrives) in [
            (draft, true),
            (null, true),
            // Still not loaded when it is tapped.
            (draft, false),
          ]) {
            routes.clear();
            TaskDocumentEntry? shown;
            await pickCompleted(
              tester,
              hiddenReport: stored,
              reportOverride: eventReportProvider(
                _eventId,
              ).overrideWith((ref) => shown),
            );

            shown = arrives ? draft : null;
            ProviderScope.containerOf(
              tester.element(find.byType(EventDetailPage)),
            ).invalidate(eventReportProvider(_eventId));
            await tester.tap(find.text('Write report'));
            await tester.pump();
            expect(routes, [eventReportRoute(_eventId, draft.id)]);
            await tester.pumpWidget(const SizedBox.shrink());
          }
        },
      );

      testWidgets('starts a report anew when the draft was deleted meanwhile, '
          'and leaves one alone that came hidden', (tester) async {
        final draft = eventReportDocument(eventReportVersion());
        TaskDocumentEntry? now = draft;
        Future<void> pick() => pickCompleted(tester, storedReport: () => now);
        Future<void> write() async {
          await tester.tap(find.text('Write report'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }

        await pick();
        now = null;
        await write();
        expect(find.text('Edit the report'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());

        await pick();
        now = draft.copyWith(meta: draft.meta.copyWith(private: true));
        await write();
        expect(find.text('Edit the report'), findsNothing);
        expect(routes, isEmpty);
      });

      testWidgets('leads on to the draft there is', (tester) async {
        final report = eventReportDocument(eventReportVersion());
        await pickCompleted(tester, report: report);
        expect(routes, isEmpty);

        await tester.tap(find.text('Write report'));
        await tester.pump();
        expect(routes, [eventReportRoute(_eventId, report.id)]);
        await tester.pump(const Duration(seconds: 1));
      });

      testWidgets('suggests nothing when its report is closed, or is there '
          'but hidden', (tester) async {
        final draft = eventReportDocument(eventReportVersion());
        final hiddenDraft = draft.copyWith(
          meta: draft.meta.copyWith(private: true),
        );
        for (final (report, hiddenReport) in [
          (eventReportDocument(eventReportVersion(), closedNumber: 1), null),
          (null, hiddenDraft),
        ]) {
          await pickCompleted(
            tester,
            report: report,
            hiddenReport: hiddenReport,
          );
          expect(find.byType(DesignSystemToast), findsNothing);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });

      testWidgets('says when it was not stored, and suggests nothing', (
        tester,
      ) async {
        await pickCompleted(tester, stored: false);

        expect(
          find.text("That didn't save — please try again."),
          findsOneWidget,
        );
        expect(find.text(nudge), findsNothing);
        await tester.pump(const Duration(seconds: 10));
      });
    });

    testWidgets('an event that starts and ends at once shows where all it '
        'holds was recorded', (tester) async {
      final event = _event();
      expect(event.meta.dateTo, event.meta.dateFrom);
      JournalEntity note(String id, double latitude, DateTime at) =>
          JournalEntity.journalEntry(
            meta: event.meta.copyWith(id: id, dateFrom: at, dateTo: at),
            geolocation: Geolocation(
              createdAt: at,
              latitude: latitude,
              longitude: 13,
              geohashString: '',
            ),
          );
      await pumpResolved(
        tester,
        linked: [
          note('before', 52.4, DateTime(2026, 5, 11, 20)),
          note('after', 52.5, DateTime(2026, 5, 13, 9)),
        ],
        extraOverrides: [mapTilesOverride()],
      );

      expect(
        [for (final dot in mapDots(tester)) dot.latitude],
        [closeTo(52.4, .001), closeTo(52.5, .001)],
      );
    });

    for (final (what, status, stars, now, offered) in [
      ('once it started', EventStatus.planned, 0, DateTime(2026, 5, 12), true),
      ('not before', EventStatus.planned, 0, DateTime(2026, 5, 11), false),
      ('not when called off', EventStatus.missed, 0, DateTime(2026, 6), false),
      (
        'nor then for its stars',
        EventStatus.missed,
        4,
        DateTime(2026, 6),
        false,
      ),
    ]) {
      testWidgets('offers the report $what', (tester) async {
        await withClock(Clock.fixed(now), () async {
          await pumpResolved(
            tester,
            linked: const [],
            controllerBuilder: () =>
                FakeEntryController(_event(status, stars.toDouble())),
          );
          expect(
            find.byType(EventReportSection),
            offered ? findsOneWidget : findsNothing,
          );
          // How it was is asked when the report is closed.
          expect(
            find.byType(EventStarRating),
            stars == 0 ? findsNothing : findsOneWidget,
          );
        });
      });
    }

    testWidgets('offers the report when it starts under an open page', (
      tester,
    ) async {
      var now = DateTime(2026, 5, 11);
      await withClock(Clock(() => now), () async {
        await pumpResolved(
          tester,
          linked: const [],
          controllerBuilder: () =>
              FakeEntryController(_event(EventStatus.planned, 0)),
        );
        expect(find.byType(EventReportSection), findsNothing);

        now = DateTime(2026, 5, 12);
        await tester.pump(const Duration(days: 1));
        await tester.pump();
        expect(find.byType(EventReportSection), findsOneWidget);
      });
    });

    testWidgets('re-picking the current status writes nothing', (
      tester,
    ) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: const [],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.text('Completed')); // status pill
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('event-status-completed')),
      ); // the current row
      await tester.pumpAndSettle();

      expect(rec.statuses, isEmpty);
      expect(
        find.byKey(const ValueKey('event-status-completed')),
        findsNothing,
        reason: 'the picker closed',
      );
    });

    for (final deleted in [true, false]) {
      testWidgets(
        'the overflow menu deletes the event through the controller'
        '${deleted ? '' : ', and says so when the delete was not stored'}',
        (tester) async {
          final rec = _RecordingEntryController(_event(), deleted: deleted);
          await pumpResolved(
            tester,
            linked: const [],
            controllerBuilder: () => rec,
            hostScaffold: true,
          );

          await tester.tap(find.byIcon(LottiIcons.more));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Delete event'));
          await tester.pumpAndSettle();
          // The destructive confirm action carries the warning glyph.
          await tester.tap(find.byIcon(LottiIcons.warning));
          await tester.pumpAndSettle();

          expect(rec.deletes, 1);
          final toast = find.text("Couldn't delete the entry — try again");
          expect(toast, deleted ? findsNothing : findsOneWidget);
          if (!deleted) {
            // Raised through the page's nested messenger: the toast floats
            // above the docked bar, not at the host's bottom edge under it.
            expect(
              tester.getRect(find.byType(SnackBar)).bottom,
              lessThanOrEqualTo(
                tester.getRect(find.byType(EntryActionBar)).top,
              ),
            );
          }
        },
      );
    }

    for (final (now, isPrivate, showsPrivate, isHeld) in [
      (DateTime(2026, 12, 21), false, false, true),
      (DateTime(2031, 12, 21), false, false, true),
      // Before it has taken place.
      (DateTime(2026, 5, 11), false, false, false),
      (DateTime(2026, 12, 21), true, false, false),
      (DateTime(2026, 12, 21), true, true, true),
    ]) {
      testWidgets(
        'the overflow menu ${isHeld ? 'leads' : 'does not lead'} into '
        'the tunnel on $now, private: $isPrivate, shown: $showsPrivate',
        (tester) async {
          final cache = MockEntitiesCacheService();
          when(() => cache.showPrivateEntries).thenReturn(showsPrivate);
          final event = _event();
          final went = <String>[];
          beamToNamedOverride = went.add;
          addTearDown(() => beamToNamedOverride = null);
          await withClock(Clock.fixed(now), () async {
            await pumpResolved(
              tester,
              linked: const [],
              controllerBuilder: () => FakeEntryController(
                event.copyWith(meta: event.meta.copyWith(private: isPrivate)),
              ),
              extraOverrides: [
                entitiesCacheServiceProvider.overrideWithValue(cache),
                configFlagProvider(enableTimeTunnelFlag)
                    .overrideWith((ref) => Stream.value(true)),
              ],
            );
            await tester.tap(find.byIcon(LottiIcons.more));
            await tester.pumpAndSettle();
            final show = find.text('Show in time tunnel');
            expect(show, isHeld ? findsOneWidget : findsNothing);
            if (isHeld) await tester.tap(show);
            await tester.pumpAndSettle();
          });
          expect(went, [if (isHeld) '/tunnel?event=$_eventId']);
        },
      );
    }

    testWidgets('the overflow menu opens what can be shared of the event', (
      tester,
    ) async {
      final version = eventReportVersion(markdown: 'It was **loud**.');
      final report = eventReportDocument(version, closedNumber: 1);
      await pumpResolved(
        tester,
        linked: [testImageEntry, testTextEntry],
        extraOverrides: [
          mapTilesOverride(),
          eventPhotoReaderProvider.overrideWithValue((_, _) async => null),
          eventReportProvider(_eventId).overrideWithValue(report),
          taskDocumentCurrentVersionProvider((
            taskId: _eventId,
            documentId: report.id,
          )).overrideWith((ref) async => version),
          peopleOnEntryProvider(_eventId).overrideWith(
            (ref) async => [makeTestPerson(id: 'p1', title: 'Pip')],
          ),
        ],
      );
      await tester.tap(find.byIcon(LottiIcons.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share summary'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final source = tester
          .widget<EventShareSheet>(find.byType(EventShareSheet))
          .source;
      expect(source.title, 'Launch Party');
      expect(source.when, 'Tue, 12 May 2026');
      expect(source.report, 'It was loud.');
      expect(source.isReportTicked, isTrue);
      expect(source.people, 'Pip');
      expect(
        source.items.map((item) => item.id),
        unorderedEquals([testImageEntry.meta.id, testTextEntry.meta.id]),
      );
    });

    testWidgets('an event that holds nothing yet has nothing to share', (
      tester,
    ) async {
      await pumpResolved(tester, linked: [testTask]);
      await tester.tap(find.byIcon(LottiIcons.more));
      await tester.pumpAndSettle();
      expect(find.text('Delete event'), findsOneWidget);
      expect(find.text('Share summary'), findsNothing);
    });

    testWidgets('the overflow menu opens the cover picker and sets the cover', (
      tester,
    ) async {
      final rec = _RecordingEntryController(_event());
      // A linked photo gives the event a cover, so "Change cover" is offered.
      await pumpResolved(
        tester,
        linked: [testImageEntry],
        controllerBuilder: () => rec,
      );

      await tester.tap(find.byIcon(LottiIcons.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change cover'));
      await tester.pumpAndSettle();

      expect(find.byType(EventCoverPicker), findsOneWidget);
      final pickerTile = find.descendant(
        of: find.byType(EventCoverPicker),
        matching: find.byType(EventCoverImage),
      );
      expect(pickerTile, findsOneWidget);
      await tester.tap(pickerTile);
      await tester.pumpAndSettle();

      expect(rec.covers, [testImageEntry.meta.id]);
    });

    testWidgets('Set cover in the photo viewer persists that photo as the '
        'cover', (tester) async {
      final rec = _RecordingEntryController(_event());
      await pumpResolved(
        tester,
        linked: [testImageEntry],
        controllerBuilder: () => rec,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(EventPhotoStrip),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(EventPhotoGalleryViewer), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(EventPhotoGalleryViewer),
          matching: find.text('Set cover'),
        ),
      );
      await tester.pump();

      expect(rec.covers, [testImageEntry.meta.id]);
    });

    testWidgets('a default cover hides the hero Set cover chip', (
      tester,
    ) async {
      // No coverArtId: the linked photo is the newest-photo default — a
      // cover all the same, so the chip stays away.
      await pumpResolved(tester, linked: [testImageEntry]);

      expect(find.text('Set cover'), findsNothing);
    });

    testWidgets(
      "the hero's Add cover photo opens the Add sheet linked to the event",
      (tester) async {
        // No linked photo, so the hero offers the cover pill.
        await pumpResolved(
          tester,
          linked: const [],
        );
        expect(find.byType(CreateTextItem), findsNothing);

        await tester.tap(find.text('Add cover photo'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // The same sheet the bar's plus opens, scoped to this event.
        final textItem = tester.widget<CreateTextItem>(
          find.byType(CreateTextItem),
        );
        expect(textItem.linkedFromId, _eventId);
        expect(textItem.categoryId, 'cat-1');
      },
    );

    testWidgets('the back button is wired to maybePop', (tester) async {
      await pumpResolved(tester, linked: const []);
      await tester.tap(find.byIcon(LottiIcons.back));
      await tester.pump();
      // maybePop on the root no-ops, but the handler ran without leaving.
      expect(find.byType(EventDetailView), findsOneWidget);
    });

    group('action bar', () {
      testWidgets(
        "docks the shared entry action bar for the event along the page's "
        'bottom edge',
        (tester) async {
          await pumpResolved(tester, linked: const []);

          final scaffold = tester.widget<Scaffold>(
            find.descendant(
              of: find.byType(EventDetailView),
              matching: find.byType(Scaffold),
            ),
          );
          expect(scaffold.extendBody, isTrue);
          expect(scaffold.bottomNavigationBar, isA<EntryActionBar>());
          final bar = tester.widget<EntryActionBar>(
            find.byType(EntryActionBar),
          );
          expect(bar.entry.meta.id, _eventId);
          final pageRect = tester.getRect(find.byType(EventDetailPage));
          final barRect = tester.getRect(find.byType(EntryActionBar));
          expect(barRect.bottom, pageRect.bottom);
          expect(barRect.left, pageRect.left);
          expect(barRect.right, pageRect.right);
        },
      );

      testWidgets(
        'an event with nothing linked shows no Tasks section and no add '
        'buttons: the bar is where it grows from',
        (tester) async {
          await pumpResolved(tester, linked: const []);

          expect(find.text('Timeline'), findsOneWidget);
          expect(find.text('Tasks'), findsNothing);
          expect(find.text('Add'), findsNothing);
          expect(find.text('Link a prep or follow-up task'), findsNothing);
          expect(find.byKey(EntryActionBar.addTaskKey), findsOneWidget);
        },
      );

      testWidgets(
        "the bar's Add a task creates a task linked to the event in its "
        'category and opens it',
        (tester) async {
          // The created task is returned (not null), so the shared journey
          // runs its post-create glue: resolving the category agent and
          // beaming to the new task's detail page.
          when(
            () => persistence.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => testTask);

          final beamed = <String>[];
          beamToNamedOverride = beamed.add;
          final taskAgentService = MockTaskAgentService();

          final projects = MockProjectRepository();
          when(
            () => projects.inheritProjectFromTask(
              sourceTaskId: any(named: 'sourceTaskId'),
              newTaskId: any(named: 'newTaskId'),
            ),
          ).thenAnswer((_) async => false);
          await pumpResolved(
            tester,
            linked: const [],
            extraOverrides: [
              projectRepositoryProvider.overrideWithValue(projects),
              taskAgentServiceProvider.overrideWithValue(taskAgentService),
            ],
          );

          await tester.tap(find.byKey(EntryActionBar.addTaskKey));
          await tester.pump();

          verify(
            () => persistence.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: _eventId,
              categoryId: 'cat-1',
            ),
          ).called(1);
          expect(beamed, ['/tasks/${testTask.meta.id}']);
          // The event's category ('cat-1', Friends) has no default task
          // template, so no agent is created — but the service was resolved.
          verifyNever(
            () => taskAgentService.createTaskAgent(
              taskId: any(named: 'taskId'),
              templateId: any(named: 'templateId'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          );
        },
      );

      testWidgets("the bar's plus opens the Add sheet linked to the event", (
        tester,
      ) async {
        await pumpResolved(
          tester,
          linked: const [],
        );
        expect(find.byType(CreateTextItem), findsNothing);

        await tester.tap(find.byKey(EntryActionBar.addKey));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // The new entry is scoped to this event and inherits its category.
        final textItem = tester.widget<CreateTextItem>(
          find.byType(CreateTextItem),
        );
        expect(textItem.linkedFromId, _eventId);
        expect(textItem.categoryId, 'cat-1');
        // A photo imported from it is filed under the event's category too.
        final imageItem = tester.widget<ImportImageItem>(
          find.byType(ImportImageItem),
        );
        expect(imageItem.linkedFromId, _eventId);
        expect(imageItem.categoryId, 'cat-1');
      });

      group('AI running', () {
        // A second entry id: the shared fixtures' image and audio share one.
        final memo = testAudioEntry.copyWith(
          meta: testAudioEntry.meta.copyWith(id: 'memo-1'),
        );

        InferenceStatusController statusOf(
          WidgetTester tester,
          String id,
          AiResponseType type,
        ) =>
            ProviderScope.containerOf(
              tester.element(find.byType(EventDetailPage)),
            ).read(
              inferenceStatusControllerProvider((
                id: id,
                aiResponseType: type,
              )).notifier,
            );

        AiThinkingShaderPresence bars(WidgetTester tester) =>
            tester.widget<AiThinkingShaderPresence>(
              find.descendant(
                of: find.byKey(EntryActionBar.topSlotKey),
                matching: find.byType(AiThinkingShaderPresence),
              ),
            );

        testWidgets('a voice memo transcribing runs the bar, named for the '
            'memo, and the bar settles when it ends', (tester) async {
          await pumpResolved(tester, linked: [testImageEntry, memo]);
          expect(bars(tester).isRunning, isFalse);

          final status = statusOf(
            tester,
            'memo-1',
            AiResponseType.audioTranscription,
          )..begin();
          await tester.pump();

          expect(bars(tester).isRunning, isTrue);
          expect(
            tester
                .widget<AiRunningDecoderBars>(
                  find.byType(AiRunningDecoderBars),
                )
                .entryId,
            'memo-1',
          );
          expect(find.text('Transcribing audio'), findsOneWidget);

          status.end(InferenceStatus.idle);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          expect(bars(tester).isRunning, isFalse);
          expect(find.text('Transcribing audio'), findsNothing);
        });

        testWidgets('a photo being analysed runs the bar too', (tester) async {
          await pumpResolved(tester, linked: [testImageEntry, memo]);

          statusOf(
            tester,
            testImageEntry.meta.id,
            AiResponseType.imageAnalysis,
          ).begin();
          await tester.pump();

          expect(bars(tester).isRunning, isTrue);
          expect(find.text('Analyzing image'), findsOneWidget);
        });
      });

      testWidgets("the bar's record button is scoped to this event", (
        tester,
      ) async {
        await pumpResolved(tester, linked: const []);

        final mic = tester.widget<GlassRecordButton>(
          find.byType(GlassRecordButton),
        );
        // A recording started here is the event's voice memo, and the mic
        // lights only for a session linked to this very event.
        expect(mic.linkedId, _eventId);
      });
    });

    group('people', () {
      final pip = makeTestPerson(id: 'pip', title: 'Pip Penguin');
      final rocko = makeTestPerson(id: 'rocko', title: 'Rocko');
      late MockPersonTimelineRepository timeline;

      setUp(() {
        timeline = MockPersonTimelineRepository();
        when(
          () => timeline.setPeopleOn(
            entryId: any(named: 'entryId'),
            currentIds: any(named: 'currentIds'),
            personIds: any(named: 'personIds'),
          ),
        ).thenAnswer((_) async => true);
      });

      List<Override> peopleOverrides() => [
        peopleOnEntryProvider(_eventId).overrideWith((ref) => [pip]),
        personTimelineRepositoryProvider.overrideWithValue(timeline),
        relationshipsListControllerProvider.overrideWith(
          () => FixedPeopleList([
            (relationship: pip, lastMeeting: null, lastCheckIn: null),
            (relationship: rocko, lastMeeting: null, lastCheckIn: null),
          ]),
        ),
      ];

      Future<void> pickRocko(WidgetTester tester) async {
        await tester.tap(find.text('Edit people'));
        await tester.pumpAndSettle();
        expect(find.text('Who was there?'), findsOneWidget);
        await tester.tap(find.text('Rocko').last);
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('person-picker-apply')));
        await tester.pumpAndSettle();
      }

      testWidgets('shows who the event was with, and opens a person', (
        tester,
      ) async {
        final beamed = <String>[];
        beamToNamedOverride = beamed.add;
        await pumpResolved(
          tester,
          linked: const [],
          extraOverrides: peopleOverrides(),
        );

        final view = tester.widget<EventDetailView>(
          find.byType(EventDetailView),
        );
        expect(view.people.map((p) => p.name), ['Pip Penguin']);

        await tester.tap(find.text('Pip Penguin'));
        await tester.pump();

        expect(beamed, ['/people/pip']);
      });

      testWidgets('the picker writes only the change in who was there', (
        tester,
      ) async {
        await pumpResolved(
          tester,
          linked: const [],
          extraOverrides: peopleOverrides(),
        );

        await pickRocko(tester);

        verify(
          () => timeline.setPeopleOn(
            entryId: _eventId,
            currentIds: {'pip'},
            personIds: {'pip', 'rocko'},
          ),
        ).called(1);
        expect(find.text('Could not update who was there.'), findsNothing);
      });

      testWidgets('a write that did not land says so above the bar', (
        tester,
      ) async {
        when(
          () => timeline.setPeopleOn(
            entryId: any(named: 'entryId'),
            currentIds: any(named: 'currentIds'),
            personIds: any(named: 'personIds'),
          ),
        ).thenAnswer((_) async => false);
        await pumpResolved(
          tester,
          linked: const [],
          extraOverrides: peopleOverrides(),
          hostScaffold: true,
        );

        await pickRocko(tester);

        expect(find.text('Could not update who was there.'), findsOneWidget);
        expect(
          tester.getRect(find.byType(SnackBar)).bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(EntryActionBar)).top),
        );
      });

      testWidgets('closing the picker writes nothing', (tester) async {
        await pumpResolved(
          tester,
          linked: const [],
          extraOverrides: peopleOverrides(),
        );

        await tester.tap(find.text('Edit people'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rocko').last);
        await tester.pump();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();

        verifyNever(
          () => timeline.setPeopleOn(
            entryId: any(named: 'entryId'),
            currentIds: any(named: 'currentIds'),
            personIds: any(named: 'personIds'),
          ),
        );
      });
    });

    group('project', () {
      final waddle = makeTestProject(id: 'waddle', title: 'Project Waddle');
      final shelf = makeTestProject(id: 'shelf', title: 'Ice Shelf Trip');
      late List<String?> saved;
      late bool stored;

      setUp(() {
        saved = [];
        stored = true;
        when(
          () => projects.getChoices(any()),
        ).thenAnswer((_) async => [waddle, shelf]);
        when(() => projects.setProjectOf(_eventId, any())).thenAnswer((
          it,
        ) async {
          saved.add(it.positionalArguments[1] as String?);
          return stored;
        });
      });

      Future<void> pumpWith(
        WidgetTester tester, {
        ProjectEntry? project,
        bool tab = true,
      }) {
        when(
          () => projects.getProjectOf(_eventId),
        ).thenAnswer((_) async => project);
        return pumpResolved(
          tester,
          linked: const [],
          extraOverrides: [
            configFlagProvider(
              enableProjectsFlag,
            ).overrideWith((ref) => Stream.value(tab)),
          ],
        );
      }

      testWidgets('a chip adds the event to one, offering those of its '
          'category first', (tester) async {
        await pumpWith(tester);
        await tester.tap(find.text('Add to project'));
        await tester.pumpAndSettle();
        // Nothing to take it out of yet.
        expect(find.text('No project'), findsNothing);
        verify(() => projects.getChoices('cat-1')).called(1);

        await tester.tap(find.text('Ice Shelf Trip'));
        await tester.pumpAndSettle();
        expect(saved, ['shelf']);
        expect(find.text('Project Waddle'), findsNothing);
      });

      testWidgets('its name opens it', (tester) async {
        final beamed = <String>[];
        beamToNamedOverride = beamed.add;
        await pumpWith(tester, project: waddle);
        expect(find.text('Add to project'), findsNothing);
        await tester.tap(find.text('Project Waddle'));
        await tester.pump();
        expect(beamed, ['/projects/waddle']);
      });

      for (final (pick, id) in [
        ('Ice Shelf Trip', 'shelf'),
        ('No project', null),
      ]) {
        testWidgets('it can be changed: $pick', (tester) async {
          await pumpWith(tester, project: waddle);
          await tester.tap(find.text('Change project'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(pick));
          await tester.pumpAndSettle();
          expect(saved, [id]);
        });
      }

      testWidgets('the picker opens a project without picking it', (
        tester,
      ) async {
        await pumpWith(tester);
        await tester.tap(find.text('Add to project'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('project-open-shelf')));
        await tester.pumpAndSettle();
        verify(() => nav.beamToNamed('/projects/shelf')).called(1);
        expect(saved, isEmpty);
        expect(find.text('Project Waddle'), findsNothing);
      });

      testWidgets('a pick that was not saved keeps the picker open and says '
          'so', (tester) async {
        stored = false;
        await pumpWith(tester);
        await tester.tap(find.text('Add to project'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ice Shelf Trip'));
        await tester.pumpAndSettle();
        expect(
          find.text('Could not change the project of this event.'),
          findsOneWidget,
        );
        expect(find.text('Project Waddle'), findsOneWidget);
      });

      testWidgets('without the Projects tab there is no way in, but one out', (
        tester,
      ) async {
        await pumpWith(tester, tab: false);
        expect(find.text('Add to project'), findsNothing);

        await tester.pumpWidget(const SizedBox());
        await pumpWith(tester, project: waddle, tab: false);
        final beamed = <String>[];
        beamToNamedOverride = beamed.add;
        await tester.tap(find.text('Project Waddle'));
        await tester.pump();
        expect(beamed, isEmpty);
        expect(find.text('Change project'), findsOneWidget);
      });
    });

    group('unlink from the timeline', () {
      Future<FakeLinkedEntriesController> pumpWithLinks(
        WidgetTester tester,
      ) async {
        final links = FakeLinkedEntriesController(id: _eventId);
        await pumpResolved(
          tester,
          linked: [testImageEntry],
          extraOverrides: [
            linkedEntriesControllerProvider(
              _eventId,
            ).overrideWith(() => links),
          ],
        );
        await tester.tap(find.byIcon(LottiIcons.moreVertical));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unlink'));
        await tester.pumpAndSettle();
        return links;
      }

      testWidgets('confirming removes only the link from the event to the '
          'photo', (tester) async {
        final links = await pumpWithLinks(tester);

        expect(
          find.text('Are you sure you want to unlink this entry?'),
          findsOneWidget,
        );
        await tester.tap(find.byIcon(LottiIcons.linkOff));
        await tester.pumpAndSettle();

        expect(links.removeLinkCalls, [testImageEntry.meta.id]);
        // Nothing is written to an entry: the photo and the event stay as
        // they were.
        verifyZeroInteractions(persistence);
      });

      testWidgets('dismissing the question unlinks nothing', (tester) async {
        final links = await pumpWithLinks(tester);

        await tester.tapAt(const Offset(10, 10));
        await tester.pump(const Duration(milliseconds: 400));

        expect(links.removeLinkCalls, isEmpty);
      });
    });

    testWidgets("the AI card reads the event's category for its callout", (
      tester,
    ) async {
      await pumpResolved(tester, linked: const []);

      expect(
        tester
            .widget<EventAiSummaryCard>(find.byType(EventAiSummaryCard))
            .categoryId,
        'cat-1',
      );
    });

    testWidgets('tapping a linked task opens its task detail page', (
      tester,
    ) async {
      final beamed = <String>[];
      beamToNamedOverride = beamed.add;

      await pumpResolved(tester, linked: [testTask]);

      await tester.tap(find.text('Add tests for journal page'));
      await tester.pump();

      expect(beamed, ['/tasks/${testTask.meta.id}']);
    });
  });
}
