import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/journal_detail_slots_wiring.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/journal_detail_slots.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_action_modal.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_items.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/logic/image_analysis_trigger.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/service_overrides.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';
import '../../../../github/github_token_status.dart';
import '../../../../github/pull_request_fixtures.dart';
import '../../../../projects/test_utils.dart';

/// Resolves the host id to [_host], so the sheet's host-type rows render as
/// they would for that entity.
class _HostEntryController extends EntryController {
  new(this._host);

  final JournalEntity _host;

  @override
  Future<EntryState?> build() async {
    return EntryState.saved(
      entryId: id,
      entry: _host,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
    );
  }
}

enum _PullRequestRow { none, track, link }

void main() {
  group('CreateEntryModal', () {
    late MockNavService mockNavService;
    late MockPersistenceLogic mockPersistenceLogic;
    late MockJournalDb mockDb;

    setUp(() {
      mockNavService = MockNavService();
      mockPersistenceLogic = MockPersistenceLogic();
      mockDb = MockJournalDb();

      // Mock watchConfigFlags to return enableEventsFlag: true
      when(() => mockDb.watchConfigFlags()).thenAnswer(
        (_) => Stream<Set<ConfigFlag>>.fromIterable([
          {
            const ConfigFlag(
              name: enableEventsFlag,
              description: 'Enable Events?',
              status: true,
            ),
          },
        ]),
      );

      getIt
        ..registerSingleton<NavService>(mockNavService)
        ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
        ..registerSingleton<JournalDb>(mockDb);
    });

    tearDown(getIt.reset);

    /// Pumps a host button wired to CreateEntryModal.show and opens the
    /// modal (bottom-sheet route — the settle after the tap is required).
    Future<void> pumpAndOpenModal(
      WidgetTester tester, {
      String? linkedFromId = 'test-linked-id',
      String? categoryId = 'test-category-id',
      List<Override> extraOverrides = const [],
      ImageAnalysisTrigger? imageAnalysisTrigger,
      JournalEntity? host,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            journalDbProvider.overrideWithValue(mockDb),
            // The app's wiring, so the GitHub row appears as in production.
            journalDetailSlotsProvider.overrideWithValue(appJournalDetailSlots),
            // Task documents switched on, so their row is offered on a task.
            taskDocumentsEnabledProvider.overrideWithValue(true),
            ...extraOverrides,
          ]),
          child: makeTestableWidget2(
            Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => CreateEntryModal.show(
                    context: context,
                    linkedFromId: linkedFromId,
                    categoryId: categoryId,
                    imageAnalysisTrigger: imageAnalysisTrigger,
                    host: host,
                  ),
                  child: const Text('Open Modal'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows modal with all menu items when events enabled', (
      tester,
    ) async {
      await pumpAndOpenModal(tester);

      // "All" means all: with events enabled and a linked id, the five
      // core items must each be present exactly once (screenshot items are
      // platform-conditional and intentionally not pinned here).
      final context = tester.element(
        find.byType(DsActionRow).first,
      );
      final messages = AppLocalizations.of(context)!;
      for (final label in [
        messages.addActionAddEvent,
        messages.addActionCreateLinkedTask,
        messages.taskFirstRunRecordAudio,
        messages.addActionStartTimer,
        messages.taskFirstRunWriteNote,
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('what a row leaves to do is done on the page under the sheet', (
      tester,
    ) async {
      await pumpAndOpenModal(tester);
      final row = tester.element(find.byType(DsActionRow).first);
      late BuildContext given;
      Navigator.of(row).pop<CreateEntryFollowUp>((host) async => given = host);
      await tester.pumpAndSettle();
      expect(given.mounted, isTrue);
      expect(
        ModalRoute.of(given),
        ModalRoute.of(tester.element(find.text('Open Modal'))),
      );
    });

    testWidgets('a moment can be picked where the device suggests some, and '
        'nothing is linked', (tester) async {
      final pick = find.text('Pick a moment');
      Future<void> open({required bool isSupported, String? linkedFromId}) =>
          pumpAndOpenModal(
            tester,
            linkedFromId: linkedFromId,
            extraOverrides: [
              momentsSupportedProvider.overrideWith((ref) => isSupported),
            ],
          );
      await open(isSupported: true);
      expect(pick, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open(isSupported: true, linkedFromId: 'test-linked-id');
      expect(pick, findsNothing);
      await tester.pumpWidget(const SizedBox());
      await open(isSupported: false);
      expect(pick, findsNothing);
    });

    testWidgets(
      'the sheet draws no rules at all — the rows separate themselves',
      (tester) async {
        await pumpAndOpenModal(tester);

        final rows = find.byType(DsActionRow);
        expect(rows.evaluate().length, greaterThan(1));
        // Rounded hover targets replaced the hairlines: a rule through a
        // rounded highlight is the reason the sheet used to need a whole
        // hover-index mechanism to fade the pair bracketing the pointer.
        expect(find.byType(DesignSystemDivider), findsNothing);
        expect(
          find.descendant(of: rows.first, matching: find.byType(Divider)),
          findsNothing,
        );
      },
    );

    testWidgets('every row is an accent-tone create row with a description', (
      tester,
    ) async {
      await pumpAndOpenModal(tester);

      final rows = tester.widgetList<DsActionRow>(find.byType(DsActionRow));
      expect(rows, isNotEmpty);
      for (final row in rows) {
        expect(
          row.tone,
          DsActionRowTone.accent,
          reason: '${row.title} must read as a create, not an entry action',
        );
        expect(
          row.subtitle,
          isNotNull,
          reason: '${row.title} must say what the tap does',
        );
        expect(
          row.trailing,
          isNot(DsActionRowTrailing.none),
          reason: '${row.title} must report whether it creates or opens',
        );
      }
    });

    testWidgets('shows Timer item when linkedFromId is provided', (
      tester,
    ) async {
      await pumpAndOpenModal(tester);

      // Verify Timer item is present (timer icon)
      expect(find.byIcon(LottiIcons.timer), findsOneWidget);
    });

    testWidgets(
      'a TASK host adds the checklist row and drops the Timer row — the '
      "bar's Track time pill is that same action",
      (tester) async {
        final now = DateTime(2026, 8, 4);
        final hostTask = Task(
          meta: Metadata(
            id: 'host-task',
            createdAt: now,
            updatedAt: now,
            dateFrom: now,
            dateTo: now,
          ),
          data: TaskData(
            title: 'Host',
            status: TaskStatus.open(id: 's', createdAt: now, utcOffset: 0),
            dateFrom: now,
            dateTo: now,
            statusHistory: const [],
          ),
        );
        // The overridden controller still runs EntryController's field
        // initializers, which resolve these from getIt.
        getIt.registerSingleton<EditorStateService>(MockEditorStateService());
        final updates = MockUpdateNotifications();
        when(
          () => updates.updateStream,
        ).thenAnswer((_) => const Stream<Set<String>>.empty());
        getIt.registerSingleton<UpdateNotifications>(updates);

        await pumpAndOpenModal(
          tester,
          linkedFromId: 'host-task',
          extraOverrides: [
            entryControllerProvider(
              'host-task',
            ).overrideWith(() => _HostEntryController(hostTask)),
          ],
        );

        final context = tester.element(
          find.byType(DsActionRow).first,
        );
        final messages = AppLocalizations.of(context)!;
        expect(
          find.text(messages.taskFirstRunAddChecklist),
          findsOneWidget,
        );
        expect(find.byIcon(LottiIcons.timer), findsNothing);
        // The task's own sheet, which can also link one that exists, stands
        // in for the row that only creates.
        expect(find.text(messages.linkedTasksAdd), findsOneWidget);
        expect(find.text(messages.addActionCreateLinkedTask), findsNothing);
        // A task can hold any number of documents, so the row is always
        // offered on one.
        expect(find.text(messages.taskDocumentsAddAction), findsOneWidget);
      },
    );

    testWidgets(
      'a PROJECT host drops the Timer and the linked Task — time is tracked '
      "on the project's tasks, and those are added from its tasks panel",
      (tester) async {
        final hostProject = makeTestProject(
          id: 'host-project',
          title: 'Nest survey',
        );
        getIt.registerSingleton<EditorStateService>(MockEditorStateService());
        final updates = MockUpdateNotifications();
        when(
          () => updates.updateStream,
        ).thenAnswer((_) => const Stream<Set<String>>.empty());
        getIt.registerSingleton<UpdateNotifications>(updates);

        await pumpAndOpenModal(
          tester,
          linkedFromId: 'host-project',
          extraOverrides: [
            entryControllerProvider(
              'host-project',
            ).overrideWith(() => _HostEntryController(hostProject)),
          ],
        );

        final messages = AppLocalizations.of(
          tester.element(find.byType(DsActionRow).first),
        )!;
        expect(find.byIcon(LottiIcons.timer), findsNothing);
        expect(find.text(messages.addActionCreateLinkedTask), findsNothing);
        // Documents belong to tasks only.
        expect(find.text(messages.taskDocumentsAddAction), findsNothing);
        // The rest of the sheet stays: a note and a voice note among them.
        expect(find.text(messages.taskFirstRunWriteNote), findsOneWidget);
      },
    );

    testWidgets('a PROJECT host the caller holds decides the rows at once, '
        'with no lookup to wait for', (tester) async {
      await pumpAndOpenModal(
        tester,
        linkedFromId: 'host-project',
        host: makeTestProject(id: 'host-project', title: 'Nest survey'),
      );

      final messages = AppLocalizations.of(
        tester.element(find.byType(DsActionRow).first),
      )!;
      expect(find.byIcon(LottiIcons.timer), findsNothing);
      expect(find.text(messages.addActionCreateLinkedTask), findsNothing);
    });

    // A check-in is a standard entry for this sheet: its detail page's bar
    // opens it, and it must carry the full long tail — a timer, a linked
    // task, the clipboard's image — and nothing that only a task holds.
    testWidgets(
      'a CHECK-IN host keeps the Timer, Task and Paste rows, has no '
      'checklist or pull request row, and its image rows use its own '
      'analysis',
      (tester) async {
        final now = DateTime(2026, 8, 4);
        final hostCheckIn = CheckInEntry(
          meta: Metadata(
            id: 'host-check-in',
            createdAt: now,
            updatedAt: now,
            dateFrom: now,
            dateTo: now,
          ),
          data: const CheckInData(
            relationshipId: 'rel-1',
            interactionType: CheckInInteractionType.call,
          ),
        );
        getIt.registerSingleton<EditorStateService>(MockEditorStateService());
        final updates = MockUpdateNotifications();
        when(
          () => updates.updateStream,
        ).thenAnswer((_) => const Stream<Set<String>>.empty());
        getIt.registerSingleton<UpdateNotifications>(updates);

        final hostTrigger = MockAutomaticImageAnalysisTrigger();
        await pumpAndOpenModal(
          tester,
          linkedFromId: 'host-check-in',
          imageAnalysisTrigger: hostTrigger,
          extraOverrides: [
            entryControllerProvider(
              'host-check-in',
            ).overrideWith(() => _HostEntryController(hostCheckIn)),
            gitHubTokenStatusOverride(GitHubTokenStatus.valid),
          ],
        );

        final messages = AppLocalizations.of(
          tester.element(find.byType(DsActionRow).first),
        )!;
        expect(find.text(messages.addActionStartTimer), findsOneWidget);
        expect(find.text(messages.addActionCreateLinkedTask), findsOneWidget);
        expect(
          find.text(messages.addActionAddImageFromClipboard),
          findsOneWidget,
        );
        expect(find.text(messages.taskFirstRunAddChecklist), findsNothing);
        expect(find.text(messages.githubTrackPullRequests), findsNothing);
        expect(
          tester
              .widget<PasteImageItem>(find.byType(PasteImageItem))
              .analysisTrigger,
          same(hostTrigger),
        );
        expect(
          tester
              .widget<ImportImageItem>(find.byType(ImportImageItem))
              .analysisTrigger,
          same(hostTrigger),
        );
        // The screenshot row is listed only where capture is supported.
        if (platform.isMacOS || platform.isLinux) {
          expect(
            tester
                .widget<CreateScreenshotItem>(
                  find.byType(CreateScreenshotItem),
                )
                .analysisTrigger,
            same(hostTrigger),
          );
        }
      },
    );

    group('pull request row', () {
      final now = DateTime(2026, 8, 4);
      Task hostTask({bool tracks = false}) => Task(
        meta: Metadata(
          id: 'host-task',
          createdAt: now,
          updatedAt: now,
          dateFrom: now,
          dateTo: now,
        ),
        data: TaskData(
          title: 'Host',
          status: TaskStatus.open(id: 's', createdAt: now, utcOffset: 0),
          dateFrom: now,
          dateTo: now,
          statusHistory: const [],
          tracksPullRequests: tracks,
        ),
      );

      setUp(() {
        // The overridden controller still runs EntryController's field
        // initializers, which resolve these from getIt.
        getIt.registerSingleton<EditorStateService>(MockEditorStateService());
        final updates = MockUpdateNotifications();
        when(
          () => updates.updateStream,
        ).thenAnswer((_) => const Stream<Set<String>>.empty());
        getIt.registerSingleton<UpdateNotifications>(updates);
      });

      /// Which way in to pull requests the sheet offers, if any.
      Future<_PullRequestRow> offered(
        WidgetTester tester, {
        required GitHubTokenStatus token,
        Task? host,
        List<JournalEntity> linked = const [],
      }) async {
        final task = host ?? hostTask();
        await pumpAndOpenModal(
          tester,
          linkedFromId: task.meta.id,
          extraOverrides: [
            entryControllerProvider(
              task.meta.id,
            ).overrideWith(() => _HostEntryController(task)),
            resolvedOutgoingLinkedEntriesProvider.overrideWith(
              (ref, taskId) => linked,
            ),
            gitHubTokenStatusOverride(token),
          ],
        );
        final messages = AppLocalizations.of(
          tester.element(find.byType(DsActionRow).first),
        )!;
        final track = find.text(messages.githubTrackPullRequests).evaluate();
        final link = find.text(messages.githubLinkPullRequestTitle).evaluate();
        expect(track.length + link.length, lessThanOrEqualTo(1));
        if (track.isNotEmpty) return _PullRequestRow.track;
        return link.isNotEmpty ? _PullRequestRow.link : _PullRequestRow.none;
      }

      testWidgets(
        'offers to track pull requests on a task that does not yet, while the '
        'token is valid',
        (tester) async {
          expect(
            await offered(tester, token: GitHubTokenStatus.valid),
            _PullRequestRow.track,
          );
          expect(find.byIcon(LottiIcons.merge), findsOneWidget);
          // The slot rows keep the order they are wired in: a document,
          // then pull request tracking.
          final messages = AppLocalizations.of(
            tester.element(find.byType(DsActionRow).first),
          )!;
          expect(
            tester.getTopLeft(find.text(messages.taskDocumentsAddAction)).dy,
            lessThan(
              tester.getTopLeft(find.text(messages.githubTrackPullRequests)).dy,
            ),
          );
        },
      );

      testWidgets('is not offered without a token', (tester) async {
        expect(
          await offered(tester, token: GitHubTokenStatus.none),
          _PullRequestRow.none,
        );
      });

      testWidgets('is not offered while GitHub rejects the token', (
        tester,
      ) async {
        expect(
          await offered(tester, token: GitHubTokenStatus.rejected),
          _PullRequestRow.none,
        );
      });

      testWidgets(
        'links a pull request on a task that tracks them, also while the token '
        'is not valid',
        (tester) async {
          expect(
            await offered(
              tester,
              token: GitHubTokenStatus.rejected,
              host: hostTask(tracks: true),
            ),
            _PullRequestRow.link,
          );
        },
      );

      testWidgets(
        'links another on a task with a pull request linked before tracking was '
        'a choice',
        (tester) async {
          expect(
            await offered(
              tester,
              token: GitHubTokenStatus.valid,
              linked: [
                prEntry(clock: {'a': 1}),
              ],
            ),
            _PullRequestRow.link,
          );
        },
      );

      testWidgets('is not offered when the host is not a task', (
        tester,
      ) async {
        await pumpAndOpenModal(
          tester,
          extraOverrides: [gitHubTokenStatusOverride(GitHubTokenStatus.valid)],
        );
        final messages = AppLocalizations.of(
          tester.element(find.byType(DsActionRow).first),
        )!;
        expect(find.text(messages.githubTrackPullRequests), findsNothing);
      });
    });

    testWidgets('hides Timer item when linkedFromId is null', (tester) async {
      await pumpAndOpenModal(tester, linkedFromId: null);

      // Verify Timer item is NOT present
      expect(find.byIcon(LottiIcons.timer), findsNothing);
    });

    testWidgets('hides Event item when enableEventsFlag is false', (
      tester,
    ) async {
      // Override to disable events
      when(() => mockDb.watchConfigFlags()).thenAnswer(
        (_) => Stream<Set<ConfigFlag>>.fromIterable([
          {
            const ConfigFlag(
              name: enableEventsFlag,
              description: 'Enable Events?',
              status: false,
            ),
          },
        ]),
      );

      await pumpAndOpenModal(tester, linkedFromId: null);

      // Verify Event item is NOT present
      expect(find.byIcon(LottiIcons.calendar), findsNothing);
    });

    testWidgets(
      'hides the Event row while the flag is still loading — an unresolved '
      'flag is not permission',
      (tester) async {
        final flagController = StreamController<Set<ConfigFlag>>();
        when(
          () => mockDb.watchConfigFlags(),
        ).thenAnswer((_) => flagController.stream);

        await pumpAndOpenModal(tester, linkedFromId: null);

        expect(find.byIcon(LottiIcons.calendar), findsNothing);

        await flagController.close();
      },
    );

    testWidgets('hides the Event row when the flag stream errors', (
      tester,
    ) async {
      when(() => mockDb.watchConfigFlags()).thenAnswer(
        (_) => Stream<Set<ConfigFlag>>.error(Exception('flag backend down')),
      );

      await pumpAndOpenModal(tester, linkedFromId: null);

      expect(find.byIcon(LottiIcons.calendar), findsNothing);
    });

    for (final host in <JournalEntity>[
      testTask,
      testTextEntry,
      testRehearsalEvent,
      makeTestProject(),
    ]) {
      testWidgets(
        'offers Paste on a ${host.runtimeType}, reading the clipboard '
        'only once it is tapped',
        (tester) async {
          var reads = 0;
          await pumpAndOpenModal(
            tester,
            linkedFromId: host.meta.id,
            host: host,
            extraOverrides: [
              gitHubTokenStatusOverride(GitHubTokenStatus.valid),
              clipboardImageReaderProvider.overrideWithValue(() async {
                reads++;
                return null;
              }),
            ],
          );
          final paste = find.text('Paste an image');
          expect(paste, findsOneWidget);
          expect(reads, 0, reason: 'opening the sheet is not a paste');

          await tester.ensureVisible(paste);
          await tester.pumpAndSettle();
          await tester.tap(paste);
          await tester.pumpAndSettle();

          expect(reads, 1);
          expect(paste, findsNothing);
          expect(
            find.text("Couldn't paste an image from the clipboard"),
            findsOneWidget,
          );
        },
      );
    }

    testWidgets('displays correct icons for all standard menu items', (
      tester,
    ) async {
      await pumpAndOpenModal(
        tester,
        linkedFromId: 'test-id',
        categoryId: 'test-category',
      );

      // Verify core icons are present
      expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
      expect(find.byIcon(LottiIcons.addTask), findsOneWidget);
      expect(find.byIcon(LottiIcons.mic), findsOneWidget);
      expect(find.byIcon(LottiIcons.timer), findsOneWidget);
      expect(find.byIcon(LottiIcons.note), findsOneWidget);
    });
  });
}
