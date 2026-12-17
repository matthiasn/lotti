import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the sheet that writes the promise of the goal coached by
/// [agentId]: a new one, or [promise] to change or remove.
Future<void> showGoalPromiseSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String agentId,
  HabitDefinition? promise,
}) {
  final service = ref.read(goalPromiseServiceProvider);
  final logger = ref.read(domainLoggerProvider);
  Future<bool> attempt(Future<bool> Function() write) async {
    try {
      return await write();
    } on Object catch (error, stackTrace) {
      logger.error(
        LogDomain.general,
        error,
        stackTrace: stackTrace,
        subDomain: 'GoalPromiseSheet',
      );
      return false;
    }
  }

  return DsActionModal.show<void>(
    context: context,
    title: context.messages.goalPromiseTitle,
    builder: (sheetContext) => GoalPromiseForm(
      initialWhen: promise?.cue ?? '',
      initialThen: promise?.name ?? '',
      onSave: (when, then) => attempt(
        () async =>
            await service?.save(agentId: agentId, when: when, then: then) !=
            null,
      ),
      onRemove: promise == null || service == null
          ? null
          : () => attempt(() async {
              await service.remove(promise);
              return true;
            }),
    ),
  );
}

/// The two parts of a promise, "when …" and "I will …", with the sheet's
/// actions. [onSave] and [onRemove] answer whether the write landed; the
/// sheet closes when it did and says so under the fields when it did not.
class GoalPromiseForm extends StatefulWidget {
  const new({
    required this.onSave,
    this.initialWhen = '',
    this.initialThen = '',
    this.onRemove,
    super.key,
  });

  final String initialWhen;
  final String initialThen;
  final Future<bool> Function(String when, String then) onSave;

  /// Null for a promise that is not saved yet.
  final Future<bool> Function()? onRemove;

  @override
  State<GoalPromiseForm> createState() => _GoalPromiseFormState();
}

class _GoalPromiseFormState extends State<GoalPromiseForm> {
  late final _when = TextEditingController(text: widget.initialWhen);
  late final _then = TextEditingController(text: widget.initialThen);
  var _saving = false;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _when.addListener(_changed);
    _then.addListener(_changed);
  }

  @override
  void dispose() {
    _when.dispose();
    _then.dispose();
    super.dispose();
  }

  void _changed() => setState(() => _failed = false);

  bool get _canSave =>
      !_saving && _when.text.trim().isNotEmpty && _then.text.trim().isNotEmpty;

  Future<void> _run(Future<bool> Function() write) async {
    setState(() => _saving = true);
    final done = await write();
    if (!mounted) return;
    if (done) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final onRemove = widget.onRemove;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextarea(
          key: const ValueKey('goal-promise-when'),
          controller: _when,
          label: messages.goalPromiseWhenLabel,
          hintText: messages.goalPromiseWhenHint,
          minLines: 2,
          growWithContent: true,
          enabled: !_saving,
        ),
        SizedBox(height: tokens.spacing.step4),
        DesignSystemTextarea(
          key: const ValueKey('goal-promise-then'),
          controller: _then,
          label: messages.goalPromiseThenLabel,
          hintText: messages.goalPromiseThenHint,
          errorText: _failed ? messages.saveFailedRetry : null,
          minLines: 2,
          growWithContent: true,
          enabled: !_saving,
        ),
        SizedBox(height: tokens.spacing.step5),
        DesignSystemModalActionBar(
          primary: DesignSystemButton(
            key: const ValueKey('goal-promise-save'),
            label: messages.saveButtonLabel,
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            onPressed: _canSave
                ? () => _run(() => widget.onSave(_when.text, _then.text))
                : null,
          ),
          secondary: [
            if (onRemove != null)
              DesignSystemButton(
                key: const ValueKey('goal-promise-remove'),
                label: messages.deleteButton,
                variant: DesignSystemButtonVariant.danger,
                onPressed: _saving ? null : () => _run(onRemove),
              ),
            DesignSystemButton(
              key: const ValueKey('goal-promise-cancel'),
              label: messages.cancelButton,
              variant: DesignSystemButtonVariant.quiet,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
  }
}
