import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_in_space_page.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_controls.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../../../mocks/mocks.dart';
import '../../test_utils.dart';

class _FakeYearController extends TunnelYearController {
  new(this._load);

  final Future<TunnelYear> Function() _load;

  @override
  Future<TunnelYear> build() => _load();

  void refresh(TunnelYear year) => state = AsyncData(year);
}

void main() {
  late _FakeYearController controller;
  late ProviderContainer container;
  Object? noGpu;
  final nav = MockNavService();
  setUp(() => when(() => nav.canBeamTo(any())).thenReturn(true));
  tearDown(() => reset(nav));

  Future<void> pump(
    WidgetTester tester, {
    Future<TunnelYear> Function()? load,
    bool reduceMotion = false,
  }) async {
    const size = Size(390, 844);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    controller = _FakeYearController(load ?? () async => penguinTunnelYear());
    final app = makeTestableWidgetWithContainer(
      const YearInSpacePage(),
      overrides: [
        navServiceProvider.overrideWithValue(nav),
        tunnelYearControllerProvider.overrideWith(() => controller),
      ],
      mediaQueryData: MediaQueryData(
        size: size,
        disableAnimations: reduceMotion,
      ),
      retry: (_, _) => null,
    );
    container = app.container;
    addTearDown(container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pump();
    // Flutter GPU is off in the test engine, as on a device without it, so
    // only what surrounds the world can be tested here.
    noGpu = tester.takeException();
  }

  YearSpaceView view(WidgetTester tester) =>
      tester.widget(find.byType(YearSpaceView));

  bool controlsShow(WidgetTester tester) => tester
      .widget<Visibility>(
        find
            .ancestor(
              of: find.byType(TunnelActions),
              matching: find.byType(Visibility),
            )
            .first,
      )
      .visible;

  double dark(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(YearInSpacePage),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  testWidgets('says so where 3D graphics do not start, and still closes', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump();
    expect(find.textContaining('needs 3D graphics'), findsOneWidget);
    expect('$noGpu', contains('No GPU backend'));
    expect(find.byTooltip('Close'), findsOneWidget);
  });

  testWidgets('a year that cannot be read says so', (tester) async {
    await pump(tester, load: () async => throw StateError('no database'));
    await tester.pump();
    expect(
      find.text('The year could not be read on this device.'),
      findsOneWidget,
    );
    expect(find.byType(YearSpaceView), findsNothing);
    expect(find.byType(TunnelActions), findsNothing);
  });

  testWidgets('the arrow keys and the wheel travel', (tester) async {
    await pump(tester);
    final motion = view(tester).motion;
    expect(motion.focus, isNull);
    final start = motion.cameraZ;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    final back = motion.cameraZ;
    expect(back, greaterThan(start));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(motion.cameraZ, lessThan(back));

    final before = motion.cameraZ;
    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(200, 400),
        scrollDelta: Offset(0, 300),
      ),
    );
    await tester.pumpAndSettle();
    expect(motion.cameraZ, greaterThan(before));
  });

  testWidgets('a ride has the screen to itself until a touch ends it', (
    tester,
  ) async {
    await pump(tester);
    final motion = view(tester).motion;
    expect(controlsShow(tester), isTrue);

    await tester.tap(find.text('Play my year'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(motion.isRiding, isTrue);
    expect(controlsShow(tester), isFalse);

    await tester.tapAt(const Offset(200, 400));
    await tester.pumpAndSettle();
    expect(motion.isRiding, isFalse);
    expect(controlsShow(tester), isTrue);
  });

  testWidgets('a ride ends in the dark and comes back on today', (
    tester,
  ) async {
    await pump(tester);
    final motion = view(tester).motion;
    await tester.tap(find.text('Play my year'));
    for (var i = 0; i < 2400 && dark(tester) == 0; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(dark(tester), 1);
    // Still at the far end: the way home is not seen.
    expect(motion.cameraZ, greaterThan(1));

    await tester.pumpAndSettle();
    expect(dark(tester), 0);
    expect(motion.cameraZ, closeTo(0, 0.01));
    expect(controlsShow(tester), isTrue);
  });

  testWidgets('with reduced motion the year is walked, memory by memory', (
    tester,
  ) async {
    await pump(tester, reduceMotion: true);
    final motion = view(tester).motion;
    await tester.tap(find.text('Play my year'));
    await tester.pumpAndSettle();
    expect(motion.isRiding, isFalse);
    final first = motion.cameraZ;
    expect(first, greaterThan(0));

    await tester.tap(find.text('Next memory'));
    await tester.pumpAndSettle();
    expect(motion.cameraZ, greaterThan(first));

    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(motion.cameraZ, closeTo(0, 0.01));
  });

  testWidgets('a memory opens on its card, which follows a new mark', (
    tester,
  ) async {
    await pump(tester);
    final space = view(tester);
    final placed = space.scene.moments.firstWhere((p) => !p.moment.isSummary);
    space.onOpen(placed);
    await tester.pumpAndSettle();
    final card = find.byType(TunnelOpenedCard);
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text(placed.moment.title)),
      findsOneWidget,
    );

    controller.refresh(
      penguinTunnelYear(marks: {placed.moment.id: TunnelMark.mattered}),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<TunnelOpenedCard>(card).mark.value,
      TunnelMark.mattered,
    );
  });
}
