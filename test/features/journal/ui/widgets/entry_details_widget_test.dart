import 'dart:io';

import 'package:flutter/foundation.dart';
// animation library is not required for these assertions
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/journal_detail_slots_wiring.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/ai/ui/ai_response_card.dart';
import 'package:lotti/features/ai/ui/ai_response_summary.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/ai_attribution_summary.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/linked_event_card.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/journal_detail_slots.dart';
import 'package:lotti/features/journal/state/linked_ai_responses_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/entry_datetime_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/habit_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/entry_detail_header.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/listen_heading.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/measurement_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/social_post_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details_borders.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_labels_display.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/card_image_widget.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/journal_card.dart';
import 'package:lotti/features/journal/ui/widgets/nested_ai_responses_widget.dart';
import 'package:lotti/features/journal/ui/widgets/text_viewer_widget.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/health_import.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../classes/listen_fixtures.dart';
import '../../../../classes/social_post_fixtures.dart';
import '../../../../classes/task_document_fixtures.dart';
import '../../../../helpers/path_provider.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../widget_test_utils.dart';
import '../../../ai_consumption/test_utils.dart';
import '../../../design_system/test_utils.dart';
import '../../../github/pull_request_fixtures.dart';

// ---------------------------------------------------------------------------
// Fake entry controllers used by the coverage tests below.
// ---------------------------------------------------------------------------

/// Builds an [EntryController] state synchronously for any [JournalEntity].
class _FakeEntryController extends EntryController {
  new(this._entry);

  final JournalEntity _entry;

  @override
  Future<EntryState?> build() {
    final value = EntryState.saved(
      entryId: id,
      entry: _entry,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
      formKey: GlobalKey<FormBuilderState>(),
    );
    state = AsyncData(value);
    return SynchronousFuture(value);
  }
}

/// Replays the database-notification path used when image analysis appends
/// entry text: publish the new entity state, then replace the Quill controller.
class _ControllableEntryController extends EntryController {
  new(this._entry);

  JournalEntity _entry;

  @override
  Future<EntryState?> build() {
    _replaceEditorController();
    final value = EntryState.saved(
      entryId: id,
      entry: _entry,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
      formKey: GlobalKey<FormBuilderState>(),
    );
    state = AsyncData(value);
    return SynchronousFuture(value);
  }

  void emit(JournalEntity entry) {
    _entry = entry;
    state = AsyncData(state.requireValue?.copyWith(entry: entry));
    _replaceEditorController();
  }

  void _replaceEditorController() {
    final previous = controller;
    final next = QuillController.basic();
    final text = _entry.entryText?.plainText ?? '';
    if (text.isNotEmpty) next.document.insert(0, text);
    controller = next;
    previous.dispose();
  }
}

/// Returns a null entry (entity not yet loaded / missing).
class _NullEntryController extends EntryController {
  @override
  Future<EntryState?> build() {
    state = const AsyncData(null);
    return SynchronousFuture(null);
  }
}

/// Pins the linked AI responses for an entry so the nested-responses section can
/// be tested in both its empty (gated out) and populated states without the
/// repository/notification graph.
class _FakeLinkedAiResponsesController extends LinkedAiResponsesController {
  new(super.entryId, this._responses);

  final List<AiResponseEntry> _responses;

  @override
  Future<List<AiResponseEntry>> build() async => _responses;
}

final _testLinkedAiResponse = AiResponseEntry(
  meta: Metadata(
    id: 'linked-ai-response-1',
    createdAt: DateTime(2024, 1, 15, 10),
    dateFrom: DateTime(2024, 1, 15, 10),
    dateTo: DateTime(2024, 1, 15, 10, 5),
    updatedAt: DateTime(2024, 1, 15, 10, 5),
  ),
  data: const AiResponseData(
    model: 'test-model',
    systemMessage: 'System message',
    prompt: 'Test prompt',
    thoughts: 'Test thoughts',
    response: 'Test response',
    type: AiResponseType.audioTranscription,
  ),
);

/// Finds private widget types (e.g. `_PulsingBorder`) by runtime type name.
Finder _byPrivateType(String typeName) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == typeName);

/// Mocks returned by [_registerEntryDetailsMocks] for per-group re-stubbing.
typedef _EntryDetailsMocks = ({
  MockJournalDb journalDb,
  MockPersistenceLogic persistenceLogic,
  MockUpdateNotifications updateNotifications,
  MockEntitiesCacheService entitiesCacheService,
  MockTimeService timeService,
  MockEditorStateService editorStateService,
});

/// Registers the GetIt graph shared by every group in this file and applies
/// the baseline stubs (no categories/labels, private flag on, no unsaved
/// changes, idle timer). Tests re-stub the returned mocks where needed —
/// later when() stubs win in mocktail.
/// Cached fake documents directory — resolved once per suite instead of one
/// real filesystem call per test.
Directory? _cachedDocsDir;

Future<_EntryDetailsMocks> _registerEntryDetailsMocks() async {
  final journalDb = mockJournalDbWithMeasurableTypes([]);
  final persistenceLogic = MockPersistenceLogic();
  final updateNotifications = MockUpdateNotifications();
  final entitiesCacheService = MockEntitiesCacheService();
  final timeService = MockTimeService();
  final editorStateService = MockEditorStateService();

  // Resolve the docs directory before the (synchronous) additionalSetup runs.
  final docsDir = _cachedDocsDir ??= await getApplicationDocumentsDirectory();

  await setUpTestGetIt(
    additionalSetup: () {
      getIt
        // The widget must resolve THIS file's stubs, not the helper's stock
        // JournalDb / UpdateNotifications mocks.
        ..unregister<JournalDb>()
        ..registerSingleton<JournalDb>(journalDb)
        ..unregister<UpdateNotifications>()
        ..registerSingleton<UpdateNotifications>(updateNotifications)
        ..registerSingleton<Directory>(docsDir)
        ..registerSingleton<UserActivityService>(UserActivityService())
        ..registerSingleton<EditorStateService>(editorStateService)
        ..registerSingleton<EntitiesCacheService>(entitiesCacheService)
        ..registerSingleton<LinkService>(MockLinkService())
        ..registerSingleton<HealthImport>(MockHealthImport())
        ..registerSingleton<TimeService>(timeService)
        ..registerSingleton<PersistenceLogic>(persistenceLogic)
        ..registerSingleton<NavService>(MockNavService());
    },
  );

  when(() => entitiesCacheService.sortedCategories).thenReturn([]);
  when(() => entitiesCacheService.showPrivateEntries).thenReturn(true);
  when(() => entitiesCacheService.getLabelById(any())).thenReturn(null);
  when(() => entitiesCacheService.getCategoryById(any())).thenReturn(null);

  when(
    () => updateNotifications.updateStream,
  ).thenAnswer((_) => Stream<Set<String>>.fromIterable([]));

  when(
    // ignore: unnecessary_lambdas
    () => journalDb.watchConfigFlags(),
  ).thenAnswer(
    (_) => Stream<Set<ConfigFlag>>.fromIterable([
      <ConfigFlag>{
        const ConfigFlag(
          name: 'private',
          description: 'Show private entries?',
          status: true,
        ),
      },
    ]),
  );

  when(
    () => editorStateService.getUnsavedStream(any(), any()),
  ).thenAnswer((_) => Stream<bool>.fromIterable([false]));

  when(
    timeService.getStream,
  ).thenAnswer((_) => Stream<JournalEntity>.fromIterable([]));

  return (
    journalDb: journalDb,
    persistenceLogic: persistenceLogic,
    updateNotifications: updateNotifications,
    entitiesCacheService: entitiesCacheService,
    timeService: timeService,
    editorStateService: editorStateService,
  );
}

/// An AI response entry of [type], dated 2024-03-15, whose response carries
/// both the Summary and Prompt sections a generated prompt card parses.
AiResponseEntry _aiResponseEntry({
  required String id,
  required AiResponseType? type,
  List<String>? labelIds,
}) => JournalEntity.aiResponse(
  meta: Metadata(
    id: id,
    createdAt: DateTime(2024, 3, 15),
    updatedAt: DateTime(2024, 3, 15),
    dateFrom: DateTime(2024, 3, 15),
    dateTo: DateTime(2024, 3, 15),
    labelIds: labelIds,
  ),
  data: AiResponseData(
    model: 'test-model',
    systemMessage: '',
    prompt: 'test prompt',
    thoughts: '',
    response: '## Summary\nFix the gap\n\n## Prompt\nDo the work',
    type: type,
  ),
) as AiResponseEntry;

/// Another device hid this link after the card rendered. Toggling collapse
/// must update only that field on the latest stored version.
void _expectCollapseChange(
  MockJournalRepository repository,
  EntryLink rendered, {
  required bool collapsed,
}) {
  final captured = verify(
    () => repository.changeLink(captureAny(), captureAny()),
  ).captured;
  expect(captured, hasLength(2));
  expect(captured.first, rendered.id);
  final change = captured.last as EntryLink Function(EntryLink);
  final stored = rendered.copyWith(hidden: true, collapsed: !collapsed);
  expect(change(stored), stored.copyWith(collapsed: collapsed));
}

void main() {
  group('EntryDetailsWidget Highlight Tests', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    late JournalDb mockJournalDb;

    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      final mocks = await _registerEntryDetailsMocks();
      mockJournalDb = mocks.journalDb;
    });

    tearDown(tearDownTestGetIt);

    testWidgets('renders without highlight when isHighlighted=false', (
      tester,
    ) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // No highlight: neither the pulsing nor the timer border overlays.
      expect(_byPrivateType('PulsingBorder'), findsNothing);
      expect(_byPrivateType('TimerBorder'), findsNothing);
    });

    testWidgets(
      'wraps the entry body in a section card on the shared canvas',
      (tester) async {
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // The entry body always renders as a level02 section card — the same
        // card-on-canvas recipe as the logbook list rows.
        expect(find.byType(DesignSystemSectionCard), findsOneWidget);
        expect(find.byType(EntryDetailsContent), findsOneWidget);
      },
    );

    testWidgets('renders with highlight when isHighlighted=true', (
      tester,
    ) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
              isHighlighted: true,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The scroll highlight mounts the pulsing border overlay.
      expect(_byPrivateType('PulsingBorder'), findsOneWidget);
    });

    testWidgets('highlight toggles from false to true', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      var isHighlighted = false;

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          StatefulBuilder(
            builder: (context, setState) {
              return ProviderScope(
                overrides: getItServiceOverrides(),
                child: Column(
                  children: [
                    Expanded(
                      child: EntryDetailsWidget(
                        itemId: testTextEntry.meta.id,
                        showAiEntry: false,
                        isHighlighted: isHighlighted,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => isHighlighted = true),
                      child: const Text('Highlight'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_byPrivateType('PulsingBorder'), findsNothing);

      // Ensure button is visible before tapping (may be below fold)
      await tester.ensureVisible(find.text('Highlight'));
      await tester.tap(find.text('Highlight'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The pulsing border overlay appears once highlighted.
      expect(_byPrivateType('PulsingBorder'), findsOneWidget);
    });

    testWidgets('highlight toggles from true to false', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      var isHighlighted = true;

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          StatefulBuilder(
            builder: (context, setState) {
              return ProviderScope(
                overrides: getItServiceOverrides(),
                child: Column(
                  children: [
                    Expanded(
                      child: EntryDetailsWidget(
                        itemId: testTextEntry.meta.id,
                        showAiEntry: false,
                        isHighlighted: isHighlighted,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => isHighlighted = false),
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify button exists; highlight overlay starts present.
      expect(find.text('Clear'), findsOneWidget);
      expect(_byPrivateType('PulsingBorder'), findsOneWidget);

      // The button can sit below the fold: bring it on screen so the tap
      // actually lands (the old warnIfMissed: false silently missed it).
      await tester.ensureVisible(find.text('Clear'));
      await tester.tap(find.text('Clear'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Clearing the highlight removes the overlay.
      expect(_byPrivateType('PulsingBorder'), findsNothing);
    });

    testWidgets('highlights a visible AI analysis', (tester) async {
      final analysis = _aiResponseEntry(
        id: 'highlighted-analysis',
        type: AiResponseType.imageAnalysis,
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailsWidget(
            itemId: analysis.meta.id,
            showAiEntry: true,
            isHighlighted: true,
          ),
          overrides: [
            entryControllerProvider(analysis.meta.id).overrideWith(
              () => _FakeEntryController(analysis),
            ),
          ],
        ),
      );
      await tester.pump();

      final summary = tester.widget<AiResponseSummary>(
        find.byType(AiResponseSummary),
      );
      expect(summary.aiResponse, analysis);
      expect(find.byType(PulsingBorder), findsOneWidget);
      expect(find.byType(TimerBorder), findsNothing);
    });
  });

  group('EntryDetailsWidget Timer Highlight Tests', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    late JournalDb mockJournalDb;

    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      final mocks = await _registerEntryDetailsMocks();
      mockJournalDb = mocks.journalDb;
    });

    tearDown(tearDownTestGetIt);

    testWidgets('timer highlight renders a static border overlay', (
      tester,
    ) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
              isActiveTimer: true,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // The static timer border overlay renders, without leaving a
      // ticker active (the timer border does not animate).
      expect(_byPrivateType('TimerBorder'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets(
      'timer highlight border repaints when its theme color changes',
      (tester) async {
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        Widget subject({required Color errorColor}) {
          return makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                isActiveTimer: true,
              ),
            ),
            theme: ThemeData.from(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.indigo,
                error: errorColor,
              ),
            ),
          );
        }

        await tester.pumpWidget(subject(errorColor: Colors.red));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        int borderColor() => tester
            .widget<TimerBorder>(find.byType(TimerBorder))
            .color
            .toARGB32();
        expect(borderColor(), Colors.red.toARGB32());

        // Re-pumping with a different error color hands the border the new
        // color once the MaterialApp theme animation has settled.
        await tester.pumpWidget(subject(errorColor: Colors.deepOrange));
        await tester.pumpAndSettle();
        expect(borderColor(), Colors.deepOrange.toARGB32());
      },
    );

    testWidgets('no highlight renders plain card', (tester) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Plain card: no border overlay of either kind.
      expect(_byPrivateType('TimerBorder'), findsNothing);
      expect(_byPrivateType('PulsingBorder'), findsNothing);
    });

    testWidgets('scroll highlight renders when only isHighlighted=true', (
      tester,
    ) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
              isHighlighted: true,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // The pulsing glow renders; the timer border does not.
      expect(_byPrivateType('PulsingBorder'), findsOneWidget);
      expect(_byPrivateType('TimerBorder'), findsNothing);
    });

    testWidgets('timer highlight takes precedence in rendering order', (
      tester,
    ) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      // When both are true, isActiveTimer branch executes first
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
              isActiveTimer: true,
              isHighlighted: true,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // The timer border wins; the pulsing highlight is not mounted.
      expect(_byPrivateType('TimerBorder'), findsOneWidget);
      expect(_byPrivateType('PulsingBorder'), findsNothing);
    });
  });

  group('EntryDetailsWidget Labels Display Tests', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    late JournalDb mockJournalDb;

    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      final mocks = await _registerEntryDetailsMocks();
      mockJournalDb = mocks.journalDb;
    });

    tearDown(tearDownTestGetIt);

    testWidgets('a labelled text entry shows its label as a chip', (
      tester,
    ) async {
      final labelled = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(labelIds: const ['label-1']),
      );
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => labelled);
      final cache = getIt<EntitiesCacheService>() as MockEntitiesCacheService;
      when(() => cache.getLabelById('label-1')).thenReturn(
        LabelDefinition(
          id: 'label-1',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          name: 'Important',
          color: '#FF0000',
          vectorClock: null,
        ),
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.descendant(
          of: find.byType(EntryLabelsDisplay),
          matching: find.text('Important'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a text entry without labels has no labels row', (
      tester,
    ) async {
      when(
        () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
      ).thenAnswer((_) async => testTextEntry);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: EntryDetailsWidget(
              itemId: testTextEntry.meta.id,
              showAiEntry: false,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(EntryDetailsContent), findsOneWidget);
      expect(find.byType(EntryLabelsDisplay), findsNothing);
    });

    testWidgets(
      'does not show header or edit button for labels in detail view',
      (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // The labels display in entry details uses chips only mode (no header/edit)
        // The "Labels" header text should NOT be present
        expect(find.text('Labels'), findsNothing);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Coverage tests: branches reachable only with specific entry types/flags.
  // ---------------------------------------------------------------------------

  group('EntryDetailsWidget imported posts', () {
    setUp(() async {
      await _registerEntryDetailsMocks();
    });
    tearDown(getIt.reset);

    Future<void> show(WidgetTester tester, JournalEntity post) async {
      await tester.pumpWidget(
        makeTestableWidget(
          EntryDetailsWidget(
            itemId: post.meta.id,
            showAiEntry: false,
          ),
          overrides: [
            entryControllerProvider(
              post.meta.id,
            ).overrideWith(() => _FakeEntryController(post)),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('a post stands between its facts and what came with it, and '
        'its text can be edited', (tester) async {
      await show(
        tester,
        socialPostEntry(
          data: const SocialPostData(
            platform: SocialPlatform.instagram,
            likes: 27,
          ),
        ),
      );

      final top = tester.getTopLeft(find.byType(SocialPostHeading)).dy;
      final text = tester.getTopLeft(find.byType(EditorWidget)).dy;
      final below = tester.getTopLeft(find.byType(SocialPostAttachments)).dy;
      expect([top, text, below], [top, text, below]..sort());
      expect(find.text('27 likes'), findsOneWidget);
    });

    testWidgets('likes can be added to a post of nothing but words', (
      tester,
    ) async {
      await show(tester, socialPostEntry());

      expect(find.text('Add likes'), findsOneWidget);
    });

    testWidgets('a listen has its song above a note to write', (tester) async {
      await show(tester, listenEntry());

      expect(
        tester.getTopLeft(find.byType(ListenHeading)).dy,
        lessThan(tester.getTopLeft(find.byType(EditorWidget)).dy),
      );
    });

    testWidgets('the day the user joined has nothing to edit', (tester) async {
      await show(
        tester,
        socialPostEntry(
          text: null,
          data: const SocialPostData(
            platform: SocialPlatform.facebook,
            kind: SocialPostKind.joined,
          ),
        ),
      );

      expect(find.text('You joined Facebook'), findsOneWidget);
      expect(find.byType(EditorWidget), findsNothing);
      expect(find.byType(SocialPostAttachments), findsNothing);
    });
  });

  group('EntryDetailsWidget coverage – task & deleted branches', () {
    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      await _registerEntryDetailsMocks();
    });

    tearDown(tearDownTestGetIt);

    // Line 79: hideTaskEntries=true for a Task → SizedBox.shrink()
    testWidgets(
      'returns SizedBox.shrink when isTask and hideTaskEntries=true',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(testTask.meta.id).overrideWith(
                  () => _FakeEntryController(testTask),
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: testTask.meta.id,
                showAiEntry: false,
                hideTaskEntries: true,
              ),
            ),
          ),
        );

        await tester.pump();

        // Widget renders but the EntryDetailsContent is hidden (SizedBox.shrink)
        // so neither EntryDetailsContent nor ModernJournalCard should appear.
        expect(find.byType(EntryDetailsContent), findsNothing);
      },
    );

    for (final (kind, entry) in <(String, JournalEntity)>[
      ('pull request', prEntry(clock: {'a': 1}, snapshot: prSnapshot())),
      ('task document', taskDocumentEntry(clock: {'a': 1})),
    ]) {
      testWidgets(
        'a $kind is left to its own section on a task, and shown elsewhere',
        (tester) async {
          Future<void> pumpWith({required bool hideTaskEntries}) async {
            await tester.pumpWidget(
              makeTestableWidgetWithScaffold(
                ProviderScope(
                  overrides: withServiceOverrides([
                    entryControllerProvider(entry.meta.id).overrideWith(
                      () => _FakeEntryController(entry),
                    ),
                  ]),
                  child: EntryDetailsWidget(
                    itemId: entry.meta.id,
                    showAiEntry: false,
                    hideTaskEntries: hideTaskEntries,
                  ),
                ),
              ),
            );
            await tester.pump();
          }

          await pumpWith(hideTaskEntries: true);
          expect(find.byType(EntryDetailsContent), findsNothing);

          await pumpWith(hideTaskEntries: false);
          expect(find.byType(EntryDetailsContent), findsOneWidget);
        },
      );
    }

    // Lines 84-85, 91: isTask=true, showTaskDetails=false → ModernJournalCard
    testWidgets(
      'renders ModernJournalCard for task when showTaskDetails=false',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(testTask.meta.id).overrideWith(
                  () => _FakeEntryController(testTask),
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: testTask.meta.id,
                showAiEntry: false,
                // ignore: avoid_redundant_argument_values
                showTaskDetails: false,
              ),
            ),
          ),
        );

        await tester.pump();

        // The task collapses to the compact list card, with its logged
        // duration, in place of the per-type detail body.
        final card = tester.widget<ModernJournalCard>(
          find.byType(ModernJournalCard),
        );
        expect(card.item, testTask);
        expect(card.showLinkedDuration, isTrue);
        expect(card.removeHorizontalMargin, isTrue);
        final step2 = tester
            .element(find.byType(EntryDetailsWidget))
            .designTokens
            .spacing
            .step2;
        final padding = tester.widget<Padding>(
          find
              .ancestor(
                of: find.byType(ModernJournalCard),
                matching: find.byType(Padding),
              )
              .first,
        );
        expect(
          padding.padding,
          EdgeInsets.only(left: step2, right: step2, bottom: step2),
        );
        expect(find.byType(EntryDetailsContent), findsNothing);
      },
    );

    // AiResponseEntry with showAiEntry=false → SizedBox.shrink (line 71-72)
    testWidgets(
      'returns SizedBox.shrink for AiResponseEntry when showAiEntry=false',
      (tester) async {
        final aiEntry = JournalEntity.aiResponse(
          meta: Metadata(
            id: 'ai-entry-id',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
          ),
          data: const AiResponseData(
            model: 'test-model',
            systemMessage: '',
            prompt: 'test prompt',
            thoughts: '',
            response: 'test response',
          ),
        );

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider('ai-entry-id').overrideWith(
                  () => _FakeEntryController(aiEntry),
                ),
              ]),
              child: const EntryDetailsWidget(
                itemId: 'ai-entry-id',
                showAiEntry: false,
              ),
            ),
          ),
        );

        await tester.pump();

        // AiResponseEntry with showAiEntry=false collapses to SizedBox.shrink
        expect(find.byType(EntryDetailsContent), findsNothing);
      },
    );

    // Coding prompts (AiResponseType.promptGeneration) are exempt from the
    // `showAiEntry` gate so they render in a task's linked-entries list, which
    // always passes `showAiEntry: false`. Every other AiResponseEntry kind
    // stays gated.
    group('coding-prompt visibility gate', () {
      Future<void> pumpAiResponse(
        WidgetTester tester, {
        required AiResponseType? type,
        required bool showAiEntry,
      }) async {
        final aiEntry = _aiResponseEntry(id: 'ai-gate-id', type: type);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider('ai-gate-id').overrideWith(
                  () => _FakeEntryController(aiEntry),
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: 'ai-gate-id',
                showAiEntry: showAiEntry,
              ),
            ),
          ),
        );
        await tester.pump();
      }

      testWidgets(
        'coding prompt renders even when showAiEntry=false',
        (tester) async {
          await pumpAiResponse(
            tester,
            type: AiResponseType.promptGeneration,
            showAiEntry: false,
          );
          expect(find.byType(EntryDetailsContent), findsOneWidget);
        },
      );

      testWidgets(
        'coding prompt renders when showAiEntry=true',
        (tester) async {
          await pumpAiResponse(
            tester,
            type: AiResponseType.promptGeneration,
            showAiEntry: true,
          );
          expect(find.byType(EntryDetailsContent), findsOneWidget);
        },
      );

      // Non-coding AiResponse kinds must stay behind the `showAiEntry` gate:
      // hidden when off, visible when on. imagePromptGeneration is included to
      // prove only `promptGeneration` (not the sibling image variant) is
      // exempt.
      final gatedTypes = <AiResponseType>[
        AiResponseType.audioTranscription,
        AiResponseType.imageAnalysis,
        AiResponseType.imagePromptGeneration,
      ];

      for (final type in gatedTypes) {
        testWidgets(
          '$type stays hidden when showAiEntry=false',
          (tester) async {
            await pumpAiResponse(tester, type: type, showAiEntry: false);
            expect(find.byType(EntryDetailsContent), findsNothing);
          },
        );

        testWidgets(
          '$type renders when showAiEntry=true',
          (tester) async {
            await pumpAiResponse(tester, type: type, showAiEntry: true);
            expect(find.byType(EntryDetailsContent), findsOneWidget);
          },
        );
      }

      testWidgets(
        "a coding prompt in a task reads aloud with that task's voice, "
        "under the prompt's own source",
        (tester) async {
          final aiEntry = _aiResponseEntry(
            id: 'ai-gate-id',
            type: AiResponseType.promptGeneration,
          );
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: withServiceOverrides([
                  entryControllerProvider('ai-gate-id').overrideWith(
                    () => _FakeEntryController(aiEntry),
                  ),
                ]),
                child: EntryDetailsWidget(
                  itemId: 'ai-gate-id',
                  showAiEntry: false,
                  linkedFrom: testTask,
                ),
              ),
            ),
          );
          await tester.pump();

          final summary = tester.widget<AiResponseSummary>(
            find.byType(AiResponseSummary),
          );
          final button =
              summary.readAloud!('The prompt.') as TaskPromptReadAloudButton;
          expect(button.taskId, testTask.meta.id);
          expect(button.sourceId, 'ai-gate-id');
          expect(button.text, 'The prompt.');
        },
      );

      // A null type (legacy/unset) is not a coding prompt, so it stays gated.
      testWidgets(
        'null-type AiResponse stays hidden when showAiEntry=false',
        (tester) async {
          await pumpAiResponse(tester, type: null, showAiEntry: false);
          expect(find.byType(EntryDetailsContent), findsNothing);
        },
      );
    });

    // The header→body gap: every body gets a step3 gap under the header,
    // except a generated prompt that opens the body with its own title row,
    // whose copy/expand buttons already add the space.
    group('header to body gap', () {
      AiResponseEntry buildAiResponse({
        required AiResponseType? type,
        List<String>? labelIds,
      }) => _aiResponseEntry(id: 'ai-gap-id', type: type, labelIds: labelIds);

      Future<void> pumpContent(
        WidgetTester tester,
        AiResponseEntry entry,
      ) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  entry.meta.id,
                ).overrideWith(() => _FakeEntryController(entry)),
                labelsStreamProvider.overrideWith(
                  (ref) => Stream.value(const <LabelDefinition>[]),
                ),
              ]),
              child: EntryDetailsContent(entry.meta.id),
            ),
          ),
        );
        await tester.pump();
      }

      /// Vertical distance from the header's bottom edge to [body]'s top.
      double gapBelowHeader(WidgetTester tester, Finder body) {
        final headerBottom = tester
            .getBottomLeft(find.byType(EntryDetailHeader))
            .dy;
        return tester.getTopLeft(body).dy - headerBottom;
      }

      double step3(WidgetTester tester) => tester
          .element(find.byType(EntryDetailsContent))
          .designTokens
          .spacing
          .step3;

      testWidgets(
        'coding prompt title row sits directly under the header',
        (tester) async {
          await pumpContent(
            tester,
            buildAiResponse(type: AiResponseType.promptGeneration),
          );

          expect(gapBelowHeader(tester, find.byType(AiResponseSummary)), 0);
        },
      );

      testWidgets(
        'image prompt title row sits directly under the header',
        (tester) async {
          await pumpContent(
            tester,
            buildAiResponse(type: AiResponseType.imagePromptGeneration),
          );

          expect(gapBelowHeader(tester, find.byType(AiResponseSummary)), 0);
        },
      );

      testWidgets(
        'labelled coding prompt keeps the step3 gap above its label chips',
        (tester) async {
          final cache =
              getIt<EntitiesCacheService>() as MockEntitiesCacheService;
          when(() => cache.getLabelById('label-1')).thenReturn(
            LabelDefinition(
              id: 'label-1',
              createdAt: DateTime(2024, 3, 15),
              updatedAt: DateTime(2024, 3, 15),
              name: 'Important',
              color: '#FF0000',
              vectorClock: null,
            ),
          );

          await pumpContent(
            tester,
            buildAiResponse(
              type: AiResponseType.promptGeneration,
              labelIds: const ['label-1'],
            ),
          );

          expect(find.text('Important'), findsOneWidget);
          expect(
            gapBelowHeader(tester, find.byType(EntryLabelsDisplay)),
            step3(tester),
          );
        },
      );

      // Label ids that render no chip leave the body opening on the title
      // row, so the prompt still sits directly under the header.
      testWidgets(
        'coding prompt whose only label was deleted sits directly under '
        'the header',
        (tester) async {
          // The shared cache mock resolves every label id to null.
          await pumpContent(
            tester,
            buildAiResponse(
              type: AiResponseType.promptGeneration,
              labelIds: const ['label-deleted'],
            ),
          );

          expect(gapBelowHeader(tester, find.byType(AiResponseSummary)), 0);
        },
      );

      testWidgets(
        'coding prompt whose only label is private sits directly under the '
        'header while private entries are hidden',
        (tester) async {
          final cache =
              getIt<EntitiesCacheService>() as MockEntitiesCacheService;
          when(() => cache.showPrivateEntries).thenReturn(false);
          when(() => cache.getLabelById('label-private')).thenReturn(
            LabelDefinition(
              id: 'label-private',
              createdAt: DateTime(2024, 3, 15),
              updatedAt: DateTime(2024, 3, 15),
              name: 'Secret',
              color: '#FF0000',
              private: true,
              vectorClock: null,
            ),
          );

          await pumpContent(
            tester,
            buildAiResponse(
              type: AiResponseType.promptGeneration,
              labelIds: const ['label-private'],
            ),
          );

          expect(find.text('Secret'), findsNothing);
          expect(gapBelowHeader(tester, find.byType(AiResponseSummary)), 0);
        },
      );

      testWidgets(
        'non-prompt AI response keeps the step3 gap',
        (tester) async {
          await pumpContent(
            tester,
            buildAiResponse(type: AiResponseType.imageAnalysis),
          );

          expect(
            gapBelowHeader(tester, find.byType(AiResponseSummary)),
            step3(tester),
          );
        },
      );

      testWidgets(
        'AI response without a type keeps the step3 gap',
        (tester) async {
          await pumpContent(tester, buildAiResponse(type: null));

          expect(
            gapBelowHeader(tester, find.byType(AiResponseSummary)),
            step3(tester),
          );
        },
      );
    });

    group('JournalEvent', () {
      JournalEvent buildEvent() {
        final now = DateTime(2026, 5, 12);
        return JournalEvent(
          meta: Metadata(
            id: 'event-id',
            createdAt: now,
            updatedAt: now,
            dateFrom: now,
            dateTo: now,
          ),
          data: const EventData(
            title: 'Launch Party',
            stars: 0,
            status: EventStatus.completed,
          ),
        );
      }

      testWidgets('renders as a LinkedEventCard when the Events flag is on', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider('event-id').overrideWith(
                  () => _FakeEntryController(buildEvent()),
                ),
                resolvedOutgoingLinkedEntriesProvider(
                  'event-id',
                ).overrideWithValue(const []),
                configFlagProvider(
                  enableEventsFlag,
                ).overrideWith((ref) => Stream.value(true)),
                journalDetailSlotsProvider.overrideWithValue(
                  appJournalDetailSlots,
                ),
              ]),
              child: const EntryDetailsWidget(
                itemId: 'event-id',
                showAiEntry: true,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(LinkedEventCard), findsOneWidget);
        // Not the generic per-type editor body.
        expect(find.byType(EntryDetailsContent), findsNothing);
      });

      testWidgets('is hidden entirely when the Events flag is off', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider('event-id').overrideWith(
                  () => _FakeEntryController(buildEvent()),
                ),
                configFlagProvider(
                  enableEventsFlag,
                ).overrideWith((ref) => Stream.value(false)),
              ]),
              child: const EntryDetailsWidget(
                itemId: 'event-id',
                showAiEntry: true,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(LinkedEventCard), findsNothing);
        expect(find.byType(EntryDetailsContent), findsNothing);
      });
    });

    // Null entry → SizedBox.shrink (null item check)
    testWidgets('returns SizedBox.shrink when entry state is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: withServiceOverrides([
              entryControllerProvider(
                'missing-id',
              ).overrideWith(_NullEntryController.new),
            ]),
            child: const EntryDetailsWidget(
              itemId: 'missing-id',
              showAiEntry: false,
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(EntryDetailsContent), findsNothing);
    });

    // Deleted entry (deletedAt set) → SizedBox.shrink in EntryDetailsWidget
    testWidgets('returns SizedBox.shrink when entry has deletedAt set', (
      tester,
    ) async {
      final deletedEntry = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(deletedAt: DateTime(2024, 3, 15)),
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: withServiceOverrides([
              entryControllerProvider(
                deletedEntry.meta.id,
              ).overrideWith(() => _FakeEntryController(deletedEntry)),
            ]),
            child: EntryDetailsWidget(
              itemId: deletedEntry.meta.id,
              showAiEntry: false,
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(EntryDetailsContent), findsNothing);
    });
  });

  group('EntryDetailsWidget coverage – isHighlighted with category color', () {
    late MockEntitiesCacheService mockEntitiesCacheService;

    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      final mocks = await _registerEntryDetailsMocks();
      mockEntitiesCacheService = mocks.entitiesCacheService;
    });

    tearDown(tearDownTestGetIt);

    testWidgets(
      'uses the highlighted entry’s own category color for the pulsing border',
      (tester) async {
        final entry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(categoryId: categoryMindfulness.id),
        );
        when(
          () =>
              mockEntitiesCacheService.getCategoryById(categoryMindfulness.id),
        ).thenReturn(categoryMindfulness);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailsWidget(
              itemId: entry.meta.id,
              showAiEntry: false,
              isHighlighted: true,
            ),
            overrides: [
              entryControllerProvider(entry.meta.id).overrideWith(
                () => _FakeEntryController(entry),
              ),
            ],
          ),
        );
        await tester.pump();
        expect(
          tester.widget<PulsingBorder>(find.byType(PulsingBorder)).color,
          colorFromCssHex(categoryMindfulness.color),
        );
      },
    );

    testWidgets(
      'falls back to the interactive color when the highlighted entry has '
      'no category',
      (tester) async {
        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(null);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
              ]),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                isHighlighted: true,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          tester.widget<PulsingBorder>(find.byType(PulsingBorder)).color,
          tester
              .element(find.byType(EntryDetailsWidget))
              .designTokens
              .colors
              .interactive
              .enabled,
        );
      },
    );

    testWidgets(
      'the pulsing border takes the new color when the category color changes',
      (tester) async {
        // First render with blue category
        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(categoryMindfulness); // color: '#0000FFFF'

        Future<void> buildWidget() async {
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: withServiceOverrides([
                  entryControllerProvider(
                    testTextEntry.meta.id,
                  ).overrideWith(() => _FakeEntryController(testTextEntry)),
                ]),
                child: EntryDetailsWidget(
                  itemId: testTextEntry.meta.id,
                  showAiEntry: false,
                  isHighlighted: true,
                ),
              ),
            ),
          );
        }

        Color borderColor() =>
            tester.widget<PulsingBorder>(find.byType(PulsingBorder)).color;

        await buildWidget();
        await tester.pump();
        expect(borderColor(), colorFromCssHex(categoryMindfulness.color));

        // Change to a different category color
        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(
          CategoryDefinition(
            id: 'cat-red',
            name: 'Red',
            color: '#FF0000FF',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: null,
            active: true,
            private: false,
          ),
        );

        await buildWidget();
        // pumpAndSettle lets the highlight animation run out, so no ticker
        // outlives the test.
        await tester.pumpAndSettle();
        expect(borderColor(), colorFromCssHex('#FF0000FF'));
      },
    );
  });

  group('EntryDetailsContent coverage – entry type detail sections', () {
    late JournalDb mockJournalDb;
    late MockEntitiesCacheService cache;

    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      final mocks = await _registerEntryDetailsMocks();
      mockJournalDb = mocks.journalDb;
      cache = mocks.entitiesCacheService;
    });

    tearDown(tearDownTestGetIt);

    // Lines 483 (AiResponseEntry path – showAiEntry=true so it renders)
    testWidgets(
      'EntryDetailsContent renders AiResponseSummary for AiResponseEntry',
      (tester) async {
        final aiEntry = JournalEntity.aiResponse(
          meta: Metadata(
            id: 'ai-detail-id',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
          ),
          data: const AiResponseData(
            model: 'test-model',
            systemMessage: '',
            prompt: 'prompt text',
            thoughts: '',
            response: 'AI response text',
          ),
        );

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider('ai-detail-id').overrideWith(
                  () => _FakeEntryController(aiEntry),
                ),
              ]),
              child: const EntryDetailsWidget(
                itemId: 'ai-detail-id',
                showAiEntry: true,
              ),
            ),
          ),
        );

        await tester.pump();

        // The response renders through its summary, not the free-text editor.
        final summary = tester.widget<AiResponseSummary>(
          find.byType(AiResponseSummary),
        );
        expect(summary.aiResponse, aiEntry);
        expect(find.byType(EditorWidget), findsNothing);
      },
    );

    testWidgets(
      'JournalImage analysis text opts into task viewport stabilization',
      (tester) async {
        final scrollController = ViewportStableScrollController();
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testImageEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testImageEntry)),
              ]),
              child: SizedBox(
                height: 400,
                child: TaskScrollStabilityScope(
                  controller: scrollController,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: EntryDetailsContent(
                      testImageEntry.meta.id,
                      linkedFrom: testTask,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final stabilizedText = find.byKey(
          ValueKey('ai-generated-entry-text-size-${testImageEntry.meta.id}'),
        );
        expect(stabilizedText, findsOneWidget);
        expect(
          find.descendant(
            of: stabilizedText,
            matching: find.byType(AnimatedSize),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: stabilizedText,
            matching: find.byType(EditorWidget),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('JournalImage surfaces its terminal AI attribution', (
      tester,
    ) async {
      final attributedImage = testImageEntry.copyWith(
        data: testImageEntry.data.copyWith(
          aiAttribution: makeAiWorkAttribution(
            output: AiArtifactReference(
              type: AiArtifactType.journalImage,
              id: testImageEntry.id,
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: withServiceOverrides([
              entryControllerProvider(attributedImage.id).overrideWith(
                () => _FakeEntryController(attributedImage),
              ),
              aiAttributionDetailsProvider.overrideWith(
                (ref, attributionId) async => null,
              ),
            ]),
            child: EntryDetailsContent(attributedImage.id),
          ),
        ),
      );
      await tester.pump();

      // No projection has arrived yet, so no model or cost is known; the
      // caption still says AI work was done here and opens what is known.
      expect(find.text('Unknown model'), findsOneWidget);
      expect(find.byType(NestedAiResponsesWidget), findsOneWidget);
    });

    testWidgets(
      'JournalImage analysis refresh keeps later task content painted in place',
      (tester) async {
        const markerKey = Key('content-after-image-analysis');
        const imageFile = 'entry_details_analysis_test.png';
        final docsDir = _cachedDocsDir!..createSync(recursive: true);
        File(
          '${docsDir.path}/$imageFile',
        ).writeAsBytesSync(dsPlaceholderPngBytes);
        final initialImage = testImageEntry.copyWith(
          entryText: null,
          data: testImageEntry.data.copyWith(
            imageDirectory: '/',
            imageFile: imageFile,
          ),
        );
        final analyzedImage = initialImage.copyWith(
          entryText: EntryText(
            plainText: List.generate(
              30,
              (index) => 'Analysis detail line $index',
            ).join('\n'),
          ),
        );
        final scrollController = ViewportStableScrollController();
        addTearDown(scrollController.dispose);
        final trailingExtent = ValueNotifier<double>(1200);
        addTearDown(trailingExtent.dispose);
        final paintedMarkerTops = <double>[];
        late _ControllableEntryController entryController;

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(initialImage.id).overrideWith(
                  () => entryController = _ControllableEntryController(
                    initialImage,
                  ),
                ),
              ]),
              child: SizedBox(
                height: 600,
                child: TaskScrollStabilityScope(
                  controller: scrollController,
                  child: CustomScrollView(
                    controller: scrollController,
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 300)),
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            EntryDetailsWidget(
                              itemId: initialImage.id,
                              linkedFrom: testTask,
                              showAiEntry: false,
                            ),
                            const SizedBox(height: 500),
                            PaintPositionRecorder(
                              onPaint: paintedMarkerTops.add,
                              child: const SizedBox(
                                key: markerKey,
                                height: 40,
                              ),
                            ),
                            ValueListenableBuilder<double>(
                              valueListenable: trailingExtent,
                              builder: (context, value, child) =>
                                  SizedBox(height: value),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final markerBeforeScroll = tester.getTopLeft(find.byKey(markerKey)).dy;
        scrollController.jumpTo(
          scrollController.offset + markerBeforeScroll - 200,
        );
        await tester.pump();
        final markerTop = tester.getTopLeft(find.byKey(markerKey)).dy;
        final generatedText = find.byKey(
          ValueKey('ai-generated-entry-text-size-${initialImage.id}'),
        );
        expect(tester.getBottomLeft(generatedText).dy, lessThanOrEqualTo(0));
        final offsetBeforeAnalysis = scrollController.offset;
        final generatedTextHeightBefore = tester.getSize(generatedText).height;
        paintedMarkerTops.clear();

        entryController.emit(analyzedImage);
        // In the real task page the inference indicator can collapse at the
        // same time. That unrelated change below the marker must not be
        // subtracted from the editor's anchoring correction.
        trailingExtent.value = 1180;
        await tester.pump();
        for (var frame = 0; frame < 8; frame++) {
          await tester.pump(const Duration(milliseconds: 20));
          expect(
            tester.getTopLeft(find.byKey(markerKey)).dy,
            closeTo(markerTop, 1),
            reason: 'painted content moved during animation frame $frame',
          );
        }

        expect(
          tester.getTopLeft(find.byKey(markerKey)).dy,
          closeTo(markerTop, 1),
        );
        expect(scrollController.offset, greaterThan(offsetBeforeAnalysis));
        expect(
          tester.getSize(generatedText).height,
          greaterThan(generatedTextHeightBefore),
        );
        expect(
          paintedMarkerTops,
          isNotEmpty,
        );
        expect(
          paintedMarkerTops.every((top) => (top - markerTop).abs() <= 1),
          isTrue,
        );
        await tester.pump(const Duration(milliseconds: 200));
      },
    );

    testWidgets(
      'JournalAudio groups only the transcripts that carry an AI attribution',
      (tester) async {
        final attribution = makeAiWorkAttribution(
          output: AiArtifactReference(
            type: AiArtifactType.journalAudio,
            id: testAudioEntry.id,
          ),
        );
        AudioTranscript transcript({AiWorkAttribution? aiAttribution}) =>
            AudioTranscript(
              created: DateTime(2024, 3, 15, 10),
              library: 'penguin-whisper',
              model: 'waddle-1',
              detectedLanguage: 'en',
              transcript: 'The colony crossed the ice shelf at dawn.',
              aiAttribution: aiAttribution,
            );
        final transcribedAudio = testAudioEntry.copyWith(
          data: testAudioEntry.data.copyWith(
            transcripts: [
              transcript(),
              transcript(aiAttribution: attribution),
            ],
          ),
        );
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.getLinksFromId(transcribedAudio.meta.id),
        ).thenAnswer((_) async => <EntryLink>[]);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  transcribedAudio.meta.id,
                ).overrideWith(() => _FakeEntryController(transcribedAudio)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
                linkedAiResponsesControllerProvider(
                  transcribedAudio.meta.id,
                ).overrideWith(
                  () => _FakeLinkedAiResponsesController(
                    transcribedAudio.meta.id,
                    const [],
                  ),
                ),
                aiAttributionDetailsProvider.overrideWith(
                  (ref, attributionId) async => null,
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: transcribedAudio.meta.id,
                showAiEntry: false,
              ),
            ),
          ),
        );
        await tester.pump();

        final group = tester.widget<AiAttributionSummaryGroup>(
          find.byType(AiAttributionSummaryGroup),
        );
        expect(group.attributions, [attribution]);
      },
    );

    // A recording in a task and its follow-up carries both tasks' coding
    // prompts; its nested responses are scoped to the task it is shown in,
    // and to nothing when the parent it is shown under is not a task.
    for (final (parent, expectedTask) in [
      (testTask as JournalEntity, testTask.meta.id),
      (testTextEntry, null),
    ]) {
      testWidgets(
        'scopes nested AI responses to ${expectedTask ?? 'no task'} when '
        'shown under a ${parent.runtimeType}',
        (tester) async {
          final mockJournalRepository = MockJournalRepository();
          when(
            () => mockJournalRepository.getLinksFromId(any()),
          ).thenAnswer((_) async => <EntryLink>[]);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
                linkedFrom: parent,
              ),
              overrides: [
                entryControllerProvider(
                  testAudioEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testAudioEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
                linkedAiResponsesControllerProvider(
                  testAudioEntry.meta.id,
                ).overrideWith(
                  () => _FakeLinkedAiResponsesController(
                    testAudioEntry.meta.id,
                    const [],
                  ),
                ),
              ],
            ),
          );
          await tester.pump();

          final nested = tester.widget<NestedAiResponsesWidget>(
            find.byType(NestedAiResponsesWidget),
          );
          expect(nested.contextTaskId, expectedTask);
        },
      );
    }

    // A recording is written again and again after it stops — transcript,
    // correction, summary — each write a new version of the same entry.
    testWidgets(
      'a new version of a recording updates its card in place rather than '
      'rebuilding it',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.getLinksFromId(any()),
        ).thenAnswer((_) async => <EntryLink>[]);
        late _ControllableEntryController entryController;

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            EntryDetailsWidget(
              itemId: testAudioEntry.meta.id,
              showAiEntry: false,
            ),
            overrides: [
              entryControllerProvider(testAudioEntry.meta.id).overrideWith(
                () => entryController = _ControllableEntryController(
                  testAudioEntry,
                ),
              ),
              journalRepositoryProvider.overrideWithValue(
                mockJournalRepository,
              ),
              linkedAiResponsesControllerProvider(
                testAudioEntry.meta.id,
              ).overrideWith(
                () => _FakeLinkedAiResponsesController(
                  testAudioEntry.meta.id,
                  const [],
                ),
              ),
            ],
          ),
        );
        await tester.pump();
        final cardState = tester.state(find.byType(EntryDetailsContent));

        entryController.emit(
          testAudioEntry.copyWith(
            meta: testAudioEntry.meta.copyWith(
              vectorClock: const VectorClock({'transcriber': 7}),
            ),
            entryText: const EntryText(plainText: 'Transcript landed'),
          ),
        );
        await tester.pump();

        expect(
          tester.state(find.byType(EntryDetailsContent)),
          same(cardState),
        );
        // What the versioned key was once for: the retained card still shows
        // the text that arrived.
        expect(
          tester
              .widget<QuillEditor>(find.byType(QuillEditor))
              .controller
              .document
              .toPlainText(),
          contains('Transcript landed'),
        );
      },
    );

    // Audio entries keep a stable zero-height response host so a later result
    // can animate in without reserving an empty rhythm gap beforehand.
    testWidgets(
      'EntryDetailsContent keeps a zero-height AI response host for '
      'JournalAudio with no linked AI responses',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.getLinksFromId(testAudioEntry.meta.id),
        ).thenAnswer((_) async => <EntryLink>[]);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testAudioEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testAudioEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
                linkedAiResponsesControllerProvider(
                  testAudioEntry.meta.id,
                ).overrideWith(
                  () => _FakeLinkedAiResponsesController(
                    testAudioEntry.meta.id,
                    const [],
                  ),
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
              ),
            ),
          ),
        );

        await tester.pump();

        expect(find.byType(NestedAiResponsesWidget), findsOneWidget);
        expect(
          tester.getSize(find.byType(NestedAiResponsesWidget)).height,
          0,
        );
        // AudioPlayerWidget is still the detail section for audio entries.
        expect(find.byType(AudioPlayerWidget), findsOneWidget);
      },
    );

    testWidgets(
      'EntryDetailsContent renders NestedAiResponsesWidget for JournalAudio '
      'when linked AI responses exist',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.getLinksFromId(testAudioEntry.meta.id),
        ).thenAnswer((_) async => <EntryLink>[]);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testAudioEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testAudioEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
                linkedAiResponsesControllerProvider(
                  testAudioEntry.meta.id,
                ).overrideWith(
                  () => _FakeLinkedAiResponsesController(
                    testAudioEntry.meta.id,
                    [_testLinkedAiResponse],
                  ),
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
              ),
            ),
          ),
        );

        await tester.pump();

        // Responses present → the nested section is mounted.
        expect(find.byType(NestedAiResponsesWidget), findsOneWidget);
        expect(find.byType(AudioPlayerWidget), findsOneWidget);
      },
    );

    // Collapsible nested-AI branch: an audio entry in a parent's linked list
    // (linkedFrom set) that is expanded mounts the nested section inside the
    // collapsible body.
    testWidgets(
      'EntryDetailsContent renders nested AI responses for a collapsible '
      'audio entry',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.getLinksFromId(testAudioEntry.meta.id),
        ).thenAnswer((_) async => <EntryLink>[]);

        await tester.pumpWidget(
          // Overrides on the root scope: inside a task the nested responses
          // come through a provider derived from these, which a nested scope
          // would not reach.
          makeTestableWidgetWithScaffold(
            EntryDetailsContent(
              testAudioEntry.meta.id,
              linkedFrom: testTask,
            ),
            overrides: [
              entryControllerProvider(
                testAudioEntry.meta.id,
              ).overrideWith(() => _FakeEntryController(testAudioEntry)),
              journalRepositoryProvider.overrideWithValue(
                mockJournalRepository,
              ),
              linkedAiResponsesControllerProvider(
                testAudioEntry.meta.id,
              ).overrideWith(
                () => _FakeLinkedAiResponsesController(
                  testAudioEntry.meta.id,
                  [_testLinkedAiResponse],
                ),
              ),
            ],
          ),
        );
        // The scoped list arrives one async step after the entry's own.
        await tester.pump();
        await tester.pump();

        // The header's collapse chevron (absent on the non-collapsible
        // header) confirms the collapsible code path; the nested responses
        // add no disclosure of their own. They and the audio player render
        // in the body.
        expect(find.byIcon(LottiIcons.expand), findsOneWidget);
        expect(find.byType(NestedAiResponsesWidget), findsOneWidget);
        expect(find.byType(AudioPlayerWidget), findsOneWidget);
      },
    );

    // hasLabels branch (non-collapsible): an entry whose meta carries labelIds
    // renders the label chips.
    testWidgets(
      'EntryDetailsContent renders label chips for a labelled entry',
      (tester) async {
        final labelled = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(labelIds: const ['label-1']),
        );
        final cache = getIt<EntitiesCacheService>() as MockEntitiesCacheService;
        when(() => cache.getLabelById('label-1')).thenReturn(
          LabelDefinition(
            id: 'label-1',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            name: 'Important',
            color: '#FF0000',
            vectorClock: null,
          ),
        );

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  labelled.meta.id,
                ).overrideWith(() => _FakeEntryController(labelled)),
                labelsStreamProvider.overrideWith(
                  (ref) => Stream.value(const <LabelDefinition>[]),
                ),
              ]),
              child: EntryDetailsContent(labelled.meta.id),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Important'), findsOneWidget);
      },
    );

    // hasLabels branch (collapsible): same, but inside a parent's linked list so
    // the chips render in the collapsible body.
    testWidgets(
      'EntryDetailsContent renders label chips for a collapsible labelled entry',
      (tester) async {
        final labelled = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(labelIds: const ['label-1']),
        );
        final cache = getIt<EntitiesCacheService>() as MockEntitiesCacheService;
        when(() => cache.getLabelById('label-1')).thenReturn(
          LabelDefinition(
            id: 'label-1',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            name: 'Urgent',
            color: '#00FF00',
            vectorClock: null,
          ),
        );

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  labelled.meta.id,
                ).overrideWith(() => _FakeEntryController(labelled)),
                labelsStreamProvider.overrideWith(
                  (ref) => Stream.value(const <LabelDefinition>[]),
                ),
              ]),
              child: EntryDetailsContent(
                labelled.meta.id,
                linkedFrom: testTask,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Urgent'), findsOneWidget);
      },
    );

    Future<void> pumpDetail(WidgetTester tester, JournalEntity entry) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailsWidget(itemId: entry.meta.id, showAiEntry: false),
          overrides: [
            entryControllerProvider(entry.meta.id).overrideWith(
              () => _FakeEntryController(entry),
            ),
          ],
        ),
      );
      await tester.pump();
    }

    testWidgets('measurement shows its definition, recorded value and unit', (
      tester,
    ) async {
      when(
        () => cache.getDataTypeById(measurableChocolate.id),
      ).thenReturn(measurableChocolate);

      await pumpDetail(tester, testMeasurementChocolateEntry);

      expect(
        find.descendant(
          of: find.byType(MeasurementSummary),
          matching: find.text('Chocolate: 100 g'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'habit summary names the habit without repeating the editor note',
      (
        tester,
      ) async {
        when(
          () => mockJournalDb.getHabitById(habitFlossing.id),
        ).thenAnswer((_) async => habitFlossing);

        await pumpDetail(tester, testHabitCompletionEntry);

        final summary = find.byType(HabitSummary);
        expect(
          find.descendant(
            of: summary,
            matching: find.text('Habit completed: ${habitFlossing.name}'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: summary, matching: find.byType(TextViewerWidget)),
          findsNothing,
        );
        expect(
          tester.widget<EditorWidget>(find.byType(EditorWidget)).entryId,
          testHabitCompletionEntry.meta.id,
        );
      },
    );

    testWidgets('deleting a visible entry removes its header and editor', (
      tester,
    ) async {
      final controller = _ControllableEntryController(testTextEntry);
      final id = testTextEntry.meta.id;
      // Mount the body directly so the outer card cannot hide a missing guard.
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EntryDetailsContent(id),
          overrides: [
            entryControllerProvider(id).overrideWith(() => controller),
          ],
        ),
      );
      await tester.pump();
      expect(find.byType(EntryDetailHeader), findsOneWidget);
      expect(find.byType(EditorWidget), findsOneWidget);

      controller.emit(
        testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(deletedAt: DateTime(2024, 3, 15)),
        ),
      );
      await tester.pump();

      expect(find.byType(EntryDetailsContent), findsOneWidget);
      expect(find.byType(EntryDetailHeader), findsNothing);
      expect(find.byType(EditorWidget), findsNothing);
    });
  });

  group('_CollapsibleBody coverage – didUpdateWidget collapse/expand', () {
    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      await _registerEntryDetailsMocks();
    });

    tearDown(tearDownTestGetIt);

    for (final collapse in [true, false]) {
      testWidgets(
        'a stored link update animates the body ${collapse ? 'closed' : 'open'}',
        (tester) async {
          final link = EntryLink.basic(
            id: 'link-id',
            fromId: testTask.meta.id,
            toId: testTextEntry.meta.id,
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: null,
          );
          final collapsed = ValueNotifier(!collapse);
          addTearDown(collapsed.dispose);
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ValueListenableBuilder<bool>(
                valueListenable: collapsed,
                builder: (context, value, _) => EntryDetailsContent(
                  testTextEntry.meta.id,
                  linkedFrom: testTask,
                  link: link.copyWith(collapsed: value),
                ),
              ),
              overrides: [
                entryControllerProvider(testTextEntry.meta.id).overrideWith(
                  () => _FakeEntryController(testTextEntry),
                ),
              ],
            ),
          );
          await tester.pump();

          void expectBody(Matcher matcher) {
            final size = tester.widget<SizeTransition>(
              find.descendant(
                of: find.byType(EntryDetailsContent),
                matching: find.byType(SizeTransition),
              ),
            );
            final fade = size.child! as FadeTransition;
            expect(size.sizeFactor.value, matcher);
            expect(fade.opacity.value, matcher);
          }

          expectBody(equals(collapse ? 1 : 0));
          collapsed.value = collapse;
          await tester.pump();
          final half = AppTheme.collapseAnimationDuration ~/ 2;
          await tester.pump(half);
          expectBody(inExclusiveRange(0, 1));
          await tester.pump(AppTheme.collapseAnimationDuration - half);
          expectBody(equals(collapse ? 0 : 1));
        },
      );
    }
  });

  // ---------------------------------------------------------------------------
  // Coverage tests: _PulsingBorder timer callback and _GlowBorderPainter
  // shouldRepaint radius/strokeWidth/glowSigma branches.
  // ---------------------------------------------------------------------------

  group('_PulsingBorder timer and _GlowBorderPainter.shouldRepaint branches', () {
    late MockEntitiesCacheService mockEntitiesCacheService;

    setUpAll(setFakeDocumentsPath);

    setUp(() async {
      final mocks = await _registerEntryDetailsMocks();
      mockEntitiesCacheService = mocks.entitiesCacheService;
    });

    tearDown(tearDownTestGetIt);

    // Lines 328-329: _PulsingBorder._startDelayTimer callback.
    // The startDelay is 1000 ms.  Pumping past that threshold causes the Timer
    // to fire while the widget is still mounted, which exercises line 328
    // (`if (!mounted) return;` evaluating to false) and line 329
    // (`_controller.forward()`).
    testWidgets(
      '_PulsingBorder timer fires while mounted and starts animation',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
              ]),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                isHighlighted: true,
              ),
            ),
          ),
        );

        await tester.pump();

        // Advance time past the 1000 ms startDelay in two steps (each < 1 s)
        // so the Timer callback fires while _PulsingBorderState is still mounted.
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));

        // The animation has started: the widget is still in the tree and the
        // AnimationController is running (transient callbacks registered).
        expect(tester.binding.transientCallbackCount, greaterThan(0));

        // Settle the animation so tickers are cleaned up before the next test.
        await tester.pump(const Duration(milliseconds: 5000));
      },
    );

    // Lines 201-229: _GlowBorderPainter.paint() — the actual border-drawing
    // code. The pulsing border lives inside a FadeTransition whose opacity
    // animation starts at 0.0 (during the startDelay window). While the opacity
    // is exactly 0, RenderAnimatedOpacity skips painting its child entirely, so
    // _GlowBorderPainter.paint() never runs. Earlier tests only sampled frames
    // near t=0 where the opacity was ~0, leaving paint() uncovered.
    //
    // Here we let the startDelay (1000 ms) elapse, then step the animation
    // forward in small frames until the first up-tween (0.0 -> 1.0 over the
    // first 1/8 of the 4800 ms controller, i.e. ~600 ms) lifts the opacity to a
    // clearly non-zero value. Once opacity > 0 the FadeTransition paints its
    // child and _GlowBorderPainter.paint() executes for real. We then play the
    // animation out to completion and confirm the widget disposes cleanly with
    // no leaked Timer/ticker.
    testWidgets(
      '_PulsingBorder paints the glow border once the fade-in opacity rises '
      'above zero, then fades out and disposes cleanly',
      (tester) async {
        when(
          () => mockEntitiesCacheService.getCategoryById(any()),
        ).thenReturn(categoryMindfulness);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
              ]),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                isHighlighted: true,
              ),
            ),
          ),
        );

        await tester.pump();

        // The highlighted layout mounts a FadeTransition wrapping the
        // CustomPaint glow border. Grab the inner-most FadeTransition (the
        // _PulsingBorder one) so we can observe its opacity directly.
        FadeTransition pulsingFade() {
          return tester
              .widgetList<FadeTransition>(find.byType(FadeTransition))
              .last;
        }

        // During the 1000 ms startDelay the controller is parked at value 0,
        // so the first up-tween (begin: 0.0) yields opacity 0 and the border
        // stays hidden. Pump up to just before the delay fires.
        await tester.pump(const Duration(milliseconds: 900));
        expect(pulsingFade().opacity.value, 0.0);

        // Cross the startDelay so the Timer fires _controller.forward(), then
        // step forward in small frames. By ~600 ms into the controller the
        // first up-tween has reached its peak (high = 1.0), so the opacity is
        // unambiguously > 0 and the FadeTransition paints the CustomPaint child
        // — running _GlowBorderPainter.paint().
        await tester.pump(const Duration(milliseconds: 200)); // delay fires
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        // The fade-in has lifted the border to a clearly visible opacity.
        final visibleOpacity = pulsingFade().opacity.value;
        expect(visibleOpacity, greaterThan(0.5));

        // The CustomPaint that paint() drew is in the tree and its painter is
        // the private _GlowBorderPainter (verified via runtime type name so we
        // do not depend on the private symbol).
        final customPaints = tester.widgetList<CustomPaint>(
          find.byType(CustomPaint),
        );
        expect(
          customPaints.any(
            (cp) => cp.painter.runtimeType.toString() == '_GlowBorderPainter',
          ),
          isTrue,
        );

        // Play the animation out to completion (4800 ms controller + the
        // 1000 ms delay already elapsed). The final down-tween fades the last
        // loop to 0.0, so the border ends hidden again.
        await tester.pump(const Duration(milliseconds: 5000));
        expect(pulsingFade().opacity.value, 0.0);

        // No pending Timer / active ticker leaked: the controller has stopped
        // and the startDelay Timer already fired and was discarded.
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );

    // Lines 235-237: _GlowBorderPainter.shouldRepaint — radius, strokeWidth,
    // and glowSigma checks.
    //
    // `shouldRepaint` is only called by Flutter when a CustomPaint is rebuilt
    // with a new painter.  The `color` comparison (line 234) short-circuits
    // to `true` whenever the pulsing animation has ticked (color shifts via
    // lerp), so lines 235-237 are never reached in the existing tests.
    //
    // Strategy: keep the animation frozen at t=0 so that `tinted` equals
    // `widget.color` on every build (p=0 → no lerp shift).  Then force a
    // second build of `_PulsingBorderState` (via a StatefulBuilder setState)
    // without advancing time.  Flutter calls `shouldRepaint` comparing two
    // painters whose `color`, `radius`, `strokeWidth`, and `glowSigma` are all
    // identical — so the check falls through lines 234→235→236→237 and returns
    // false.  All four lines are now exercised.
    testWidgets(
      '_GlowBorderPainter.shouldRepaint exercises radius/strokeWidth/glowSigma '
      'checks when color is unchanged between builds',
      (tester) async {
        var counter = 0;

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            StatefulBuilder(
              builder: (context, setState) {
                return ProviderScope(
                  overrides: withServiceOverrides([
                    entryControllerProvider(
                      testTextEntry.meta.id,
                    ).overrideWith(() => _FakeEntryController(testTextEntry)),
                  ]),
                  child: Column(
                    children: [
                      EntryDetailsWidget(
                        itemId: testTextEntry.meta.id,
                        showAiEntry: false,
                        isHighlighted: true,
                      ),
                      TextButton(
                        onPressed: () => setState(() => counter++),
                        child: Text('rebuild-$counter'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );

        // First frame — widget tree is fully built; animation still at t=0
        // (Timer hasn't fired yet so _controller hasn't started).
        await tester.pump();

        // Trigger a rebuild WITHOUT advancing fake time so the animation value
        // stays at its initial position (tinted == widget.color on both builds).
        await tester.ensureVisible(
          find.widgetWithText(TextButton, 'rebuild-0'),
        );
        await tester.tap(find.widgetWithText(TextButton, 'rebuild-0'));
        await tester.pump();

        // shouldRepaint was called; CustomPaint is still in the tree.
        expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Coverage: onToggleCollapse auto-scroll path (line 552).
  //
  // When a collapsed, collapsible entry is expanded AND its card top has been
  // scrolled above the visible viewport, the delayed callback calls
  // `Scrollable.ensureVisible` to bring it back into view. Reaching this
  // requires a real Scrollable/viewport ancestor scrolled past the card so that
  // `revealedOffset.offset < currentOffset` evaluates to true.
  // ---------------------------------------------------------------------------

  group('EntryDetailsContent coverage – auto-scroll on expand', () {
    setUpAll(() {
      setFakeDocumentsPath();
      // Fallbacks for mocktail any() on changeLink(String, change).
      registerFallbackValue((EntryLink stored) => stored);
      registerFallbackValue(
        EntryLink.basic(
          id: 'fallback-link',
          fromId: 'fallback-from',
          toId: 'fallback-to',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        ),
      );
    });

    setUp(() async {
      await _registerEntryDetailsMocks();
    });

    tearDown(tearDownTestGetIt);

    // Line 552: Scrollable.ensureVisible runs when the expanded card's top is
    // above the current scroll offset. We embed the collapsible entry inside a
    // scrollable, jump the scroll position below the card, then tap the chevron
    // (collapsed → expand) so isExpanding=true and the delayed branch fires.
    testWidgets(
      'expanding a scrolled-past collapsed entry triggers ensureVisible',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        // Collapsed link so tapping the chevron expands (isExpanding=true).
        final collapsedLink = EntryLink.basic(
          id: 'link-autoscroll',
          fromId: testTask.meta.id,
          toId: testTextEntry.meta.id,
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
          collapsed: true,
        );

        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              // Fixed-height box gives the inner CustomScrollView a bounded
              // viewport so we can scroll the entry above the visible area.
              // A large cacheExtent keeps the entry's render object alive even
              // after its top is scrolled just above the viewport, so the
              // delayed callback can still resolve a render object + viewport.
              child: SizedBox(
                height: 400,
                child: CustomScrollView(
                  controller: scrollController,
                  scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
                  slivers: [
                    // Entry first (top at offset 0) so it is rendered on the
                    // initial frame and we can capture its toggle closure.
                    SliverToBoxAdapter(
                      child: EntryDetailsContent(
                        testTextEntry.meta.id,
                        linkedFrom: testTask,
                        link: collapsedLink,
                      ),
                    ),
                    // Trailing filler so we can scroll past the entry.
                    const SliverToBoxAdapter(child: SizedBox(height: 2000)),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Grab the production onToggleCollapse closure while the header (and its
        // chevron) is rendered at the top of the viewport (offset 0).
        expect(find.byIcon(LottiIcons.expand), findsOneWidget);
        final header = tester.widget<EntryDetailHeader>(
          find.byType(EntryDetailHeader),
        );
        final toggle = header.onToggleCollapse;
        expect(toggle, isNotNull);

        // Scroll down so the entry's card top (offset 0) is above the current
        // scroll offset. The large cacheExtent keeps its render object alive.
        scrollController.jumpTo(300);
        await tester.pump();

        // Invoke the expand toggle directly (collapsed → expand) so
        // isExpanding=true and the delayed auto-scroll branch is scheduled.
        toggle!();
        await tester.pump();

        // changeLink sets collapsed to false on the stored link.
        _expectCollapseChange(
          mockJournalRepository,
          collapsedLink,
          collapsed: false,
        );

        final offsetBeforeDelay = scrollController.position.pixels;
        expect(offsetBeforeDelay, 300);

        // Advance past the 600 ms collapseAnimationDuration so the delayed
        // callback runs. Because the card top (offset 0) is above the current
        // offset (300), revealedOffset.offset < currentOffset, so
        // Scrollable.ensureVisible is invoked (line 552).
        await tester.pump(const Duration(milliseconds: 700));
        // Let the 400 ms ensureVisible animation run.
        await tester.pump(const Duration(milliseconds: 500));

        // ensureVisible scrolled the entry back toward the top: the offset has
        // decreased from where it was when the delayed callback fired.
        expect(
          scrollController.position.pixels,
          lessThan(offsetBeforeDelay),
        );

        await tester.pumpAndSettle();
      },
    );

    // Negative control: when NOT scrolled past the card (offset 0), the
    // revealedOffset.offset < currentOffset guard is false, so ensureVisible is
    // never called and the scroll position stays put after the delay.
    testWidgets(
      'expanding an in-view collapsed entry does not auto-scroll',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        final collapsedLink = EntryLink.basic(
          id: 'link-no-autoscroll',
          fromId: testTask.meta.id,
          toId: testTextEntry.meta.id,
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
          collapsed: true,
        );

        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              child: SizedBox(
                height: 600,
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: EntryDetailsContent(
                        testTextEntry.meta.id,
                        linkedFrom: testTask,
                        link: collapsedLink,
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 2000)),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Entry is at the very top (offset 0) — nothing is scrolled past it.
        expect(scrollController.position.pixels, 0);

        await tester.tap(find.byIcon(LottiIcons.expand));
        await tester.pump();

        verify(
          () => mockJournalRepository.changeLink(any(), any()),
        ).called(1);

        // Run the delayed branch: card top (0) is not above current offset (0),
        // so the guard is false and ensureVisible is skipped.
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump(const Duration(milliseconds: 500));

        // Scroll position is unchanged — no auto-scroll occurred.
        expect(scrollController.position.pixels, 0);

        await tester.pumpAndSettle();
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Regression: optimistic collapse override.
  //
  // The toggle must drive the body open/closed from local state the instant the
  // chevron is tapped — the persisted `collapsed` flip only arrives later, via a
  // sync round-trip that can lag behind a large backlog. These tests pass a
  // FIXED `link` prop (never updated) so any expand/collapse can only come from
  // the local override; before the override a collapsed card whose persist lagged
  // never visibly expanded on tap.
  // ---------------------------------------------------------------------------
  group('EntryDetailsContent coverage – optimistic collapse override', () {
    setUpAll(() {
      setFakeDocumentsPath();
      registerFallbackValue((EntryLink stored) => stored);
      registerFallbackValue(
        EntryLink.basic(
          id: 'fallback-link',
          fromId: 'fallback-from',
          toId: 'fallback-to',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        ),
      );
    });

    setUp(() async {
      await _registerEntryDetailsMocks();
    });

    tearDown(tearDownTestGetIt);

    double sizeFactor(WidgetTester tester) => tester
        .widget<SizeTransition>(find.byType(SizeTransition))
        .sizeFactor
        .value;

    testWidgets(
      'tapping a collapsed entry expands it before the link prop flips',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        final collapsedLink = EntryLink.basic(
          id: 'link-optimistic-expand',
          fromId: testTask.meta.id,
          toId: testTextEntry.meta.id,
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
          collapsed: true,
        );

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              child: EntryDetailsContent(
                testTextEntry.meta.id,
                linkedFrom: testTask,
                link: collapsedLink,
              ),
            ),
          ),
        );
        await tester.pump();

        // Starts fully folded away.
        expect(sizeFactor(tester), 0.0);

        await tester.tap(find.byIcon(LottiIcons.expand));
        await tester.pump();
        await tester.pump(AppTheme.collapseAnimationDuration);

        // Expanded from the local override even though `link` is still collapsed,
        // and the flip was persisted exactly once.
        expect(sizeFactor(tester), 1.0);
        _expectCollapseChange(
          mockJournalRepository,
          collapsedLink,
          collapsed: false,
        );

        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'tapping an expanded entry collapses it before the link prop flips',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        // Expanded link (collapsed defaults to false).
        final expandedLink = EntryLink.basic(
          id: 'link-optimistic-collapse',
          fromId: testTask.meta.id,
          toId: testTextEntry.meta.id,
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              child: EntryDetailsContent(
                testTextEntry.meta.id,
                linkedFrom: testTask,
                link: expandedLink,
              ),
            ),
          ),
        );
        await tester.pump();

        // Starts fully expanded.
        expect(sizeFactor(tester), 1.0);

        await tester.tap(find.byIcon(LottiIcons.expand));
        await tester.pump();
        await tester.pump(AppTheme.collapseAnimationDuration);

        // Folded away from the local override even though `link` is still
        // expanded, and the flip was persisted exactly once.
        expect(sizeFactor(tester), 0.0);
        _expectCollapseChange(
          mockJournalRepository,
          expandedLink,
          collapsed: true,
        );

        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'clears the override once the persisted value catches up so later '
      'external changes are honored',
      (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        EntryLink linkWith({required bool collapsed}) => EntryLink.basic(
          id: 'link-reconcile',
          fromId: testTask.meta.id,
          toId: testTextEntry.meta.id,
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
          collapsed: collapsed,
        );

        late StateSetter setOuter;
        var link = linkWith(collapsed: true);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testTextEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testTextEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              child: StatefulBuilder(
                builder: (context, setState) {
                  setOuter = setState;
                  return EntryDetailsContent(
                    testTextEntry.meta.id,
                    linkedFrom: testTask,
                    link: link,
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();
        expect(sizeFactor(tester), 0.0);

        // Tap to expand → optimistic override flips open while `link` still
        // reads collapsed.
        await tester.tap(find.byIcon(LottiIcons.expand));
        await tester.pump();
        await tester.pump(AppTheme.collapseAnimationDuration);
        expect(sizeFactor(tester), 1.0);

        // The persisted value catches up (parent pushes collapsed:false). The
        // now-redundant override is reconciled away in didUpdateWidget.
        setOuter(() => link = linkWith(collapsed: false));
        await tester.pump();
        await tester.pump(AppTheme.collapseAnimationDuration);
        expect(sizeFactor(tester), 1.0);

        // A later external re-collapse must be honored: had the override stuck,
        // the card would stay stranded open and this would fail.
        setOuter(() => link = linkWith(collapsed: true));
        await tester.pump();
        await tester.pump(AppTheme.collapseAnimationDuration);
        expect(sizeFactor(tester), 0.0);

        await tester.pumpAndSettle();
      },
    );
  });

  group('EntryDetailsWidget Collapsible Tests', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    late JournalDb mockJournalDb;

    setUpAll(() {
      setFakeDocumentsPath();
      registerFallbackValue((EntryLink stored) => stored);
      registerFallbackValue(
        EntryLink.basic(
          id: 'fallback',
          fromId: 'from',
          toId: 'to',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        ),
      );
    });

    setUp(() async {
      final mocks = await _registerEntryDetailsMocks();
      mockJournalDb = mocks.journalDb;
    });

    tearDown(tearDownTestGetIt);

    group('non-collapsible entries', () {
      testWidgets('text entry without link is NOT collapsible', (tester) async {
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
              ),
            ),
          ),
        );
        await tester.pump();

        // No collapse arrow should be shown for text entries
        expect(find.byIcon(LottiIcons.expand), findsNothing);
      });

      testWidgets('image entry without linkedFrom is NOT collapsible', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                // No linkedFrom = not in linked context
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byIcon(LottiIcons.expand), findsNothing);
      });
    });

    group('collapsible image entry', () {
      final testLink = EntryLink.basic(
        id: 'link-1',
        fromId: testTask.meta.id,
        toId: testImageEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      );

      testWidgets('shows collapse arrow for image in linked context', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLink,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byIcon(LottiIcons.expand), findsOneWidget);
      });

      testWidgets('shows SizeTransition for collapsible entry', (tester) async {
        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLink,
              ),
            ),
          ),
        );
        await tester.pump();

        // Two now, mirroring audio: the collapsed thumbnail preview and the
        // full body, animating as inverses of each other.
        expect(find.byType(SizeTransition), findsNWidgets(2));
      });

      testWidgets(
        'does NOT show collapsible AnimatedSize for non-collapsible',
        (tester) async {
          when(
            () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
          ).thenAnswer((_) async => testTextEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: getItServiceOverrides(),
                child: EntryDetailsWidget(
                  itemId: testTextEntry.meta.id,
                  showAiEntry: false,
                ),
              ),
            ),
          );
          await tester.pump();

          // Non-collapsible entries don't use AnimatedSize for collapse
          expect(find.byIcon(LottiIcons.expand), findsNothing);
        },
      );

      testWidgets('SizeTransition is fully expanded when not collapsed', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLink, // collapsed is null (expanded)
              ),
            ),
          ),
        );
        await tester.pump();

        // The body's transition, not the collapsed preview's — the two run as
        // inverses, so "the" SizeTransition is now ambiguous.
        final sizeTransition = tester.widget<SizeTransition>(
          find.ancestor(
            of: find.byType(EntryImageWidget),
            matching: find.byType(SizeTransition),
          ),
        );
        expect(sizeTransition.sizeFactor.value, 1.0);
      });

      testWidgets('SizeTransition is fully collapsed when collapsed', (
        tester,
      ) async {
        final collapsedLink = testLink.copyWith(collapsed: true);

        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: collapsedLink,
              ),
            ),
          ),
        );
        await tester.pump();

        // The body's transition; the preview's runs at 1.0 as its inverse.
        final sizeTransition = tester.widget<SizeTransition>(
          find.ancestor(
            of: find.byType(EntryImageWidget),
            matching: find.byType(SizeTransition),
          ),
        );
        expect(sizeTransition.sizeFactor.value, 0.0);
      });
    });

    group('collapsible audio entry', () {
      final testAudioLink = EntryLink.basic(
        id: 'link-audio',
        fromId: testTask.meta.id,
        toId: testAudioEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      );

      testWidgets('shows collapse arrow for audio in linked context', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
        ).thenAnswer((_) async => testAudioEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testAudioLink,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);

        expect(find.byIcon(LottiIcons.expand), findsOneWidget);
      });

      testWidgets(
        'audio entry with no explicit collapse choice defaults to the '
        'compressed one-line view',
        (tester) async {
          // `collapsed` is null on the link — no user choice yet. Audio (and
          // only audio) reads that as collapsed, with a one-line preview of
          // the transcribed content under the header.
          when(
            () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
          ).thenAnswer((_) async => testAudioEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: getItServiceOverrides(),
                child: EntryDetailsWidget(
                  itemId: testAudioEntry.meta.id,
                  showAiEntry: false,
                  linkedFrom: testTask,
                  link: testAudioLink,
                ),
              ),
            ),
          );

          await tester.pump();
          await tester.pump(AppTheme.chevronRotationDuration);

          // The full body is shut...
          final bodyTransition = tester.widget<SizeTransition>(
            find.ancestor(
              of: find.byType(AudioPlayerWidget),
              matching: find.byType(SizeTransition),
            ),
          );
          expect(bodyTransition.sizeFactor.value, 0.0);
          // ...and the one-line preview of the entry's content is open.
          final oneLiner = find.text('test image entry text');
          final previewTransition = tester.widget<SizeTransition>(
            find.ancestor(
              of: oneLiner,
              matching: find.byType(SizeTransition),
            ),
          );
          expect(previewTransition.sizeFactor.value, 1.0);

          // Tapping the preview expands the entry in place.
          await tester.tap(oneLiner);
          await tester.pump();
          await tester.pump(AppTheme.collapseAnimationDuration);
          expect(
            tester
                .widget<SizeTransition>(
                  find.ancestor(
                    of: find.byType(AudioPlayerWidget),
                    matching: find.byType(SizeTransition),
                  ),
                )
                .sizeFactor
                .value,
            1.0,
          );
        },
      );

      testWidgets('audio entry collapses with collapsed link', (tester) async {
        final collapsedLink = testAudioLink.copyWith(collapsed: true);

        when(
          () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
        ).thenAnswer((_) async => testAudioEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: collapsedLink,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);

        // Two SizeTransitions now: the collapsed one-line preview (open) and
        // the full body (shut). The body is the one holding the player.
        final sizeTransition = tester.widget<SizeTransition>(
          find.ancestor(
            of: find.byType(AudioPlayerWidget),
            matching: find.byType(SizeTransition),
          ),
        );
        expect(sizeTransition.sizeFactor.value, 0.0);
      });
    });

    group('collapsible text entry', () {
      final textLink = EntryLink.basic(
        id: 'link-text',
        fromId: testTask.meta.id,
        toId: testTextEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      );

      testWidgets('text entry in linked context IS collapsible', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: textLink,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byIcon(LottiIcons.expand), findsOneWidget);
      });

      testWidgets('shows SizeTransition for collapsible text entry', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: textLink,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(SizeTransition), findsOneWidget);
      });

      testWidgets('SizeTransition is fully expanded when not collapsed', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: textLink,
              ),
            ),
          ),
        );
        await tester.pump();

        final sizeTransition = tester.widget<SizeTransition>(
          find.byType(SizeTransition),
        );
        expect(sizeTransition.sizeFactor.value, 1.0);
      });

      testWidgets('SizeTransition is fully collapsed when collapsed', (
        tester,
      ) async {
        final collapsedLink = textLink.copyWith(collapsed: true);

        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: collapsedLink,
              ),
            ),
          ),
        );
        await tester.pump();

        final sizeTransition = tester.widget<SizeTransition>(
          find.byType(SizeTransition),
        );
        expect(sizeTransition.sizeFactor.value, 0.0);
      });

      testWidgets('tapping chevron sets collapsed true on the stored link', (
        tester,
      ) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: textLink,
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.byIcon(LottiIcons.expand));
        await tester.pump();

        _expectCollapseChange(mockJournalRepository, textLink, collapsed: true);

        await tester.pumpAndSettle();
      });
    });

    group('expanded content structure', () {
      final testLinkStruct = EntryLink.basic(
        id: 'link-struct',
        fromId: testTask.meta.id,
        toId: testImageEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      );

      testWidgets('expanded image entry shows EntryImageWidget', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLinkStruct,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(EntryImageWidget), findsOneWidget);
      });

      testWidgets('expanded image entry shows date under image', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLinkStruct,
              ),
            ),
          ),
        );
        await tester.pump();

        // EntryDatetimeWidget should appear in expanded content
        expect(find.byType(EntryDatetimeWidget), findsAtLeastNWidgets(1));
      });

      testWidgets('collapsed image entry hides image content', (tester) async {
        final collapsedLink = testLinkStruct.copyWith(collapsed: true);

        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: collapsedLink,
              ),
            ),
          ),
        );
        await tester.pump();

        final sizeTransition = tester.widget<SizeTransition>(
          find.ancestor(
            of: find.byType(EntryImageWidget),
            matching: find.byType(SizeTransition),
          ),
        );
        expect(sizeTransition.sizeFactor.value, 0.0);
      });
    });

    group('expanded audio content structure', () {
      final testAudioLinkStruct = EntryLink.basic(
        id: 'link-audio-struct',
        fromId: testTask.meta.id,
        toId: testAudioEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      );

      testWidgets('expanded audio entry shows AudioPlayerWidget', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
        ).thenAnswer((_) async => testAudioEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testAudioLinkStruct,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);

        expect(find.byType(AudioPlayerWidget), findsOneWidget);
      });

      testWidgets('expanded audio entry shows date under player', (
        tester,
      ) async {
        when(
          () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
        ).thenAnswer((_) async => testAudioEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testAudioLinkStruct,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);

        expect(find.byType(EntryDatetimeWidget), findsAtLeastNWidgets(1));
      });

      testWidgets('collapsed audio entry hides player content', (tester) async {
        final collapsedLink = testAudioLinkStruct.copyWith(collapsed: true);

        when(
          () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
        ).thenAnswer((_) async => testAudioEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: collapsedLink,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);

        // Two SizeTransitions now: the collapsed one-line preview (open) and
        // the full body (shut). The body is the one holding the player.
        final sizeTransition = tester.widget<SizeTransition>(
          find.ancestor(
            of: find.byType(AudioPlayerWidget),
            matching: find.byType(SizeTransition),
          ),
        );
        expect(sizeTransition.sizeFactor.value, 0.0);
      });

      testWidgets('a recording on its own page asks about the words it may '
          'have misheard', (tester) async {
        final asked = correctedRecording(id: testAudioEntry.meta.id);
        when(
          () => mockJournalDb.journalEntityById(asked.meta.id),
        ).thenAnswer((_) async => asked);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: asked.meta.id,
                showAiEntry: false,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Opus 5.6 → Opus 4.5'), findsOneWidget);
      });

      for (final collapsed in [true, false]) {
        testWidgets('a ${collapsed ? 'collapsed' : 'open'} recording asks '
            'about the words it may have misheard', (tester) async {
          final asked = correctedRecording(id: testAudioEntry.meta.id);
          when(
            () => mockJournalDb.journalEntityById(asked.meta.id),
          ).thenAnswer((_) async => asked);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: getItServiceOverrides(),
                child: EntryDetailsWidget(
                  itemId: asked.meta.id,
                  showAiEntry: false,
                  linkedFrom: testTask,
                  link: testAudioLinkStruct.copyWith(collapsed: collapsed),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(AppTheme.chevronRotationDuration);

          // Outside the fold, so nothing hides that an answer is awaited.
          final row = find.text('Opus 5.6 → Opus 4.5');
          expect(row, findsOneWidget);
          expect(
            find.ancestor(of: row, matching: find.byType(SizeTransition)),
            findsNothing,
          );
        });
      }
    });

    group('task audio timeline', () {
      final collapsedAudioLink = EntryLink.basic(
        id: 'link-audio-oneliner',
        fromId: testTask.meta.id,
        toId: testAudioEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      ).copyWith(collapsed: true);

      AiResponseEntry summaryEntry({
        required String id,
        required String oneLiner,
        required DateTime dateFrom,
        AiResponseType type = AiResponseType.audioSummary,
      }) => AiResponseEntry(
        meta: Metadata(
          id: id,
          createdAt: dateFrom,
          dateFrom: dateFrom,
          dateTo: dateFrom,
          updatedAt: dateFrom,
        ),
        data: AiResponseData(
          model: 'test-model',
          systemMessage: '',
          prompt: '',
          thoughts: '',
          response: 'full markdown body',
          oneLiner: oneLiner,
          tldr: 'the short version',
          type: type,
        ),
      );

      Future<void> pumpAudio(
        WidgetTester tester,
        List<AiResponseEntry> responses, {
        bool collapsed = true,
        JournalAudio? recording,
      }) async {
        final mockJournalRepository = MockJournalRepository();
        final audio = recording ?? testAudioEntry;
        when(
          () => mockJournalRepository.getParentTaskIds(any()),
        ).thenAnswer((_) async => {});
        when(
          () => mockJournalRepository.getLinksFromId(testAudioEntry.meta.id),
        ).thenAnswer((_) async => <EntryLink>[]);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            SingleChildScrollView(
              child: EntryDetailsWidget(
                itemId: audio.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: collapsedAudioLink.copyWith(collapsed: collapsed),
              ),
            ),
            overrides: [
              entryControllerProvider(audio.id).overrideWith(
                () => _ControllableEntryController(audio),
              ),
              journalRepositoryProvider.overrideWithValue(
                mockJournalRepository,
              ),
              linkedAiResponsesControllerProvider(audio.id).overrideWith(
                () => _FakeLinkedAiResponsesController(audio.id, responses),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
      }

      testWidgets('a long recording folds to six lines and opens the full '
          'editor in one tap', (tester) async {
        final words = List.generate(9, (i) => 'Meeting note $i').join('\n');
        await pumpAudio(
          tester,
          const [],
          collapsed: false,
          recording: testAudioEntry.copyWith(
            entryText: EntryText(plainText: words),
          ),
        );
        final preview = find.text(words);
        expect(tester.widget<Text>(preview).maxLines, 6);
        expect(tester.widget<Text>(preview).overflow, TextOverflow.ellipsis);
        expect(find.byType(QuillEditor), findsNothing);

        await tester.tap(find.text('Show more'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<QuillEditor>(find.byType(QuillEditor))
              .controller
              .document
              .toPlainText()
              .trim(),
          words,
        );
        await tester.tap(find.text('Show less'));
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(preview).maxLines, 6);
      });

      testWidgets(
        'a restored draft stays editable while the saved transcript is long',
        (tester) async {
          await pumpAudio(
            tester,
            const [],
            collapsed: false,
            recording: testAudioEntry.copyWith(
              entryText: EntryText(
                plainText: List.filled(8, 'Meeting notes').join('\n'),
              ),
            ),
          );
          final controller =
              ProviderScope.containerOf(
                  tester.element(find.byType(EntryDetailsContent)),
                ).read(entryControllerProvider(testAudioEntry.id).notifier)
                ..setDirty(value: true, requestFocus: false);
          await tester.pumpAndSettle();
          expect(find.text('Show more'), findsNothing);
          expect(
            tester.widget<QuillEditor>(find.byType(QuillEditor)).controller,
            same(controller.controller),
          );
        },
      );

      testWidgets('a short recording keeps its editor without a toggle', (
        tester,
      ) async {
        await pumpAudio(tester, const [], collapsed: false);
        expect(find.text('Show more'), findsNothing);
        expect(
          tester
              .widget<QuillEditor>(find.byType(QuillEditor))
              .controller
              .document
              .toPlainText()
              .trim(),
          testAudioEntry.entryText!.plainText,
        );
      });

      testWidgets('only the newest one-liner is visible while closed', (
        tester,
      ) async {
        await pumpAudio(tester, [
          for (final n in [2, 1])
            summaryEntry(
              id: 's$n',
              oneLiner: 'Decision $n',
              dateFrom: DateTime(2024, n),
            ),
          _aiResponseEntry(id: 'p', type: AiResponseType.promptGeneration),
        ]);
        expect(find.text('Decision 2').hitTestable(), findsOneWidget);
        expect(find.text('Decision 1').hitTestable(), findsNothing);
        expect(find.byType(AudioPlayerWidget).hitTestable(), findsNothing);
        expect(find.byType(QuillEditor).hitTestable(), findsNothing);
        expect(find.byType(AgentMarkdownView).hitTestable(), findsNothing);
        expect(find.byKey(const Key('p')).hitTestable(), findsNothing);
      });

      testWidgets('a short legacy summary opens from its job name', (
        tester,
      ) async {
        final legacy = _testLinkedAiResponse.copyWith(
          data: _testLinkedAiResponse.data.copyWith(
            type: AiResponseType.audioSummary,
          ),
        );
        await pumpAudio(tester, [legacy], collapsed: false);
        expect(find.byType(AgentMarkdownView), findsNothing);
        await tester.tap(find.text('Summary'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<AgentMarkdownView>(find.byType(AgentMarkdownView)).text,
          legacy.data.response,
        );
      });

      testWidgets('summaries and coding prompts open independently', (
        tester,
      ) async {
        await pumpAudio(tester, [
          for (final n in [1, 2]) ...[
            summaryEntry(
              id: 's$n',
              oneLiner: 'Decision $n',
              dateFrom: DateTime(2024, n),
            ),
            _aiResponseEntry(id: 'p$n', type: AiResponseType.promptGeneration),
          ],
        ], collapsed: false);
        Finder inside(String id, Finder child) => find.descendant(
          of: find.byKey(Key(id)),
          matching: child,
        );
        Future<void> tap(Finder control) async {
          await tester.ensureVisible(control);
          await tester.tap(control);
          await tester.pumpAndSettle();
        }

        expect(find.byType(AgentMarkdownView), findsNothing);
        for (final n in [1, 2]) {
          expect(
            tester
                .widget<Text>(inside('s$n', find.text('Decision $n')))
                .maxLines,
            1,
          );
          expect(
            tester
                .widget<Text>(inside('p$n', find.text('Fix the gap')))
                .maxLines,
            1,
          );
        }
        // The copy action must not make a prompt taller than its summary
        // neighbour. Both rows grow with the text, with one small gap.
        final summary = inside('s1', find.byType(CompactAiResponseRow));
        final prompt = inside('p1', find.byType(CompactAiResponseRow));
        final spacing = tester.element(summary).designTokens.spacing;
        final line = tester.getSize(inside('s1', find.text('Decision 1')));
        final rowHeight = line.height + 2 * spacing.step3;
        expect(tester.getSize(summary).height, rowHeight);
        expect(tester.getSize(prompt).height, rowHeight);
        expect(
          tester.getTopLeft(prompt).dy - tester.getBottomLeft(summary).dy,
          spacing.step2,
        );

        await tap(inside('s2', find.text('Decision 2')));
        expect(
          tester
              .widget<AgentMarkdownView>(
                inside('s2', find.byType(AgentMarkdownView)),
              )
              .text,
          'full markdown body',
        );
        expect(inside('s1', find.byType(AgentMarkdownView)), findsNothing);
        await tap(inside('p1', find.byIcon(LottiIcons.expand)));
        expect(
          tester
              .widgetList<AgentMarkdownView>(
                inside('p1', find.byType(AgentMarkdownView)),
              )
              .map((view) => view.text),
          contains('Do the work'),
        );
        expect(inside('p2', find.byType(AgentMarkdownView)), findsNothing);
        await tap(inside('s2', find.byKey(AiResponseCard.collapseToggleKey)));
        expect(inside('s2', find.byType(AgentMarkdownView)), findsNothing);
        expect(
          tester
              .widgetList<AgentMarkdownView>(
                inside('p1', find.byType(AgentMarkdownView)),
              )
              .map((view) => view.text),
          contains('Do the work'),
        );
        await tap(inside('p1', find.byIcon(LottiIcons.expand)));
        expect(find.byType(AgentMarkdownView), findsNothing);
      });

      testWidgets(
        'falls back to the transcript preview when no summary exists — a '
        'recording that was never summarized still needs a label',
        (tester) async {
          await pumpAudio(tester, const []);

          final preview = find.text('test image entry text');
          expect(preview, findsOneWidget);
          // What the user said stays in neutral ink, with no agent mark.
          final tokens = tester.element(preview).designTokens;
          expect(
            tester.widget<Text>(preview).style?.color,
            tokens.colors.text.mediumEmphasis,
          );
          expect(find.byIcon(LottiIcons.magic), findsNothing);
        },
      );

      testWidgets(
        "prefers the summary's one-liner over the transcript preview",
        (tester) async {
          await pumpAudio(tester, [
            summaryEntry(
              id: 'summary-1',
              oneLiner: 'Agreed to ship the export flow behind a flag.',
              dateFrom: DateTime(2024, 5),
            ),
          ]);

          final line = find
              .text(
                'Agreed to ship the export flow behind a flag.',
              )
              .hitTestable();
          expect(line, findsOneWidget);
          expect(find.text('test image entry text'), findsNothing);

          // Two voices: the model's words read in the agent's violet behind
          // its sparkle, so they cannot pass for the user's own note.
          final accent = tester.element(line).designTokens.colors.aiCard.accent;
          expect(tester.widget<Text>(line).style?.color, accent);
          final sparkle = find.byIcon(LottiIcons.magic).hitTestable();
          expect(sparkle, findsOneWidget);
          expect(tester.widget<Icon>(sparkle).color, accent);
          expect(
            tester.getCenter(sparkle).dx,
            lessThan(tester.getTopLeft(line).dx),
          );
        },
      );

      testWidgets(
        'a summary gets several lines while collapsed — clamping it to one '
        'left a phone showing the first clause and an ellipsis, which is the '
        'opposite of what summarizing an hour of notes is for',
        (tester) async {
          // Narrow, so a real summary genuinely needs to wrap. Not phone
          // width to the pixel: this harness's header row overflows below
          // ~450 for reasons that have nothing to do with the summary.
          await tester.binding.setSurfaceSize(const Size(460, 844));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          const summary =
              'The team agreed to ship the export flow behind a flag, '
              'moved the migration to next sprint, and asked design for a '
              'second pass on the empty state before the review on Friday.';
          await pumpAudio(tester, [
            summaryEntry(
              id: 'summary-multiline',
              oneLiner: summary,
              dateFrom: DateTime(2024, 5),
            ),
          ]);

          final rendered = tester.widget<Text>(
            find.text(summary).hitTestable(),
          );
          expect(rendered.maxLines, 5);
          expect(rendered.overflow, TextOverflow.ellipsis);
          // Not just the property: the collapsed card actually gives the
          // summary the height to use those lines.
          final style = rendered.style!;
          expect(
            tester.getSize(find.text(summary).hitTestable()).height,
            greaterThan(style.fontSize! * 2),
          );
        },
      );

      testWidgets(
        'the raw-transcript fallback stays on one line — it is a preview of '
        'what expanding shows in full, not a condensation of it',
        (tester) async {
          await pumpAudio(tester, const []);

          expect(
            tester.widget<Text>(find.text('test image entry text')).maxLines,
            1,
          );
        },
      );

      testWidgets(
        'shows the newest summary when several exist, so a re-run supersedes '
        'the earlier snapshot without deleting it',
        (tester) async {
          // The controller sorts newest-first; mirror that here rather than
          // relying on list order matching chronology.
          await pumpAudio(tester, [
            summaryEntry(
              id: 'summary-new',
              oneLiner: 'Rollout was pushed to next sprint.',
              dateFrom: DateTime(2024, 6),
            ),
            summaryEntry(
              id: 'summary-old',
              oneLiner: 'Agreed to ship the export flow behind a flag.',
              dateFrom: DateTime(2024, 5),
            ),
          ]);

          expect(
            find.text('Rollout was pushed to next sprint.').hitTestable(),
            findsOneWidget,
          );
          expect(
            find
                .text('Agreed to ship the export flow behind a flag.')
                .hitTestable(),
            findsNothing,
          );
        },
      );

      testWidgets(
        'ignores a non-summary linked response — an image analysis or coding '
        'prompt on the same recording must not become its label',
        (tester) async {
          await pumpAudio(tester, [
            summaryEntry(
              id: 'prompt-1',
              oneLiner: 'Not a summary one-liner.',
              dateFrom: DateTime(2024, 6),
              type: AiResponseType.promptGeneration,
            ),
          ]);

          expect(find.text('Not a summary one-liner.'), findsNothing);
          expect(find.text('test image entry text'), findsOneWidget);
        },
      );

      testWidgets(
        'falls back when a summary carries no one-liner, as one synced from a '
        'client that predates the tiers would not',
        (tester) async {
          await pumpAudio(tester, [
            AiResponseEntry(
              meta: Metadata(
                id: 'summary-untiered',
                createdAt: DateTime(2024, 6),
                dateFrom: DateTime(2024, 6),
                dateTo: DateTime(2024, 6),
                updatedAt: DateTime(2024, 6),
              ),
              data: const AiResponseData(
                model: 'test-model',
                systemMessage: '',
                prompt: '',
                thoughts: '',
                response: 'full markdown body',
                type: AiResponseType.audioSummary,
              ),
            ),
          ]);

          expect(find.text('test image entry text'), findsOneWidget);
        },
      );
    });

    group('collapsed image preview', () {
      final collapsedImageLink = EntryLink.basic(
        id: 'link-image-preview',
        fromId: testTask.meta.id,
        toId: testImageEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      ).copyWith(collapsed: true);

      AiResponseEntry analysisEntry({
        required String id,
        required DateTime dateFrom,
        String? oneLiner,
        AiResponseType type = AiResponseType.imageAnalysis,
      }) => AiResponseEntry(
        meta: Metadata(
          id: id,
          createdAt: dateFrom,
          dateFrom: dateFrom,
          dateTo: dateFrom,
          updatedAt: dateFrom,
        ),
        data: AiResponseData(
          model: 'test-model',
          systemMessage: '',
          prompt: '',
          thoughts: '',
          response: 'full analysis body',
          oneLiner: oneLiner,
          tldr: 'the short version',
          type: type,
        ),
      );

      Future<void> pumpCollapsedImage(
        WidgetTester tester,
        List<AiResponseEntry> responses, {
        List<Override> extraOverrides = const [],
      }) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.getLinksFromId(testImageEntry.meta.id),
        ).thenAnswer((_) async => <EntryLink>[]);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(
                  testImageEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testImageEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
                linkedAiResponsesControllerProvider(
                  testImageEntry.meta.id,
                ).overrideWith(
                  () => _FakeLinkedAiResponsesController(
                    testImageEntry.meta.id,
                    responses,
                  ),
                ),
                ...extraOverrides,
              ]),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: collapsedImageLink,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);
      }

      // A description is a model's words about a picture of someone the
      // user knows, and it used to render in the same ink as their own
      // caption — nothing said a model had written it, or which one.
      // The expanded card has always carried AiAttributionSummary for a
      // JournalImage; the collapsed row did not, so a model's description
      // sat in exactly the ink the user's own caption uses. It is the same
      // pill, not a second way of saying the same thing.
      AiAttributionDetails describedByModel() {
        final attribution = makeAiWorkAttribution();
        return AiAttributionDetails(
          attribution: attribution,
          interactions: [
            makeConsumptionEvent(
              attributionId: attribution.id,
              providerModelId: 'gpt-5',
              credits: 0.25,
              costCreditsDecimal: '0.25',
            ),
          ],
        );
      }

      List<Override> attribution(AiAttributionDetails? details) =>
          withServiceOverrides([
            aiAttributionForArtifactProvider.overrideWith(
              (ref, artifact) async => details,
            ),
            aiAttributionDetailsProvider.overrideWith(
              (ref, id) async => details,
            ),
          ]);

      testWidgets('a photo the AI worked on carries the attribution caption', (
        tester,
      ) async {
        await pumpCollapsedImage(
          tester,
          [
            analysisEntry(
              id: 'analysis-1',
              dateFrom: DateTime(2024, 6),
              oneLiner: 'Two penguins on the ice.',
            ),
          ],
          extraOverrides: attribution(describedByModel()),
        );
        await tester.pump();

        final pill = find.byKey(
          const ValueKey('image-analysis-attribution'),
        );
        expect(pill, findsOneWidget);
        // The model that wrote it, named from the consumption record rather
        // than guessed from the response's wire id — and its cost, which no
        // surface showed for an automatic description before.
        expect(
          find.descendant(of: pill, matching: find.textContaining('gpt-5')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: pill, matching: find.textContaining('€0.25')),
          findsOneWidget,
        );
      });

      testWidgets('an expanded photo with no attribution leaves no hole where '
          'the caption would be', (tester) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.getLinksFromId(testImageEntry.meta.id),
        ).thenAnswer((_) async => <EntryLink>[]);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: [
                entryControllerProvider(
                  testImageEntry.meta.id,
                ).overrideWith(() => _FakeEntryController(testImageEntry)),
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
                linkedAiResponsesControllerProvider(
                  testImageEntry.meta.id,
                ).overrideWith(
                  () => _FakeLinkedAiResponsesController(
                    testImageEntry.meta.id,
                    [
                      analysisEntry(
                        id: 'analysis-1',
                        dateFrom: DateTime(2024, 6),
                      ),
                    ],
                  ),
                ),
                ...attribution(null),
              ],
              child: SingleChildScrollView(
                child: EntryDetailsWidget(
                  itemId: testImageEntry.meta.id,
                  showAiEntry: false,
                  linkedFrom: testTask,
                  link: collapsedImageLink.copyWith(collapsed: false),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);

        // The photo's own caption renders nothing, and takes no rhythm step
        // with it: the analysis follows the note directly, behind the one
        // gap the nested responses bring themselves.
        final caption = find.byWidgetPredicate(
          (widget) =>
              widget is AiAttributionSummary &&
              widget.key == null &&
              widget.artifact.type == AiArtifactType.journalImage,
        );
        expect(tester.getSize(caption).height, 0);
        expect(
          tester.getTopLeft(find.byType(NestedAiResponsesWidget)).dy,
          tester.getBottomLeft(find.byType(EditorWidget)).dy,
        );
      });

      testWidgets('a photo with no AI work behind it shows no attribution', (
        tester,
      ) async {
        await pumpCollapsedImage(
          tester,
          const [],
          extraOverrides: attribution(null),
        );
        await tester.pump();

        final caption = find.byKey(
          const ValueKey('image-analysis-attribution'),
        );
        expect(
          find.descendant(of: caption, matching: find.byType(Text)),
          findsNothing,
        );
      });

      testWidgets(
        'shows a thumbnail while collapsed — an image collapsed to text alone '
        'would be harder to place than the card it replaced',
        (tester) async {
          await pumpCollapsedImage(tester, const []);

          expect(find.byType(CardImageWidget), findsOneWidget);
        },
      );

      testWidgets("prefers the newest analysis's one-liner as the label", (
        tester,
      ) async {
        await pumpCollapsedImage(tester, [
          analysisEntry(
            id: 'analysis-new',
            dateFrom: DateTime(2024, 6),
            oneLiner: 'Dashboard shows the error rate flat at 0.2%.',
          ),
          analysisEntry(
            id: 'analysis-old',
            dateFrom: DateTime(2024, 5),
            oneLiner: 'An older reading of the same screenshot.',
          ),
        ]);

        expect(
          find.text('Dashboard shows the error rate flat at 0.2%.'),
          findsOneWidget,
        );
        expect(
          find.text('An older reading of the same screenshot.'),
          findsNothing,
        );
      });

      testWidgets(
        "falls back to the image's own text when no analysis carries a "
        'one-liner — the legacy path appends its analysis there',
        (tester) async {
          await pumpCollapsedImage(tester, [
            analysisEntry(id: 'analysis-untiered', dateFrom: DateTime(2024, 6)),
          ]);

          // testImageEntry's entryText.
          expect(find.text('test image entry text'), findsOneWidget);
        },
      );

      testWidgets(
        'ignores a non-analysis response — an audio summary or coding prompt '
        'linked to the same image must not become its label',
        (tester) async {
          await pumpCollapsedImage(tester, [
            analysisEntry(
              id: 'summary-1',
              dateFrom: DateTime(2024, 6),
              oneLiner: 'Not an image analysis one-liner.',
              type: AiResponseType.audioSummary,
            ),
          ]);

          expect(
            find.text('Not an image analysis one-liner.'),
            findsNothing,
          );
          expect(find.text('test image entry text'), findsOneWidget);
        },
      );

      testWidgets(
        'tapping the collapsed row expands the card, same as the chevron — '
        'the whole row is the target, not just the chevron in the header',
        (tester) async {
          final mockJournalRepository = MockJournalRepository();
          when(
            () => mockJournalRepository.getLinksFromId(testImageEntry.meta.id),
          ).thenAnswer((_) async => <EntryLink>[]);
          when(
            () => mockJournalRepository.changeLink(any(), any()),
          ).thenAnswer((_) async => true);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: withServiceOverrides([
                  entryControllerProvider(
                    testImageEntry.meta.id,
                  ).overrideWith(() => _FakeEntryController(testImageEntry)),
                  journalRepositoryProvider.overrideWithValue(
                    mockJournalRepository,
                  ),
                  linkedAiResponsesControllerProvider(
                    testImageEntry.meta.id,
                  ).overrideWith(
                    () => _FakeLinkedAiResponsesController(
                      testImageEntry.meta.id,
                      const [],
                    ),
                  ),
                ]),
                child: EntryDetailsContent(
                  testImageEntry.meta.id,
                  linkedFrom: testTask,
                  link: collapsedImageLink,
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(AppTheme.chevronRotationDuration);

          await tester.tap(find.byType(CardImageWidget));
          await tester.pump();
          // Expanding schedules a delayed reveal-into-viewport check; pump
          // past it so no timer outlives the tree.
          await tester.pump(AppTheme.collapseAnimationDuration);

          _expectCollapseChange(
            mockJournalRepository,
            collapsedImageLink,
            collapsed: false,
          );
        },
      );

      testWidgets(
        'still shows the thumbnail when there is no text at all to label it',
        (tester) async {
          final untitled = testImageEntry.copyWith(entryText: null);
          final mockJournalRepository = MockJournalRepository();
          when(
            () => mockJournalRepository.getLinksFromId(untitled.meta.id),
          ).thenAnswer((_) async => <EntryLink>[]);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: withServiceOverrides([
                  entryControllerProvider(
                    untitled.meta.id,
                  ).overrideWith(() => _FakeEntryController(untitled)),
                  journalRepositoryProvider.overrideWithValue(
                    mockJournalRepository,
                  ),
                  linkedAiResponsesControllerProvider(
                    untitled.meta.id,
                  ).overrideWith(
                    () => _FakeLinkedAiResponsesController(
                      untitled.meta.id,
                      const [],
                    ),
                  ),
                ]),
                child: EntryDetailsWidget(
                  itemId: untitled.meta.id,
                  showAiEntry: false,
                  linkedFrom: testTask,
                  link: collapsedImageLink,
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(AppTheme.chevronRotationDuration);

          expect(find.byType(CardImageWidget), findsOneWidget);
        },
      );
    });

    group('collapse state from link', () {
      testWidgets('link with collapsed=null renders as expanded', (
        tester,
      ) async {
        final nullCollapsedLink = EntryLink.basic(
          id: 'link-null',
          fromId: testTask.meta.id,
          toId: testImageEntry.meta.id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
          // collapsed not set -> null
        );

        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: nullCollapsedLink,
              ),
            ),
          ),
        );
        await tester.pump();

        final sizeTransition = tester.widget<SizeTransition>(
          find.ancestor(
            of: find.byType(EntryImageWidget),
            matching: find.byType(SizeTransition),
          ),
        );
        expect(sizeTransition.sizeFactor.value, 1.0);
      });

      testWidgets('link with collapsed=false renders as expanded', (
        tester,
      ) async {
        final falseCollapsedLink = EntryLink.basic(
          id: 'link-false',
          fromId: testTask.meta.id,
          toId: testImageEntry.meta.id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
          collapsed: false,
        );

        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: falseCollapsedLink,
              ),
            ),
          ),
        );
        await tester.pump();

        final sizeTransition = tester.widget<SizeTransition>(
          find.ancestor(
            of: find.byType(EntryImageWidget),
            matching: find.byType(SizeTransition),
          ),
        );
        expect(sizeTransition.sizeFactor.value, 1.0);
      });
    });

    group('parameter defaults', () {
      test('EntryDetailsWidget link defaults to null', () {
        const widget = EntryDetailsWidget(
          itemId: 'test-id',
          showAiEntry: false,
        );

        expect(widget.link, isNull);
        expect(widget.linkedFrom, isNull);
      });
    });

    group('onToggleCollapse callback', () {
      testWidgets('collapsible image entry passes onToggleCollapse to header', (
        tester,
      ) async {
        final testLinkToggle = EntryLink.basic(
          id: 'link-toggle',
          fromId: testTask.meta.id,
          toId: testImageEntry.meta.id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        );

        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLinkToggle,
              ),
            ),
          ),
        );
        await tester.pump();

        // The collapse arrow should be present (isCollapsible = true)
        expect(find.byIcon(LottiIcons.expand), findsOneWidget);

        // The EntryDetailHeader widget should be rendered with collapse props
        final header = tester.widget<EntryDetailHeader>(
          find.byType(EntryDetailHeader),
        );
        expect(header.isCollapsible, isTrue);
        expect(header.isCollapsed, isFalse);
        expect(header.onToggleCollapse, isNotNull);
      });

      testWidgets('tapping chevron sets collapsed true on the stored link', (
        tester,
      ) async {
        final mockJournalRepository = MockJournalRepository();
        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenAnswer((_) async => true);

        final testLinkTapCollapse = EntryLink.basic(
          id: 'link-tap-collapse',
          fromId: testTask.meta.id,
          toId: testImageEntry.meta.id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        );

        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLinkTapCollapse,
              ),
            ),
          ),
        );
        await tester.pump();

        // Tap the collapse chevron
        await tester.tap(find.byIcon(LottiIcons.expand));
        await tester.pump();

        // Verify changeLink set collapsed: true
        _expectCollapseChange(
          mockJournalRepository,
          testLinkTapCollapse,
          collapsed: true,
        );

        // Drain the Future.delayed timer from the auto-scroll logic
        await tester.pumpAndSettle();
      });

      testWidgets(
        'tapping chevron on collapsed entry sets collapsed false on the stored link',
        (tester) async {
          final mockJournalRepository = MockJournalRepository();
          when(
            () => mockJournalRepository.changeLink(any(), any()),
          ).thenAnswer((_) async => true);

          final testLinkTapExpand = EntryLink.basic(
            id: 'link-tap-expand',
            fromId: testTask.meta.id,
            toId: testImageEntry.meta.id,
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            vectorClock: null,
            collapsed: true,
          );

          when(
            () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
          ).thenAnswer((_) async => testImageEntry);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ProviderScope(
                overrides: withServiceOverrides([
                  journalRepositoryProvider.overrideWithValue(
                    mockJournalRepository,
                  ),
                ]),
                child: EntryDetailsWidget(
                  itemId: testImageEntry.meta.id,
                  showAiEntry: false,
                  linkedFrom: testTask,
                  link: testLinkTapExpand,
                ),
              ),
            ),
          );
          await tester.pump();

          // Tap the collapse chevron (which should expand)
          await tester.tap(find.byIcon(LottiIcons.expand));
          await tester.pump();

          // Verify changeLink set collapsed: false
          _expectCollapseChange(
            mockJournalRepository,
            testLinkTapExpand,
            collapsed: false,
          );

          // Drain the Future.delayed timer from the auto-scroll logic
          await tester.pumpAndSettle();
        },
      );

      testWidgets('collapsible text entry passes onToggleCollapse to header', (
        tester,
      ) async {
        final textLinkToggle = EntryLink.basic(
          id: 'link-text-toggle',
          fromId: testTask.meta.id,
          toId: testTextEntry.meta.id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        );

        when(
          () => mockJournalDb.journalEntityById(testTextEntry.meta.id),
        ).thenAnswer((_) async => testTextEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testTextEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: textLinkToggle,
              ),
            ),
          ),
        );
        await tester.pump();

        final header = tester.widget<EntryDetailHeader>(
          find.byType(EntryDetailHeader),
        );
        expect(header.isCollapsible, isTrue);
        expect(header.onToggleCollapse, isNotNull);
      });
    });

    group('collapse toggle error handling', () {
      testWidgets('catches exception from changeLink and logs it', (
        tester,
      ) async {
        final mockJournalRepository = MockJournalRepository();
        final mockLoggingService = MockDomainLogger();

        when(
          () => mockJournalRepository.changeLink(any(), any()),
        ).thenThrow(Exception('db write failed'));

        when(
          () => mockLoggingService.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: any<String?>(named: 'subDomain'),
          ),
        ).thenAnswer((_) async {});

        await getIt.unregister<DomainLogger>();
        getIt.registerSingleton<DomainLogger>(mockLoggingService);

        final testLinkError = EntryLink.basic(
          id: 'link-error',
          fromId: testTask.meta.id,
          toId: testImageEntry.meta.id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        );

        when(
          () => mockJournalDb.journalEntityById(testImageEntry.meta.id),
        ).thenAnswer((_) async => testImageEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: withServiceOverrides([
                journalRepositoryProvider.overrideWithValue(
                  mockJournalRepository,
                ),
              ]),
              child: EntryDetailsWidget(
                itemId: testImageEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testLinkError,
              ),
            ),
          ),
        );
        await tester.pump();

        // Tap the collapse chevron — changeLink will throw synchronously,
        // so a single frame is enough for the catch path to run.
        await tester.tap(find.byIcon(LottiIcons.expand));
        await tester.pump();

        // Verify the exception was captured via LoggingService
        verify(
          () => mockLoggingService.error(
            LogDomain.persistence,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'onToggleCollapse',
          ),
        ).called(1);
        // tearDownTestGetIt resets GetIt — no manual unregister needed.
      });
    });

    group('collapsible audio layout', () {
      final testAudioLinkLayout = EntryLink.basic(
        id: 'link-audio-layout',
        fromId: testTask.meta.id,
        toId: testAudioEntry.meta.id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      );

      testWidgets('expanded audio shows date under player', (tester) async {
        when(
          () => mockJournalDb.journalEntityById(testAudioEntry.meta.id),
        ).thenAnswer((_) async => testAudioEntry);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ProviderScope(
              overrides: getItServiceOverrides(),
              child: EntryDetailsWidget(
                itemId: testAudioEntry.meta.id,
                showAiEntry: false,
                linkedFrom: testTask,
                link: testAudioLinkLayout,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(AppTheme.chevronRotationDuration);

        // In collapsible audio layout, both AudioPlayer and date are shown
        expect(find.byType(AudioPlayerWidget), findsOneWidget);
        expect(find.byType(EntryDatetimeWidget), findsAtLeastNWidgets(1));
      });
    });
  });

  group('checklist slots', () {
    setUpAll(setFakeDocumentsPath);
    setUp(_registerEntryDetailsMocks);
    tearDown(tearDownTestGetIt);

    final now = DateTime(2026, 5, 12);
    Metadata meta(String id) => Metadata(
      id: id,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now,
    );

    Future<void> pump(
      WidgetTester tester,
      JournalEntity entry, {
      required JournalDetailSlots slots,
      JournalEntity? linkedFrom,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ProviderScope(
            overrides: withServiceOverrides([
              entryControllerProvider(
                entry.meta.id,
              ).overrideWith(() => _FakeEntryController(entry)),
              resolvedOutgoingLinkedEntriesProvider(
                entry.meta.id,
              ).overrideWithValue(const []),
              journalDetailSlotsProvider.overrideWithValue(slots),
            ]),
            child: EntryDetailsWidget(
              itemId: entry.meta.id,
              showAiEntry: true,
              linkedFrom: linkedFrom,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('a checklist shows the checklist slot for its own task', (
      tester,
    ) async {
      final calls = <({String checklistId, String taskId})>[];
      await pump(
        tester,
        Checklist(
          meta: meta('checklist-1'),
          data: const ChecklistData(
            title: 'Packing',
            linkedChecklistItems: [],
            linkedTasks: ['task-1'],
          ),
        ),
        slots: JournalDetailSlots(
          checklistBody: ({required checklistId, required taskId}) {
            calls.add((checklistId: checklistId, taskId: taskId));
            return const Text('checklist slot');
          },
        ),
      );

      expect(find.text('checklist slot'), findsOneWidget);
      expect(calls.last, (checklistId: 'checklist-1', taskId: 'task-1'));
    });

    testWidgets(
      'a checklist item shows the item slot under the task it is opened from',
      (tester) async {
        final calls = <({String itemId, String checklistId, String taskId})>[];
        await pump(
          tester,
          ChecklistItem(
            meta: meta('item-1'),
            data: const ChecklistItemData(
              title: 'Passport',
              isChecked: false,
              linkedChecklists: ['checklist-1'],
            ),
          ),
          linkedFrom: testTask,
          slots: JournalDetailSlots(
            checklistItemBody:
                ({required itemId, required checklistId, required taskId}) {
                  calls.add((
                    itemId: itemId,
                    checklistId: checklistId,
                    taskId: taskId,
                  ));
                  return const Text('item slot');
                },
          ),
        );

        expect(find.text('item slot'), findsOneWidget);
        expect(calls.last, (
          itemId: 'item-1',
          checklistId: 'checklist-1',
          taskId: testTask.meta.id,
        ));
      },
    );

    testWidgets(
      'a checklist item opened on its own gets its first checklist and no task',
      (tester) async {
        final calls = <({String itemId, String checklistId, String taskId})>[];
        await pump(
          tester,
          ChecklistItem(
            meta: meta('item-2'),
            data: const ChecklistItemData(
              title: 'Tickets',
              isChecked: false,
              linkedChecklists: ['checklist-1', 'checklist-9'],
            ),
          ),
          slots: JournalDetailSlots(
            checklistItemBody:
                ({required itemId, required checklistId, required taskId}) {
                  calls.add((
                    itemId: itemId,
                    checklistId: checklistId,
                    taskId: taskId,
                  ));
                  return const Text('item slot');
                },
          ),
        );

        expect(find.text('item slot'), findsOneWidget);
        expect(calls.last, (
          itemId: 'item-2',
          checklistId: 'checklist-1',
          taskId: '',
        ));
        // The slot is the whole body: no free-text editor beside it.
        expect(find.byType(EditorWidget), findsNothing);
      },
    );

    testWidgets('a checklist renders nothing while its slot is unwired', (
      tester,
    ) async {
      await pump(
        tester,
        Checklist(
          meta: meta('checklist-2'),
          data: const ChecklistData(
            title: 'Unwired',
            linkedChecklistItems: [],
            linkedTasks: ['task-2'],
          ),
        ),
        slots: const JournalDetailSlots(),
      );

      expect(find.text('Unwired'), findsNothing);
    });
  });
}
