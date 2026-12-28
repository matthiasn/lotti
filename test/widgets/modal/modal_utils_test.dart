import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/widgets/misc/wolt_modal_config.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../../test_utils/material_ui_finders.dart';
import '../../widget_test_utils.dart';

class _TestNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushedRoutes = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route);
    super.didPush(route, previousRoute);
  }
}

/// Runs [build] inside a mounted [BuildContext] and returns its result.
///
/// Replaces the MaterialApp + Builder + `return const SizedBox()`
/// scaffolding that every page-construction test used to repeat, and moves
/// the assertions out of the builder callback.
Future<T> _buildInContext<T>(
  WidgetTester tester,
  T Function(BuildContext context) build,
) async {
  late T result;
  await tester.pumpWidget(
    MaterialApp(
      builder: LegacyMaterialBridge.builder,
      home: Builder(
        builder: (context) {
          result = build(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return result;
}

void main() {
  group('ModalUtils', () {
    group('modalTypeBuilder', () {
      testWidgets('returns bottomSheet for small screens', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: MediaQuery(
              data: const MediaQueryData(size: Size(300, 600)),
              child: Builder(
                builder: (context) {
                  final modalType = ModalUtils.modalTypeBuilder(context);
                  // WoltModalType doesn't expose an enum, but the concrete
                  // runtimeType distinguishes bottom sheet from dialog.
                  expect(
                    modalType.runtimeType,
                    WoltModalType.bottomSheet().runtimeType,
                  );
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      });

      testWidgets('returns dialog for large screens', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(WoltModalConfig.pageBreakpoint + 100, 800),
              ),
              child: Builder(
                builder: (context) {
                  final modalType = ModalUtils.modalTypeBuilder(context);
                  // WoltModalType doesn't expose an enum, but the concrete
                  // runtimeType distinguishes bottom sheet from dialog.
                  expect(
                    modalType.runtimeType,
                    WoltModalType.dialog().runtimeType,
                  );
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      });

      testWidgets('returns bottomSheet at exact breakpoint', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(WoltModalConfig.pageBreakpoint - 1, 800),
              ),
              child: Builder(
                builder: (context) {
                  final modalType = ModalUtils.modalTypeBuilder(context);
                  // WoltModalType doesn't expose an enum, but the concrete
                  // runtimeType distinguishes bottom sheet from dialog.
                  expect(
                    modalType.runtimeType,
                    WoltModalType.bottomSheet().runtimeType,
                  );
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      });
    });

    group('shouldUseRootNavigatorForBottomSheet', () {
      testWidgets('returns true for narrow screens', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: MediaQuery(
              data: const MediaQueryData(size: Size(300, 600)),
              child: Builder(
                builder: (context) {
                  expect(
                    ModalUtils.shouldUseRootNavigatorForBottomSheet(context),
                    isTrue,
                  );
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      });

      testWidgets('returns false for wide screens', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(WoltModalConfig.pageBreakpoint + 100, 800),
              ),
              child: Builder(
                builder: (context) {
                  expect(
                    ModalUtils.shouldUseRootNavigatorForBottomSheet(context),
                    isFalse,
                  );
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      });
    });

    group('getModalBarrierColor', () {
      testWidgets('returns correct color for dark theme', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            theme: ThemeData.dark(),
            home: Builder(
              builder: (context) {
                final color = ModalUtils.getModalBarrierColor(
                  isDark: true,
                  context: context,
                );
                // A neutral scrim: a tinted surface here read as haze over
                // the page instead of dimming it.
                expect(color.a, closeTo(170 / 255.0, 0.01));
                final expectedColor = context.colorScheme.scrim;
                expect(color.r, expectedColor.r);
                expect(color.g, expectedColor.g);
                expect(color.b, expectedColor.b);
                return const SizedBox();
              },
            ),
          ),
        );
      });

      testWidgets('returns correct color for light theme', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            theme: ThemeData.light(),
            home: Builder(
              builder: (context) {
                final color = ModalUtils.getModalBarrierColor(
                  isDark: false,
                  context: context,
                );
                expect(color.a, closeTo(110 / 255.0, 0.01));
                final expectedColor = context.colorScheme.scrim;
                expect(color.r, expectedColor.r);
                expect(color.g, expectedColor.g);
                expect(color.b, expectedColor.b);
                return const SizedBox();
              },
            ),
          ),
        );
      });
    });

    group('modalSheetPage', () {
      testWidgets('creates page with minimal configuration', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
          ),
        );

        expect(page, isA<WoltModalSheetPage>());
        expect(page.hasSabGradient, false);
        expect(page.navBarHeight, dsTokensLight.spacing.step10);
        expect(page.hasTopBarLayer, true);
        expect(page.isTopBarLayerAlwaysVisible, true);
      });

      testWidgets('creates page with title', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
            title: 'Test Title',
          ),
        );

        expect(page.topBarTitle, isNotNull);
        expect(page.topBarTitle, isA<Padding>());
      });

      testWidgets('uses the title as a named modal route heading', (
        tester,
      ) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
            title: 'Edit entry',
          ),
        );
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(body: page.topBarTitle),
          ),
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel('Edit entry')),
          matchesSemantics(
            label: 'Edit entry',
            isHeader: true,
            namesRoute: true,
            scopesRoute: true,
          ),
        );
        semantics.dispose();
      });

      testWidgets(
        'a quiet title keeps the shared type and route semantics in the '
        'medium ink',
        (tester) async {
          late DsTokens tokens;
          final semantics = tester.ensureSemantics();
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              Builder(
                builder: (context) {
                  tokens = context.designTokens;
                  return Column(
                    children: [
                      ModalUtils.modalTitle(context, 'penguin/colony'),
                      ModalUtils.modalTitle(
                        context,
                        'penguin/igloo',
                        quiet: true,
                      ),
                    ],
                  );
                },
              ),
            ),
          );

          final loud = tester.widget<Text>(find.text('penguin/colony'));
          final quiet = tester.widget<Text>(find.text('penguin/igloo'));
          expect(loud.style!.color, tokens.colors.text.highEmphasis);
          expect(quiet.style!.color, tokens.colors.text.mediumEmphasis);
          expect(quiet.style!.fontSize, loud.style!.fontSize);
          expect(quiet.style!.fontWeight, loud.style!.fontWeight);
          expect(
            tester.getSemantics(find.bySemanticsLabel('penguin/igloo')),
            matchesSemantics(
              label: 'penguin/igloo',
              isHeader: true,
              namesRoute: true,
              scopesRoute: true,
            ),
          );
          semantics.dispose();
        },
      );

      testWidgets('creates page with back button that fires onTapBack', (
        tester,
      ) async {
        var backPressed = false;
        Widget? leading;

        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  leading ??= ModalUtils.modalSheetPage(
                    context: context,
                    child: const Text('Test Content'),
                    onTapBack: () => backPressed = true,
                  ).leadingNavBarWidget;
                  return leading!;
                },
              ),
            ),
          ),
        );

        expect(leading, isA<IconButton>());
        final button = leading! as IconButton;
        expect(button.tooltip, 'Back');
        expect(button.padding, EdgeInsets.all(dsTokensLight.spacing.step4));
        // A plain mediumEmphasis glyph with NO filled container: the old
        // surface-filled chip was the brightest element on a dark sheet,
        // outshining the content it existed to dismiss.
        final icon = tester.widget<Icon>(find.byIcon(LottiIcons.back));
        expect(icon.size, dsTokensLight.spacing.step6);
        expect(icon.color, dsTokensLight.colors.text.mediumEmphasis);
        expect(
          find.ancestor(
            of: find.byIcon(LottiIcons.back),
            matching: find.byType(Container),
          ),
          findsNothing,
        );

        // The back button must actually invoke the supplied callback.
        await tester.tap(find.byType(IconButton));
        expect(backPressed, isTrue);
      });

      testWidgets('creates page with close button', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
            showCloseButton: true,
          ),
        );

        expect(page.trailingNavBarWidget, isNotNull);
        expect(page.trailingNavBarWidget, isA<Builder>());
      });

      testWidgets('creates page with sticky action bar', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
            stickyActionBar: const Text('Action Bar'),
          ),
        );

        expect(page.stickyActionBar, isNotNull);
        expect(page.stickyActionBar, isA<Text>());
      });

      testWidgets('creates page with custom padding', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
            padding: const EdgeInsets.all(10),
          ),
        );

        // The padding is applied in Padding widget
        expect(page.child, isA<Padding>());
      });

      testWidgets('creates page with custom navBarHeight', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
            navBarHeight: 80,
          ),
        );

        expect(page.navBarHeight, 80);
      });

      testWidgets('creates page without top bar layer', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.modalSheetPage(
            context: context,
            child: const Text('Test Content'),
            hasTopBarLayer: false,
          ),
        );

        expect(page.hasTopBarLayer, false);
      });

      testWidgets('uses padding wrapper for content', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            theme: ThemeData.dark(),
            home: Builder(
              builder: (context) {
                final page = ModalUtils.modalSheetPage(
                  context: context,
                  child: const Text('Test Content'),
                );

                // The child should be a Padding widget
                expect(page.child, isA<Padding>());

                return const SizedBox();
              },
            ),
          ),
        );
      });
    });

    group('showSinglePageModal', () {
      testWidgets('shows modal with basic configuration', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSinglePageModal<void>(
                        context: context,
                        builder: (context) => const Text('Modal Content'),
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Modal Content'), findsOneWidget);
      });

      testWidgets('shows modal with title', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSinglePageModal<void>(
                        context: context,
                        builder: (context) => const Text('Modal Content'),
                        title: 'Modal Title',
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Modal Title'), findsOneWidget);
        expect(find.text('Modal Content'), findsOneWidget);
      });

      testWidgets('shows modal with sticky action bar', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSinglePageModal<void>(
                        context: context,
                        builder: (context) => const Text('Modal Content'),
                        stickyActionBar: const Text('Action Bar'),
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Action Bar'), findsOneWidget);
      });

      testWidgets('moves focus into the modal and restores its invoker', (
        tester,
      ) async {
        final triggerFocusNode = FocusNode(debugLabel: 'open-modal');
        late BuildContext triggerContext;
        addTearDown(triggerFocusNode.dispose);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Builder(
              builder: (context) {
                triggerContext = context;
                return ElevatedButton(
                  focusNode: triggerFocusNode,
                  onPressed: () {
                    ModalUtils.showSinglePageModal<void>(
                      context: context,
                      title: 'Edit entry',
                      builder: (_) => const Text('Modal content'),
                    );
                  },
                  child: const Text('Open modal'),
                );
              },
            ),
          ),
        );

        triggerFocusNode.requestFocus();
        await tester.pump();
        expect(triggerFocusNode.hasFocus, isTrue);

        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed!();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(find.text('Modal content'), findsOneWidget);
        expect(triggerFocusNode.hasFocus, isFalse);
        final modalContext = tester.element(find.text('Modal content'));
        expect(FocusScope.of(modalContext).hasFocus, isTrue);

        Navigator.of(triggerContext).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(find.text('Modal content'), findsNothing);
        expect(triggerFocusNode.hasFocus, isTrue);
      });

      testWidgets('dismisses modal on barrier tap', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSinglePageModal<void>(
                        context: context,
                        builder: (context) => const Text('Modal Content'),
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Modal Content'), findsOneWidget);

        // Tap outside the modal
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.text('Modal Content'), findsNothing);
      });
    });

    group('showBottomSheet', () {
      testWidgets(
        'pushes bottom sheets to the root navigator on narrow screens',
        (
          tester,
        ) async {
          final rootObserver = _TestNavigatorObserver();
          final nestedObserver = _TestNavigatorObserver();

          await tester.pumpWidget(
            MaterialApp(
              builder: LegacyMaterialBridge.builder,
              navigatorObservers: [rootObserver],
              home: MediaQuery(
                data: const MediaQueryData(size: Size(300, 600)),
                child: Navigator(
                  observers: [nestedObserver],
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (context) => Scaffold(
                      body: Center(
                        child: ElevatedButton(
                          onPressed: () {
                            ModalUtils.showBottomSheet<void>(
                              context: context,
                              builder: (_) => const Text('Bottom Sheet'),
                            );
                          },
                          child: const Text('Show Modal'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Show Modal'));
          await tester.pumpAndSettle();

          expect(find.text('Bottom Sheet'), findsOneWidget);
          expect(
            rootObserver.pushedRoutes.whereType<PopupRoute<dynamic>>(),
            hasLength(1),
          );
          expect(
            nestedObserver.pushedRoutes.whereType<PopupRoute<dynamic>>(),
            isEmpty,
          );
        },
      );

      testWidgets('keeps wide-screen bottom sheets on the local navigator', (
        tester,
      ) async {
        final rootObserver = _TestNavigatorObserver();
        final nestedObserver = _TestNavigatorObserver();

        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            navigatorObservers: [rootObserver],
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(WoltModalConfig.pageBreakpoint + 100, 800),
              ),
              child: Navigator(
                observers: [nestedObserver],
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () {
                          ModalUtils.showBottomSheet<void>(
                            context: context,
                            builder: (_) => const Text('Bottom Sheet'),
                          );
                        },
                        child: const Text('Show Modal'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Bottom Sheet'), findsOneWidget);
        expect(
          rootObserver.pushedRoutes.whereType<PopupRoute<dynamic>>(),
          isEmpty,
        );
        expect(
          nestedObserver.pushedRoutes.whereType<PopupRoute<dynamic>>(),
          hasLength(1),
        );
      });
    });

    group('showMultiPageModal', () {
      testWidgets('shows multi-page modal', (tester) async {
        final pageIndexNotifier = ValueNotifier<int>(0);

        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showMultiPageModal<void>(
                        context: context,
                        pageIndexNotifier: pageIndexNotifier,
                        pageListBuilder: (context) => [
                          SliverWoltModalSheetPage(
                            mainContentSliversBuilder: (context) => [
                              const SliverToBoxAdapter(
                                child: Text('Page 1'),
                              ),
                            ],
                          ),
                          SliverWoltModalSheetPage(
                            mainContentSliversBuilder: (context) => [
                              const SliverToBoxAdapter(
                                child: Text('Page 2'),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Page 1'), findsOneWidget);
        expect(find.text('Page 2'), findsNothing);

        // Navigate to page 2
        pageIndexNotifier.value = 1;
        await tester.pumpAndSettle();

        expect(find.text('Page 1'), findsNothing);
        expect(find.text('Page 2'), findsOneWidget);
      });

      testWidgets('respects barrierDismissible setting', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showMultiPageModal<void>(
                        context: context,
                        barrierDismissible: false,
                        pageListBuilder: (context) => [
                          SliverWoltModalSheetPage(
                            mainContentSliversBuilder: (context) => [
                              const SliverToBoxAdapter(
                                child: Text('Non-dismissible'),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Non-dismissible'), findsOneWidget);

        // Try to tap outside - modal should not dismiss
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.text('Non-dismissible'), findsOneWidget);
      });

      testWidgets('close uses the active page context after pagination', (
        tester,
      ) async {
        final pageIndexNotifier = ValueNotifier<int>(0);
        addTearDown(pageIndexNotifier.dispose);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  ModalUtils.showMultiPageModal<void>(
                    context: context,
                    pageIndexNotifier: pageIndexNotifier,
                    pageListBuilder: (modalContext) => [
                      ModalUtils.modalSheetPage(
                        context: modalContext,
                        showCloseButton: true,
                        child: ElevatedButton(
                          onPressed: () => pageIndexNotifier.value = 1,
                          child: const Text('Next page'),
                        ),
                      ),
                      ModalUtils.modalSheetPage(
                        context: modalContext,
                        showCloseButton: true,
                        child: const Text('Second page'),
                      ),
                    ],
                  );
                },
                child: const Text('Show paginated modal'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show paginated modal'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        await tester.tap(find.text('Next page'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('Second page'), findsOneWidget);

        await tester.tap(findMaterialTooltip('Close'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(tester.takeException(), isNull);
        expect(find.text('Second page'), findsNothing);
      });
    });

    group('showWoltModal', () {
      const fieldKey = ValueKey('sheet-field');

      /// Pumps a host at [size], opens a sheet holding a focused text field
      /// and returns the sheet's result future.
      Future<Future<String?>> openSheetWithFocusedField(
        WidgetTester tester, {
        required Size size,
        bool barrierDismissible = true,
        Color? modalBarrierColor,
        NavigatorObserver? observer,
      }) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        late BuildContext hostContext;
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            navigatorObservers: [?observer],
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  hostContext = context;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        );
        final result = ModalUtils.showWoltModal<String>(
          context: hostContext,
          barrierDismissible: barrierDismissible,
          modalBarrierColor: modalBarrierColor,
          pageListBuilder: (modalContext) => [
            ModalUtils.modalSheetPage(
              context: modalContext,
              title: 'Sheet',
              child: const TextField(key: fieldKey, autofocus: true),
            ),
          ],
        );
        await tester.pumpAndSettle();
        expect(
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<TextField>()
              ?.key,
          fieldKey,
        );
        return result;
      }

      for (final (label, size) in [
        ('phone', const Size(390, 800)),
        ('desktop', const Size(1400, 900)),
      ]) {
        testWidgets(
          'Escape closes a dismissible sheet while its field has focus '
          '($label)',
          (tester) async {
            final result = await openSheetWithFocusedField(tester, size: size);
            String? popped = 'not popped';
            result.then((value) => popped = value).ignore();

            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();

            expect(find.byKey(fieldKey), findsNothing);
            // Same as a barrier tap: no result.
            expect(popped, isNull);
          },
        );
      }

      testWidgets('Escape leaves a non-dismissible sheet open', (tester) async {
        await openSheetWithFocusedField(
          tester,
          size: const Size(1400, 900),
          barrierDismissible: false,
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        expect(find.byKey(fieldKey), findsOneWidget);
      });

      testWidgets('uses the design-system scrim unless one is passed', (
        tester,
      ) async {
        final observer = _TestNavigatorObserver();
        await openSheetWithFocusedField(
          tester,
          size: const Size(1400, 900),
          observer: observer,
        );
        final defaultScrim = ModalUtils.getModalBarrierColor(
          isDark: false,
          context: tester.element(find.byKey(fieldKey)),
        );
        expect(
          (observer.pushedRoutes.last as WoltModalSheetRoute<String>)
              .modalBarrierColor,
          defaultScrim,
        );

        final overrideObserver = _TestNavigatorObserver();
        await tester.pumpWidget(const SizedBox.shrink());
        await openSheetWithFocusedField(
          tester,
          size: const Size(1400, 900),
          modalBarrierColor: Colors.purple,
          observer: overrideObserver,
        );
        expect(
          (overrideObserver.pushedRoutes.last as WoltModalSheetRoute<String>)
              .modalBarrierColor,
          Colors.purple,
        );
      });
    });

    group('sliverModalSheetPage', () {
      testWidgets('creates sliver page with minimal configuration', (
        tester,
      ) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.sliverModalSheetPage(
            context: context,
            slivers: const [
              SliverToBoxAdapter(child: Text('Test Sliver')),
            ],
          ),
        );

        expect(page, isA<SliverWoltModalSheetPage>());
        expect(page.hasSabGradient, false);
        expect(page.useSafeArea, true);
        expect(page.resizeToAvoidBottomInset, true);
        expect(page.navBarHeight, dsTokensLight.spacing.step10);
      });

      testWidgets('creates sliver page with title', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.sliverModalSheetPage(
            context: context,
            slivers: const [
              SliverToBoxAdapter(child: Text('Test Sliver')),
            ],
            title: 'Sliver Title',
          ),
        );

        expect(page.topBarTitle, isNotNull);
        expect(page.topBarTitle, isA<Padding>());
      });

      testWidgets('creates sliver page with back button that fires onTapBack', (
        tester,
      ) async {
        var backPressed = false;
        Widget? leading;

        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  leading ??= ModalUtils.sliverModalSheetPage(
                    context: context,
                    slivers: const [
                      SliverToBoxAdapter(child: Text('Test Sliver')),
                    ],
                    onTapBack: () => backPressed = true,
                  ).leadingNavBarWidget;
                  return leading!;
                },
              ),
            ),
          ),
        );

        expect(leading, isA<IconButton>());
        expect((leading! as IconButton).tooltip, 'Back');

        // The back button must actually invoke the supplied callback.
        await tester.tap(find.byType(IconButton));
        expect(backPressed, isTrue);
      });

      testWidgets('creates sliver page with close button', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.sliverModalSheetPage(
            context: context,
            slivers: const [
              SliverToBoxAdapter(child: Text('Test Sliver')),
            ],
          ),
        );

        expect(page.trailingNavBarWidget, isNotNull);
        expect(page.trailingNavBarWidget, isA<Builder>());
      });

      testWidgets('creates sliver page without close button', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.sliverModalSheetPage(
            context: context,
            slivers: const [
              SliverToBoxAdapter(child: Text('Test Sliver')),
            ],
            showCloseButton: false,
          ),
        );

        expect(page.trailingNavBarWidget, isNull);
      });

      testWidgets('creates sliver page with scroll controller', (tester) async {
        final scrollController = ScrollController();

        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.sliverModalSheetPage(
            context: context,
            slivers: const [
              SliverToBoxAdapter(child: Text('Test Sliver')),
            ],
            scrollController: scrollController,
          ),
        );

        expect(page.scrollController, equals(scrollController));

        scrollController.dispose();
      });

      testWidgets('creates sliver page with sticky action bar', (tester) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.sliverModalSheetPage(
            context: context,
            slivers: const [
              SliverToBoxAdapter(child: Text('Test Sliver')),
            ],
            stickyActionBar: const Text('Sticky Bar'),
          ),
        );

        expect(page.stickyActionBar, isNotNull);
        expect(page.stickyActionBar, isA<Text>());
      });

      testWidgets('creates sliver page with custom navBarHeight', (
        tester,
      ) async {
        final page = await _buildInContext(
          tester,
          (context) => ModalUtils.sliverModalSheetPage(
            context: context,
            slivers: const [
              SliverToBoxAdapter(child: Text('Test Sliver')),
            ],
            navBarHeight: 100,
          ),
        );

        expect(page.navBarHeight, 100);
      });
    });

    group('showSingleSliverPageModal', () {
      testWidgets('shared sliver close button dismisses its route', (
        tester,
      ) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  ModalUtils.showSingleSliverPageModal<void>(
                    context: context,
                    builder: (modalContext) => ModalUtils.sliverModalSheetPage(
                      context: modalContext,
                      slivers: const [
                        SliverToBoxAdapter(
                          child: Text('Closable sliver content'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Show closable sliver'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show closable sliver'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('Closable sliver content'), findsOneWidget);

        await tester.tap(findMaterialTooltip('Close'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(tester.takeException(), isNull);
        expect(find.text('Closable sliver content'), findsNothing);
      });

      testWidgets('shows sliver modal with basic configuration', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSingleSliverPageModal<void>(
                        context: context,
                        builder: (context) => SliverWoltModalSheetPage(
                          mainContentSliversBuilder: (context) => [
                            const SliverToBoxAdapter(
                              child: Text('Sliver Modal Content'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Show Sliver Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Sliver Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Sliver Modal Content'), findsOneWidget);
      });

      testWidgets('dismisses sliver modal on barrier tap', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSingleSliverPageModal<void>(
                        context: context,
                        builder: (context) => SliverWoltModalSheetPage(
                          mainContentSliversBuilder: (context) => [
                            const SliverToBoxAdapter(
                              child: Text('Dismissible Sliver'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Dismissible Sliver'), findsOneWidget);

        // Tap outside the modal
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.text('Dismissible Sliver'), findsNothing);
      });

      testWidgets('respects barrierDismissible for sliver modal', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSingleSliverPageModal<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => SliverWoltModalSheetPage(
                          mainContentSliversBuilder: (context) => [
                            const SliverToBoxAdapter(
                              child: Text('Non-dismissible Sliver'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Non-dismissible Sliver'), findsOneWidget);

        // Try to tap outside - modal should not dismiss
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.text('Non-dismissible Sliver'), findsOneWidget);
      });

      testWidgets('applies modal decorator', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      ModalUtils.showSingleSliverPageModal<void>(
                        context: context,
                        modalDecorator: (child) => ColoredBox(
                          color: Colors.red.withValues(alpha: 0.1),
                          child: child,
                        ),
                        builder: (context) => SliverWoltModalSheetPage(
                          mainContentSliversBuilder: (context) => [
                            const SliverToBoxAdapter(
                              child: Text('Decorated Modal'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Show Modal'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Modal'));
        await tester.pumpAndSettle();

        expect(find.text('Decorated Modal'), findsOneWidget);
        // The decorator should be applied but is hard to test visually
      });
    });

    group('maxModalHeight', () {
      Future<double> maxAt(WidgetTester tester, Size size) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        return _buildInContext(tester, ModalUtils.maxModalHeight);
      }

      testWidgets('a bottom sheet takes 90% of a phone-width window', (
        tester,
      ) async {
        expect(await maxAt(tester, const Size(390, 800)), closeTo(720, 0.01));
      });

      testWidgets('a dialog takes 80% of a desktop-width window', (
        tester,
      ) async {
        expect(await maxAt(tester, const Size(1280, 900)), closeTo(720, 0.01));
        expect(await maxAt(tester, const Size(1280, 500)), closeTo(400, 0.01));
      });

      testWidgets('a dialog keeps its 360pt floor while the window can spare '
          'the margin around it', (tester) async {
        expect(await maxAt(tester, const Size(1280, 420)), closeTo(360, 0.01));
        expect(await maxAt(tester, const Size(1280, 408)), closeTo(360, 0.01));
      });

      testWidgets('a keyboard takes its height out of the window first', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(390, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        expect(
          await _buildInContext(
            tester,
            (context) => ModalUtils.maxModalHeight(context, keyboardInset: 300),
          ),
          closeTo(450, 0.01),
        );
      });

      testWidgets('a window too short for that margin gets 80% of itself', (
        tester,
      ) async {
        expect(await maxAt(tester, const Size(1280, 400)), closeTo(320, 0.01));
      });
    });

    group('defaultPadding', () {
      testWidgets('maps the standard inset to spacing tokens', (tester) async {
        final padding = await _buildInContext(
          tester,
          ModalUtils.defaultPadding,
        );

        expect(padding.left, dsTokensLight.spacing.step5);
        expect(padding.top, dsTokensLight.spacing.step5);
        expect(padding.right, dsTokensLight.spacing.step5);
        expect(padding.bottom, dsTokensLight.spacing.step8);
      });
    });
  });
}
