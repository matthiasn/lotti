import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/extended_header_modal.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/initial_modal_page_content.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/speech_modal/speech_modal.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../../helpers/service_overrides.dart';
import '../../../../../../mocks/mocks.dart';
import '../../../../../../test_data/test_data.dart';
import '../../../../../../widget_test_utils.dart';

class _TestEntryController extends EntryController {
  new(this._entry, {this.deleted = true});

  final JournalEntity _entry;
  final bool deleted;

  /// Holds each delete until it completes, when set.
  Completer<void>? held;

  /// What each delete was asked to do about the route.
  final beamedBack = <bool>[];

  @override
  Future<bool> delete({required bool beamBack}) async {
    beamedBack.add(beamBack);
    await held?.future;
    return deleted;
  }

  @override
  Future<EntryState?> build() async {
    return EntryState.saved(
      entryId: id,
      entry: _entry,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    final cacheService = MockEntitiesCacheService();
    final journalDb = MockJournalDb();
    final updateNotifications = MockUpdateNotifications();

    when(() => cacheService.showPrivateEntries).thenReturn(true);
    when(() => cacheService.getLabelById(any())).thenReturn(null);
    when(() => updateNotifications.updateStream).thenAnswer(
      (_) => const Stream.empty(),
    );

    await getIt.reset();
    getIt
      ..registerSingleton<EntitiesCacheService>(cacheService)
      ..registerSingleton<EditorStateService>(MockEditorStateService())
      ..registerSingleton<JournalDb>(journalDb)
      ..registerSingleton<UpdateNotifications>(updateNotifications)
      ..registerSingleton<LinkService>(MockLinkService());
  });

  tearDown(getIt.reset);

  Future<void> pumpAndOpenModal(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: withServiceOverrides([
          entryControllerProvider(
            testAudioEntry.meta.id,
          ).overrideWith(() => _TestEntryController(testAudioEntry)),
          labelsStreamProvider.overrideWith(
            (ref) => Stream<List<LabelDefinition>>.value([]),
          ),
        ]),
        child: makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => ExtendedHeaderModal.show(
                context: context,
                entryId: testAudioEntry.meta.id,
                linkedFromId: null,
                link: null,
                inLinkedEntries: false,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    // Modal entrance animation — settle is genuinely required.
    await tester.pumpAndSettle();
  }

  group('ExtendedHeaderModal', () {
    testWidgets('opens on the initial actions page', (tester) async {
      await pumpAndOpenModal(tester);

      expect(find.byType(InitialModalPageContent), findsOneWidget);
      expect(find.text('Actions'), findsOneWidget);
      expect(find.byType(SpeechModalContent), findsNothing);
    });

    testWidgets(
      'tapping the speech item switches to the speech recognition page '
      'and the back button returns to page 0',
      (tester) async {
        await pumpAndOpenModal(tester);

        // The audio entry exposes the speech action; tapping it flips the
        // shared pageIndexNotifier to 1.
        await tester.tap(find.byIcon(LottiIcons.transcribe));
        await tester.pumpAndSettle();

        expect(find.byType(SpeechModalContent), findsOneWidget);
        expect(find.byType(InitialModalPageContent), findsNothing);

        // The speech page's back button resets the notifier to 0. Hit-tested:
        // the header now rides inside the page content, and Wolt keeps the
        // other page's copy in the tree behind an IgnorePointer.
        await tester.tap(find.byIcon(LottiIcons.back).hitTestable());
        await tester.pumpAndSettle();

        expect(find.byType(InitialModalPageContent), findsOneWidget);
        expect(find.byType(SpeechModalContent), findsNothing);
      },
    );

    for (final (name, pushed, deleted, beamsBack, staysOpen, dismissed) in [
      (
        'pops a pushed page, back to the one beneath',
        true,
        true,
        false,
        false,
        false,
      ),
      (
        'pops it too when the sheet was closed first',
        true,
        true,
        false,
        false,
        true,
      ),
      ('that failed keeps the pushed page', true, false, false, true, false),
      ('beams back from a page with a route', false, true, true, true, false),
    ]) {
      testWidgets('a delete $name', (tester) async {
        tester.view
          ..physicalSize = const Size(900, 2000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final controller = _TestEntryController(
          testAudioEntry,
          deleted: deleted,
        );
        final page = Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ExtendedHeaderModal.show(
                context: context,
                entryId: testAudioEntry.meta.id,
                linkedFromId: null,
                link: null,
                inLinkedEntries: false,
              ),
              child: const Text('open'),
            ),
          ),
        );
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            pushed ? const Scaffold(body: Text('beneath')) : page,
            overrides: withServiceOverrides([
              entryControllerProvider(
                testAudioEntry.meta.id,
              ).overrideWith(() => controller),
              labelsStreamProvider.overrideWith(
                (ref) => Stream<List<LabelDefinition>>.value([]),
              ),
            ]),
            mediaQueryData: const MediaQueryData(size: Size(900, 2000)),
          ),
        );
        if (pushed) {
          Navigator.of(
            tester.element(find.text('beneath')),
          ).push(MaterialPageRoute<void>(builder: (_) => page));
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete entry'));
        await tester.pumpAndSettle();
        if (dismissed) controller.held = Completer<void>();
        await tester.tap(find.text('Yes, delete this entry'));
        await tester.pumpAndSettle();
        if (dismissed) {
          Navigator.of(tester.element(find.byType(InitialModalPageContent)))
              .pop();
          await tester.pumpAndSettle();
          expect(find.text('open'), findsOneWidget);
          controller.held!.complete();
          await tester.pumpAndSettle();
          expect(find.text('beneath'), findsOneWidget);
        }

        expect(controller.beamedBack, [beamsBack]);
        expect(find.byType(InitialModalPageContent), findsNothing);
        expect(find.text('open'), staysOpen ? findsOneWidget : findsNothing);
      });
    }
  });
}
