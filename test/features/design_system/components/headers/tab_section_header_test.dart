import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/headers/tab_section_header.dart';
import 'package:lotti/features/design_system/components/search/design_system_search.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  group('TabSectionHeader', () {
    Future<void> pump(
      WidgetTester tester, {
      required TabSectionHeader header,
      Size size = const Size(1200, 800),
    }) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Theme(
            data: DesignSystemTheme.dark(),
            child: Scaffold(body: header),
          ),
          mediaQueryData: MediaQueryData(size: size),
        ),
      );
      await tester.pump();
    }

    TabSectionHeader buildHeader({
      ValueChanged<String>? onSearchChanged,
      VoidCallback? onSearchCleared,
      ValueChanged<String>? onSearchPressed,
      VoidCallback? onFilterPressed,
      Widget? titleLeading,
      Widget? titleTrailing,
      Widget? titleSuffix,
      Widget? titleAction,
      double maxWidth = kDetailContentMaxWidth,
      bool filtersActive = false,
      String query = '',
    }) {
      return TabSectionHeader(
        title: 'Tasks',
        query: query,
        searchHint: 'Search tasks',
        filterTooltip: 'Filter tasks',
        onSearchChanged: onSearchChanged ?? (_) {},
        onSearchCleared: onSearchCleared ?? () {},
        onSearchPressed: onSearchPressed ?? (_) {},
        onFilterPressed: onFilterPressed ?? () {},
        titleLeading: titleLeading,
        titleTrailing: titleTrailing,
        titleSuffix: titleSuffix,
        titleAction: titleAction,
        maxWidth: maxWidth,
        filtersActive: filtersActive,
      );
    }

    testWidgets('renders title, search input and filter icon', (tester) async {
      await pump(tester, header: buildHeader());

      expect(find.text('Tasks'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(LottiIcons.filter), findsOneWidget);
    });

    testWidgets('the trailing slot shows what the page passes and keeps its '
        'size empty', (tester) async {
      final squares = find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox &&
            widget.width == TapTargets.minimum &&
            widget.height == TapTargets.minimum,
      );
      const trailingKey = Key('trailing');
      await pump(
        tester,
        header: buildHeader(titleTrailing: const SizedBox(key: trailingKey)),
      );
      expect(
        find.descendant(of: squares, matching: find.byKey(trailingKey)),
        findsOneWidget,
      );
      final withTrailing = squares.evaluate().length;

      // The design system carries no feature control of its own: without a
      // trailing widget the slot is empty but still reserves its square, so
      // the title row and the search row keep ending on one edge.
      await pump(tester, header: buildHeader());
      expect(find.byIcon(LottiIcons.notification), findsNothing);
      expect(squares.evaluate().length, withTrailing);
    });

    testWidgets('the trailing slot reaches into the gutter by the header '
        'bleed, and the search field, alone on its row, ends on the gutter', (
      tester,
    ) async {
      const trailingKey = Key('trailing');
      const width = 400.0;
      await pump(
        tester,
        size: const Size(width, 800),
        header: buildHeader(titleTrailing: const SizedBox(key: trailingKey)),
      );
      final tokens = tester.element(find.byType(TabSectionHeader)).designTokens;
      final bellSlot = find.ancestor(
        of: find.byKey(trailingKey),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.width == TapTargets.minimum &&
              widget.height == TapTargets.minimum,
        ),
      );
      final edge =
          width - (tokens.spacing.step5 - tabHeaderTrailingBleed(tokens));

      expect(tester.getTopRight(bellSlot.first).dx, edge);
      // Nothing in or beside the field takes its width.
      expect(
        tester.getTopRight(find.byType(DesignSystemSearch)).dx,
        width - tokens.spacing.step5,
      );
    });

    testWidgets('a page action stands before the trailing slot, in a column '
        'as wide as the page asks for', (tester) async {
      const actionKey = Key('action');
      const trailingKey = Key('trailing');
      await pump(
        tester,
        size: const Size(1440, 800),
        header: buildHeader(
          titleAction: const SizedBox(key: actionKey, width: 100, height: 32),
          titleTrailing: const SizedBox(key: trailingKey),
          maxWidth: kEventsContentMaxWidth,
        ),
      );
      final gutter = tester
          .element(find.byType(TabSectionHeader))
          .designTokens
          .spacing
          .step5;

      expect(
        tester.getRect(find.byKey(actionKey)).right,
        lessThan(tester.getRect(find.byKey(trailingKey)).left),
      );
      expect(
        tester.getRect(find.text('Tasks')).left,
        (1440 - kEventsContentMaxWidth) / 2 + gutter,
      );
    });

    testWidgets('fires onSearchChanged as the user types', (tester) async {
      final changes = <String>[];
      await pump(
        tester,
        header: buildHeader(onSearchChanged: changes.add),
      );

      await tester.enterText(find.byType(TextField), 'agentic');
      await tester.pump();

      expect(changes, contains('agentic'));
    });

    testWidgets('fires onSearchPressed with the current query on submit', (
      tester,
    ) async {
      final pressed = <String>[];
      await pump(
        tester,
        header: buildHeader(
          query: 'agentic',
          onSearchPressed: pressed.add,
        ),
      );

      // The leading search action button forwards the controller text.
      await tester.tap(find.byIcon(LottiIcons.search));
      await tester.pump();

      expect(pressed, ['agentic']);
    });

    testWidgets('fires onSearchCleared when the clear button is tapped', (
      tester,
    ) async {
      var cleared = 0;
      final changes = <String>[];
      await pump(
        tester,
        header: buildHeader(
          query: 'agentic',
          onSearchCleared: () => cleared++,
          onSearchChanged: changes.add,
        ),
      );

      // A non-empty query exposes the cancel affordance.
      await tester.tap(find.byIcon(LottiIcons.closeCircled));
      await tester.pump();

      expect(cleared, 1);
      // Clearing also resets the text through onChanged('').
      expect(changes, contains(''));
      expect(find.text('agentic'), findsNothing);
    });

    testWidgets('fires onFilterPressed when the filter icon is tapped', (
      tester,
    ) async {
      var filterTaps = 0;
      await pump(
        tester,
        header: buildHeader(onFilterPressed: () => filterTaps++),
      );

      await tester.tap(find.byIcon(LottiIcons.filter));
      await tester.pump();

      expect(filterTaps, 1);
    });

    testWidgets(
      'replaces the default bell with [titleTrailing] when supplied',
      (
        tester,
      ) async {
        await pump(
          tester,
          header: buildHeader(
            titleTrailing: const Icon(
              LottiIcons.notificationActive,
              key: ValueKey('custom-trailing'),
            ),
          ),
        );

        expect(find.byKey(const ValueKey('custom-trailing')), findsOneWidget);
        // Default bell is replaced, not layered.
        expect(find.byIcon(LottiIcons.notification), findsNothing);
      },
    );

    testWidgets('renders an actionable leading control before the title', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        header: buildHeader(
          titleLeading: IconButton(
            key: const ValueKey('title-leading'),
            onPressed: () => taps++,
            icon: const Icon(LottiIcons.sidebar),
          ),
        ),
      );

      final leading = find.byKey(const ValueKey('title-leading'));
      expect(leading, findsOneWidget);
      expect(
        tester.getCenter(leading).dx,
        lessThan(tester.getCenter(find.text('Tasks')).dx),
      );
      await tester.tap(leading);
      expect(taps, 1);
    });

    testWidgets('renders the inline titleSuffix after the title', (
      tester,
    ) async {
      await pump(
        tester,
        header: buildHeader(
          titleSuffix: const Text(
            '· My filter',
            key: ValueKey('title-suffix'),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('title-suffix')), findsOneWidget);
    });

    testWidgets(
      'the Filters pill leads the lane under the search field and is '
      'selected exactly while filters narrow the list',
      (tester) async {
        DsPill chip() => tester.widget<DsPill>(
          find.byKey(tabSectionHeaderFiltersKey),
        );

        await pump(tester, header: buildHeader());
        expect(chip().label, 'Filters');
        expect(chip().selected, isFalse);
        // Below the field, not beside it.
        expect(
          tester.getTopLeft(find.byKey(tabSectionHeaderFiltersKey)).dy,
          greaterThan(tester.getBottomLeft(find.byType(DesignSystemSearch)).dy),
        );

        await pump(tester, header: buildHeader(filtersActive: true));
        expect(chip().selected, isTrue);
      },
    );

    testWidgets('the Filters pill grows with enlarged text', (tester) async {
      Future<double> height(double scale) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TabFiltersPill(active: false, semanticsLabel: '', onTap: () {}),
            mediaQueryData: MediaQueryData(
              textScaler: TextScaler.linear(scale),
            ),
          ),
        );
        return tester.getSize(find.byKey(tabSectionHeaderFiltersKey)).height;
      }

      expect(await height(1), DsPill.height);
      expect(await height(2), greaterThan(DsPill.height * 1.5));
    });
  });

  testWidgets('the title row seats an action just before its trailing slot', (
    tester,
  ) async {
    const actionKey = Key('title-action');
    const trailingKey = Key('title-trailing');
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const TabSectionTitleRow(
          title: 'Tasks',
          titleAction: SizedBox.square(key: actionKey, dimension: 40),
          titleTrailing: SizedBox.square(key: trailingKey, dimension: 36),
        ),
      ),
    );

    final action = tester.getRect(find.byKey(actionKey));
    final trailing = tester.getRect(find.byKey(trailingKey));
    expect(action.right, lessThanOrEqualTo(trailing.left));
    expect(action.center.dy, trailing.center.dy);
    expect(
      tester.getRect(find.text('Tasks')).right,
      lessThanOrEqualTo(action.left),
    );
  });
}
