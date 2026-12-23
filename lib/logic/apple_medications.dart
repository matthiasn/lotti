import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/utils/platform.dart';

/// What the stored daily totals of a medicine are called, followed by its id.
const _medicationPrefix = 'Medication.';

/// The data type the daily total of the medicine with [id] is stored under,
/// and a habit rule names it by.
String medicationDataType(String id) => '$_medicationPrefix$id';

/// The id of the medicine whose daily total is stored under [dataType].
String medicationIdOf(String dataType) =>
    dataType.substring(_medicationPrefix.length);

/// Whether [dataType] is the daily total of a medicine.
bool isMedicationDataType(String dataType) =>
    dataType.startsWith(_medicationPrefix);

/// A medicine the user shared from Apple Health.
class AppleMedication {
  const new({
    required this.id,
    required this.name,
    this.unit = '',
    this.dose,
  });

  /// Apple's stable identifier of the medicine.
  final String id;
  final String name;

  /// What a dose is counted in ("mL"); empty for single tablets.
  final String unit;

  /// The dose of the last time it was due or taken, to start from; null
  /// when there was none lately.
  final num? dose;

  String get dataType => medicationDataType(id);
}

/// One dose logged as taken.
typedef AppleMedicationDose = ({DateTime at, num quantity});

/// The medicines in Apple Health the user shared with Lotti, and their doses.
///
/// Read through a channel of our own (`ios/Runner/AppleMedications.swift`),
/// since the health plugin has no medicines. Apple offers them from iOS 26
/// on; everywhere else [isSupported] is false and nothing asks for them.
class AppleMedications {
  const new();

  static const channel = MethodChannel('com.matthiasn.lotti/medications');

  /// Whether this device can share medicines at all.
  Future<bool> isSupported() async {
    if (!isIOS) return false;
    try {
      return await channel.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens Apple's own sheet, where the user picks the medicines Lotti may
  /// read. Medicines not picked there stay unknown to Lotti.
  Future<void> choose() => channel.invokeMethod<void>('choose');

  /// The medicines picked in [choose] that are still in use.
  Future<List<AppleMedication>> shared() async {
    final found = await channel.invokeListMethod<Map<dynamic, dynamic>>(
      'shared',
    );
    return [
      for (final medication in found ?? const <Map<dynamic, dynamic>>[])
        if (medication case {
          'id': final String id,
          'name': final String name,
        })
          AppleMedication(
            id: id,
            name: name,
            unit: medication['unit'] as String? ?? '',
            dose: medication['dose'] as num?,
          ),
    ];
  }

  /// The doses of the medicine with [id] logged as taken from [from] on.
  Future<List<AppleMedicationDose>> taken(String id, DateTime from) async {
    final found = await channel.invokeListMethod<Map<dynamic, dynamic>>(
      'taken',
      {'id': id, 'from': from.millisecondsSinceEpoch},
    );
    return [
      for (final dose in found ?? const <Map<dynamic, dynamic>>[])
        if (dose case {'at': final int at, 'quantity': final num quantity})
          (at: DateTime.fromMillisecondsSinceEpoch(at), quantity: quantity),
    ];
  }
}

final Provider<AppleMedications> appleMedicationsProvider =
    Provider<AppleMedications>(
      (ref) => const AppleMedications(),
      name: 'appleMedicationsProvider',
    );

/// Whether medicines can be picked on this device; false until known.
final FutureProvider<bool> medicationsSupportedProvider = FutureProvider<bool>(
  (ref) => ref.watch(appleMedicationsProvider).isSupported(),
  name: 'medicationsSupportedProvider',
);
