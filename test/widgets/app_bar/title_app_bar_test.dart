import 'package:beamer/beamer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mocks.dart';
import '../../widget_test_utils.dart';

void main() {
  setUp(setUpTestGetIt);
  tearDown(tearDownTestGetIt);

  group('TitleAppBar', () {
    Future<void> pumpAppBar(
      WidgetTester tester, {
      required bool showBackButton,
      List<Widget>? actions,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            appBar: TitleAppBar(
              title: 'Page Title',
              showBackButton: showBackButton,
              actions: actions,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('renders title text with app bar style', (tester) async {
      await pumpAppBar(tester, showBackButton: false);

      expect(find.text('Page Title'), findsOneWidget);
      final text = tester.widget<Text>(find.text('Page Title'));
      expect(text.style, appBarTextStyleNew);
    });

    testWidgets('shows BackWidget when showBackButton is true', (
      tester,
    ) async {
      await pumpAppBar(tester, showBackButton: true);

      expect(find.byType(BackWidget), findsOneWidget);
    });

    testWidgets('hides BackWidget when showBackButton is false', (
      tester,
    ) async {
      await pumpAppBar(tester, showBackButton: false);

      expect(find.byType(BackWidget), findsNothing);
    });

    testWidgets('renders actions', (tester) async {
      await pumpAppBar(
        tester,
        showBackButton: false,
        actions: const [Icon(LottiIcons.settings)],
      );

      expect(find.byIcon(LottiIcons.settings), findsOneWidget);
    });
  });

  group('TitleWidgetAppBar', () {
    testWidgets('renders arbitrary title widget with custom margin', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const Scaffold(
            appBar: TitleWidgetAppBar(
              title: Icon(LottiIcons.star),
              showBackButton: false,
              margin: EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(LottiIcons.star), findsOneWidget);

      final container = tester.widget<Container>(
        find.ancestor(
          of: find.byIcon(LottiIcons.star),
          matching: find.byType(Container),
        ),
      );
      expect(
        container.margin,
        const EdgeInsets.symmetric(horizontal: 10),
      );
    });

    testWidgets('preferredSize is toolbar height', (tester) async {
      const bar = TitleWidgetAppBar(title: Text('t'));
      expect(bar.preferredSize, const Size.fromHeight(kToolbarHeight));
      expect(
        const TitleAppBar(title: 't').preferredSize,
        const Size.fromHeight(kToolbarHeight),
      );
    });
  });

  group('BackWidget', () {
    testWidgets('tapping calls NavService.beamBack by default', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      getIt.registerSingleton<NavService>(mockNavService);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(const BackWidget()),
      );
      await tester.pump();

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      verify(mockNavService.beamBack).called(1);
    });

    testWidgets('on a pushed page, tapping pops back to what pushed it '
        'instead of beaming the tab back', (tester) async {
      final mockNavService = MockNavService();
      getIt.registerSingleton<NavService>(mockNavService);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: BackWidget()),
                ),
              ),
              child: const Text('origin'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('origin'));
      await tester.pumpAndSettle();
      expect(find.text('origin'), findsNothing);

      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      expect(find.text('origin'), findsOne);
      expect(find.byType(BackWidget), findsNothing);
      verifyNever(mockNavService.beamBack);
    });

    testWidgets('a page Beamer placed — a Page route — beams back', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      getIt.registerSingleton<NavService>(mockNavService);
      final navigator = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Navigator(
            key: navigator,
            pages: const [
              MaterialPage<void>(child: Text('list')),
              MaterialPage<void>(child: Scaffold(body: BackWidget())),
            ],
            onDidRemovePage: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      verify(mockNavService.beamBack).called(1);
    });

    // After a restart the tab's history holds only its root and the page, so
    // a beam back would skip the page's parent; a pop lets Beamer go to the
    // target the page names.
    testWidgets('a Beamer page with its own back target pops instead of '
        'beaming back', (tester) async {
      final mockNavService = MockNavService();
      getIt.registerSingleton<NavService>(mockNavService);
      final removed = <Page<Object?>>[];

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Navigator(
            pages: const [
              MaterialPage<void>(child: Text('event')),
              BeamPage(
                key: ValueKey('entry'),
                popToNamed: '/events/event-1',
                child: Scaffold(body: BackWidget()),
              ),
            ],
            onDidRemovePage: removed.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      expect(removed.map((page) => page.key), [const ValueKey('entry')]);
      verifyNever(mockNavService.beamBack);
    });

    testWidgets('tapping calls onPressed override instead of NavService', (
      tester,
    ) async {
      final mockNavService = MockNavService();
      getIt.registerSingleton<NavService>(mockNavService);
      var pressed = 0;

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(BackWidget(onPressed: () => pressed++)),
      );
      await tester.pump();

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      expect(pressed, 1);
      verifyNever(mockNavService.beamBack);
    });

    testWidgets('a disabled arrow ignores taps and says so', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        var pressed = 0;
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            BackWidget(onPressed: () => pressed++, enabled: false),
          ),
        );
        await tester.pump();

        await tester.tap(find.byType(IconButton), warnIfMissed: false);
        await tester.pump();

        expect(pressed, 0);
        final label = MaterialLocalizations.of(
          tester.element(find.byType(IconButton)),
        ).backButtonTooltip;
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
          ),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('exposes a localized back button to screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(const BackWidget(onPressed: _noop)),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final button = find.byType(IconButton);
        final icon = tester.widget<Icon>(find.byIcon(LottiIcons.chevronLeft));
        expect(icon.size, 30);
        final expectedLabel = MaterialLocalizations.of(
          tester.element(button),
        ).backButtonTooltip;
        final semanticBackButton = find.bySemanticsLabel(expectedLabel);
        expect(semanticBackButton, findsOneWidget);
        expect(
          tester.getSemantics(semanticBackButton),
          matchesSemantics(
            label: expectedLabel,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
      } finally {
        semantics.dispose();
      }
    });
  });
}

void _noop() {}
