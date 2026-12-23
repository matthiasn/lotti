import 'dart:ui' as ui;

import 'package:beamer/beamer.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/tasks/ui/widgets/task_detail_back_leading.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/app_bar/glass_action_button.dart';
import 'package:lotti/widgets/app_bar/glass_back_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';

/// Serves a fixed task so the cover-art question has an answer without a
/// database behind it.
class _FixedEntryController extends EntryController {
  new(this._entry);

  final JournalEntity _entry;

  @override
  Future<EntryState?> build() async => EntryState.saved(
    entryId: id,
    entry: _entry,
    showMap: false,
    isFocused: false,
    shouldShowEditorToolBar: false,
  );
}

void main() {
  late MockNavService mockNavService;
  late ValueNotifier<List<String>> stack;

  setUp(() async {
    mockNavService = MockNavService();
    stack = ValueNotifier<List<String>>(const <String>[]);
    when(() => mockNavService.desktopTaskDetailStack).thenReturn(stack);

    await setUpTestGetIt(
      additionalSetup: () {
        // `EntryController`'s own field initializers resolve this from getIt
        // even when the controller is overridden, and the show button reads
        // that provider to find out whether cover art sits behind it.
        getIt
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<EditorStateService>(MockEditorStateService());
      },
    );
  });

  tearDown(() async {
    stack.dispose();
    await tearDownTestGetIt();
  });

  Future<void> pumpLeading(WidgetTester tester) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(const TaskDetailDesktopLeading()),
  );

  group('TaskDetailDesktopLeading — back arrow', () {
    testWidgets('hides the button while at most one task is stacked', (
      tester,
    ) async {
      await pumpLeading(tester);
      expect(find.byType(GlassBackButton), findsNothing);

      stack.value = const ['base-task'];
      await tester.pump();
      expect(find.byType(GlassBackButton), findsNothing);
    });

    testWidgets('shows the button for a layered linked task and pops on tap', (
      tester,
    ) async {
      stack.value = const ['base-task', 'linked-task'];
      await pumpLeading(tester);

      expect(find.byType(GlassBackButton), findsOneWidget);

      await tester.tap(find.byType(GlassBackButton));
      verify(() => mockNavService.popDesktopTaskDetail()).called(1);
    });

    testWidgets('on a page pushed over another surface, shows the button '
        'with nothing stacked, and pops back to that surface', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    body: Builder(
                      builder: (context) => SizedBox(
                        width: TaskDetailDesktopLeading.widthFor(context),
                        child: const TaskDetailDesktopLeading(),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('origin'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('origin'));
      await tester.pumpAndSettle();

      // Sized for the arrow, though the split's stack is empty.
      expect(find.byType(GlassBackButton), findsOneWidget);
      expect(
        tester.getSize(find.byType(TaskDetailDesktopLeading)).width,
        greaterThan(kMinInteractiveDimension + 8),
      );

      await tester.tap(find.byType(GlassBackButton));
      await tester.pumpAndSettle();

      expect(find.text('origin'), findsOne);
      expect(find.byType(TaskDetailDesktopLeading), findsNothing);
      verifyNever(() => mockNavService.popDesktopTaskDetail());
    });

    testWidgets('over a place that Beamer goes back to, such as the time '
        'tunnel, goes back there and leaves the stack alone', (tester) async {
      stack.value = const ['base-task', 'linked-task'];
      final removed = <Object?>[];
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Navigator(
            pages: const [
              MaterialPage<void>(child: Text('tunnel')),
              BeamPage(
                key: ValueKey('task'),
                popToNamed: '/tunnel',
                child: Scaffold(body: TaskDetailDesktopLeading()),
              ),
            ],
            onDidRemovePage: (page) => removed.add(page.key),
          ),
        ),
      );
      await tester.pumpAndSettle();
      stack.value = const ['base-task'];
      await tester.pump();

      await tester.tap(find.byType(GlassBackButton));
      await tester.pumpAndSettle();
      expect(removed, [const ValueKey('task')]);
      verifyNever(() => mockNavService.popDesktopTaskDetail());
    });

    testWidgets('reacts to stack pushes and pops', (tester) async {
      stack.value = const ['base-task'];
      await pumpLeading(tester);
      expect(find.byType(GlassBackButton), findsNothing);

      // A linked task gets layered on top — the back affordance appears.
      stack.value = const ['base-task', 'linked-task'];
      await tester.pump();
      expect(find.byType(GlassBackButton), findsOneWidget);

      // Back at the base task — the arrow disappears again.
      stack.value = const ['base-task'];
      await tester.pump();
      expect(find.byType(GlassBackButton), findsNothing);
    });
  });

  group('TaskDetailShowListButton', () {
    /// A task whose cover art puts an image behind the pane's top-left
    /// corner, wired through the entry controller the button reads.
    List<Override> withCoverArt({required bool coverArt}) =>
        withServiceOverrides([
          entryControllerProvider(testTask.meta.id).overrideWith(
            () => _FixedEntryController(
              coverArt
                  ? testTask.copyWith(
                      data: testTask.data.copyWith(coverArtId: 'cover-1'),
                    )
                  : testTask,
            ),
          ),
        ]);

    testWidgets('exposes its action and label', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TaskDetailShowListButton(onPressed: () => presses++),
        ),
      );
      await tester.pump();

      expect(findMaterialTooltip('Show list'), findsOneWidget);
      final semanticsFinder = find.bySemanticsLabel('Show list');
      expect(semanticsFinder, findsOneWidget);
      final semantics = tester.getSemantics(semanticsFinder);
      expect(
        semantics.getSemanticsData().hasAction(ui.SemanticsAction.tap),
        isTrue,
      );

      await tester.tap(find.byIcon(LottiIcons.sidebar));
      expect(presses, 1);
    });

    testWidgets(
      'takes the plain toolbar treatment over an ordinary task — the corner '
      'it restores from is the same corner the hide toggle sat in',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailShowListButton(
              onPressed: () {},
              taskId: testTask.meta.id,
            ),
            overrides: withServiceOverrides(withCoverArt(coverArt: false)),
          ),
        );
        await tester.pump();

        expect(find.byType(GlassActionButton), findsNothing);
        expect(
          tester.widget<Icon>(find.byIcon(LottiIcons.sidebar)).color,
          tester
              .element(find.byIcon(LottiIcons.sidebar))
              .designTokens
              .colors
              .text
              .mediumEmphasis,
        );
      },
    );

    testWidgets(
      'wears glass only where cover art is actually behind it, in white so it '
      'survives whatever the photograph is',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TaskDetailShowListButton(
              onPressed: () {},
              taskId: testTask.meta.id,
            ),
            overrides: withServiceOverrides(withCoverArt(coverArt: true)),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(find.byType(GlassActionButton), findsOneWidget);
        expect(
          tester.widget<Icon>(find.byIcon(LottiIcons.sidebar)).color,
          Colors.white,
        );
      },
    );
  });

  group('TaskDetailDesktopLeading — hide-list toggle', () {
    /// Mounts the leading cluster inside a split whose panes are stand-ins:
    /// only the scope's two flags and its visibility callback matter here.
    Future<List<bool>> pumpSplit(
      WidgetTester tester, {
      required bool listPaneVisible,
      required bool canHideListPane,
      List<String> detailStack = const ['base-task'],
      bool glass = false,
    }) async {
      stack.value = detailStack;
      final visibilityChanges = <bool>[];
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ListDetailFocusTraversal(
            debugLabel: 'test-split',
            listPaneVisible: listPaneVisible,
            canHideListPane: canHideListPane,
            onListPaneVisibilityChanged: visibilityChanges.add,
            listPane: const SizedBox(width: 100),
            divider: const SizedBox(width: 4),
            detailPane: Align(
              alignment: Alignment.topLeft,
              child: TaskDetailDesktopLeading(glass: glass),
            ),
          ),
        ),
      );
      await tester.pump();
      return visibilityChanges;
    }

    testWidgets('hides the list pane on tap', (tester) async {
      final changes = await pumpSplit(
        tester,
        listPaneVisible: true,
        canHideListPane: true,
      );

      await tester.tap(find.byKey(const ValueKey('tasks-hide-list-pane')));
      await tester.pump();

      expect(changes, [false]);
    });

    testWidgets('stands down where hiding the list is not offered', (
      tester,
    ) async {
      await pumpSplit(
        tester,
        listPaneVisible: true,
        canHideListPane: false,
      );
      expect(find.byKey(const ValueKey('tasks-hide-list-pane')), findsNothing);

      // Already hidden: the show button owns that corner instead.
      await pumpSplit(
        tester,
        listPaneVisible: false,
        canHideListPane: true,
      );
      expect(find.byKey(const ValueKey('tasks-hide-list-pane')), findsNothing);
    });

    testWidgets('renders nothing outside a split layout, as on mobile', (
      tester,
    ) async {
      await pumpLeading(tester);

      expect(find.byKey(const ValueKey('tasks-hide-list-pane')), findsNothing);
    });

    testWidgets(
      'sits beside the back arrow when a linked task is stacked, rather than '
      'displacing it',
      (tester) async {
        await pumpSplit(
          tester,
          listPaneVisible: true,
          canHideListPane: true,
          detailStack: const ['base-task', 'linked-task'],
        );

        final back = find.byType(GlassBackButton);
        final hide = find.byKey(const ValueKey('tasks-hide-list-pane'));
        expect(back, findsOneWidget);
        expect(hide, findsOneWidget);
        // One row: same vertical centre, toggle trailing the arrow.
        expect(
          tester.getCenter(hide).dy,
          closeTo(tester.getCenter(back).dy, 0.5),
        );
        expect(
          tester.getTopLeft(hide).dx,
          greaterThan(tester.getBottomRight(back).dx),
        );
        // And the bar reserves room for both, so neither is clipped out of
        // the leading slot.
        final cluster = find.byType(TaskDetailDesktopLeading);
        expect(
          TaskDetailDesktopLeading.widthFor(tester.element(cluster)),
          greaterThanOrEqualTo(tester.getSize(cluster).width),
        );
      },
    );

    testWidgets(
      "takes the compact bar's own action treatment — a bare glyph, like the "
      'two icons at the other end of the same row, not a tinted chip',
      (tester) async {
        await pumpSplit(
          tester,
          listPaneVisible: true,
          canHideListPane: true,
        );

        final hide = find.byKey(const ValueKey('tasks-hide-list-pane'));
        expect(find.byType(GlassActionButton), findsNothing);
        expect(
          tester
              .widget<Icon>(
                find.descendant(of: hide, matching: find.byType(Icon)),
              )
              .color,
          tester.element(hide).designTokens.colors.text.mediumEmphasis,
          reason: "the bar's action colour, so the row reads as one set",
        );
        // Stock IconButton: the ink is centred on the glyph. A left-aligned
        // glyph inside a full-size target drew its hover ring off to one side.
        final glyph = find.descendant(of: hide, matching: find.byType(Icon));
        expect(
          tester.getCenter(glyph),
          within(distance: 0.5, from: tester.getCenter(hide)),
        );
      },
    );

    testWidgets(
      'wears the glass treatment only over cover art, where the trailing '
      'actions are glass too',
      (tester) async {
        await pumpSplit(
          tester,
          listPaneVisible: true,
          canHideListPane: true,
          glass: true,
        );

        final hide = find.byKey(const ValueKey('tasks-hide-list-pane'));
        expect(
          tester.widget<GlassActionButton>(hide).size,
          40,
          reason: 'the same container the show-list button uses',
        );
        expect(
          tester
              .widget<Icon>(
                find.descendant(of: hide, matching: find.byType(Icon)),
              )
              .color,
          Colors.white,
          reason: 'white over a photograph, regardless of theme',
        );
      },
    );
  });
}
