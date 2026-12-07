import 'package:country_flags/country_flags.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/widgets/modal/language_selection_modal_content.dart';
import 'package:lotti/widgets/settings/settings_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helper.dart';

void main() {
  group('LanguageSelectionModalContent', () {
    Future<void> pumpHarness(
      WidgetTester tester, {
      LanguageCallback? onLanguageSelected,
      String? initialLanguageCode,
    }) async {
      final queryNotifier = ValueNotifier<String>('');
      final controller = TextEditingController();

      addTearDown(() {
        queryNotifier.dispose();
        controller.dispose();
      });

      await tester.pumpWidget(
        WidgetTestBench(
          child: Builder(
            builder: (context) {
              return ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 600),
                child: Column(
                  children: [
                    LanguageSelectionModalContent.buildHeader(
                      context: context,
                      controller: controller,
                      queryNotifier: queryNotifier,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: LanguageSelectionModalContent(
                          initialLanguageCode: initialLanguageCode,
                          searchQuery: queryNotifier,
                          onLanguageSelected: onLanguageSelected ?? (_) {},
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    }

    testWidgets('displays all supported languages', (tester) async {
      final selectedLanguages = <SupportedLanguage?>[];

      await pumpHarness(
        tester,
        onLanguageSelected: selectedLanguages.add,
      );

      expect(find.text('English'), findsOneWidget);
      expect(find.text('German'), findsOneWidget);
      expect(find.text('Spanish'), findsOneWidget);
      expect(find.text('French'), findsOneWidget);

      expect(find.byType(CountryFlag), findsWidgets);
      expect(
        find.byType(CountryFlag).evaluate().length,
        equals(SupportedLanguage.values.length),
      );
    });

    testWidgets('filters languages by search query', (tester) async {
      await pumpHarness(tester);

      await tester.enterText(find.byType(TextField), 'German');
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(SettingsCard),
          matching: find.text('German'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(SettingsCard),
          matching: find.text('English'),
        ),
        findsNothing,
      );
    });

    testWidgets('clearing the search restores the full list', (tester) async {
      await pumpHarness(tester);

      await tester.enterText(find.byType(TextField), 'German');
      await tester.pump();
      expect(find.text('English'), findsNothing);

      await tester.tap(find.byIcon(LottiIcons.closeCircled));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(find.text('English'), findsOneWidget);
      expect(find.text('German'), findsOneWidget);
    });

    testWidgets('filters languages by language code', (tester) async {
      await pumpHarness(tester);

      await tester.enterText(find.byType(TextField), 'de');
      await tester.pump();

      expect(find.text('German'), findsOneWidget);
    });

    testWidgets('callback is called when language is selected', (tester) async {
      final selectedLanguages = <SupportedLanguage?>[];

      await pumpHarness(
        tester,
        onLanguageSelected: selectedLanguages.add,
      );

      await tester.tap(find.text('Arabic'));
      await tester.pump();

      expect(selectedLanguages, hasLength(1));
      expect(selectedLanguages.first, equals(SupportedLanguage.ar));
    });

    testWidgets('displays selected language at the top', (tester) async {
      await pumpHarness(
        tester,
        initialLanguageCode: 'de',
      );

      final germanInSettings = find.descendant(
        of: find.byType(SettingsCard),
        matching: find.text('German'),
      );
      expect(germanInSettings, findsOneWidget);
      expect(find.text('Currently selected'), findsOneWidget);
    });

    testWidgets(
      'tapping the pinned selected language closes the picker without '
      'changing the selection',
      (tester) async {
        final selectedLanguages = <SupportedLanguage?>[];
        final queryNotifier = ValueNotifier<String>('');
        addTearDown(queryNotifier.dispose);

        await tester.pumpWidget(
          WidgetTestBench(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: SingleChildScrollView(
                        child: LanguageSelectionModalContent(
                          initialLanguageCode: 'de',
                          searchQuery: queryNotifier,
                          onLanguageSelected: selectedLanguages.add,
                        ),
                      ),
                    ),
                  ),
                ),
                child: const Text('open picker'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open picker'));
        await tester.pumpAndSettle();
        expect(find.text('Currently selected'), findsOneWidget);

        await tester.tap(find.text('German'));
        await tester.pumpAndSettle();

        expect(find.byType(LanguageSelectionModalContent), findsNothing);
        expect(find.text('open picker'), findsOneWidget);
        expect(selectedLanguages, isEmpty);
      },
    );

    testWidgets('displays clear option when language is selected', (
      tester,
    ) async {
      await pumpHarness(
        tester,
        initialLanguageCode: 'de',
      );

      expect(find.text('Clear'), findsOneWidget);
      expect(find.byIcon(LottiIcons.close), findsOneWidget);
    });

    testWidgets('clear option removes language selection', (tester) async {
      final selectedLanguages = <SupportedLanguage?>[];

      await pumpHarness(
        tester,
        initialLanguageCode: 'de',
        onLanguageSelected: selectedLanguages.add,
      );

      await tester.dragUntilVisible(
        find.text('Clear'),
        find.byType(SingleChildScrollView),
        const Offset(0, -80),
      );
      await tester.tap(find.text('Clear'));
      await tester.pump();

      expect(selectedLanguages, hasLength(1));
      expect(selectedLanguages.first, isNull);
    });

    testWidgets('search field has correct placeholder', (tester) async {
      await pumpHarness(tester);

      final l10n = AppLocalizations.of(
        tester.element(find.byType(TextField)),
      )!;
      expect(find.byIcon(LottiIcons.search), findsOneWidget);
      expect(find.text(l10n.searchHint), findsOneWidget);
    });

    testWidgets('lists languages alphabetically by display name', (
      tester,
    ) async {
      await pumpHarness(tester);

      final cards = tester
          .widgetList<SettingsCard>(find.byType(SettingsCard))
          .toList();

      final titles = cards.map((card) => card.title).toList();
      final sorted = List.of(titles)
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

      expect(titles, equals(sorted));
    });

    testWidgets('shows Nigeria flag for Nigerian language codes', (
      tester,
    ) async {
      await pumpHarness(tester);

      for (final code in ['ig', 'pcm', 'yo']) {
        expect(find.byKey(ValueKey('flag-$code')), findsOneWidget);
      }
    });

    testWidgets('shows Ghana flag for Twi language', (tester) async {
      await pumpHarness(tester);

      expect(find.byKey(const ValueKey('flag-tw')), findsOneWidget);
      expect(find.text('Twi'), findsOneWidget);
    });
  });

  group('showLanguageSelectionModal', () {
    testWidgets('rows run edge to edge, so their hover spans the sheet', (
      tester,
    ) async {
      await tester.pumpWidget(
        WidgetTestBench(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showLanguageSelectionModal(
                context: context,
                initialLanguageCode: null,
                onSelected: (_) async {},
                headerPadding: EdgeInsets.zero,
              ),
              child: const Text('pick'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('pick'));
      await tester.pumpAndSettle();

      // The sheet's own inset around the body: top and bottom only.
      final inset = tester
          .widget<Padding>(
            find
                .ancestor(
                  of: find.byType(LanguageSelectionModalContent),
                  matching: find.byType(Padding),
                )
                .first,
          )
          .padding;
      final spacing = tester
          .element(find.byType(LanguageSelectionModalContent))
          .designTokens
          .spacing;
      expect(inset, EdgeInsets.symmetric(vertical: spacing.step5));

      // So a row's hover surface is as wide as the sheet's body.
      final body = tester.getRect(find.byType(LanguageSelectionModalContent));
      final row = tester.getRect(
        find.ancestor(
          of: find.text('German'),
          matching: find.byType(ListTile),
        ),
      );
      expect(row.left, body.left);
      expect(row.right, body.right);
    });

    testWidgets('hands the picked code on, then closes', (tester) async {
      final picked = <String?>[];
      await tester.pumpWidget(
        WidgetTestBench(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showLanguageSelectionModal(
                context: context,
                initialLanguageCode: 'fr',
                onSelected: (code) async => picked.add(code),
                headerPadding: EdgeInsets.zero,
              ),
              child: const Text('pick'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('pick'));
      await tester.pumpAndSettle();
      // The current language is pinned on top.
      expect(find.byKey(const ValueKey('flag-fr')), findsOneWidget);

      await tester.ensureVisible(find.text('German'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('German'));
      await tester.pumpAndSettle();

      expect(picked, ['de']);
      expect(find.byType(LanguageSelectionModalContent), findsNothing);
    });

    testWidgets('clearing hands on null', (tester) async {
      final picked = <String?>[];
      await tester.pumpWidget(
        WidgetTestBench(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showLanguageSelectionModal(
                context: context,
                initialLanguageCode: 'fr',
                onSelected: (code) async => picked.add(code),
                headerPadding: EdgeInsets.zero,
              ),
              child: const Text('pick'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('pick'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Clear'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(picked, [null]);
    });
  });
}
