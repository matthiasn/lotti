// ignore_for_file: cascade_invocations

import 'dart:async';

import 'package:easy_debounce/easy_debounce.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/theming/state/theming_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/theming_settings_keys.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

/// Elapses past the controller's initial `_loadThemeMode` load and settles
/// microtasks — the shared init-wait for every fakeAsync test here.
void waitForInit(FakeAsync async) {
  async
    ..elapse(const Duration(milliseconds: 100))
    ..flushMicrotasks();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemingController', () {
    late MockOutboxService outboxService;
    late MockSettingsDb settingsDb;
    late MockJournalDb journalDb;
    late MockDomainLogger mockDomainLogger;
    late MockUpdateNotifications mockUpdateNotifications;
    late StreamController<bool> tooltipController;
    late StreamController<Set<String>> notificationsController;
    late ProviderContainer container;
    late Future<String?> Function() themeModeLoader;

    setUpAll(() {
      registerFallbackValue(
        const SyncMessage.themingSelection(
          lightThemeName: '',
          darkThemeName: '',
          themeMode: '',
          updatedAt: 0,
          status: SyncEntryStatus.update,
        ),
      );
      registerFallbackValue(StackTrace.empty);
    });

    setUp(() async {
      outboxService = MockOutboxService();
      mockDomainLogger = MockDomainLogger();

      tooltipController = StreamController<bool>.broadcast();
      notificationsController = StreamController<Set<String>>.broadcast();
      themeModeLoader = () async => 'system';

      final mocks = await setUpTestGetIt(
        additionalSetup: () {
          GetIt.I.allowReassignment = true;
          GetIt.I
            ..registerSingleton<OutboxService>(outboxService)
            // The helper registers a real DomainLogger; these tests verify
            // error() calls, so reassign it with a mock.
            ..registerSingleton<DomainLogger>(mockDomainLogger);
        },
      );
      settingsDb = mocks.settingsDb;
      journalDb = mocks.journalDb;
      mockUpdateNotifications = mocks.updateNotifications;

      // Override the helper's defaults with this file's behaviors.
      when(
        () => mockUpdateNotifications.updateStream,
      ).thenAnswer((_) => notificationsController.stream);
      when(
        () => settingsDb.itemByKey(themeModeKey),
      ).thenAnswer((_) => themeModeLoader());
      // The outbound sync message round-trips the scheme names a legacy
      // device last stored; nothing stored by default.
      when(
        () => settingsDb.itemsByKeys(any()),
      ).thenAnswer((_) async => <String, String?>{});
      when(
        () => journalDb.watchConfigFlag(enableTooltipFlag),
      ).thenAnswer((_) => tooltipController.stream);
      when(
        () => outboxService.enqueueMessage(any<SyncMessage>()),
      ).thenAnswer((_) async {});
      when(
        () => mockDomainLogger.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(named: 'subDomain'),
        ),
      ).thenAnswer((_) async {});

      container = ProviderContainer(overrides: getItServiceOverrides());
    });

    tearDown(() async {
      EasyDebounce.cancelAll();
      await tooltipController.close();
      await notificationsController.close();
      container.dispose();
      await tearDownTestGetIt();
    });

    group('themingControllerProvider', () {
      test('initial state carries the design-system theme pair', () {
        final state = container.read(themingControllerProvider);
        expect(state.themeMode, equals(ThemeMode.system));
        expect(state.darkTheme!.brightness, Brightness.dark);
        expect(state.lightTheme!.brightness, Brightness.light);
        // The one theme is the design system's: the scaffold background must
        // be the token surface, not a scheme-derived Material color — this is
        // the regression the FlexColorScheme removal exists to prevent.
        expect(
          state.darkTheme!.scaffoldBackgroundColor,
          dsTokensDark.colors.background.level01,
        );
        expect(
          state.lightTheme!.extension<DsTokens>(),
          isNotNull,
          reason: 'token components resolve context.designTokens from here',
        );
      });

      test('dark theme text carries the emoji font fallback', () {
        // Skia has no automatic color-emoji fallback on Linux; without this
        // chain the sync verification emoji row renders as tofu.
        final state = container.read(themingControllerProvider);
        expect(
          state.darkTheme!.textTheme.bodyMedium!.fontFamilyFallback,
          contains('Noto Color Emoji'),
        );
      });

      test('loads saved theme mode on init', () {
        fakeAsync((async) {
          themeModeLoader = () async => 'dark';

          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);

          expect(states.last.themeMode, equals(ThemeMode.dark));
        });
      });

      test('late local commit cannot enqueue into a replacement profile', () {
        fakeAsync((async) {
          final committed = Completer<SavedSettingsGroup>();
          when(
            () => settingsDb.saveLocalSettingsGroup(
              any(),
              stampKey: any(named: 'stampKey'),
              timestamp: any(named: 'timestamp'),
              retainedDefaults: any(named: 'retainedDefaults'),
            ),
          ).thenAnswer((_) => committed.future);
          final controller = container.read(themingControllerProvider.notifier);
          waitForInit(async);
          controller.onThemeSelectionChanged({ThemeMode.dark});
          container.dispose();
          final replacementOutbox = MockOutboxService();
          when(
            () => replacementOutbox.enqueueMessage(any<SyncMessage>()),
          ).thenAnswer((_) async {});
          GetIt.I.registerSingleton<OutboxService>(replacementOutbox);
          committed.complete((
            updatedAt: 2000,
            values: {
              lightSchemeNameKey: 'Indigo',
              darkSchemeNameKey: 'Shark',
              themeModeKey: 'dark',
            },
          ));
          async.elapse(const Duration(seconds: 1));
          verifyNever(() => outboxService.enqueueMessage(any()));
          verifyNever(() => replacementOutbox.enqueueMessage(any()));
          // Teardown owns this replacement container, not the disposed profile.
          container = ProviderContainer(overrides: getItServiceOverrides());
        }, initialTime: DateTime(2026));
      });

      test('local theme version waits for commit before publishing', () {
        fakeAsync((async) {
          final committed = Completer<SavedSettingsGroup>();
          when(
            () => settingsDb.saveLocalSettingsGroup(
              any(),
              stampKey: any(named: 'stampKey'),
              timestamp: any(named: 'timestamp'),
              retainedDefaults: any(named: 'retainedDefaults'),
            ),
          ).thenAnswer((_) => committed.future);
          final controller = container.read(themingControllerProvider.notifier);
          waitForInit(async);
          controller.onThemeSelectionChanged({ThemeMode.dark});
          async.elapse(const Duration(seconds: 1));
          verifyNever(() => outboxService.enqueueMessage(any()));
          committed.complete((
            updatedAt: 2000,
            values: {
              lightSchemeNameKey: 'Indigo',
              darkSchemeNameKey: 'Shark',
              themeModeKey: 'dark',
            },
          ));
          async.flushMicrotasks();
          async.elapse(const Duration(milliseconds: 250));
          final message =
              verify(
                    () => outboxService.enqueueMessage(captureAny()),
                  ).captured.single
                  as SyncThemingSelection;
          expect(message.updatedAt, 2000);
          expect(message.lightThemeName, 'Indigo');
          expect(message.darkThemeName, 'Shark');
          expect(message.themeMode, 'dark');
        }, initialTime: DateTime(2026));
      });

      test('failed local theme commit is logged without publishing', () {
        fakeAsync((async) {
          final error = StateError('injected preference write failure');
          when(
            () => settingsDb.saveLocalSettingsGroup(
              any(),
              stampKey: any(named: 'stampKey'),
              timestamp: any(named: 'timestamp'),
              retainedDefaults: any(named: 'retainedDefaults'),
            ),
          ).thenAnswer((_) async => throw error);
          final controller = container.read(themingControllerProvider.notifier);
          waitForInit(async);
          controller.onThemeSelectionChanged({ThemeMode.dark});
          async.elapse(const Duration(seconds: 1));
          verifyNever(() => outboxService.enqueueMessage(any()));
          verify(
            () => mockDomainLogger.error(
              LogDomain.theming,
              error,
              stackTrace: any(named: 'stackTrace'),
              subDomain: 'persist',
            ),
          ).called(1);
        }, initialTime: DateTime(2026));
      });

      test('theme debounce publishes its commit despite a remote reload', () {
        fakeAsync((async) {
          final controller = container.read(themingControllerProvider.notifier);
          waitForInit(async);
          controller.onThemeSelectionChanged({ThemeMode.dark});
          async.flushMicrotasks();
          themeModeLoader = () async => 'light';
          notificationsController.add({settingsNotification});
          async.flushMicrotasks();
          expect(
            container.read(themingControllerProvider).themeMode,
            ThemeMode.light,
          );
          async.elapse(const Duration(milliseconds: 250));
          final message =
              verify(
                    () => outboxService.enqueueMessage(captureAny()),
                  ).captured.single
                  as SyncThemingSelection;
          expect(message.themeMode, 'dark');
        }, initialTime: DateTime(2026));
      });

      test('onThemeSelectionChanged updates mode and enqueues sync', () {
        fakeAsync((async) {
          final controller = container.read(themingControllerProvider.notifier);

          waitForInit(async);
          clearInteractions(outboxService);

          controller.onThemeSelectionChanged({ThemeMode.dark});

          // Wait for debounce
          async.elapse(const Duration(milliseconds: 400));
          async.flushMicrotasks();

          final state = container.read(themingControllerProvider);
          expect(state.themeMode, equals(ThemeMode.dark));

          verify(
            () => settingsDb.saveLocalSettingsGroup(
              {themeModeKey: 'dark'},
              stampKey: themePrefsUpdatedAtKey,
              timestamp: any(named: 'timestamp'),
              retainedDefaults: any(named: 'retainedDefaults'),
            ),
          ).called(1);

          final captured = verify(
            () => outboxService.enqueueMessage(captureAny()),
          ).captured;
          expect(captured.length, 1);

          final message = captured.first as SyncThemingSelection;
          expect(message.themeMode, 'dark');
          // The scheme-name fields survive for wire compatibility with app
          // versions that still selected FlexColorScheme themes; with
          // nothing stored, the legacy default goes out so an old receiver
          // is told nothing new.
          expect(message.lightThemeName, kLegacyDefaultThemeName);
          expect(message.darkThemeName, kLegacyDefaultThemeName);
          expect(message.status, SyncEntryStatus.update);
        });
      });

      test('round-trips stored legacy scheme names in outbound sync', () {
        fakeAsync((async) {
          // A legacy device synced its custom schemes here earlier. A
          // mode-only change from this version must echo those names back —
          // sending a constant reset the older device's picks to its
          // fallback scheme.
          when(
            () => settingsDb.itemsByKeys(any()),
          ).thenAnswer(
            (_) async => <String, String?>{
              lightSchemeNameKey: 'Sakura',
              darkSchemeNameKey: 'Shark',
            },
          );

          final controller = container.read(themingControllerProvider.notifier);

          waitForInit(async);
          clearInteractions(outboxService);

          controller.onThemeSelectionChanged({ThemeMode.light});

          async.elapse(const Duration(milliseconds: 400));
          async.flushMicrotasks();

          final captured = verify(
            () => outboxService.enqueueMessage(captureAny()),
          ).captured;
          final message = captured.first as SyncThemingSelection;
          expect(message.lightThemeName, 'Sakura');
          expect(message.darkThemeName, 'Shark');
          expect(message.themeMode, 'light');
        });
      });

      test('onThemeSelectionChanged with empty set throws and persists '
          'nothing', () {
        fakeAsync((async) {
          final controller = container.read(themingControllerProvider.notifier);

          waitForInit(async);
          clearInteractions(settingsDb);
          clearInteractions(outboxService);

          // The impl reads `modes.first`, so an empty selection set surfaces
          // a StateError rather than silently mutating state. This documents
          // the current (uncovered) crash path: a SegmentedButton must never
          // emit an empty set. If a defensive guard is added to the impl,
          // this expectation should change to a no-op.
          expect(
            () => controller.onThemeSelectionChanged(<ThemeMode>{}),
            throwsStateError,
          );

          // Nothing was persisted or enqueued on the failed call.
          verifyNever(
            () => settingsDb.saveLocalSettingsGroup(
              any(),
              stampKey: themePrefsUpdatedAtKey,
              timestamp: any(named: 'timestamp'),
              retainedDefaults: any(named: 'retainedDefaults'),
            ),
          );
          async.elapse(const Duration(milliseconds: 400));
          async.flushMicrotasks();
          verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
        });
      });

      test('debouncing - rapid changes send only final state', () {
        fakeAsync((async) {
          final controller = container.read(themingControllerProvider.notifier);

          waitForInit(async);
          clearInteractions(outboxService);

          controller
            ..onThemeSelectionChanged({ThemeMode.light})
            ..onThemeSelectionChanged({ThemeMode.dark});

          // Wait for debounce
          async.elapse(const Duration(milliseconds: 300));
          async.flushMicrotasks();

          // Verify enqueueMessage called exactly once (debounced)
          final captured = verify(
            () => outboxService.enqueueMessage(captureAny()),
          ).captured;
          expect(captured.length, 1);

          // Verify message contains the final mode
          final message = captured.first as SyncThemingSelection;
          expect(message.themeMode, 'dark');
        });
      });

      test('reloads theme mode when sync updates arrive', () {
        fakeAsync((async) {
          var callCount = 0;
          themeModeLoader = () async {
            callCount++;
            return callCount == 1 ? 'system' : 'dark';
          };

          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);
          expect(states.last.themeMode, ThemeMode.system);

          clearInteractions(settingsDb);
          clearInteractions(outboxService);

          // Trigger reload via settings notification
          notificationsController.add({settingsNotification});

          async.elapse(const Duration(milliseconds: 200));
          async.flushMicrotasks();

          // Verify the synced mode was applied…
          verify(() => settingsDb.itemByKey(themeModeKey)).called(1);
          expect(states.last.themeMode, ThemeMode.dark);

          // …and NO sync message was enqueued (synced changes don't re-sync)
          verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
        });
      });
    });

    group('enableTooltipsProvider', () {
      test('initial state is loading', () {
        final state = container.read(enableTooltipsProvider);
        expect(state, const AsyncValue<bool>.loading());
      });

      test('emits true when flag is enabled', () {
        fakeAsync((async) {
          final states = <AsyncValue<bool>>[];
          container.listen(
            enableTooltipsProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          async.flushMicrotasks();

          tooltipController.add(true);
          async.flushMicrotasks();

          expect(states.last.hasValue, isTrue);
          expect(states.last.value, isTrue);
        });
      });

      test('emits false when flag is disabled', () {
        fakeAsync((async) {
          final states = <AsyncValue<bool>>[];
          container.listen(
            enableTooltipsProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          async.flushMicrotasks();

          tooltipController.add(false);
          async.flushMicrotasks();

          expect(states.last.hasValue, isTrue);
          expect(states.last.value, isFalse);
        });
      });

      test('handles stream errors', () async {
        final error = Exception('Database error');
        final completer = Completer<void>();

        container.listen(
          enableTooltipsProvider,
          (_, next) {
            if (next.hasError && !completer.isCompleted) {
              completer.complete();
            }
          },
        );

        tooltipController.addError(error);

        // Error propagation is deterministic (addError -> provider error ->
        // listener completes the completer on a microtask), so await directly
        // rather than racing a real wall-clock timeout (fake-time policy).
        await completer.future;

        final state = container.read(enableTooltipsProvider);
        expect(state.hasError, isTrue);
      });
    });

    group('error handling', () {
      test('handles error in _loadThemeMode and logs it', () {
        fakeAsync((async) {
          themeModeLoader = () => Future<String?>.error(
            Exception('Database error'),
          );

          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          async.elapse(const Duration(milliseconds: 200));
          async.flushMicrotasks();

          // Controller should still be in valid state (with default values)
          final state = container.read(themingControllerProvider);
          expect(state.themeMode, equals(ThemeMode.system));
          expect(state.darkTheme, isNotNull);

          // Verify error was captured
          verify(
            () => mockDomainLogger.error(
              LogDomain.theming,
              any<Object>(),
              stackTrace: any<StackTrace>(named: 'stackTrace'),
              subDomain: 'init',
            ),
          ).called(1);
        });
      });

      test('gracefully handles OutboxService not registered', () {
        fakeAsync((async) {
          GetIt.I.unregister<OutboxService>();

          final controller = container.read(themingControllerProvider.notifier);

          waitForInit(async);

          controller.onThemeSelectionChanged({ThemeMode.dark});

          async.elapse(const Duration(milliseconds: 400));
          async.flushMicrotasks();

          // The missing OutboxService only skips sync enqueueing — the
          // local state change and persistence still happen.
          final state = container.read(themingControllerProvider);
          expect(state.themeMode, ThemeMode.dark);
          verify(
            () => settingsDb.saveLocalSettingsGroup(
              {themeModeKey: 'dark'},
              stampKey: themePrefsUpdatedAtKey,
              timestamp: any(named: 'timestamp'),
              retainedDefaults: any(named: 'retainedDefaults'),
            ),
          ).called(1);
        });
      });

      test('ignores notifications without settingsNotification key', () {
        fakeAsync((async) {
          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);

          clearInteractions(settingsDb);

          // Emit unrelated notification
          notificationsController.add({'unrelated_notification'});

          waitForInit(async);

          // Verify settings were NOT reloaded
          verifyNever(() => settingsDb.itemByKey(themeModeKey));
        });
      });

      test('handles error during theme reload from sync and logs it', () {
        fakeAsync((async) {
          var callCount = 0;
          themeModeLoader = () {
            callCount++;
            if (callCount > 1) {
              return Future<String?>.error(Exception('Reload error'));
            }
            return Future<String?>.syncValue('system');
          };

          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);

          // Trigger reload via settings notification
          notificationsController.add({settingsNotification});

          async.elapse(const Duration(milliseconds: 200));
          async.flushMicrotasks();

          // Verify error was logged
          verify(
            () => mockDomainLogger.error(
              LogDomain.theming,
              any<Object>(),
              stackTrace: any<StackTrace>(named: 'stackTrace'),
              subDomain: 'theme_prefs_reload',
            ),
          ).called(1);

          // Controller should still be in valid state
          final state = container.read(themingControllerProvider);
          expect(state, isNotNull);
        });
      });

      test('handles error in enqueueMessage and logs it', () {
        fakeAsync((async) {
          when(
            () => outboxService.enqueueMessage(any<SyncMessage>()),
          ).thenThrow(Exception('Enqueue error'));

          final controller = container.read(themingControllerProvider.notifier);

          waitForInit(async);

          controller.onThemeSelectionChanged({ThemeMode.dark});

          // Wait for debounce
          async.elapse(const Duration(milliseconds: 400));
          async.flushMicrotasks();

          // Verify error was logged
          verify(
            () => mockDomainLogger.error(
              LogDomain.theming,
              any<Object>(),
              stackTrace: any<StackTrace>(named: 'stackTrace'),
              subDomain: 'enqueue',
            ),
          ).called(1);
        });
      });

      test('does not enqueue sync message when applying synced changes', () {
        fakeAsync((async) {
          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);

          clearInteractions(outboxService);

          // Trigger reload via settings notification (simulates sync update)
          notificationsController.add({settingsNotification});

          async.elapse(const Duration(milliseconds: 400));
          async.flushMicrotasks();

          // Verify NO sync message was enqueued during sync application
          verifyNever(() => outboxService.enqueueMessage(any<SyncMessage>()));
        });
      });

      test('handles null theme mode string gracefully', () {
        fakeAsync((async) {
          themeModeLoader = () async => null;

          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);

          // Should default to system theme mode
          expect(states.last.themeMode, equals(ThemeMode.system));
        });
      });

      test('handles invalid theme mode string gracefully', () {
        fakeAsync((async) {
          themeModeLoader = () async => 'invalid_mode';

          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);

          // Should default to system theme mode
          expect(states.last.themeMode, equals(ThemeMode.system));
        });
      });

      test('unrelated notification does not trigger theme reload', () {
        fakeAsync((async) {
          final states = <ThemingState>[];
          container.listen(
            themingControllerProvider,
            (_, next) => states.add(next),
            fireImmediately: true,
          );

          waitForInit(async);

          // Initial load completed
          verify(() => settingsDb.itemByKey(themeModeKey)).called(1);

          // Emit unrelated notification (should be ignored)
          notificationsController.add({'some_other_notification'});

          async.elapse(const Duration(milliseconds: 200));
          async.flushMicrotasks();

          // No additional load triggered
          verifyNever(() => settingsDb.itemByKey(themeModeKey));
        });
      });
    });

    group('ThemingState', () {
      test('copyWith preserves all values when no arguments provided', () {
        final original = ThemingState(
          darkTheme: ThemeData.dark(),
          lightTheme: ThemeData.light(),
          themeMode: ThemeMode.dark,
        );

        final copy = original.copyWith();

        expect(copy.darkTheme, same(original.darkTheme));
        expect(copy.lightTheme, same(original.lightTheme));
        expect(copy.themeMode, equals(ThemeMode.dark));
      });

      test('copyWith can update individual theme fields', () {
        final original = ThemingState(
          darkTheme: ThemeData.dark(),
          lightTheme: ThemeData.light(),
        );

        final newDarkTheme = ThemeData.dark();
        final newLightTheme = ThemeData.light();

        final copy = original.copyWith(
          darkTheme: newDarkTheme,
          lightTheme: newLightTheme,
        );

        expect(copy.darkTheme, equals(newDarkTheme));
        expect(copy.lightTheme, equals(newLightTheme));
        expect(copy.themeMode, equals(ThemeMode.system));
      });

      test('copyWith updates only themeMode and leaves null fields null', () {
        // Original carries no themes — verifies the null-coalescing path
        // keeps nulls null while a single non-null override applies.
        const original = ThemingState();

        final copy = original.copyWith(themeMode: ThemeMode.light);

        expect(copy.themeMode, equals(ThemeMode.light));
        expect(copy.darkTheme, isNull);
        expect(copy.lightTheme, isNull);
      });
    });
  });
}
