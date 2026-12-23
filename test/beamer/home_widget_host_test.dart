import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/home_widget_host.dart';
import 'package:lotti/features/companion/model/companion_customization.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/front_agent/ui/front_chat_surface.dart';
import 'package:lotti/features/home_widget/service/companion_portrait.dart';
import 'package:lotti/features/home_widget/service/home_widget_publisher.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/tasks/state/task_list_creation_category.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/home_widget/test_bridge.dart';
import '../mocks/mocks.dart';
import '../widget_test_utils.dart';

class _Seed extends Notifier<int> {
  @override
  int build() => 0;

  void roll() => state++;
}

/// Lockdown as the test left it, without the category cache it mirrors to.
class _Lockdown extends LockdownController {
  new(this._state);

  final LockdownState _state;

  @override
  LockdownState build() => _state;
}

final _seedProvider = NotifierProvider<_Seed, int>(_Seed.new);

void main() {
  late FakeHomeWidgetBridge bridge;
  late MockDomainLogger logger;
  late MockNavService nav;
  late MockEntryCreationService entries;
  late MockJournalDb journalDb;
  late MockUpdateNotifications notifications;
  late StreamController<Set<String>> updates;
  late StreamController<bool> companion;
  late StreamController<bool> titles;
  late StreamController<bool> widgets;
  late bool widgetsOn;
  late List<(CompanionLook, CompanionPortrait)> drawn;
  late Future<String?> Function() taskListCategory;
  late bool frontChatOn;
  late LockdownState lockdown;
  late List<BuildContext> listeningOpens;

  setUpAll(() => registerFallbackValue(MockBuildContext()));

  setUp(() {
    bridge = FakeHomeWidgetBridge();
    addTearDown(bridge.taps.close);
    logger = MockDomainLogger();
    nav = MockNavService();
    entries = MockEntryCreationService();
    journalDb = MockJournalDb();
    notifications = MockUpdateNotifications();
    updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    companion = StreamController<bool>.broadcast();
    addTearDown(companion.close);
    titles = StreamController<bool>.broadcast();
    addTearDown(titles.close);
    widgets = StreamController<bool>.broadcast();
    addTearDown(widgets.close);
    widgetsOn = true;
    resetHomeWidgetLaunchLink();
    when(
      () => journalDb.watchConfigFlag(enableHomeWidgetsFlag),
    ).thenAnswer((_) => widgets.stream);
    when(
      () => journalDb.getConfigFlag(enableHomeWidgetsFlag),
    ).thenAnswer((_) async => widgetsOn);
    drawn = [];
    when(
      () => journalDb.watchConfigFlag(homeWidgetTitlesFlag),
    ).thenAnswer((_) => titles.stream);
    when(
      () => journalDb.watchConfigFlag(enableCompanionFlag),
    ).thenAnswer((_) => companion.stream);
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    when(() => journalDb.getConfigFlag(homeWidgetTitlesFlag)).thenAnswer(
      (_) async => false,
    );
    when(
      () => journalDb.getTasksDueOnOrBefore(any()),
    ).thenAnswer((_) async => []);
    when(journalDb.getAllHabitDefinitions).thenAnswer((_) async => []);
    when(
      () => journalDb.getHabitCompletionRecordsInRange(
        rangeStart: any(named: 'rangeStart'),
      ),
    ).thenAnswer((_) async => []);
    when(entries.startRecording).thenAnswer((_) async => null);
    when(entries.createTextEntry).thenAnswer((_) async => null);
    when(
      () => entries.createTaskAndOpen(categoryId: any(named: 'categoryId')),
    ).thenAnswer((_) async => null);
    taskListCategory = () async => null;
    frontChatOn = false;
    lockdown = LockdownState.inactive;
    listeningOpens = [];
    when(
      () => journalDb.getConfigFlag(enableFrontAgentFlag),
    ).thenAnswer((_) async => frontChatOn);
    when(() => entries.importImage(any())).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, {bool supported = true}) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Builder(
          builder: (context) => HomeWidgetHost(
            navigatorContext: () => context,
            child: const Text('app'),
          ),
        ),
        overrides: [
          homeWidgetsSupportedProvider.overrideWithValue(supported),
          homeWidgetBridgeProvider.overrideWithValue(bridge),
          homeWidgetPortraitRendererProvider.overrideWithValue((
            look,
            portrait,
          ) async {
            drawn.add((look, portrait));
            return Uint8List.fromList([7]);
          }),
          companionLookRollProvider.overrideWith(
            (ref) => CompanionLookRoll(
              customization: const CompanionCustomization(),
              picked: CompanionLook.grandma,
              seed: ref.watch(_seedProvider),
            ),
          ),
          navServiceProvider.overrideWithValue(nav),
          lockdownControllerProvider.overrideWith(() => _Lockdown(lockdown)),
          frontChatListeningOpenerProvider.overrideWithValue((context) async {
            listeningOpens.add(context);
          }),
          taskListCreationCategoryProvider.overrideWithValue(
            () => taskListCategory(),
          ),
          entryCreationServiceProvider.overrideWithValue(entries),
          journalDbProvider.overrideWithValue(journalDb),
          updateNotificationsProvider.overrideWithValue(notifications),
          domainLoggerProvider.overrideWithValue(logger),
        ],
      ),
    );
    // The flag's stored value arrives once the host listens.
    widgets.add(widgetsOn);
    await tester.pump();
  }

  testWidgets('publishes in the app language, and again after a change', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('app'), findsOneWidget);
    expect(bridge.saved.single, contains('"due":"Tasks due"'));

    updates.add({'any'});
    await tester.pump(const Duration(seconds: 2));

    // Nothing the widgets show changed, so nothing is written again.
    expect(bridge.saved, hasLength(1));
    // Two builds, each reading today and tomorrow.
    verify(() => journalDb.getTasksDueOnOrBefore(any())).called(4);
  });

  testWidgets('the widgets get the companion while she is switched on', (
    tester,
  ) async {
    await pump(tester);
    expect(bridge.images, isEmpty);
    expect(bridge.cleared, isEmpty);

    companion.add(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(drawn.map((d) => d.$2), CompanionPortrait.values);
    // Her own outfit on the plain portrait, another on each button.
    expect(drawn.first.$1.id, CompanionLook.grandma.id);
    expect(drawn.map((d) => d.$1.id).toSet(), hasLength(drawn.length));
    expect(bridge.images['companion_voice'], [7]);

    companion.add(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(bridge.images, isEmpty);
    expect(bridge.cleared, hasLength(CompanionPortrait.values.length));
  });

  testWidgets('a new roll of her look draws the portraits again', (
    tester,
  ) async {
    await pump(tester);
    companion.add(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    drawn.clear();

    ProviderScope.containerOf(
      tester.element(find.text('app')),
    ).read(_seedProvider.notifier).roll();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(drawn.map((d) => d.$2), CompanionPortrait.values);
  });

  testWidgets('leaving and returning to the app publish at once', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    clearInteractions(journalDb);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    // Twice, with no debounce: not for the state in between.
    verify(() => journalDb.getConfigFlag(homeWidgetTitlesFlag)).called(2);
  });

  testWidgets('a launch link or a capture that fails is logged', (
    tester,
  ) async {
    bridge.launchError = Exception('no plugin');
    when(entries.createTextEntry).thenThrow(StateError('no database'));

    await pump(tester);
    bridge.taps.add(Uri.parse('lotti://capture/note?homeWidget'));
    await tester.pump();
    await tester.pump();

    final logged = verify(
      () => logger.error(
        LogDomain.general,
        captureAny(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'homeWidget',
      ),
    ).captured;
    expect(logged, [isA<Exception>(), isA<StateError>()]);
  });

  test('by default the plugin is the bridge, on iOS only', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(homeWidgetBridgeProvider),
      isA<PluginHomeWidgetBridge>(),
    );
    expect(container.read(homeWidgetsSupportedProvider), isIOS);
    final png = await container.read(homeWidgetPortraitRendererProvider)(
      CompanionLook.grandma,
      CompanionPortrait.voice,
    );
    // A PNG, by its signature.
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
  });

  testWidgets('a tap opens the task, the list or the habits', (tester) async {
    await pump(tester);

    bridge.taps
      ..add(Uri.parse('lotti://tasks/t1?homeWidget'))
      ..add(Uri.parse('lotti://tasks?homeWidget'))
      ..add(Uri.parse('lotti://habits?homeWidget'));
    await tester.pump(const Duration(seconds: 2));

    verify(() => nav.beamToNamedWhenReady('/tasks/t1')).called(1);
    verify(() => nav.beamToNamedWhenReady('/tasks')).called(1);
    verify(() => nav.beamToNamedWhenReady('/habits')).called(1);
  });

  testWidgets('the tap that launched the app records straight away', (
    tester,
  ) async {
    bridge.launchUri = Uri.parse('lotti://capture/voice?homeWidget');

    await pump(tester);
    await tester.pump(const Duration(seconds: 2));

    verify(entries.startRecording).called(1);
  });

  testWidgets('a second host does not follow the launch tap again', (
    tester,
  ) async {
    bridge.launchUri = Uri.parse('lotti://capture/voice?homeWidget');
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));

    // A profile switch: the old host goes, a new one is mounted.
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));

    verify(entries.startRecording).called(1);
  });

  testWidgets('a host replaced while it asks leaves the tap to the next', (
    tester,
  ) async {
    bridge
      ..launchUri = Uri.parse('lotti://capture/voice?homeWidget')
      ..launchGate = Completer<void>();
    await pump(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    bridge.launchGate!.complete();
    await tester.pump(const Duration(seconds: 2));

    verify(entries.startRecording).called(1);
  });

  testWidgets('a host replaced before it captures leaves that to the next', (
    tester,
  ) async {
    bridge
      ..launchUri = Uri.parse('lotti://capture/voice?homeWidget')
      ..launchGate = Completer<void>();
    await pump(tester);
    // The link arrives; the capture waits for the next frame.
    bridge.launchGate!.complete();
    await tester.idle();

    // That frame takes the host away instead.
    await tester.pumpWidget(const SizedBox.shrink());
    verifyNever(entries.startRecording);
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));

    verify(entries.startRecording).called(1);
  });

  testWidgets('a host replaced while it checks the switch keeps the launch tap '
      'for the next', (tester) async {
    final answer = Completer<bool>();
    when(
      () => journalDb.getConfigFlag(enableHomeWidgetsFlag),
    ).thenAnswer((_) => answer.future);
    bridge.launchUri = Uri.parse('lotti://capture/voice?homeWidget');
    await pump(tester);
    await tester.idle();

    // The host goes while the switch is being read, and it reads "off".
    await tester.pumpWidget(const SizedBox.shrink());
    answer.complete(false);
    await tester.idle();

    // The next host finds the widgets on and follows the tap.
    when(
      () => journalDb.getConfigFlag(enableHomeWidgetsFlag),
    ).thenAnswer((_) async => true);
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));

    verify(entries.startRecording).called(1);
  });

  testWidgets('a host replaced while her switch is read leaves the launch '
      'tap to the next', (tester) async {
    final first = Completer<bool>();
    when(
      () => journalDb.getConfigFlag(enableFrontAgentFlag),
    ).thenAnswer((_) => first.future);
    bridge.launchUri = Uri.parse('lotti://capture/voice?homeWidget');
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));

    // The host goes while it asks whether her chat is on.
    await tester.pumpWidget(const SizedBox.shrink());
    first.complete(false);
    await tester.idle();
    verifyNever(entries.startRecording);

    // The tap was not used up: the next host records.
    when(
      () => journalDb.getConfigFlag(enableFrontAgentFlag),
    ).thenAnswer((_) async => false);
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    verify(entries.startRecording).called(1);

    // And only once: a third host leaves it alone.
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    verifyNever(entries.startRecording);
  });

  testWidgets('with her chat on, the voice button opens her listening', (
    tester,
  ) async {
    frontChatOn = true;
    await pump(tester);

    bridge.taps.add(Uri.parse('lotti://capture/voice?homeWidget'));
    await tester.pump();
    await tester.pump();

    // Over the pages, and no plain recording beside her.
    expect(listeningOpens, hasLength(1));
    expect(listeningOpens.single.mounted, isTrue);
    verifyNever(entries.startRecording);
  });

  testWidgets('under lockdown the voice button keeps to a plain recording', (
    tester,
  ) async {
    frontChatOn = true;
    lockdown = const LockdownState(categoryIds: {'work'});
    await pump(tester);

    bridge.taps.add(Uri.parse('lotti://capture/voice?homeWidget'));
    await tester.pump();
    await tester.pump();

    // Her thread spans every category: lockdown keeps that door shut.
    expect(listeningOpens, isEmpty);
    verify(entries.startRecording).called(1);
  });

  testWidgets('a host gone before her switch is read records nothing', (
    tester,
  ) async {
    final flag = Completer<bool>();
    when(
      () => journalDb.getConfigFlag(enableFrontAgentFlag),
    ).thenAnswer((_) => flag.future);
    await pump(tester);

    bridge.taps.add(Uri.parse('lotti://capture/voice?homeWidget'));
    await tester.pump();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    flag.complete(true);
    await tester.pump();

    expect(listeningOpens, isEmpty);
    verifyNever(entries.startRecording);
  });

  testWidgets('switching task titles publishes at once', (tester) async {
    await pump(tester);
    // The stored value, read as the host starts, only joins the publish
    // already scheduled.
    titles.add(false);
    await tester.pump();
    await tester.pump();
    expect(bridge.saved, isEmpty);
    await tester.pump(const Duration(seconds: 2));
    expect(bridge.saved, hasLength(1));
    clearInteractions(journalDb);

    titles.add(true);
    await tester.pump();
    await tester.pump();

    // Built again without waiting for the debounce or a changed entry.
    verify(() => journalDb.getConfigFlag(homeWidgetTitlesFlag)).called(1);
  });

  testWidgets('each other capture button starts its own entry', (tester) async {
    await pump(tester);

    for (final kind in ['note', 'task', 'photo']) {
      bridge.taps.add(Uri.parse('lotti://capture/$kind?homeWidget'));
      await tester.pump();
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 2));

    verify(entries.createTextEntry).called(1);
    verify(entries.createTaskAndOpen).called(1);
    verify(() => entries.importImage(any())).called(1);
  });

  testWidgets("a task from the widget starts in the task list's category", (
    tester,
  ) async {
    taskListCategory = () async => 'work';
    await pump(tester);

    bridge.taps.add(Uri.parse('lotti://capture/task?homeWidget'));
    await tester.pump();
    await tester.pump();

    verify(() => entries.createTaskAndOpen(categoryId: 'work')).called(1);
  });

  testWidgets('a host gone before the category is known makes no task', (
    tester,
  ) async {
    final category = Completer<String?>();
    taskListCategory = () => category.future;
    await pump(tester);

    bridge.taps.add(Uri.parse('lotti://capture/task?homeWidget'));
    await tester.pump();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    category.complete('work');
    await tester.pump();

    verifyNever(
      () => entries.createTaskAndOpen(categoryId: any(named: 'categoryId')),
    );
  });

  testWidgets('switched off, nothing of the journal reaches the widgets', (
    tester,
  ) async {
    widgetsOn = false;
    bridge.launchUri = Uri.parse('lotti://capture/voice?homeWidget');
    await pump(tester);
    companion.add(true);
    await tester.pump(const Duration(seconds: 2));

    // The widgets are told they are off, in the app's language, and get no
    // day and no companion.
    expect(bridge.saved.single, contains('"enabled":false'));
    expect(bridge.saved.single, contains('"days":[]'));
    expect(
      bridge.saved.single,
      contains('"off":"Turn on widgets in Lotti"'),
    );
    verifyNever(() => journalDb.getTasksDueOnOrBefore(any()));
    expect(drawn, isEmpty);
    expect(bridge.images, isEmpty);

    // Their taps lead nowhere, the one that launched the app included.
    bridge.taps
      ..add(Uri.parse('lotti://tasks/t1?homeWidget'))
      ..add(Uri.parse('lotti://capture/note?homeWidget'));
    await tester.pump();
    await tester.pump();
    verifyNever(() => nav.beamToNamedWhenReady(any()));
    verifyNever(entries.createTextEntry);
    verifyNever(entries.startRecording);
  });

  testWidgets('switching the widgets on publishes the day at once', (
    tester,
  ) async {
    widgetsOn = false;
    bridge.launchUri = Uri.parse('lotti://capture/voice?homeWidget');
    await pump(tester);
    companion.add(true);
    await tester.pump(const Duration(seconds: 2));

    widgetsOn = true;
    widgets.add(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(bridge.saved, hasLength(2));
    expect(bridge.saved.last, isNot(contains('"enabled"')));
    expect(bridge.saved.last, contains('"dueCount":0'));
    expect(drawn.map((d) => d.$2), CompanionPortrait.values);

    // The tap that launched the app while they were off stays dropped.
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    verifyNever(entries.startRecording);
  });

  testWidgets('a tap that cannot be checked against the switch is logged', (
    tester,
  ) async {
    await pump(tester);
    when(
      () => journalDb.getConfigFlag(enableHomeWidgetsFlag),
    ).thenAnswer((_) async => throw StateError('closed'));

    bridge.taps.add(Uri.parse('lotti://habits?homeWidget'));
    await tester.pump();
    await tester.pump();

    verify(
      () => logger.error(
        LogDomain.general,
        any(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'homeWidget',
      ),
    ).called(1);
    verifyNever(() => nav.beamToNamedWhenReady(any()));
  });

  testWidgets('a host that leaves takes its snapshot off the widgets', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(bridge.saved, hasLength(1));
    bridge.reloaded.clear();

    // A profile switch: the numbers are not the next profile's to show.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(bridge.cleared, [homeWidgetSnapshotKey]);
    expect(bridge.reloaded, homeWidgetKinds);
  });

  testWidgets('does nothing where there are no widgets', (tester) async {
    await pump(tester, supported: false);
    updates.add({'any'});
    await tester.pump(const Duration(seconds: 2));

    expect(bridge.appGroupId, isNull);
    expect(bridge.saved, isEmpty);
  });
}
