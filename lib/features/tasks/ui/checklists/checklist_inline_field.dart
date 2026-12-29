import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_item_row.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The words of a checklist item, typed in the row itself: the row's own text
/// style and no box, so nothing jumps when a title becomes a field.
///
/// Enter and *Done* hand non-empty text to [onSubmit]; *Done*, Escape, Enter
/// on an empty field and a tap elsewhere while nothing was typed call
/// [onClose]. Unsaved words are never dropped or saved by a tap elsewhere.
/// With [staysOpen] Enter empties the field for the next item instead of
/// closing it.
class ChecklistInlineField extends StatefulWidget {
  const new({
    required this.onSubmit,
    required this.onClose,
    this.initialValue = '',
    this.staysOpen = false,
    super.key,
  });

  final ValueChanged<String> onSubmit;
  final VoidCallback onClose;
  final String initialValue;
  final bool staysOpen;

  @override
  State<ChecklistInlineField> createState() => _ChecklistInlineFieldState();
}

class _ChecklistInlineFieldState extends State<ChecklistInlineField> {
  late final _controller = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initialValue,
      selection: TextSelection.collapsed(offset: widget.initialValue.length),
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Hands over what was typed, if it is new; says whether there was text.
  bool _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return false;
    if (text != widget.initialValue) widget.onSubmit(text);
    return true;
  }

  void _onEnter() {
    if (_submit() && widget.staysOpen) {
      _controller.clear();
    } else {
      widget.onClose();
    }
  }

  void _onDone() {
    _submit();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.body.bodySmall;
    return AppCommandScope(
      handlers: {
        AppCommandId.save: AppCommandHandler(invoke: (_) => _onEnter()),
        AppCommandId.cancel: AppCommandHandler(
          invoke: (_) => widget.onClose(),
        ),
      },
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              minLines: 1,
              maxLines: 4,
              // Enter submits, also where the field wraps.
              keyboardType: TextInputType.text,
              textInputAction: widget.staysOpen
                  ? TextInputAction.next
                  : TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _onEnter(),
              // Keeps focus and keyboard: the default gives them up.
              onEditingComplete: () {},
              onTapOutside: (_) {
                if (_controller.text.trim() == widget.initialValue) {
                  widget.onClose();
                }
              },
              style: style.copyWith(color: tokens.colors.text.highEmphasis),
              // `collapsed` only clears `border`: the app theme would still
              // draw its focused outline, tight around the words. The row's
              // padding is the field's own, so all of the row takes a tap.
              decoration:
                  InputDecoration.collapsed(
                    hintText: context.messages.checklistItemHint,
                    hintStyle: style.copyWith(
                      color: tokens.colors.text.lowEmphasis,
                    ),
                  ).copyWith(
                    focusedBorder: InputBorder.none,
                    contentPadding: ChecklistRowFrame.textPadding(tokens),
                    // Desktop's compact density would cut the padding short.
                    visualDensity: VisualDensity.standard,
                  ),
            ),
          ),
          DesignSystemButton(
            label: context.messages.doneButton,
            variant: DesignSystemButtonVariant.tertiary,
            onPressed: _onDone,
          ),
        ],
      ),
    );
  }
}
