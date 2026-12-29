import 'dart:async';
import 'dart:io';

import 'package:flutter_rating/flutter_rating.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/journal_card_wiring.dart';
import 'package:lotti/classes/ai_input.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/journal_card_ports.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/journal_card.dart';
import 'package:lotti/features/journal/ui/widgets/time_span_bar.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/labels/ui/widgets/label_chip.dart';
import 'package:lotti/features/relationships/state/relationships_providers.dart';
import 'package:lotti/features/tasks/state/checklist_completion_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/utils/entry_tools.dart' as entry_tools;
import 'package:lotti/widgets/cards/modern_base_card.dart';
import 'package:lotti/widgets/cards/modern_icon_container.dart';
import 'package:lotti/widgets/tasks/linked_duration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:research_package/model.dart';

import '../../../../../classes/listen_fixtures.dart';
import '../../../../../classes/social_post_fixtures.dart';
import '../../../../../classes/task_document_fixtures.dart';
import '../../../../../helpers/fake_entry_controller.dart';
import '../../../../../helpers/fake_video.dart';
import '../../../../../helpers/task_progress_test_controller.dart';
import '../../../../../mocks/mocks.dart'
    show
        MockEditorStateService,
        MockEntitiesCacheService,
        MockJournalDb,
        MockTimeService,
        MockUpdateNotifications,
        RecordingMockNavService;
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';

/// Fake completion controller bound to the checklist fixture id, so the
/// checklist card can surface its `done/total` progress chip + bar.
class _FakeChecklistCompletion extends ChecklistCompletionController {
  new() : super(const (id: 'test-checklist-id', taskId: null));

  @override
  Future<ChecklistCompletionState> build() async =>
      (completedCount: 2, totalCount: 3);
}

/// Completion controller that never resolves, so the card renders with the
/// completion counts still loading — used to verify the chip + bar are reserved
/// from the entity's item count before the async counts arrive.
class _LoadingChecklistCompletion extends ChecklistCompletionController {
  new() : super(const (id: 'test-checklist-id', taskId: null));

  @override
  Future<ChecklistCompletionState> build() =>
      Completer<ChecklistCompletionState>().future;
}

/// Loads until [_loaded] completes.
class _SlowEntryController extends EntryController {
  new(this._loaded);

  final Future<EntryState?> _loaded;

  @override
  Future<EntryState?> build() => _loaded;
}

void main() {
  late RecordingMockNavService mockNavService;
  late MockEntitiesCacheService mockEntitiesCacheService;
  late MockTimeService mockTimeService;
  late MockJournalDb mockJournalDb;

  setUp(() {
    mockNavService = RecordingMockNavService();
    mockEntitiesCacheService = MockEntitiesCacheService();
    mockTimeService = MockTimeService();

    // ModernJournalCard renders text for image entries (it never reads files
    // off disk), so a plain Directory reference is enough for the defensive
    // getIt<Directory>() registration — no real filesystem call needed.
    final tempDir = Directory(
      p.join(Directory.systemTemp.path, 'journal_card_test'),
    );

    mockJournalDb = MockJournalDb();
    when(
      () => mockJournalDb.getHabitById(any()),
    ).thenAnswer((_) async => habitFlossing);
    when(
      mockJournalDb.getAllMeasurableDataTypes,
    ).thenAnswer((_) async => <MeasurableDataType>[]);

    final mockUpdateNotifications = MockUpdateNotifications();
    when(
      () => mockUpdateNotifications.updateStream,
    ).thenAnswer((_) => const Stream.empty());

    getIt
      ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
      ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
      ..registerSingleton<TimeService>(mockTimeService)
      ..registerSingleton<NavService>(mockNavService)
      ..registerSingleton<Directory>(tempDir)
      ..registerSingleton<EditorStateService>(MockEditorStateService())
      ..registerSingleton<JournalDb>(mockJournalDb);

    when(() => mockTimeService.linkedFrom).thenReturn(null);
    when(mockTimeService.getStream).thenAnswer((_) => Stream.value(null));
    when(
      () => mockEntitiesCacheService.getCategoryById(any()),
    ).thenReturn(
      CategoryDefinition(
        id: 'test-category-id',
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        name: 'Test Category',
        vectorClock: null,
        private: false,
        active: true,
        color: '#FF0000',
      ),
    );
    when(() => mockEntitiesCacheService.getCategoryById(null)).thenReturn(null);
    // Measurement cards resolve their data type via the cache; default to the
    // chocolate type so name + unit render. Individual tests can override.
    when(
      () => mockEntitiesCacheService.getDataTypeById(any()),
    ).thenReturn(measurableChocolate);
  });

  tearDown(() async {
    await getIt.reset();
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  group('ModernJournalCard', () {
    testWidgets('renders journal entry text as the title', (tester) async {
      final testEntry = testTextEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testEntry),
        ),
      );

      // Text entries render their plain text directly as the title (no rich
      // text viewer anymore).
      expect(find.text(testEntry.entryText!.plainText), findsOneWidget);
      // Leading glyph for a plain journal entry.
      expect(find.byIcon(LottiIcons.note), findsOneWidget);
    });

    testWidgets('entry text uses the 14px list row scale, matching the '
        'tasks list rows', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testTextEntry),
        ),
      );

      final text = tester.widget<Text>(
        find.text(testTextEntry.entryText!.plainText),
      );
      final context = tester.element(find.byType(ModernJournalCard));
      final expected =
          context.designTokens.typography.styles.subtitle.subtitle2;
      expect(text.style?.fontSize, expected.fontSize);
      expect(text.style?.fontWeight, expected.fontWeight);
    });

    testWidgets('a goal renders as a flag row titled with the goal', (
      tester,
    ) async {
      final goal = GoalEntry(
        meta: testTextEntry.meta.copyWith(id: 'goal-waddle'),
        data: const GoalData(
          title: 'Waddle to the ice shelf daily',
          statement: 'Keep the colony moving.',
          criteria: GoalCriterion.habit(
            criterionId: 'criterion-waddle',
            habitId: 'habit-waddle',
            targetCount: 5,
            window: GoalWindow.rollingDays(count: 7),
          ),
          specVersion: 1,
          specVersionId: 'agent-1:spec-v1',
        ),
      );

      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: goal)),
      );

      expect(find.text('Waddle to the ice shelf daily'), findsOneWidget);
      expect(find.byIcon(LottiIcons.flag), findsOneWidget);
    });

    testWidgets(
      'a task document renders titled with its name, and a version with its '
      'first line of text, heading marks removed',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: taskDocumentEntry(clock: {'a': 1})),
          ),
        );
        expect(find.text('Client one-pager'), findsOneWidget);
        expect(find.byIcon(LottiIcons.description), findsOneWidget);

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(
              item: taskDocumentVersionEntry(
                markdown: '\n\n## Next steps\n\nShare the rollout plan.',
              ),
            ),
          ),
        );
        expect(find.text('Next steps'), findsOneWidget);
        expect(find.textContaining('##'), findsNothing);
      },
    );

    testWidgets(
      'an imported post is titled with its text, else with its album, else as '
      'a post',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(ModernJournalCard(item: socialPostEntry())),
        );
        expect(find.text('First day on the ice.'), findsOneWidget);
        expect(find.textContaining(' · Facebook'), findsOneWidget);
        expect(find.byIcon(LottiIcons.location), findsNothing);
        expect(find.byIcon(LottiIcons.favorite), findsNothing);

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: socialPostEntry(text: null)),
          ),
        );
        expect(find.text('Social media post'), findsOneWidget);

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(
              item: socialPostEntry(
                text: null,
                data: const SocialPostData(
                  platform: SocialPlatform.facebook,
                  title: 'Ice shelf',
                ),
              ),
            ),
          ),
        );
        expect(find.text('Ice shelf'), findsOneWidget);
        expect(find.text('Social media post'), findsNothing);
      },
    );

    testWidgets('a listen is titled with its song and says who it is by', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: listenEntry(text: 'On the ferry')),
        ),
      );
      expect(find.text('Thin Ice'), findsOneWidget);
      expect(
        find.textContaining(' · The Emperors · Shelf Life'),
        findsOneWidget,
      );
      expect(find.text('On the ferry'), findsOneWidget);
      expect(find.byIcon(LottiIcons.music), findsOneWidget);
    });

    testWidgets('an imported post shows its place, likes and first photo', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(
            item: socialPostEntry(
              data: const SocialPostData(
                platform: SocialPlatform.instagram,
                place: 'Nuuk, Greenland',
                likes: 38,
                mediaIds: ['first', 'second'],
              ),
            ),
          ),
          overrides: [
            entryControllerProvider(
              'first',
            ).overrideWith(() => FakeEntryController(testImageEntry)),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Nuuk, Greenland'), findsOneWidget);
      expect(find.text('38'), findsOneWidget);
      expect(
        tester
            .widgetList<CoverArtThumbnail>(find.byType(CoverArtThumbnail))
            .map((it) => it.imageId),
        ['first'],
      );
    });

    testWidgets('an imported wish says on whose timeline it is', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(
            item: socialPostEntry(
              text: 'Happy birthday!',
              data: const SocialPostData(
                platform: SocialPlatform.facebook,
                title: "Pip wrote on Olive's timeline.",
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Facebook → Olive'), findsOneWidget);
    });

    for (final (text, title) in [
      ('Seal on the ice', 'Seal on the ice'),
      (null, 'Instagram story'),
    ]) {
      testWidgets('an imported story says once that it is one: $text', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(
              item: socialPostEntry(
                text: text,
                data: const SocialPostData(
                  platform: SocialPlatform.instagram,
                  kind: SocialPostKind.story,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.textContaining('Instagram story'), findsOneWidget);
        expect(find.text(title), findsOneWidget);
      });
    }

    testWidgets('the text of an imported post does not wrap anew when its '
        'photo has loaded', (tester) async {
      final loaded = Completer<EntryState?>();
      final words = List.filled(20, 'penguin').join(' ');
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(
            item: socialPostEntry(
              text: words,
              data: const SocialPostData(
                platform: SocialPlatform.instagram,
                mediaIds: ['first'],
              ),
            ),
          ),
          overrides: [
            entryControllerProvider(
              'first',
            ).overrideWith(() => _SlowEntryController(loaded.future)),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final text = find.text(words, findRichText: true).first;
      expect(find.byType(CoverArtThumbnail), findsNothing);
      final before = tester.getRect(text);

      loaded.complete(
        EntryState.saved(
          entryId: 'first',
          entry: testImageEntry,
          showMap: false,
          isFocused: false,
          shouldShowEditorToolBar: false,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CoverArtThumbnail), findsOneWidget);
      expect(tester.getRect(text), before);
    });

    testWidgets('an imported post that has only a video shows that', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(
            item: socialPostEntry(
              data: const SocialPostData(
                platform: SocialPlatform.facebook,
                mediaIds: ['fjord'],
              ),
            ),
          ),
          overrides: [
            entryControllerProvider(
              'fjord',
            ).overrideWith(() => FakeEntryController(testVideo('fjord'))),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(VideoThumbnail), findsOneWidget);
    });

    testWidgets('the only fact of an imported post stands below its date, '
        'which it would cut short', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(
            item: socialPostEntry(
              data: const SocialPostData(
                platform: SocialPlatform.facebook,
                place: 'Giza, Egypt',
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.text('Giza, Egypt')).dy,
        greaterThan(
          tester.getBottomLeft(find.textContaining(' · Facebook')).dy,
        ),
      );
    });

    testWidgets('the day the user joined says just that', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(
            item: socialPostEntry(
              text: null,
              data: const SocialPostData(
                platform: SocialPlatform.facebook,
                kind: SocialPostKind.joined,
              ),
            ),
          ),
        ),
      );

      expect(find.text('You joined Facebook'), findsOneWidget);
      expect(find.textContaining(' · Facebook'), findsNothing);
    });

    testWidgets(
      'a pull request renders as a merge row titled with its snapshot, or '
      'with owner/repo#number before the first refresh',
      (tester) async {
        PullRequestEntry pr(PullRequestSnapshot? snapshot) => PullRequestEntry(
          meta: testTextEntry.meta.copyWith(id: 'pr-entry'),
          data: PullRequestData(
            owner: 'Penguin',
            repo: 'Colony',
            number: 12,
            snapshot: snapshot,
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(ModernJournalCard(item: pr(null))),
        );
        expect(find.text('penguin/colony#12'), findsOneWidget);
        expect(find.byIcon(LottiIcons.merge), findsOneWidget);

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(
              item: pr(
                PullRequestSnapshot(
                  observedAt: DateTime.utc(2024, 3, 15),
                  title: 'Waddle faster',
                  status: PullRequestStatus.open,
                  htmlUrl: 'https://github.com/Penguin/Colony/pull/12',
                  headSha: 'abc1234',
                  headRef: 'waddle',
                  baseRef: 'main',
                ),
              ),
            ),
          ),
        );
        expect(find.text('Waddle faster'), findsOneWidget);
        expect(find.text('penguin/colony#12'), findsNothing);
      },
    );

    testWidgets('selected flag reaches the base card', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testTextEntry, selected: true),
        ),
      );

      final baseCard = tester.widget<ModernBaseCard>(
        find.byType(ModernBaseCard),
      );
      expect(baseCard.selected, isTrue);
    });

    testWidgets('multi-line entry text collapses to a single-spaced preview', (
      tester,
    ) async {
      final entry = testTextEntry.copyWith(
        entryText: const EntryText(
          plainText: 'Title line\n\nBody paragraph after a blank line.',
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: entry)),
      );

      // The first line renders at title tier; the remainder drops to the
      // quiet caption preview — neither keeps the blank line.
      expect(find.text('Title line'), findsOneWidget);
      expect(
        find.text('Body paragraph after a blank line.'),
        findsOneWidget,
      );
    });

    testWidgets('task row shares the feed anatomy: 14px title, date line, '
        'priority + status chips, and the opens-elsewhere glyph', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: testTask)),
      );
      await tester.pump();

      final context = tester.element(find.byType(ModernJournalCard));
      final title = tester.widget<Text>(find.text(testTask.data.title));
      expect(
        title.style?.fontSize,
        context.designTokens.typography.styles.subtitle.subtitle2.fontSize,
      );
      // The same humanized date line every other card type shows.
      expect(
        find.text(
          entry_tools.entryDateLabel(context, testTask.meta.dateFrom),
        ),
        findsOneWidget,
      );
      // Tasks navigate to the Tasks tab, so the row carries the quiet
      // opens-elsewhere marker.
      expect(find.byIcon(LottiIcons.openExternal), findsOneWidget);
    });

    testWidgets('task with an empty title shows the untitled placeholder', (
      tester,
    ) async {
      final untitledTask = testTask.copyWith(
        data: testTask.data.copyWith(title: '   '),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: untitledTask)),
      );
      await tester.pump();

      final context = tester.element(find.byType(ModernJournalCard));
      final placeholder = context.messages.taskUntitled;
      final text = tester.widget<Text>(find.text(placeholder));
      // Rendered in the error color, italic — an obvious gap rather than a
      // silently blank card, matching the tasks list row.
      expect(
        text.style?.color,
        context.designTokens.colors.alert.error.ink,
      );
      expect(text.style?.fontStyle, FontStyle.italic);
    });

    testWidgets('event row carries the opens-elsewhere glyph too', (
      tester,
    ) async {
      final event = JournalEvent(
        meta: testTask.meta.copyWith(id: 'event-glyph'),
        data: const EventData(
          title: 'Concert',
          status: EventStatus.planned,
          stars: 3,
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: event)),
      );
      await tester.pump();

      expect(find.byIcon(LottiIcons.openExternal), findsOneWidget);
    });

    testWidgets('a private event keeps its shield beside the glyph', (
      tester,
    ) async {
      // Status indicators and the opens-elsewhere glyph share the trailing
      // cluster, so a private event must show both, not either-or.
      final event = JournalEvent(
        meta: testTask.meta.copyWith(
          id: 'event-private',
          private: true,
          starred: true,
          flag: EntryFlag.import,
        ),
        data: const EventData(
          title: 'Concert',
          status: EventStatus.planned,
          stars: 3,
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: event)),
      );
      await tester.pump();

      expect(find.byIcon(LottiIcons.shield), findsOneWidget);
      expect(find.byIcon(LottiIcons.openExternal), findsOneWidget);
      // The event has its own rating. Journal stars and flags are suppressed.
      expect(find.byIcon(LottiIcons.star), findsNothing);
      expect(find.byIcon(LottiIcons.flag), findsNothing);
    });

    testWidgets(
      'private shield is a neutral annotation and the import flag warning '
      'orange — never error red',
      (tester) async {
        final entry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            private: true,
            flag: EntryFlag.import,
            starred: false,
          ),
        );
        await tester.pumpWidget(
          makeTestableWidget(ModernJournalCard(item: entry)),
        );
        await tester.pump();

        final context = tester.element(find.byType(ModernJournalCard));
        final tokens = context.designTokens;
        // Privacy is a property, not an alert: neutral ink keeps semantic
        // hues (status blue, error red) unambiguous; the tooltip carries the
        // meaning.
        final shield = tester.widget<Icon>(find.byIcon(LottiIcons.shield));
        expect(shield.color, tokens.colors.text.mediumEmphasis);
        expect(
          find.ancestor(
            of: find.byIcon(LottiIcons.shield),
            matching: find.byType(Tooltip),
          ),
          findsOneWidget,
        );
        final flag = tester.widget<Icon>(find.byIcon(LottiIcons.flag));
        expect(flag.color, tokens.colors.alert.warning.defaultColor);
        expect(shield.color, isNot(Theme.of(context).colorScheme.error));
      },
    );

    testWidgets('surfaces a tracked entry as a span in a linked timeline', (
      tester,
    ) async {
      // testTextEntry spans 13:00–14:00. In a task/event linked timeline
      // (showLinkedDuration) it reads as a tracked interval, not a bare note.
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testTextEntry, showLinkedDuration: true),
        ),
      );

      expect(find.byType(TimeSpanBar), findsOneWidget);
      expect(find.byIcon(LottiIcons.timer), findsOneWidget);
      expect(find.text('1h'), findsOneWidget);
    });

    testWidgets("a tracked span reads on the device's clock", (tester) async {
      Future<TimeSpanBar> spanOn({required bool use24Hour}) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testTextEntry, showLinkedDuration: true),
            mediaQueryData: phoneMediaQueryData.copyWith(
              alwaysUse24HourFormat: use24Hour,
            ),
          ),
        );
        return tester.widget<TimeSpanBar>(find.byType(TimeSpanBar));
      }

      final twelve = await spanOn(use24Hour: false);
      expect(twelve.startLabel, '1:00\u202fPM');
      expect(twelve.endLabel, '2:00\u202fPM');

      final twentyFour = await spanOn(use24Hour: true);
      expect(twentyFour.startLabel, '13:00');
      expect(twentyFour.endLabel, '14:00');
    });

    testWidgets(
      'a tracked entry with more text stacks the preview above the span bar',
      (tester) async {
        // Both secondary pieces exist: the text remainder and the tracked
        // interval. They must stack instead of one displacing the other.
        final tracked = testTextEntry.copyWith(
          entryText: const EntryText(
            plainText: 'Tracked work\nMore detail about the work',
          ),
        );
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: tracked, showLinkedDuration: true),
          ),
        );
        await tester.pump();

        expect(find.text('More detail about the work'), findsOneWidget);
        expect(find.byType(TimeSpanBar), findsOneWidget);
        // Reading order: the note preview sits above the interval bar.
        expect(
          tester.getTopLeft(find.text('More detail about the work')).dy,
          lessThan(tester.getTopLeft(find.byType(TimeSpanBar)).dy),
        );
      },
    );

    testWidgets('keeps a tracked entry a plain note in the main logbook', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testTextEntry),
        ),
      );

      expect(find.byType(TimeSpanBar), findsNothing);
      expect(find.byIcon(LottiIcons.note), findsOneWidget);
    });

    testWidgets('renders journal audio entry with mic glyph and duration', (
      tester,
    ) async {
      final audioEntry = testAudioEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: audioEntry),
        ),
      );

      expect(find.byIcon(LottiIcons.mic), findsOneWidget);
      // The audio entry spans one hour; a duration chip surfaces it as H:MM:SS.
      expect(find.text('01:00:00'), findsOneWidget);
    });

    testWidgets('renders image entry preview text', (tester) async {
      // The JournalImage branch renders entryText.plainText directly as the
      // title, so the displayed content is assertable.
      final imageEntry = testImageEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: imageEntry),
        ),
      );

      expect(find.text(imageEntry.entryText!.plainText), findsOneWidget);
      expect(find.byIcon(LottiIcons.image), findsOneWidget);
    });

    testWidgets('renders a video with its text and length', (tester) async {
      final video = testVideo('fjord').copyWith(
        entryText: const EntryText(plainText: 'Out on the fjord'),
      );

      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: video)),
      );

      expect(find.text('Out on the fjord'), findsOneWidget);
      expect(find.text('00:08'), findsOneWidget);
    });

    testWidgets('names a video that has no text', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testVideo('fjord', duration: null)),
        ),
      );

      expect(find.text('Video'), findsOneWidget);
    });

    testWidgets('audio mic glyph is tinted with the token accent', (
      tester,
    ) async {
      // The mic glyph color no longer varies with transcripts; without a
      // category it falls back to the design-token accent (not the Material
      // colorScheme.primary, which would introduce a second accent family).
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testAudioEntryWithTranscripts),
        ),
      );

      final BuildContext context = tester.element(
        find.byType(ModernJournalCard),
      );
      final glyph = tester.widget<TintedTypeGlyph>(
        find.byType(TintedTypeGlyph),
      );
      expect(glyph.icon, LottiIcons.mic);
      expect(glyph.color, context.designTokens.colors.interactive.enabled);
    });

    testWidgets('renders day plan entry with custom label', (tester) async {
      // DayPlanEntry branch using the provided dayLabel.
      final dayPlanEntry = JournalEntity.dayPlan(
        meta: Metadata(
          id: 'day-plan-id',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          dateFrom: DateTime(2024, 3, 15),
          dateTo: DateTime(2024, 3, 15),
          categoryId: 'test-category-id',
        ),
        data: DayPlanData(
          planDate: DateTime(2024, 3, 15),
          status: const DayPlanStatus.draft(),
          dayLabel: 'Focused Workday',
        ),
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: dayPlanEntry),
        ),
      );

      expect(find.text('Focused Workday'), findsOneWidget);
      expect(find.byIcon(LottiIcons.today), findsOneWidget);
    });

    testWidgets('renders day plan entry with fallback label', (tester) async {
      // DayPlanEntry branch with null dayLabel -> localized fallback.
      final dayPlanEntry = JournalEntity.dayPlan(
        meta: Metadata(
          id: 'day-plan-fallback-id',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          dateFrom: DateTime(2024, 3, 15),
          dateTo: DateTime(2024, 3, 15),
          categoryId: 'test-category-id',
        ),
        data: DayPlanData(
          planDate: DateTime(2024, 3, 15),
          status: const DayPlanStatus.draft(),
        ),
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: dayPlanEntry),
        ),
      );

      // Falls back to the localized "Day Plan" label.
      expect(find.text('Day Plan'), findsOneWidget);
    });

    testWidgets('renders measurement entry with ruler glyph and value chip', (
      tester,
    ) async {
      final measurementEntry = testMeasurementChocolateEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: measurementEntry),
        ),
      );

      // Leading glyph for measurements is now the ruler.
      expect(find.byIcon(LottiIcons.measure), findsOneWidget);
      // Humanized name comes from the resolved data type.
      expect(find.text(measurableChocolate.displayName), findsOneWidget);
      // value 100 + unit 'g' -> '100 g' chip.
      expect(find.text('100 g'), findsOneWidget);
    });

    testWidgets('a choice recording shows the choice title as its chip', (
      tester,
    ) async {
      when(
        () => mockEntitiesCacheService.getDataTypeById(measurableHydration.id),
      ).thenReturn(measurableHydration);

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testMeasurementHydrationEntry),
        ),
      );

      expect(find.text('Hydration'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);
      // The occurrence count backing the value never surfaces.
      expect(find.text('1'), findsNothing);
    });

    testWidgets('a choice the definition dropped shows the removed label', (
      tester,
    ) async {
      when(
        () => mockEntitiesCacheService.getDataTypeById(measurableHydration.id),
      ).thenReturn(measurableHydration);
      final orphan = testMeasurementHydrationEntry.copyWith(
        data: testMeasurementHydrationEntry.data.copyWith(choiceId: 'gone'),
      );

      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: orphan)),
      );

      final BuildContext context = tester.element(
        find.byType(ModernJournalCard),
      );
      expect(
        find.text(context.messages.measurableChoiceNotFound),
        findsOneWidget,
      );
    });

    testWidgets('measurement falls back to not-found when type is unknown', (
      tester,
    ) async {
      when(
        () => mockEntitiesCacheService.getDataTypeById(any()),
      ).thenReturn(null);

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testMeasurementChocolateEntry),
        ),
      );

      final BuildContext context = tester.element(
        find.byType(ModernJournalCard),
      );
      expect(find.text(context.messages.measurableNotFound), findsOneWidget);
    });

    testWidgets('renders quantitative entry with heart-pulse glyph + value', (
      tester,
    ) async {
      final healthEntry = testBpSystolicEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: healthEntry),
        ),
      );

      expect(find.byIcon(LottiIcons.heartRate), findsOneWidget);
      // Humanized type name from the curated registry.
      expect(find.text('Systolic Blood Pressure'), findsOneWidget);
      // value 122 + humanized unit -> '122 mmHg'.
      expect(find.text('122 mmHg'), findsOneWidget);
    });

    testWidgets('renders coverage measurement with its own value', (
      tester,
    ) async {
      when(
        () => mockEntitiesCacheService.getDataTypeById(any()),
      ).thenReturn(measurableCoverage);

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testMeasuredCoverageEntry),
        ),
      );

      expect(find.byIcon(LottiIcons.measure), findsOneWidget);
      expect(find.text(measurableCoverage.displayName), findsOneWidget);
      // value 55 + unit '%' -> '55 %'.
      // Same rule as the entry summary: no space before a percent sign.
      expect(find.text('55%'), findsOneWidget);
    });

    final unmarked = testTextEntry.meta.copyWith(
      starred: false,
      private: false,
      flag: EntryFlag.none,
    );
    for (final (label, meta, icon) in [
      ('starred', unmarked.copyWith(starred: true), LottiIcons.star),
      ('private', unmarked.copyWith(private: true), LottiIcons.shield),
      ('imported', unmarked.copyWith(flag: EntryFlag.import), LottiIcons.flag),
      ('unmarked', unmarked, null),
      ('follow-up', unmarked.copyWith(flag: EntryFlag.followUpNeeded), null),
    ]) {
      testWidgets(
        'journal indicators and tooltips match the metadata ($label)',
        (tester) async {
          final entry = testTextEntry.copyWith(meta: meta);
          await tester.pumpWidget(
            makeTestableWidget(ModernJournalCard(item: entry)),
          );

          final messages = tester
              .element(find.byType(ModernJournalCard))
              .messages;
          for (final (glyph, tooltip) in [
            (LottiIcons.star, messages.journalFilterStarred),
            (LottiIcons.shield, messages.journalFilterPrivate),
            (LottiIcons.flag, messages.journalFilterFlagged),
          ]) {
            final expected = glyph == icon ? findsOneWidget : findsNothing;
            expect(find.byIcon(glyph), expected);
            expect(find.byTooltip(tooltip), expected);
          }
        },
      );
    }

    testWidgets('limits the text title to a few lines', (tester) async {
      final testEntry = testTextEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testEntry),
        ),
      );

      // The title tier clamps to 2 lines with ellipsis overflow — a body
      // excerpt must never render three bold lines.
      final textWidget = tester.widget<Text>(
        find.text(testEntry.entryText!.plainText),
      );
      expect(textWidget.maxLines, 2);
      expect(textWidget.overflow, TextOverflow.ellipsis);
    });

    testWidgets('hides deleted entries', (tester) async {
      final deletedEntry = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(
          deletedAt: DateTime(2024, 3, 15, 14),
        ),
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: deletedEntry),
        ),
      );

      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.byType(ModernBaseCard), findsNothing);
    });

    testWidgets('navigates to task detail on tap', (tester) async {
      final taskEntry = testTask;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: taskEntry),
        ),
      );

      await tester.tap(find.byType(ModernBaseCard));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        mockNavService.navigationHistory,
        ['/tasks/${taskEntry.meta.id}'],
      );
    });

    testWidgets('navigates to journal detail on tap', (tester) async {
      final testEntry = testTextEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: testEntry),
        ),
      );

      await tester.tap(find.byType(ModernBaseCard));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        mockNavService.navigationHistory,
        ['/journal/${testEntry.meta.id}'],
      );
    });

    testWidgets(
      'linked progress uses this task’s logged time and estimate only when enabled',
      (tester) async {
        Future<void> pumpCard({required bool enabled}) async {
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              ModernJournalCard(item: testTask, showLinkedDuration: enabled),
              overrides: [
                taskProgressControllerProvider(testTask.meta.id).overrideWith(
                  () => TestTaskProgressController(
                    progress: const Duration(minutes: 45),
                    estimate: const Duration(hours: 3),
                  ),
                ),
              ],
            ),
          );
          await tester.pump();
        }

        await pumpCard(enabled: true);
        expect(find.text('00:45:00'), findsOneWidget);
        expect(find.text('03:00:00'), findsOneWidget);
        final bar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(bar.value, 0.25);

        await pumpCard(enabled: false);
        expect(find.byType(LinkedDuration), findsNothing);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.text('00:45:00'), findsNothing);
        expect(find.text('03:00:00'), findsNothing);
      },
    );

    testWidgets('renders workout entry with sport glyph and metric chips', (
      tester,
    ) async {
      final workoutEntry = testWorkoutRunning;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: workoutEntry),
        ),
      );

      // Running workout -> directions-run glyph + humanized title.
      expect(find.byIcon(LottiIcons.running), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      // 1-hour run -> '60 min' duration chip.
      expect(find.text('60 min'), findsOneWidget);
      // ~632 kcal energy -> '632 kcal' chip (whole-number formatting).
      expect(find.text('632 kcal'), findsOneWidget);
      // ~5629 m -> '5.6 km' distance chip.
      expect(find.text('5.6 km'), findsOneWidget);
    });

    testWidgets('renders habit completion entry with name and status chip', (
      tester,
    ) async {
      final habitEntry = testHabitCompletionEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: habitEntry),
        ),
      );

      // The habit name is resolved through the notification-driven stream.
      await tester.pump();

      final BuildContext context = tester.element(
        find.byType(ModernJournalCard),
      );
      expect(find.text(habitFlossing.name), findsOneWidget);
      // Default completionType (success) -> localized "Completed" chip.
      expect(
        find.text(context.messages.habitCompletionStatusCompleted),
        findsOneWidget,
      );
      expect(find.byIcon(LottiIcons.confirmCircled), findsWidgets);
    });

    for (final (outcome, said) in [
      (HabitCompletionType.success, 'Taken'),
      (HabitCompletionType.skip, 'Skipped'),
    ]) {
      testWidgets('a medicine that was ${outcome.name} reads "$said"', (
        tester,
      ) async {
        when(
          () => mockJournalDb.getHabitById(any()),
        ).thenAnswer((_) async => habitFlossing.copyWith(isMedicine: true));
        final entry = testHabitCompletionEntry;
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(
              item: entry.copyWith(
                data: entry.data.copyWith(completionType: outcome),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text(said), findsOneWidget);
        expect(find.text('Completed'), findsNothing);
      });
    }

    testWidgets('leads with a category-coloured glyph tile, not a badge', (
      tester,
    ) async {
      final entryWithCategory = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(categoryId: 'test-category-id'),
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: entryWithCategory),
        ),
      );

      // Category identity is now conveyed by the colour of the leading glyph
      // tile, not by an inline category badge in the meta row.
      expect(find.byType(TintedTypeGlyph), findsOneWidget);
    });

    testWidgets('renders leading type glyph for every card', (tester) async {
      final audioEntry = testAudioEntry;

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: audioEntry),
        ),
      );

      // Every card leads with one TintedTypeGlyph (wrapping ModernIconContainer).
      expect(find.byType(TintedTypeGlyph), findsOneWidget);
      expect(find.byType(ModernIconContainer), findsOneWidget);
    });

    // Comprehensive per-type rendering.
    group('Comprehensive entity tests', () {
      late JournalEvent testEvent;
      late Checklist testChecklist;
      late ChecklistItem testChecklistItem;
      late ChecklistItem testUncheckedChecklistItem;
      late SurveyEntry testSurvey;
      late AiResponseEntry testAiResponse;

      setUp(() {
        final testDate = DateTime(2024, 3, 15, 10, 30);
        const categoryId = 'test-category-id';
        const entryText = EntryText(
          plainText: 'Test Entry',
          markdown: 'Test Entry',
        );

        // Shared metadata builder — every fixture differs only in id.
        Metadata meta(String id) => Metadata(
          id: id,
          createdAt: testDate,
          updatedAt: testDate,
          dateFrom: testDate,
          dateTo: testDate.add(const Duration(hours: 1)),
          categoryId: categoryId,
        );

        testEvent = JournalEvent(
          meta: meta('test-event-id'),
          data: const EventData(
            title: 'Test Event Title',
            status: EventStatus.tentative,
            stars: 3.5,
          ),
          entryText: entryText,
        );

        testChecklist = Checklist(
          meta: meta('test-checklist-id'),
          data: const ChecklistData(
            title: 'Test Checklist',
            linkedChecklistItems: ['item1', 'item2'],
            linkedTasks: ['task1'],
          ),
          entryText: entryText,
        );

        testChecklistItem = ChecklistItem(
          meta: meta('test-checklist-item-id'),
          data: const ChecklistItemData(
            title: 'Test Checklist Item',
            isChecked: true,
            linkedChecklists: ['checklist-id'],
            id: 'item-uuid',
          ),
          entryText: entryText,
        );

        testUncheckedChecklistItem = ChecklistItem(
          meta: meta('unchecked-item-id'),
          data: const ChecklistItemData(
            title: 'Unchecked Item',
            isChecked: false,
            linkedChecklists: ['checklist-id'],
            id: 'unchecked-item-uuid',
          ),
          entryText: entryText,
        );

        testSurvey = SurveyEntry(
          meta: meta('test-survey-id'),
          data: SurveyData(
            taskResult: RPTaskResult(identifier: 'panasSurveyTask'),
            scoreDefinitions: {
              'Positive Affect Score': {'q1', 'q3', 'q5'},
              'Negative Affect Score': {'q2', 'q4', 'q6'},
            },
            calculatedScores: {
              'Positive Affect Score': 15,
              'Negative Affect Score': 8,
            },
          ),
          entryText: entryText,
        );

        testAiResponse = AiResponseEntry(
          meta: meta('test-ai-response-id'),
          data: const AiResponseData(
            model: 'gpt-4',
            systemMessage: 'You are a helpful assistant',
            prompt: 'Summarize this entry',
            thoughts: 'Thinking about the best way to summarize',
            response: 'This is a test AI response',
            suggestedActionItems: [
              AiActionItem(
                title: 'Test action item',
                completed: false,
              ),
            ],
            // ignore: deprecated_member_use_from_same_package
            type: AiResponseType.taskSummary,
          ),
          entryText: entryText,
        );
      });

      testWidgets('renders event with title, status chip and stars', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testEvent),
          ),
        );

        expect(find.text(testEvent.data.title), findsOneWidget);
        expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
        // Status is humanized into a chip ("Tentative").
        expect(find.text('Tentative'), findsOneWidget);
        // 3.5 stars are rendered through the rating widget.
        expect(find.byType(StarRating), findsOneWidget);
      });

      testWidgets('renders checklist with progress chip and bar', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testChecklist),
            overrides: [
              journalChecklistCountsProvider.overrideWith(
                checklistCountsFromTasks,
              ),
              checklistCompletionControllerProvider(
                (id: 'test-checklist-id', taskId: null),
              ).overrideWith(_FakeChecklistCompletion.new),
            ],
          ),
        );
        // Let the AsyncNotifier resolve so the progress chip renders.
        await tester.pump();

        expect(find.text(testChecklist.data.title), findsOneWidget);
        expect(find.byIcon(LottiIcons.checkAll), findsOneWidget);
        // 2/3 completed -> chip + a linear progress bar.
        expect(find.text('2/3'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
      });

      testWidgets('reserves the progress chip + bar before counts resolve', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testChecklist),
            overrides: [
              journalChecklistCountsProvider.overrideWith(
                checklistCountsFromTasks,
              ),
              checklistCompletionControllerProvider(
                (id: 'test-checklist-id', taskId: null),
              ).overrideWith(_LoadingChecklistCompletion.new),
            ],
          ),
        );
        await tester.pump();

        // The completion counts are still loading, but the chip + bar are
        // already laid out from the checklist's two linked items (shown as 0
        // done), so the row keeps a stable height — when the real counts land
        // they swap in without growing the card and shoving the feed.
        expect(find.text('0/2'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
      });

      testWidgets('renders checked checklist item with marked glyph', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testChecklistItem),
          ),
        );

        expect(find.text(testChecklistItem.data.title), findsOneWidget);
        expect(find.byIcon(LottiIcons.checkboxChecked), findsOneWidget);
        // Checked items render with a strikethrough title.
        final title = tester.widget<Text>(
          find.text(testChecklistItem.data.title),
        );
        expect(title.style?.decoration, TextDecoration.lineThrough);
      });

      testWidgets('renders unchecked checklist item with blank glyph', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testUncheckedChecklistItem),
          ),
        );

        expect(
          find.text(testUncheckedChecklistItem.data.title),
          findsOneWidget,
        );
        expect(
          find.byIcon(LottiIcons.checkboxUnchecked),
          findsOneWidget,
        );
        // Unchecked items keep a normal (non-struck) title.
        final title = tester.widget<Text>(
          find.text(testUncheckedChecklistItem.data.title),
        );
        expect(title.style?.decoration, isNot(TextDecoration.lineThrough));
      });

      testWidgets('renders survey with humanized name and score chips', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testSurvey),
          ),
        );

        expect(find.byIcon(LottiIcons.clipboardText), findsOneWidget);
        // panasSurveyTask -> "PANAS" title.
        expect(find.text('PANAS'), findsOneWidget);
        // Calculated scores become compact chips ("Positive 15").
        expect(find.text('Positive 15'), findsOneWidget);
        expect(find.text('Negative 8'), findsOneWidget);
      });

      testWidgets('renders project entry with title and folder glyph', (
        tester,
      ) async {
        final testProject = ProjectEntry(
          meta: Metadata(
            id: 'test-project-id',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            categoryId: 'test-category-id',
          ),
          data: ProjectData(
            title: 'Device Synchronization',
            status: ProjectStatus.active(
              id: 'ps-1',
              createdAt: DateTime(2024, 3, 15),
              utcOffset: 60,
            ),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testProject),
          ),
        );

        expect(find.text('Device Synchronization'), findsOneWidget);
        expect(find.byIcon(LottiIcons.folder), findsOneWidget);
      });

      testWidgets(
        'renders relationship entry with the person name and note preview',
        (tester) async {
          final testRelationship = RelationshipEntry(
            meta: Metadata(
              id: 'test-relationship-id',
              createdAt: DateTime(2024, 3, 15),
              updatedAt: DateTime(2024, 3, 15),
              dateFrom: DateTime(2024, 3, 15),
              dateTo: DateTime(2024, 3, 15),
              categoryId: 'test-category-id',
            ),
            data: RelationshipData(
              title: 'Anna Example',
              status: RelationshipStatus.active(
                id: 'rs-1',
                createdAt: DateTime(2024, 3, 15),
                utcOffset: 60,
              ),
            ),
            entryText: const EntryText(plainText: 'Met at the conference'),
          );

          await tester.pumpWidget(
            makeTestableWidget(
              ModernJournalCard(item: testRelationship),
            ),
          );

          // The title is the person, not the note: free-form notes about a
          // person live in entryText and stay a secondary preview.
          expect(find.text('Anna Example'), findsOneWidget);
          expect(find.text('Met at the conference'), findsOneWidget);
          expect(find.byIcon(LottiIcons.person), findsOneWidget);
        },
      );

      testWidgets(
        'a check-in row is named for its person, with the note it was logged '
        'with below, picks the glyph from the interaction type and says it '
        'opens elsewhere',
        (tester) async {
          CheckInEntry checkIn(CheckInInteractionType type, {String? text}) =>
              CheckInEntry(
                meta: Metadata(
                  id: 'test-check-in-id',
                  createdAt: DateTime(2024, 3, 15),
                  updatedAt: DateTime(2024, 3, 15),
                  dateFrom: DateTime(2024, 3, 15),
                  dateTo: DateTime(2024, 3, 15),
                  categoryId: 'test-category-id',
                ),
                data: CheckInData(
                  relationshipId: 'test-relationship-id',
                  interactionType: type,
                ),
                entryText: text == null ? null : EntryText(plainText: text),
              );

          await tester.pumpWidget(
            makeTestableWidget(
              ModernJournalCard(
                item: checkIn(
                  CheckInInteractionType.videoCall,
                  text: 'Caught up about the move',
                ),
              ),
              overrides: [
                journalRelationshipNameProvider.overrideWith(
                  relationshipNameFromRelationships,
                ),
                relationshipNameProvider(
                  'test-relationship-id',
                ).overrideWith((ref) async => 'Frida Kjellsen'),
              ],
            ),
          );
          await tester.pump();

          expect(find.text('Check-in with Frida Kjellsen'), findsOneWidget);
          expect(find.text('Caught up about the move'), findsOneWidget);
          expect(find.byIcon(LottiIcons.video), findsOneWidget);
          expect(find.byIcon(LottiIcons.openExternal), findsOneWidget);
          // The glyph names the tab the row opens on.
          expect(find.byTooltip('People'), findsOneWidget);

          // Every interaction type maps to its own glyph, shared with the
          // relationship detail page's check-in rows.
          const glyphs = {
            CheckInInteractionType.inPerson: LottiIcons.people,
            CheckInInteractionType.call: LottiIcons.call,
            CheckInInteractionType.message: LottiIcons.chat,
            CheckInInteractionType.other: LottiIcons.forum,
          };
          for (final entry in glyphs.entries) {
            await tester.pumpWidget(
              makeTestableWidget(
                ModernJournalCard(item: checkIn(entry.key, text: 'Talked')),
                overrides: [
                  journalRelationshipNameProvider.overrideWith(
                    relationshipNameFromRelationships,
                  ),
                  relationshipNameProvider(
                    'test-relationship-id',
                  ).overrideWith((ref) async => 'Frida Kjellsen'),
                ],
              ),
            );
            expect(
              find.byIcon(entry.value),
              findsOneWidget,
              reason: '${entry.key} must render ${entry.value}',
            );
          }
        },
      );

      testWidgets(
        'a check-in whose person cannot be read falls back to the localized '
        'type label',
        (tester) async {
          final bare = CheckInEntry(
            meta: Metadata(
              id: 'bare-check-in-id',
              createdAt: DateTime(2024, 3, 15),
              updatedAt: DateTime(2024, 3, 15),
              dateFrom: DateTime(2024, 3, 15),
              dateTo: DateTime(2024, 3, 15),
              categoryId: 'test-category-id',
            ),
            data: const CheckInData(
              relationshipId: 'test-relationship-id',
              interactionType: CheckInInteractionType.call,
            ),
          );

          await tester.pumpWidget(
            makeTestableWidget(
              ModernJournalCard(item: bare),
              overrides: [
                journalRelationshipNameProvider.overrideWith(
                  relationshipNameFromRelationships,
                ),
                relationshipNameProvider(
                  'test-relationship-id',
                ).overrideWith((ref) async => null),
              ],
            ),
          );
          await tester.pump();

          expect(find.text('Check-in'), findsOneWidget);
        },
      );

      testWidgets('renders rating entry with label and insights glyph', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testRatingEntry),
          ),
        );

        expect(find.text('Session Rating'), findsOneWidget);
        expect(find.byIcon(LottiIcons.insights), findsOneWidget);
      });

      testWidgets('renders AI response with preview and sparkle glyph', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testAiResponse),
          ),
        );

        // AI responses preview their text and carry an "AI" chip + sparkle.
        expect(find.text('This is a test AI response'), findsOneWidget);
        expect(find.byIcon(LottiIcons.aiSpark), findsWidgets);
        expect(find.text('AI'), findsOneWidget);
      });

      testWidgets('renders a full date+time label, not a raw ISO timestamp', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testEvent),
          ),
        );

        // The meta row shows a full, humanised timestamp (e.g.
        // "Mar 15, 2024 10:30 AM") — resolved via the same code path so the
        // locale matches the rendered card…
        final BuildContext context = tester.element(
          find.byType(ModernJournalCard),
        );
        expect(
          find.text(
            entry_tools.entryDateLabel(context, testEvent.meta.dateFrom),
          ),
          findsOneWidget,
        );
        // …and never the raw 'yyyy-MM-dd HH:mm' ISO format.
        expect(
          find.text(
            entry_tools.dfShorter.format(testEvent.meta.dateFrom),
          ),
          findsNothing,
        );
      });

      testWidgets('navigates to checklist detail on tap', (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testChecklist),
          ),
        );

        await tester.tap(find.byType(ModernBaseCard));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          mockNavService.navigationHistory,
          ['/journal/${testChecklist.meta.id}'],
        );
      });

      testWidgets('navigates to event detail on tap', (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testEvent),
          ),
        );

        await tester.tap(find.byType(ModernBaseCard));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Events open the dedicated event page, not the generic journal route.
        expect(
          mockNavService.navigationHistory,
          ['/events/${testEvent.meta.id}'],
        );
      });

      testWidgets("navigates to the check-in on its person's page on tap", (
        tester,
      ) async {
        final checkIn = CheckInEntry(
          meta: Metadata(
            id: 'check-in-1',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
          ),
          data: const CheckInData(
            relationshipId: 'rel-1',
            interactionType: CheckInInteractionType.call,
          ),
        );
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: checkIn),
            overrides: [
              journalRelationshipNameProvider.overrideWith(
                relationshipNameFromRelationships,
              ),
              relationshipNameProvider(
                'rel-1',
              ).overrideWith((ref) async => 'Wanja'),
            ],
          ),
        );

        await tester.tap(find.byType(ModernBaseCard));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // A check-in's page is its person's, on the People tab.
        expect(
          mockNavService.navigationHistory,
          ['/people/rel-1/check-ins/check-in-1'],
        );
      });

      testWidgets('navigates to AI response detail on tap', (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: testAiResponse),
          ),
        );

        await tester.tap(find.byType(ModernBaseCard));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          mockNavService.navigationHistory,
          ['/journal/${testAiResponse.meta.id}'],
        );
      });

      testWidgets('handles entries with multiple metadata flags', (
        tester,
      ) async {
        final flaggedEntry = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            flag: EntryFlag.import,
            private: true,
            starred: true,
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: flaggedEntry),
          ),
        );

        expect(find.byIcon(LottiIcons.flag), findsOneWidget);
        expect(find.byIcon(LottiIcons.shield), findsOneWidget);
        expect(find.byIcon(LottiIcons.star), findsOneWidget);
      });
    });

    group('Labels display', () {
      // Override for labelsStreamProvider to avoid real database access
      final labelsOverride = labelsStreamProvider.overrideWith(
        (ref) => Stream.value(<LabelDefinition>[]),
      );

      testWidgets('renders labels when labelIds are present', (tester) async {
        // Arrange labels in the cache
        final labelA = LabelDefinition(
          id: 'label-a',
          name: 'Bug',
          color: '#FF0000',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );
        final labelB = LabelDefinition(
          id: 'label-b',
          name: 'Feature',
          color: '#00FF00',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        when(
          () => mockEntitiesCacheService.getLabelById('label-a'),
        ).thenReturn(labelA);
        when(
          () => mockEntitiesCacheService.getLabelById('label-b'),
        ).thenReturn(labelB);
        when(
          () => mockEntitiesCacheService.showPrivateEntries,
        ).thenReturn(false);

        // Build entry with two labels
        final entryWithLabels = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            labelIds: ['label-a', 'label-b'],
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: entryWithLabels),
            overrides: [labelsOverride],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Two LabelChips should be rendered
        expect(find.byType(LabelChip), findsNWidgets(2));
        expect(find.text('Bug'), findsOneWidget);
        expect(find.text('Feature'), findsOneWidget);
      });

      testWidgets('renders labels for tasks too', (tester) async {
        // The shared scaffold renders labels for every entry type, tasks
        // included.
        final labelA = LabelDefinition(
          id: 'label-a',
          name: 'Bug',
          color: '#FF0000',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        when(
          () => mockEntitiesCacheService.getLabelById('label-a'),
        ).thenReturn(labelA);
        when(
          () => mockEntitiesCacheService.showPrivateEntries,
        ).thenReturn(false);

        final taskWithLabels = testTask.copyWith(
          meta: testTask.meta.copyWith(
            labelIds: ['label-a'],
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: taskWithLabels),
            overrides: [labelsOverride],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(LabelChip), findsOneWidget);
        expect(find.text('Bug'), findsOneWidget);
      });

      testWidgets('filters out private labels when showPrivate is false', (
        tester,
      ) async {
        final publicLabel = LabelDefinition(
          id: 'label-public',
          name: 'Public',
          color: '#FF0000',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
          private: false,
        );
        final privateLabel = LabelDefinition(
          id: 'label-private',
          name: 'Private',
          color: '#00FF00',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
          private: true,
        );

        when(
          () => mockEntitiesCacheService.getLabelById('label-public'),
        ).thenReturn(publicLabel);
        when(
          () => mockEntitiesCacheService.getLabelById('label-private'),
        ).thenReturn(privateLabel);
        when(
          () => mockEntitiesCacheService.showPrivateEntries,
        ).thenReturn(false);

        final entryWithLabels = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            labelIds: ['label-public', 'label-private'],
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: entryWithLabels),
            overrides: [labelsOverride],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Only public label should be shown
        expect(find.byType(LabelChip), findsOneWidget);
        expect(find.text('Public'), findsOneWidget);
        expect(find.text('Private'), findsNothing);
      });

      testWidgets('shows private labels when showPrivate is true', (
        tester,
      ) async {
        final privateLabel = LabelDefinition(
          id: 'label-private',
          name: 'Private',
          color: '#00FF00',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
          private: true,
        );

        when(
          () => mockEntitiesCacheService.getLabelById('label-private'),
        ).thenReturn(privateLabel);
        when(
          () => mockEntitiesCacheService.showPrivateEntries,
        ).thenReturn(true);

        final entryWithLabels = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            labelIds: ['label-private'],
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: entryWithLabels),
            overrides: [labelsOverride],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(LabelChip), findsOneWidget);
        expect(find.text('Private'), findsOneWidget);
      });

      testWidgets('displays labels sorted alphabetically', (tester) async {
        final labelZ = LabelDefinition(
          id: 'label-z',
          name: 'Zebra',
          color: '#FF0000',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );
        final labelA = LabelDefinition(
          id: 'label-a',
          name: 'Apple',
          color: '#00FF00',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        when(
          () => mockEntitiesCacheService.getLabelById('label-z'),
        ).thenReturn(labelZ);
        when(
          () => mockEntitiesCacheService.getLabelById('label-a'),
        ).thenReturn(labelA);
        when(
          () => mockEntitiesCacheService.showPrivateEntries,
        ).thenReturn(false);

        final entryWithLabels = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            labelIds: ['label-z', 'label-a'],
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: entryWithLabels),
            overrides: [labelsOverride],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final chips = tester.widgetList<LabelChip>(find.byType(LabelChip));
        final names = chips.map((c) => c.label.name).toList();

        // Labels should be sorted alphabetically
        expect(names, equals(['Apple', 'Zebra']));
      });

      testWidgets('does not render labels when entry has no labelIds', (
        tester,
      ) async {
        when(
          () => mockEntitiesCacheService.showPrivateEntries,
        ).thenReturn(false);

        final entryWithoutLabels = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            labelIds: null,
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: entryWithoutLabels),
            overrides: [labelsOverride],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(LabelChip), findsNothing);
      });

      testWidgets('handles cache returning null for unknown label IDs', (
        tester,
      ) async {
        final knownLabel = LabelDefinition(
          id: 'label-known',
          name: 'Known',
          color: '#FF0000',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        when(
          () => mockEntitiesCacheService.getLabelById('label-known'),
        ).thenReturn(knownLabel);
        when(
          () => mockEntitiesCacheService.getLabelById('label-unknown'),
        ).thenReturn(null);
        when(
          () => mockEntitiesCacheService.showPrivateEntries,
        ).thenReturn(false);

        final entryWithMixedLabels = testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            labelIds: ['label-known', 'label-unknown'],
          ),
        );

        await tester.pumpWidget(
          makeTestableWidget(
            ModernJournalCard(item: entryWithMixedLabels),
            overrides: [labelsOverride],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Only the known label should be rendered
        expect(find.byType(LabelChip), findsOneWidget);
        expect(find.text('Known'), findsOneWidget);
      });
    });
  });

  group('Branch coverage — edge cases', () {
    final testDate = DateTime(2024, 3, 15, 10, 30);
    Metadata meta(String id) => Metadata(
      id: id,
      createdAt: testDate,
      updatedAt: testDate,
      dateFrom: testDate,
      dateTo: testDate.add(const Duration(hours: 1)),
      categoryId: 'test-category-id',
    );

    testWidgets('event with an empty title falls back to the type label', (
      tester,
    ) async {
      final event = JournalEvent(
        meta: meta('e-empty'),
        data: const EventData(title: '', status: EventStatus.planned, stars: 0),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: event)),
      );

      final context = tester.element(find.byType(ModernJournalCard));
      expect(
        find.text(context.messages.entryTypeLabelJournalEvent),
        findsOneWidget,
      );
    });

    testWidgets('text entry with empty text falls back to the type label', (
      tester,
    ) async {
      final entry = JournalEntry(
        meta: meta('t-empty'),
        entryText: const EntryText(plainText: '', markdown: ''),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: entry)),
      );

      final context = tester.element(find.byType(ModernJournalCard));
      expect(
        find.text(context.messages.entryTypeLabelJournalEntry),
        findsOneWidget,
      );
    });

    for (final (sport, icon) in [
      ('walking', LottiIcons.walk),
      ('swimming', LottiIcons.swimming),
      ('cycling', LottiIcons.cycling),
    ]) {
      testWidgets('workout "$sport" leads with its sport glyph', (
        tester,
      ) async {
        final workout = WorkoutEntry(
          meta: meta('w-$sport'),
          data: WorkoutData(
            dateFrom: testDate,
            dateTo: testDate.add(const Duration(minutes: 20)),
            id: 'w-$sport',
            workoutType: sport,
            energy: 100,
            distance: null,
            source: null,
          ),
        );
        await tester.pumpWidget(
          makeTestableWidget(ModernJournalCard(item: workout)),
        );

        expect(find.byIcon(icon), findsOneWidget);
      });
    }

    testWidgets('workout distance under 1 km renders metres', (tester) async {
      final workout = WorkoutEntry(
        meta: meta('w-short'),
        data: WorkoutData(
          dateFrom: testDate,
          dateTo: testDate.add(const Duration(minutes: 5)),
          id: 'w-short',
          workoutType: 'running',
          energy: null,
          distance: 800,
          source: null,
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: workout)),
      );

      expect(find.text('800 m'), findsOneWidget);
    });

    testWidgets('CFQ11 survey shows its instrument name', (tester) async {
      final survey = SurveyEntry(
        meta: meta('s-cfq'),
        data: SurveyData(
          taskResult: RPTaskResult(identifier: 'cfq11SurveyTask'),
          scoreDefinitions: const {},
          calculatedScores: const {'Score': 12},
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: survey)),
      );

      expect(find.text('CFQ 11'), findsOneWidget);
    });

    testWidgets('survey with an unknown id falls back to the type label', (
      tester,
    ) async {
      final survey = SurveyEntry(
        meta: meta('s-unknown'),
        data: SurveyData(
          taskResult: RPTaskResult(identifier: 'somethingElse'),
          scoreDefinitions: const {},
          calculatedScores: const {},
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: survey)),
      );

      final context = tester.element(find.byType(ModernJournalCard));
      expect(
        find.text(context.messages.entryTypeLabelSurveyEntry),
        findsOneWidget,
      );
    });

    testWidgets('audio under an hour shows an mm:ss duration chip', (
      tester,
    ) async {
      final audio = testAudioEntry.copyWith(
        meta: testAudioEntry.meta.copyWith(id: 'a-short'),
        data: testAudioEntry.data.copyWith(
          dateFrom: testDate,
          dateTo: testDate.add(const Duration(minutes: 2, seconds: 5)),
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: audio)),
      );

      expect(find.text('02:05'), findsOneWidget);
    });

    for (final completion in [
      HabitCompletionType.skip,
      HabitCompletionType.fail,
      HabitCompletionType.open,
    ]) {
      testWidgets('habit completion (${completion.name}) shows its state', (
        tester,
      ) async {
        final habit = HabitCompletionEntry(
          meta: meta('h-${completion.name}'),
          data: HabitCompletionData(
            dateFrom: testDate,
            dateTo: testDate,
            habitId: 'habit-1',
            completionType: completion,
          ),
        );
        await tester.pumpWidget(
          makeTestableWidget(ModernJournalCard(item: habit)),
        );

        final context = tester.element(find.byType(ModernJournalCard));
        final label = switch (completion) {
          HabitCompletionType.skip =>
            context.messages.habitCompletionStatusSkipped,
          HabitCompletionType.fail =>
            context.messages.habitCompletionStatusFailed,
          HabitCompletionType.open =>
            context.messages.habitCompletionStatusOpen,
          HabitCompletionType.success =>
            context.messages.habitCompletionStatusCompleted,
        };
        expect(find.text(label), findsOneWidget);
      });
    }

    testWidgets('habit card re-subscribes when the habit id changes', (
      tester,
    ) async {
      HabitCompletionEntry habit(String id, HabitCompletionType type) =>
          HabitCompletionEntry(
            meta: meta('hc-shared'),
            data: HabitCompletionData(
              dateFrom: testDate,
              dateTo: testDate,
              habitId: id,
              completionType: type,
            ),
          );

      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(
            item: habit('habit-a', HabitCompletionType.success),
          ),
        ),
      );
      final context = tester.element(find.byType(ModernJournalCard));
      final completed = context.messages.habitCompletionStatusCompleted;
      final failed = context.messages.habitCompletionStatusFailed;
      expect(find.text(completed), findsOneWidget);

      // Re-pump a different habit (id + outcome) in the same position so
      // didUpdateWidget fires and the stream is re-created.
      await tester.pumpWidget(
        makeTestableWidget(
          ModernJournalCard(item: habit('habit-b', HabitCompletionType.fail)),
        ),
      );
      expect(find.text(failed), findsOneWidget);
      expect(find.text(completed), findsNothing);
    });

    testWidgets('habit tile is tinted by its resolved category colour', (
      tester,
    ) async {
      // Resolve the habit to a definition that carries a category so
      // `_habitColor` takes the `colorFromCssHex(category.color)` branch rather
      // than the primary fallback.
      when(
        () => mockJournalDb.getHabitById(any()),
      ).thenAnswer((_) async => habitFlossing.copyWith(categoryId: 'cat-id'));

      final habit = HabitCompletionEntry(
        meta: meta('h-cat'),
        data: HabitCompletionData(
          dateFrom: testDate,
          dateTo: testDate,
          habitId: 'habit-1',
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(ModernJournalCard(item: habit)),
      );
      // Resolve the habit via the stream so `_habitColor` runs with a non-null
      // habit + category.
      await tester.pump();

      expect(find.text(habitFlossing.name), findsOneWidget);
    });
  });
}
