import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/config_flag_placement.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/config_flags_on_flags_page.dart';
import '../mocks/mocks.dart';
import 'test_utils.dart';

final expectedFlags = <ConfigFlag>{
  const ConfigFlag(
    name: privateFlag,
    description: 'Show private entries?',
    status: true,
  ),
  const ConfigFlag(
    name: enableHomeWidgetsFlag,
    description: 'Enable home screen widgets?',
    status: false,
  ),
  const ConfigFlag(
    name: homeWidgetTitlesFlag,
    description: 'Show task titles in home screen widgets?',
    status: false,
  ),
  const ConfigFlag(
    name: enableVoiceNoteInboxFlag,
    description: 'List voice notes without a task in the bell?',
    status: false,
  ),
  const ConfigFlag(
    name: recordLocationFlag,
    description: 'Record geolocation?',
    status: false,
  ),
  // enableSyncFlag removed; enableMatrixFlag is the source of truth for sync visibility
  const ConfigFlag(
    name: enableMatrixFlag,
    description: 'Enable Matrix Sync',
    status: false,
  ),
  const ConfigFlag(
    name: enableTooltipFlag,
    description: 'Enable Tooltips',
    status: true,
  ),
  const ConfigFlag(
    name: enableAiStreamingFlag,
    description: 'Enable AI streaming responses?',
    status: true,
  ),
  const ConfigFlag(
    name: enableQueryChatFlag,
    description: 'Enable experimental task, project and category chat?',
    status: false,
  ),
  const ConfigFlag(
    name: enableAiSummaryTtsFlag,
    description: 'Enable local AI summary playback?',
    status: true,
  ),
  const ConfigFlag(
    name: enableCompanionFlag,
    description: 'Show the companion character beside spoken summaries?',
    status: true,
  ),
  const ConfigFlag(
    name: enableFrontAgentFlag,
    description:
        'Enable the companion chat: ask anything, she finds who knows?',
    status: false,
  ),
  const ConfigFlag(
    name: resendAttachments,
    description: 'Resend Attachments',
    status: false,
  ),
  const ConfigFlag(
    name: enableLoggingFlag,
    description: 'Enable logging?',
    status: false,
  ),
  const ConfigFlag(
    name: enableHabitsPageFlag,
    description: 'Enable Habits Page?',
    status: false,
  ),
  const ConfigFlag(
    name: enableDashboardsPageFlag,
    description: 'Enable Dashboards Page?',
    status: false,
  ),
  const ConfigFlag(
    name: enableUnifiedGoalsFlag,
    description: 'Enable unified Goals page?',
    status: true,
  ),
  const ConfigFlag(
    name: enableDailyOsPageFlag,
    description: 'Enable DailyOS Page?',
    status: true,
  ),
  const ConfigFlag(
    name: enableNotificationsFlag,
    description: 'Enable notifications?',
    status: false,
  ),
  // The per-kind switches narrow what the master flag lets through, so they
  // seed on; the wording switch seeds off (ADR 0074).
  const ConfigFlag(
    name: notifyTaskSuggestionsFlag,
    description: 'Notify about task suggestions?',
    status: true,
  ),
  const ConfigFlag(
    name: notifyCheckInRemindersFlag,
    description: 'Notify about check-in reminders?',
    status: true,
  ),
  const ConfigFlag(
    name: notifyGoalAlertsFlag,
    description: 'Notify when a goal slips?',
    status: true,
  ),
  const ConfigFlag(
    name: notifyHabitRemindersFlag,
    description: 'Notify with habit reminders?',
    status: true,
  ),
  const ConfigFlag(
    name: notifyHabitAutoCompletionsFlag,
    description: 'Notify about auto-completed habits?',
    status: true,
  ),
  const ConfigFlag(
    name: notifySyncConflictsFlag,
    description: 'Notify about sync conflicts?',
    status: true,
  ),
  const ConfigFlag(
    name: showTaskBadgeFlag,
    description: 'Show the task count on the app icon?',
    status: true,
  ),
  const ConfigFlag(
    name: notifyAgentCopyFlag,
    description: "Word alerts in the agent's own words?",
    status: false,
  ),
  const ConfigFlag(
    name: enableEventsFlag,
    description: 'Enable Events?',
    status: false,
  ),
  const ConfigFlag(
    name: enableRelationshipsFlag,
    description: 'Enable People Page?',
    status: false,
  ),
  const ConfigFlag(
    name: enableSessionRatingsFlag,
    description: 'Enable session ratings?',
    status: false,
  ),
  const ConfigFlag(
    name: enableProjectsFlag,
    description: 'Enable Projects?',
    status: false,
  ),
  for (final domain in LogDomain.values)
    ConfigFlag(
      name: domain.flagName,
      description: 'Log ${domain.label}',
      status: domain.defaultEnabled,
    ),
  const ConfigFlag(
    name: logSlowQueriesFlag,
    description: 'Log slow database queries',
    status: false,
  ),
  const ConfigFlag(
    name: enableWhatsNewFlag,
    description: "Enable What's New feature?",
    status: false,
  ),
  const ConfigFlag(
    name: dailyOsOnboardingEnabledFlag,
    description: 'Enable the Daily OS onboarding walkthrough?',
    status: false,
  ),
  const ConfigFlag(
    name: enableTaskDocumentsFlag,
    description: 'Enable task documents?',
    status: true,
  ),
  const ConfigFlag(
    name: enableForkHealingFlag,
    description: 'Enable agent fork healing?',
    status: false,
  ),
  const ConfigFlag(
    name: enableTimeTunnelFlag,
    description: 'Enable the time tunnel?',
    status: false,
  ),
  const ConfigFlag(
    name: enableTimeTunnelFlightFlag,
    description: 'Fly through the time tunnel from memory to memory?',
    status: false,
  ),
  const ConfigFlag(
    name: enableYearInSpaceFlag,
    description: 'Enable the year in space?',
    status: false,
  ),
};

void main() {
  setUpAll(registerJournalDbTestFallbacks);

  JournalDb? db;
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockLoggingService = MockDomainLogger();
  late Directory testDirectory;

  group('JournalDb config flags - ', () {
    // The expensive ~40-step migration ladder runs once for the whole file;
    // each test re-uses the instance and starts clean via clearAllTables.
    setUpAll(() async {
      db = JournalDb(inMemoryDatabase: true);
    });

    setUp(() async {
      testDirectory = setupTestDirectory();
      reset(mockLoggingService);
      registerJournalDbTestServices(
        updateNotifications: mockUpdateNotifications,
        loggingService: mockLoggingService,
        documentsDirectory: testDirectory,
      );
      await clearAllTables(db!);
      await initConfigFlags(db!, inMemoryDatabase: true);
    });

    tearDown(() async {
      unregisterJournalDbTestServices();
      if (testDirectory.existsSync()) {
        testDirectory.deleteSync(recursive: true);
      }
    });

    tearDownAll(() async {
      await db?.close();
      await getIt.reset();
    });

    group('versioned flag writes', () {
      const before = ConfigFlag(
        name: 'versioned',
        description: 'A',
        status: true,
      );
      const after = ConfigFlag(
        name: 'versioned',
        description: 'B',
        status: false,
      );

      test('queued local edits advance past a future received stamp', () async {
        await db!.applyConfigFlagVersion(before, updatedAt: 300);
        final a = db!.saveLocalConfigFlag(after, timestamp: 200);
        final b = db!.saveLocalConfigFlag(before, timestamp: 200);
        expect((await a).updatedAt, 301);
        expect((await b).updatedAt, 302);
        final stale = await db!.applyConfigFlagVersion(after, updatedAt: 301);
        expect(stale.applied, isFalse);
        expect(await db!.getConfigFlagByName(before.name), before);
        final stamp = await db!
            .customSelect(
              "SELECT updated_at FROM config_flag_versions WHERE name = 'versioned'",
            )
            .getSingle();
        expect(stamp.read<int>('updated_at'), 302);
        final noOp = await db!.saveLocalConfigFlag(before, timestamp: 999);
        expect(noOp.applied, isFalse);
        expect(noOp.updatedAt, 302);
      });

      test('stamped flags list each versioned flag with its stamp, and leave '
          'out a flag no version stamps', () async {
        await db!.applyConfigFlagVersion(before, updatedAt: 300);
        await db!.insertFlagIfNotExists(
          const ConfigFlag(
            name: 'unversioned',
            description: 'Never changed since stamps',
            status: true,
          ),
        );

        expect(await db!.stampedConfigFlags(), [
          (flag: before, updatedAt: 300),
        ]);
      });

      test(
        'stamp failure rolls back payload and cache before a retry',
        () async {
          await db!.applyConfigFlagVersion(before, updatedAt: 100);
          await db!.customStatement(
            'CREATE TRIGGER reject_flag_stamp BEFORE INSERT ON config_flag_versions '
            "WHEN NEW.name = 'versioned' BEGIN "
            "SELECT RAISE(ABORT, 'injected flag stamp failure'); END",
          );
          addTearDown(
            () =>
                db!.customStatement('DROP TRIGGER IF EXISTS reject_flag_stamp'),
          );
          await expectLater(
            db!.applyConfigFlagVersion(after, updatedAt: 200),
            throwsA(isA<Exception>()),
          );
          expect(await db!.getConfigFlagByName(before.name), before);
          final row = await (db!.select(
            db!.configFlags,
          )..where((row) => row.name.equals(before.name))).getSingle();
          expect(row, before);
          final stamp = await db!
              .customSelect(
                "SELECT updated_at FROM config_flag_versions WHERE name = 'versioned'",
              )
              .getSingle();
          expect(stamp.read<int>('updated_at'), 100);
          await db!.customStatement('DROP TRIGGER reject_flag_stamp');
          expect(
            (await db!.applyConfigFlagVersion(after, updatedAt: 200)).applied,
            isTrue,
          );
          expect(await db!.getConfigFlagByName(before.name), after);
        },
      );

      test(
        'status wins a stamp tie before description and flags stay independent',
        () async {
          await db!.applyConfigFlagVersion(before, updatedAt: 100);
          expect(
            (await db!.applyConfigFlagVersion(after, updatedAt: 100)).applied,
            isFalse,
          );
          final renamed = before.copyWith(description: 'Z');
          expect(
            (await db!.applyConfigFlagVersion(renamed, updatedAt: 100)).applied,
            isTrue,
          );
          expect(
            (await db!.applyConfigFlagVersion(before, updatedAt: 100)).applied,
            isFalse,
          );
          final other = after.copyWith(name: 'other-versioned');
          expect(
            (await db!.applyConfigFlagVersion(other, updatedAt: 1)).applied,
            isTrue,
          );
          expect(await db!.getConfigFlagByName(before.name), renamed);
          expect(await db!.getConfigFlagByName(other.name), other);
          expect(await db!.deleteConfigFlag(before.name), isTrue);
          final remaining = await db!
              .customSelect(
                "SELECT name FROM config_flag_versions WHERE name = 'versioned'",
              )
              .get();
          expect(remaining, isEmpty);
        },
      );
    });

    group('watchConfigFlags before flags loaded -', () {
      test('emits flags after async bootstrap when not yet loaded', () async {
        // Create a fresh db that has NOT had initConfigFlags called yet.
        final freshDb = JournalDb(inMemoryDatabase: true);
        addTearDown(freshDb.close);

        // watchConfigFlags is called before flags are loaded; it should still
        // emit a non-null set (possibly empty on a bare db, but no crash).
        final flags = await freshDb.watchConfigFlags().first;
        expect(flags, isNotNull);
      });
    });

    test(
      'Config flags are initialized as expected',
      () async {
        final flags = await db?.watchConfigFlags().first;
        expect(flags, expectedFlags);
      },
    );

    test(
      'every initialized flag has exactly one settings home',
      () async {
        // The authoring guard behind the Sections / Notifications / Config
        // Flags split: a flag `initConfigFlags` creates but no page lists is a
        // stored value no user can ever reach, and one two pages list is a
        // value that can disagree with itself across two screens.
        //
        // Placed here rather than beside any page because this is where
        // the definition lives — the test above proves `expectedFlags` is
        // what a real database ends up holding, so adding a flag forces an
        // edit here and this assertion then demands it be given a home.
        final stored = (await db!.watchConfigFlags().first)
            .map((flag) => flag.name)
            .toSet();

        // The per-domain logging toggles and the slow-query switch have
        // their own surface (Advanced → Logging), so neither list carries
        // them.
        final loggingOwned = {
          for (final domain in LogDomain.values) domain.flagName,
          logSlowQueriesFlag,
        };

        final pages = {
          'Sections': sectionFlags.toSet(),
          'Notifications': notificationSettingsFlags.toSet(),
          'Config Flags': configFlagsOnFlagsPage.toSet(),
        };

        for (final (index, page) in pages.entries.indexed) {
          for (final other in pages.entries.skip(index + 1)) {
            expect(
              page.value.intersection(other.value),
              isEmpty,
              reason:
                  'a flag must not be listed on both ${page.key} and '
                  '${other.key}',
            );
          }
        }
        final listed = pages.values.expand((flags) => flags).toSet();
        expect(
          stored.difference(listed).difference(loggingOwned),
          isEmpty,
          reason: 'flag created by initConfigFlags with no settings row',
        );
        expect(
          listed.difference(stored),
          isEmpty,
          reason: 'settings row for a flag initConfigFlags never creates',
        );
      },
    );

    test(
      'ConfigFlag can be retrieved by name',
      () async {
        expect(
          await db?.getConfigFlagByName(recordLocationFlag),
          const ConfigFlag(
            name: recordLocationFlag,
            description: 'Record geolocation?',
            status: false,
          ),
        );

        final flag = await db?.getConfigFlagByName(recordLocationFlag);
        await db?.upsertConfigFlag(flag!.copyWith(status: !flag.status));

        expect(
          await db?.getConfigFlagByName(recordLocationFlag),
          const ConfigFlag(
            name: recordLocationFlag,
            description: 'Record geolocation?',
            status: true,
          ),
        );

        expect(await db?.getConfigFlagByName('invalid'), null);
      },
    );

    test(
      'watchConfigFlag returns correct flag status as a stream',
      () async {
        final existingFlag = await db!.getConfigFlagByName(recordLocationFlag);
        await db!.upsertConfigFlag(existingFlag!.copyWith(status: false));

        final emittedValuesFuture = db!
            .watchConfigFlag(recordLocationFlag)
            .take(2)
            .toList();
        await db!.upsertConfigFlag(existingFlag.copyWith(status: true));

        expect(await emittedValuesFuture, [false, true]);
      },
    );

    test(
      'watchConfigFlags emits updates from the shared in-memory snapshot',
      () async {
        final existingFlag = await db!.getConfigFlagByName(recordLocationFlag);
        await db!.upsertConfigFlag(existingFlag!.copyWith(status: false));

        final emittedFlagsFuture = db!.watchConfigFlags().take(2).toList();
        await db!.upsertConfigFlag(existingFlag.copyWith(status: true));
        final emittedFlags = await emittedFlagsFuture;
        final initialFlags = emittedFlags.first;
        expect(
          initialFlags
              .singleWhere((flag) => flag.name == recordLocationFlag)
              .status,
          false,
        );
        final updatedFlags = emittedFlags.last;

        expect(
          updatedFlags
              .singleWhere((flag) => flag.name == recordLocationFlag)
              .status,
          true,
        );
      },
    );

    test(
      'getConfigFlag retrieves flag value correctly',
      () async {
        expect(await db?.getConfigFlag(privateFlag), true);
        expect(await db?.getConfigFlag(recordLocationFlag), false);
        expect(await db?.getConfigFlag('non-existent-flag'), false);
      },
    );

    test(
      'upsertConfigFlag updates existing flag or inserts new one',
      () async {
        // Update existing flag
        const newFlag = ConfigFlag(
          name: recordLocationFlag,
          description: 'Record geolocation?',
          status: true,
        );

        await db?.upsertConfigFlag(newFlag);
        expect(
          await db?.getConfigFlagByName(recordLocationFlag),
          newFlag,
        );

        // Insert new flag
        const customFlag = ConfigFlag(
          name: 'custom_flag_test',
          description: 'Custom flag for testing',
          status: true,
        );

        await db?.upsertConfigFlag(customFlag);
        expect(
          await db?.getConfigFlagByName('custom_flag_test'),
          customFlag,
        );
      },
    );

    test(
      'insertFlagIfNotExists inserts only if flag does not exist',
      () async {
        // Try to insert existing flag with different status
        const existingFlag = ConfigFlag(
          name: privateFlag,
          description: 'Show private entries?',
          status: false, // Original is true
        );

        await db?.insertFlagIfNotExists(existingFlag);

        // Should still have the original value
        expect(
          await db?.getConfigFlagByName(privateFlag),
          const ConfigFlag(
            name: privateFlag,
            description: 'Show private entries?',
            status: true,
          ),
        );

        // Insert a new flag
        const newTestFlag = ConfigFlag(
          name: 'test_new_flag',
          description: 'Test new flag insertion',
          status: true,
        );

        await db?.insertFlagIfNotExists(newTestFlag);
        expect(
          await db?.getConfigFlagByName('test_new_flag'),
          newTestFlag,
        );
      },
    );

    group('watchConfigFlags bootstrap failure -', () {
      test(
        'bootstrap errors surface on the stream instead of going unhandled',
        () async {
          final throwingDb = _BootstrapThrowingJournalDb();
          addTearDown(throwingDb.close);

          await expectLater(
            throwingDb.watchConfigFlags().first,
            throwsStateError,
          );
        },
      );
    });

    group('config flags bootstrap -', () {
      test(
        'getConfigFlag bootstraps and loads persisted flags into the cache',
        () async {
          // Persist a flag directly via SQL so the in-memory cache does NOT
          // know about it, then force a fresh bootstrap on a new JournalDb
          // sharing nothing with `db`.
          final freshDb = JournalDb(inMemoryDatabase: true);
          addTearDown(freshDb.close);

          // Seed a flag row before any bootstrap so the bootstrap's
          // listConfigFlags() returns a non-empty set, exercising the
          // change-detection + cache-replacement branch.
          await freshDb
              .into(freshDb.configFlags)
              .insert(
                const ConfigFlag(
                  name: 'bootstrap-test-flag',
                  description: 'Bootstrap test flag',
                  status: true,
                ),
              );

          // Reset the in-memory cache state is not exposed; instead use a
          // brand-new db and read through getConfigFlag which triggers
          // _ensureConfigFlagsLoaded -> _replaceConfigFlags.
          final value = await freshDb.getConfigFlag('bootstrap-test-flag');
          expect(value, isTrue);
          expect(await freshDb.getConfigFlag('missing-flag'), isFalse);
        },
      );

      test(
        'a failed bootstrap is not cached — the next read retries and '
        'succeeds once the underlying query recovers',
        () async {
          final flakyDb = _FlakyBootstrapJournalDb();
          addTearDown(flakyDb.close);

          // The async bootstrap failure propagates to the caller…
          await expectLater(
            flakyDb.getConfigFlag('retry-flag'),
            throwsA(anything),
          );

          // …but must reset the bootstrap future so this read starts a
          // fresh load instead of replaying the cached failure.
          flakyDb.failBootstrap = false;
          await flakyDb
              .into(flakyDb.configFlags)
              .insert(
                const ConfigFlag(
                  name: 'retry-flag',
                  description: 'Retry flag',
                  status: true,
                ),
              );
          expect(await flakyDb.getConfigFlag('retry-flag'), isTrue);
        },
      );
    });
  });
}

/// Forces the lazy config-flag bootstrap to fail so the stream error path
/// in `watchConfigFlags` is exercised.
class _BootstrapThrowingJournalDb extends JournalDb {
  new() : super(inMemoryDatabase: true);

  @override
  drift.Selectable<ConfigFlag> listConfigFlags() {
    throw StateError('config flags unavailable');
  }
}

/// Fails the config-flag bootstrap *asynchronously* (the query itself
/// errors, unlike [_BootstrapThrowingJournalDb]'s synchronous throw) so the
/// bootstrap future's failure-reset path is exercised; flipping
/// [failBootstrap] lets the same instance recover afterwards.
class _FlakyBootstrapJournalDb extends JournalDb {
  new() : super(inMemoryDatabase: true);

  bool failBootstrap = true;

  @override
  drift.Selectable<ConfigFlag> listConfigFlags() {
    if (failBootstrap) {
      // Querying a non-existent table fails when the statement runs, which
      // is after the bootstrap future has been installed.
      return customSelect('SELECT * FROM no_such_table').map(
        (_) => throw StateError('unreachable - the query itself fails'),
      );
    }
    return super.listConfigFlags();
  }
}
