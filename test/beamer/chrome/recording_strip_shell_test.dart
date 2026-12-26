import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/chrome/recording_strip_shell.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip_layer.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/speech/ui/widgets/recording/strip/strip_test_bench.dart';
import '../../widget_test_utils.dart';

/// Records what bottom inset it was built with, and how many times it was
/// created — a page under the shell.
class _Page extends StatefulWidget {
  const new();

  static int created = 0;
  static EdgeInsets? padding;
  static EdgeInsets? viewPadding;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  @override
  void initState() {
    super.initState();
    _Page.created++;
  }

  @override
  Widget build(BuildContext context) {
    _Page.padding = MediaQuery.paddingOf(context);
    _Page.viewPadding = MediaQuery.viewPaddingOf(context);
    return const SizedBox.expand();
  }
}

void main() {
  late StripBench bench;

  setUp(() {
    bench = StripBench();
    _Page.created = 0;
    _Page.padding = null;
    _Page.viewPadding = null;
  });
  tearDown(() => bench.dispose());

  BuildContext shellContext(WidgetTester tester) =>
      tester.element(find.byType(RecordingStripShell));

  Future<void> pump(
    WidgetTester tester, {
    bool omitAudio = false,
    bool showsTake = true,
    MediaQueryData mediaQueryData = phoneMediaQueryData,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        RecordingStripShell(
          omitAudio: omitAudio,
          showsTake: showsTake,
          child: const _Page(),
        ),
        mediaQueryData: mediaQueryData,
        overrides: bench.overrides,
      ),
    );
    bench.build(shellContext(tester));
    await tester.pump();
  }

  testWidgets('with nothing recording the page keeps its own inset', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byType(RecordingStripLayer), findsOneWidget);
    expect(find.byType(RecordingStrip), findsNothing);
    expect(_Page.padding!.bottom, phoneMediaQueryData.padding.bottom);
  });

  testWidgets('a take puts the strip flush on the bottom edge, edge to '
      'edge, and lifts the page by its whole extent', (tester) async {
    await pump(tester);
    await bench.startTake(tester);
    await tester.pump(RecordingStripLayer.motion);

    final context = shellContext(tester);
    final extent = RecordingStripLayer.lift(
      context,
      RecordingStripContent.strip,
    );
    final strip = tester.getRect(find.byType(RecordingStrip));

    expect(strip.bottom, phoneMediaQueryData.size.height);
    expect(strip.left, 0);
    expect(strip.right, phoneMediaQueryData.size.width);
    expect(strip.height, extent);
    expect(_Page.padding!.bottom, extent);
    expect(_Page.viewPadding!.bottom, extent);
  });

  testWidgets('a saved take gives the page its own inset back at once — no '
      'card lifts it after Stop', (tester) async {
    await pump(tester);
    await bench.startTake(tester);
    final container = ProviderScope.containerOf(shellContext(tester));
    await container.read(recordingSessionProvider).stop();
    await tester.pump();

    expect(
      container.read(recordingStripContentProvider),
      RecordingStripContent.none,
    );
    expect(_Page.padding!.bottom, phoneMediaQueryData.padding.bottom);
  });

  testWidgets('a take shown elsewhere (showsTake false) draws no strip and '
      'leaves the page its own inset', (tester) async {
    await pump(tester, showsTake: false);
    await bench.startTake(tester);
    await tester.pump(RecordingStripLayer.motion);

    expect(find.byType(RecordingStrip), findsNothing);
    expect(_Page.padding!.bottom, phoneMediaQueryData.padding.bottom);
  });

  testWidgets('the page is never torn down when a take starts or ends', (
    tester,
  ) async {
    await pump(tester);
    await bench.startTake(tester);
    await bench.recorder.stop();
    await tester.pump();

    expect(_Page.created, 1);
  });

  testWidgets('on a build without a recorder there is no strip, and the page '
      'keeps its inset through a take', (tester) async {
    await pump(tester, omitAudio: true);
    // Nothing on screen reads the recorder here; build it as the app would.
    ProviderScope.containerOf(
      shellContext(tester),
    ).read(audioRecorderControllerProvider);
    await bench.startTake(tester);

    expect(find.byType(RecordingStripLayer), findsNothing);
    expect(_Page.padding!.bottom, phoneMediaQueryData.padding.bottom);
  });

  group('a take that failed is said on the page it was asked for', () {
    // Told by the open sidebar too, which draws no strip of its own here.
    Future<void> fail(
      WidgetTester tester,
      Future<void> Function(RecordingSession session) act,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const RecordingStripShell(
            omitAudio: false,
            showsTake: false,
            child: Scaffold(body: _Page()),
          ),
          mediaQueryData: phoneMediaQueryData,
          overrides: bench.overrides,
        ),
      );
      bench.build(shellContext(tester));
      await act(
        ProviderScope.containerOf(
          shellContext(tester),
        ).read(recordingSessionProvider),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a refused microphone leads to the settings', (tester) async {
      bench.recorder.recordFailure = AudioRecordingFailure.permissionDenied;
      await fail(tester, (session) => session.start(linkedId: stripSubjectId));

      expect(find.text('Allow microphone access'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(bench.settingsOpened, 1);
      expect(find.text('Allow microphone access'), findsNothing);
    });

    for (final (answer, stops) in [('Stop that recording', 1), ('Cancel', 0)]) {
      testWidgets("another subject's running take: $answer", (tester) async {
        await fail(tester, (session) async {
          await bench.recorder.record(linkedId: 'other-task');
          await session.start(linkedId: stripSubjectId);
        });

        expect(find.text('A recording is already running'), findsOneWidget);
        await tester.tap(find.text(answer));
        await tester.pumpAndSettle();
        expect(bench.recorder.stopCalls, stops);
        expect(find.text('A recording is already running'), findsNothing);
      });
    }

    testWidgets('a start that failed is a toast', (tester) async {
      bench.recorder.recordFailure = AudioRecordingFailure.startFailed;
      await fail(tester, (session) => session.start(linkedId: stripSubjectId));

      expect(find.text("Recording didn't start"), findsOneWidget);
      expect(find.byKey(confirmationModalKey), findsNothing);
    });

    testWidgets('a take that could not be saved is a toast', (tester) async {
      bench.recorder.stopResult = null;
      await fail(tester, (session) async {
        await bench.recorder.record(linkedId: stripSubjectId);
        await session.stop();
      });

      expect(find.text("Recording couldn't be saved"), findsOneWidget);
    });
  });
}
