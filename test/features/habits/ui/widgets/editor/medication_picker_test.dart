import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/habits/model/habit_form_mapping.dart';
import 'package:lotti/features/habits/ui/widgets/editor/medication_picker.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  late MockAppleMedications medications;
  List<HabitSignalForm>? saved;

  setUp(() {
    saved = null;
    medications = MockAppleMedications();
    when(medications.choose).thenAnswer((_) async {});
    when(medications.shared).thenAnswer(
      (_) async => const [
        AppleMedication(id: 'krill', name: 'Krill oil', dose: 2, unit: 'mL'),
        AppleMedication(id: 'kelp', name: 'Kelp'),
      ],
    );
  });

  Future<void> open(
    WidgetTester tester, {
    List<HabitSignalForm> selected = const [],
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => saved = await showMedicationPicker(
                context,
                selected: selected,
              ),
              child: const Text('open'),
            ),
          ),
        ),
        mediaQueryData: const MediaQueryData(size: Size(800, 1400)),
        overrides: [appleMedicationsProvider.overrideWithValue(medications)],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder dose(String id) => find.descendant(
    of: find.byKey(ValueKey('medication-dose-$id')),
    matching: find.byType(TextField),
  );

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  VoidCallback? save(WidgetTester tester) => tester
      .widget<DesignSystemButton>(find.byKey(const ValueKey('medication-save')))
      .onPressed;

  testWidgets('nothing is picked for the user; each pick starts at its last '
      'dose, and only picked ones are saved', (tester) async {
    await open(tester);
    expect(dose('krill'), findsNothing);
    // Apple's own sheet opens only on a tap.
    verifyNever(medications.choose);

    await tap(tester, 'medication-krill');
    expect(tester.widget<TextField>(dose('krill')).controller!.text, '2');
    expect(find.text('Usual dose a day (mL)'), findsOneWidget);
    await tester.enterText(dose('krill'), '2.5');
    await tester.pump();
    await tap(tester, 'medication-save');

    expect(saved, [
      const HabitSignalForm(
        kind: HabitSignalKind.health,
        id: 'Medication.krill',
        mode: HabitSignalMode.atLeast,
        threshold: 2.5,
        title: 'Krill oil',
      ),
    ]);
  });

  testWidgets('a dose has to be a number above zero', (tester) async {
    await open(tester);
    await tap(tester, 'medication-kelp');
    expect(save(tester), isNotNull);
    for (final wrong in ['', '0', 'two']) {
      await tester.enterText(dose('kelp'), wrong);
      await tester.pump();
      expect(save(tester), isNull, reason: '"$wrong"');
    }
    // Taking it out again leaves nothing to correct.
    await tester.tap(find.text('Kelp'));
    await tester.pumpAndSettle();
    expect(save(tester), isNotNull);
  });

  testWidgets('Choose in Apple Health opens its sheet and shows what was '
      'added there', (tester) async {
    when(medications.shared).thenAnswer((_) async => const []);
    await open(tester);
    expect(find.textContaining('Lotti sees no medicines yet'), findsOneWidget);

    when(medications.shared).thenAnswer(
      (_) async => const [AppleMedication(id: 'kelp', name: 'Kelp')],
    );
    await tap(tester, 'medication-choose');
    verify(medications.choose).called(1);
    expect(find.text('Kelp'), findsOneWidget);
  });

  testWidgets('a failed read says so, without the reason, and keeps what the '
      'habit already names', (tester) async {
    when(medications.shared).thenThrow(PlatformException(code: 'failed'));
    await open(
      tester,
      selected: const [
        HabitSignalForm(
          kind: HabitSignalKind.health,
          id: 'Medication.old',
          mode: HabitSignalMode.atLeast,
          threshold: 3,
          title: 'Old one',
        ),
      ],
    );
    expect(
      find.text('The medicines could not be read. Please try again.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(dose('old')).controller!.text, '3');
    await tap(tester, 'medication-save');
    expect(saved!.single.id, 'Medication.old');
  });
}
