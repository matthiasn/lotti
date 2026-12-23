import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/habits/model/habit_form_mapping.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the sheet that picks a habit's medicines and their usual doses.
/// Answers the picked ones as signals, or null when it was closed without
/// saving.
Future<List<HabitSignalForm>?> showMedicationPicker(
  BuildContext context, {
  required List<HabitSignalForm> selected,
}) => DsActionModal.show<List<HabitSignalForm>>(
  context: context,
  title: context.messages.medicationTitle,
  builder: (_) => MedicationPicker(selected: selected),
);

/// The medicines the user shared from Apple Health, to pick those a habit is
/// about, each with the dose that counts as taken for a day.
///
/// Asking Apple Health for access is a button of its own: the system sheet
/// opens because the user tapped it, never because this one opened.
class MedicationPicker extends ConsumerStatefulWidget {
  const new({required this.selected, super.key});

  final List<HabitSignalForm> selected;

  @override
  ConsumerState<MedicationPicker> createState() => _MedicationPickerState();
}

class _MedicationPickerState extends ConsumerState<MedicationPicker> {
  /// Null until the first read is back.
  List<AppleMedication>? _shared;
  var _busy = true;
  var _failed = false;
  final _doses = <String, TextEditingController>{};

  NumberFormat get _numbers =>
      NumberFormat.decimalPattern(context.messages.localeName);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shared != null || !_busy || _doses.isNotEmpty) return;
    for (final signal in widget.selected) {
      _doses[signal.id] = _doseField(signal.threshold ?? 1);
    }
    _read();
  }

  @override
  void dispose() {
    for (final field in _doses.values) {
      field.dispose();
    }
    super.dispose();
  }

  TextEditingController _doseField(num dose) =>
      TextEditingController(text: _numbers.format(dose))
        ..addListener(() => setState(() {}));

  Future<void> _read({bool choose = false}) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    final medications = ref.read(appleMedicationsProvider);
    try {
      if (choose) await medications.choose();
      final shared = await medications.shared();
      if (!mounted) return;
      setState(() => _shared = shared);
    } on Object {
      // Said on the sheet and not logged: the error may name a medicine.
      if (!mounted) return;
      setState(() => _failed = true);
    }
    setState(() => _busy = false);
  }

  /// What can be picked: the shared ones, and those this habit already
  /// names even when they are no longer shared.
  List<AppleMedication> get _offered => [
    ...?_shared,
    for (final signal in widget.selected)
      if (!(_shared ?? const []).any((m) => m.dataType == signal.id))
        AppleMedication(
          id: medicationIdOf(signal.id),
          name: signal.title ?? '',
        ),
  ];

  void _toggle(AppleMedication medication) => setState(() {
    final field = _doses.remove(medication.dataType);
    if (field == null) {
      _doses[medication.dataType] = _doseField(medication.dose ?? 1);
    } else {
      // Its field is still in the tree until this frame is built.
      WidgetsBinding.instance.addPostFrameCallback((_) => field.dispose());
    }
  });

  num? _dose(String dataType) {
    final value = _numbers.tryParse(_doses[dataType]?.text.trim() ?? '');
    return value != null && value.isFinite && value > 0 ? value : null;
  }

  void _save() => Navigator.of(context).pop([
    for (final medication in _offered)
      if (_doses.containsKey(medication.dataType))
        HabitSignalForm(
          kind: HabitSignalKind.health,
          id: medication.dataType,
          mode: HabitSignalMode.atLeast,
          threshold: _dose(medication.dataType),
          title: medication.name,
        ),
  ]);

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final offered = _offered;
    Text said(String text) => Text(
      text,
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step4,
      children: [
        said(messages.medicationHelp),
        if (_shared == null && _busy)
          DesignSystemSpinner(semanticsLabel: messages.medicationTitle)
        else if (_failed)
          Semantics(liveRegion: true, child: said(messages.medicationFailed))
        else if (offered.isEmpty)
          said(messages.medicationNone),
        for (final medication in offered)
          DesignSystemSelectionRow(
            key: ValueKey('medication-${medication.id}'),
            title: medication.name,
            type: DesignSystemSelectionRowType.multiSelect,
            selected: _doses.containsKey(medication.dataType),
            onTap: () => _toggle(medication),
            secondaryLine: switch (_doses[medication.dataType]) {
              null => null,
              final field => DesignSystemTextInput(
                key: ValueKey('medication-dose-${medication.id}'),
                controller: field,
                label: [
                  messages.medicationDose,
                  if (medication.unit.isNotEmpty) '(${medication.unit})',
                ].join(' '),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            },
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DesignSystemButton(
            key: const ValueKey('medication-choose'),
            label: messages.medicationChoose,
            variant: DesignSystemButtonVariant.secondary,
            isLoading: _busy && _shared != null,
            onPressed: _busy ? null : () => _read(choose: true),
          ),
        ),
        DesignSystemButton(
          key: const ValueKey('medication-save'),
          label: messages.saveButtonLabel,
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          onPressed: _doses.keys.every((id) => _dose(id) != null)
              ? _save
              : null,
        ),
      ],
    );
  }
}
