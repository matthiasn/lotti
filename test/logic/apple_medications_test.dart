import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:lotti/utils/platform.dart' as platform;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const medications = AppleMedications();
  late List<MethodCall> calls;

  void answer(Object? Function(MethodCall call) reply) =>
      messenger.setMockMethodCallHandler(AppleMedications.channel, (
        call,
      ) async {
        calls.add(call);
        return reply(call);
      });

  setUp(() {
    calls = [];
    final original = platform.isIOS;
    platform.isIOS = true;
    addTearDown(() {
      platform.isIOS = original;
      messenger.setMockMethodCallHandler(AppleMedications.channel, null);
    });
  });

  test('a data type names its medicine, and no other type is taken for '
      'one', () {
    expect(medicationIdOf(medicationDataType('a.b')), 'a.b');
    expect(isMedicationDataType(medicationDataType('a')), isTrue);
    expect(isMedicationDataType('HealthDataType.WEIGHT'), isFalse);
  });

  test('is supported only where iOS says so', () async {
    // An iOS without our channel.
    expect(await medications.isSupported(), isFalse);
    answer((_) => true);
    expect(await medications.isSupported(), isTrue);

    // Other platforms are not even asked.
    platform.isIOS = false;
    calls.clear();
    expect(await medications.isSupported(), isFalse);
    expect(calls, isEmpty);
  });

  test(
    'reads the shared medicines, passing over what it cannot read',
    () async {
      answer(
        (_) => [
          {'id': 'a', 'name': 'Krill oil', 'unit': 'mL', 'dose': 2.5},
          {'id': 'b', 'name': 'Kelp'},
          {'name': 'No id'},
        ],
      );
      final shared = await medications.shared();
      expect(
        [for (final m in shared) (m.id, m.name, m.unit, m.dose)],
        [('a', 'Krill oil', 'mL', 2.5), ('b', 'Kelp', '', null)],
      );
      expect(shared.first.dataType, 'Medication.a');
    },
  );

  test('asks for the doses of one medicine since a day', () async {
    final at = DateTime(2026, 8, 8, 9);
    answer(
      (_) => [
        {'at': at.millisecondsSinceEpoch, 'quantity': 1.0},
      ],
    );
    expect(await medications.taken('a', DateTime(2026, 8)), [
      (at: at, quantity: 1.0),
    ]);
    expect(calls.single.arguments, {
      'id': 'a',
      'from': DateTime(2026, 8).millisecondsSinceEpoch,
    });
  });

  test('choosing opens the sheet of Apple Health', () async {
    answer((_) => null);
    await medications.choose();
    expect(calls.single.method, 'choose');
  });
}
