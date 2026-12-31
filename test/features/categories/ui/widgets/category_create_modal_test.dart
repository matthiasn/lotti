import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/categories/ui/widgets/category_create_modal.dart';
import 'package:lotti/features/categories/ui/widgets/category_icon_picker.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/widgets/category_icon_data.dart';
import 'package:lotti/widgets/settings/settings_color_picker_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';

void main() {
  late MockCategoryRepository mockRepository;
  late MockDomainLogger mockDomainLogger;

  setUp(() {
    mockRepository = MockCategoryRepository();
    mockDomainLogger = MockDomainLogger();
    registerFallbackValue(FakeCategoryDefinition());
  });

  Widget createTestWidget({
    required void Function(CategoryDefinition) onCategoryCreated,
    VoidCallback? onCancel,
    String initialName = 'Test Category',
    String? initialColor,
    CategoryIcon? initialIcon,
  }) {
    return ProviderScope(
      overrides: withServiceOverrides([
        categoryRepositoryProvider.overrideWithValue(mockRepository),
        domainLoggerProvider.overrideWithValue(mockDomainLogger),
      ]),
      child: WidgetTestBench(
        child: CategoryCreateModal(
          onCategoryCreated: onCategoryCreated,
          onCancel: onCancel ?? () {},
          initialName: initialName,
          initialColor: initialColor,
          initialIcon: initialIcon,
        ),
      ),
    );
  }

  // Stubs createCategory to echo back its name/color/icon arguments so a
  // test can assert exactly what the modal forwarded to the repository.
  void stubCreateCategory({void Function(CategoryIcon?)? onIcon}) {
    when(
      () => mockRepository.createCategory(
        name: any(named: 'name'),
        color: any(named: 'color'),
        icon: any(named: 'icon'),
      ),
    ).thenAnswer((invocation) async {
      final icon =
          invocation.namedArguments[const Symbol('icon')] as CategoryIcon?;
      onIcon?.call(icon);
      final testDate = DateTime(2024, 3, 15, 10, 30);
      return CategoryDefinition(
        id: 'test-id',
        name: invocation.namedArguments[const Symbol('name')] as String,
        color: invocation.namedArguments[const Symbol('color')] as String,
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
        private: false,
        active: true,
        icon: icon,
      );
    });
  }

  testWidgets('displays initial category name', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        onCategoryCreated: (_) {},
      ),
    );

    expect(find.text('Test Category'), findsOneWidget);
  });

  testWidgets('calls repository and callback when saving', (tester) async {
    final createdCategories = <CategoryDefinition>[];

    when(
      () => mockRepository.createCategory(
        name: any(named: 'name'),
        color: any(named: 'color'),
      ),
    ).thenAnswer((invocation) async {
      final testDate = DateTime(2024, 3, 15, 10, 30);
      final category = CategoryDefinition(
        id: 'test-id',
        name: invocation.namedArguments[const Symbol('name')] as String,
        color: invocation.namedArguments[const Symbol('color')] as String,
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
        private: false,
        active: true,
      );
      return category;
    });

    await tester.pumpWidget(
      createTestWidget(
        initialName: 'New Category',
        onCategoryCreated: createdCategories.add,
      ),
    );

    // Find and tap the save button
    final saveButton = find.text('Save');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify repository was called with correct parameters
    verify(
      () => mockRepository.createCategory(
        name: 'New Category',
        color: any(named: 'color'),
      ),
    ).called(1);

    // Verify callback was called
    expect(createdCategories.length, 1);
    expect(createdCategories.first.name, 'New Category');
  });

  testWidgets('can modify category name', (tester) async {
    when(
      () => mockRepository.createCategory(
        name: any(named: 'name'),
        color: any(named: 'color'),
      ),
    ).thenAnswer((invocation) async {
      final testDate = DateTime(2024, 3, 15, 10, 30);
      return CategoryDefinition(
        id: 'test-id',
        name: invocation.namedArguments[const Symbol('name')] as String,
        color: invocation.namedArguments[const Symbol('color')] as String,
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
        private: false,
        active: true,
      );
    });

    await tester.pumpWidget(
      createTestWidget(
        initialName: 'Initial Name',
        onCategoryCreated: (_) {},
      ),
    );

    // Find and modify the text field
    final textField = find.byType(TextField);
    await tester.enterText(textField, 'Modified Name');

    // Find and tap the save button
    final saveButton = find.text('Save');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify repository was called with modified name
    verify(
      () => mockRepository.createCategory(
        name: 'Modified Name',
        color: any(named: 'color'),
      ),
    ).called(1);
  });

  testWidgets('cancel closes the form without creating', (tester) async {
    var cancelled = 0;
    await tester.pumpWidget(
      createTestWidget(
        onCategoryCreated: (_) {},
        onCancel: () => cancelled++,
      ),
    );

    // Find and tap the cancel button
    final cancelButton = find.text('Cancel');
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();
    expect(cancelled, 1);

    // Verify repository was not called
    verifyNever(
      () => mockRepository.createCategory(
        name: any(named: 'name'),
        color: any(named: 'color'),
      ),
    );
  });

  testWidgets(
    'shows an error toast when saving with an empty name and does not '
    'call the repository',
    (tester) async {
      final createdCategories = <CategoryDefinition>[];

      await tester.pumpWidget(
        createTestWidget(
          initialName: '   ',
          onCategoryCreated: createdCategories.add,
        ),
      );

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      verifyNever(
        () => mockRepository.createCategory(
          name: any(named: 'name'),
          color: any(named: 'color'),
        ),
      );
      expect(createdCategories, isEmpty);
      expect(find.textContaining('Category name is required'), findsOneWidget);
    },
  );

  testWidgets(
    'a colour picked in the colour field is the one saved',
    (tester) async {
      String? capturedColor;
      when(
        () => mockRepository.createCategory(
          name: any(named: 'name'),
          color: any(named: 'color'),
          icon: any(named: 'icon'),
        ),
      ).thenAnswer((invocation) async {
        final color =
            invocation.namedArguments[const Symbol('color')] as String;
        capturedColor = color;
        final testDate = DateTime(2024, 3, 15, 10, 30);
        return CategoryDefinition(
          id: 'test-id',
          name: invocation.namedArguments[const Symbol('name')] as String,
          color: color,
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
          private: false,
          active: true,
        );
      });

      // Tall surface so the picker modal is on-screen; a preset seed opens
      // it on the preset swatches.
      tester.view.physicalSize = const Size(1024, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        createTestWidget(onCategoryCreated: (_) {}, initialColor: '#0066CC'),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(SettingsColorPickerField),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColorIndicator &&
              colorToCssHex(widget.color) == '#E63946',
        ),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(capturedColor, '#E63946');
    },
  );

  testWidgets(
    'shows an error toast when the repository throws and keeps the modal open',
    (tester) async {
      when(
        () => mockRepository.createCategory(
          name: any(named: 'name'),
          color: any(named: 'color'),
        ),
      ).thenThrow(Exception('DB offline'));

      final createdCategories = <CategoryDefinition>[];

      await tester.pumpWidget(
        createTestWidget(
          initialName: 'Broken',
          onCategoryCreated: createdCategories.add,
        ),
      );

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(createdCategories, isEmpty);
      expect(
        find.textContaining('Failed to create category'),
        findsOneWidget,
      );
      // Modal stays mounted so the user can fix and retry.
      expect(find.byType(CategoryCreateModal), findsOneWidget);
      verify(
        () => mockDomainLogger.error(
          LogDomain.general,
          any(that: isA<Exception>()),
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'CategoryCreateModal',
          message: 'Error creating category',
        ),
      ).called(1);
    },
  );

  testWidgets(
    'seeds the picker colour from initialColor and forwards it on save',
    (tester) async {
      // initialColor is non-null, so initState parses it via
      // colorFromCssHex instead of falling back to Colors.red. Tapping
      // Save without touching the picker should hand that exact colour
      // to the repository.
      const initialHex = '#00FF00';
      String? capturedColor;
      when(
        () => mockRepository.createCategory(
          name: any(named: 'name'),
          color: any(named: 'color'),
          icon: any(named: 'icon'),
        ),
      ).thenAnswer((invocation) async {
        final color =
            invocation.namedArguments[const Symbol('color')] as String;
        capturedColor = color;
        final testDate = DateTime(2024, 3, 15, 10, 30);
        return CategoryDefinition(
          id: 'test-id',
          name: invocation.namedArguments[const Symbol('name')] as String,
          color: color,
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
          private: false,
          active: true,
        );
      });

      await tester.pumpWidget(
        createTestWidget(
          initialName: 'Seeded',
          initialColor: initialHex,
          onCategoryCreated: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // The save closure round-trips _pickerColor through colorToCssHex,
      // so the captured value must equal the canonical encoding of the
      // colour we seeded — proving initState used colorFromCssHex.
      expect(
        capturedColor,
        equals(colorToCssHex(colorFromCssHex(initialHex))),
      );
    },
  );

  testWidgets(
    'renders the initial icon using the picker colour',
    (tester) async {
      // With both initialColor and initialIcon set, the icon preview in
      // _buildIconPicker tints the chosen icon with _pickerColor (the
      // `_selectedIcon != null` branch) rather than the muted
      // onSurfaceVariant used for the placeholder.
      const initialHex = '#123456';

      await tester.pumpWidget(
        createTestWidget(
          initialName: 'Has Icon',
          initialColor: initialHex,
          initialIcon: CategoryIcon.fitness,
          onCategoryCreated: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      // The display name of the seeded icon is shown.
      expect(find.text(CategoryIcon.fitness.displayName), findsOneWidget);

      // The preview Icon uses the seeded colour, not a fallback.
      final iconWidget = tester.widget<Icon>(
        find.byIcon(CategoryIcon.fitness.iconData),
      );
      expect(iconWidget.color, equals(colorFromCssHex(initialHex)));
    },
  );

  testWidgets(
    'opens the icon picker, applies the chosen icon, and saves it',
    (tester) async {
      CategoryIcon? savedIcon;
      stubCreateCategory(onIcon: (icon) => savedIcon = icon);

      await tester.pumpWidget(
        createTestWidget(
          initialName: 'Pick Icon',
          onCategoryCreated: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      // No icon selected yet: the placeholder text is shown.
      final placeholder = find.text('Select an icon');
      expect(placeholder, findsOneWidget);

      // Tap the icon picker tile to open the CategoryIconPicker dialog.
      // The tile sits below the colour picker inside a scroll view, so
      // bring it on-screen before tapping.
      await tester.ensureVisible(placeholder);
      await tester.pumpAndSettle();
      await tester.tap(placeholder);
      await tester.pumpAndSettle();
      expect(find.byType(CategoryIconPicker), findsOneWidget);

      // Select an icon from the grid; the picker pops with that value
      // and the modal's _showIconPicker applies it via setState. The
      // first enum value renders in the initial viewport of the lazily
      // built GridView, so no scrolling inside the dialog is needed.
      const chosen = CategoryIcon.fitness;
      final chosenTile = find.text(chosen.displayName);
      expect(chosenTile, findsOneWidget);
      await tester.tap(chosenTile);
      await tester.pumpAndSettle();

      // Dialog closed and the modal now shows the chosen icon's name.
      expect(find.byType(CategoryIconPicker), findsNothing);
      expect(find.text(chosen.displayName), findsOneWidget);

      // Saving forwards the newly selected icon to the repository.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      verify(
        () => mockRepository.createCategory(
          name: 'Pick Icon',
          color: any(named: 'color'),
          icon: chosen,
        ),
      ).called(1);
      expect(savedIcon, equals(chosen));
    },
  );

  testWidgets(
    'dismissing the icon picker without a selection keeps the placeholder',
    (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          initialName: 'No Pick',
          onCategoryCreated: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      final placeholder = find.text('Select an icon');
      await tester.ensureVisible(placeholder);
      await tester.pumpAndSettle();
      await tester.tap(placeholder);
      await tester.pumpAndSettle();
      expect(find.byType(CategoryIconPicker), findsOneWidget);

      // Close the dialog via its close button -> showDialog resolves to
      // null, so _showIconPicker takes the `result == null` path and
      // leaves _selectedIcon untouched (no setState).
      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryIconPicker), findsNothing);
      // Still the placeholder; no icon was applied.
      expect(find.text('Select an icon'), findsOneWidget);
    },
  );
}
