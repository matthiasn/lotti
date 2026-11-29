import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/projects/ui/widgets/project_action_bar.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/stub_audio_recorder_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

void main() {
  final project = makeTestProject(
    id: 'project-1',
    title: 'Nest survey',
    categoryId: 'cat-1',
  );
  late MockEntryCreationService creation;
  late List<String> paths;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    creation = MockEntryCreationService();
    paths = [];
    beamToNamedOverride = paths.add;
    await setUpTestGetIt();
    when(
      () => creation.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => creation.createTextEntry(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => testTextEntry);
    when(
      () => creation.importImage(
        any(),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
        analysisTrigger: any(named: 'analysisTrigger'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => creation.showCreateEntryModal(
        any(),
        linkedFromId: any(named: 'linkedFromId'),
        categoryId: any(named: 'categoryId'),
        host: any(named: 'host'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  Future<void> pumpBar(
    WidgetTester tester, {
    double width = 800,
    AudioRecorderState? recorder,
  }) async {
    tester.view.physicalSize = Size(width, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The project's page is the one on screen, so the bar is its home.
    final nav = MockNavService();
    final active = ValueNotifier<String>('/projects/${project.meta.id}');
    addTearDown(active.dispose);
    when(() => nav.activeRoute).thenAnswer((_) => active.value);
    when(() => nav.activeRouteChanges).thenReturn(active);
    await tester.pumpWidget(
      makeTestableWidget(
        Material(child: ProjectActionBar(project: project)),
        mediaQueryData: MediaQueryData(size: Size(width, 400)),
        overrides: [
          entryCreationServiceProvider.overrideWithValue(creation),
          navServiceProvider.overrideWithValue(nav),
          audioRecorderControllerProvider.overrideWith(
            () => StubAudioRecorderController(recorder),
          ),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets('records first, then a note, an image and the Add sheet — '
      'everything linked to the project, in its category', (tester) async {
    await pumpBar(tester);
    expect(find.byType(DesignSystemGlassStrip), findsOne);

    await tester.tap(find.byKey(ProjectActionBar.audioKey));
    verify(
      () => creation.startRecording(
        linkedId: 'project-1',
        categoryId: 'cat-1',
      ),
    ).called(1);

    await tester.tap(find.byKey(ProjectActionBar.imageKey));
    verify(
      () => creation.importImage(
        any(),
        linkedId: 'project-1',
        categoryId: 'cat-1',
        analysisTrigger: any(named: 'analysisTrigger'),
      ),
    ).called(1);

    // The project in hand goes along, so the sheet's project rules hold
    // from its first frame.
    await tester.tap(find.byKey(ProjectActionBar.addKey));
    verify(
      () => creation.showCreateEntryModal(
        any(),
        linkedFromId: 'project-1',
        categoryId: 'cat-1',
        host: project,
      ),
    ).called(1);
  });

  testWidgets('a note is made linked to the project and opens, so the '
      'writing starts at once', (tester) async {
    await pumpBar(tester);

    await tester.tap(find.byKey(ProjectActionBar.noteKey));
    await tester.pump();

    verify(
      () =>
          creation.createTextEntry(linkedId: 'project-1', categoryId: 'cat-1'),
    ).called(1);
    expect(paths, ['/journal/${testTextEntry.meta.id}']);
  });

  testWidgets('a phone-width bar keeps all four buttons on one line', (
    tester,
  ) async {
    await pumpBar(tester, width: 320);
    final keys = [
      ProjectActionBar.audioKey,
      ProjectActionBar.noteKey,
      ProjectActionBar.imageKey,
      ProjectActionBar.addKey,
    ];
    final tops = {
      for (final key in keys) tester.getRect(find.byKey(key)).top,
    };
    expect(tops, hasLength(1));
  });

  AudioRecorderState recording({String linkedId = 'project-1'}) =>
      AudioRecorderState(
        status: AudioRecorderStatus.recording,
        progress: const Duration(seconds: 25),
        dBFS: -100,
        inlineHostVisible: false,
        linkedId: linkedId,
      );

  // The same recording row as a task's, an event's and an entry's bar.
  testWidgets('a take for this project turns the mic into the Stop of the '
      "bar's recording row, with the running time", (tester) async {
    await pumpBar(tester, recorder: recording());

    expect(find.byKey(ProjectActionBar.audioKey), findsNothing);
    final band = find.byKey(ActionBarRecording.bandKey);
    expect(band, findsOneWidget);
    expect(
      find.descendant(
        of: band,
        matching: find.byKey(ActionBarRecording.stopKey),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.byKey(ActionBarRecording.timeKey)).data,
      '00:25',
    );
  });

  testWidgets("another subject's take leaves the mic in place and shows no "
      'row', (tester) async {
    await pumpBar(tester, recorder: recording(linkedId: 'another'));

    expect(find.byKey(ProjectActionBar.audioKey), findsOneWidget);
    expect(find.byKey(ActionBarRecording.bandKey), findsNothing);
  });
}
