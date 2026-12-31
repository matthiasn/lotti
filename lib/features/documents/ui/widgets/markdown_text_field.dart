import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_editing_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the format row's controls by.
abstract final class MarkdownFormatRowKeys {
  static const heading = Key('markdown-format-heading');
  static const list = Key('markdown-format-list');
  static const bold = Key('markdown-format-bold');
  static const undo = Key('markdown-format-undo');
}

/// Text on the page itself, without a frame and as tall as what is in it: the
/// page around it is what scrolls.
class PageTextField extends StatelessWidget {
  const new({
    required this.controller,
    required this.style,
    this.hintText,
    this.focusNode,
    this.undoController,
    this.enabled = true,
    this.autofocus = false,
    this.semanticsLabel,
    this.textInputAction,
    super.key,
  });

  final TextEditingController controller;
  final TextStyle style;
  final String? hintText;
  final FocusNode? focusNode;
  final UndoHistoryController? undoController;
  final bool enabled;
  final bool autofocus;
  final String? semanticsLabel;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Semantics(
      label: semanticsLabel,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        undoController: undoController,
        enabled: enabled,
        autofocus: autofocus,
        maxLines: null,
        keyboardType: textInputAction == null
            ? TextInputType.multiline
            : TextInputType.text,
        textInputAction: textInputAction,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          if (controller is MarkdownEditingController)
            const MarkdownTypingFormatter(),
        ],
        // Headings stand taller than the lines around them.
        strutStyle: StrutStyle.disabled,
        cursorColor: tokens.colors.interactive.enabled,
        style: style,
        // `collapsed` clears only `border`; the theme would add its outlines.
        decoration:
            InputDecoration.collapsed(
              hintText: hintText,
              hintStyle: style.copyWith(color: tokens.colors.text.lowEmphasis),
            ).copyWith(
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              filled: false,
            ),
      ),
    );
  }
}

/// The few things that cannot be typed as words: a heading, a list, bold — and
/// the way back.
class MarkdownFormatRow extends StatelessWidget {
  const new({
    required this.controller,
    required this.undoController,
    super.key,
  });

  final MarkdownEditingController controller;
  final UndoHistoryController undoController;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    Widget button(Key key, String label, VoidCallback onPressed) =>
        DesignSystemButton(
          key: key,
          label: label,
          variant: DesignSystemButtonVariant.quiet,
          onPressed: onPressed,
        );
    // Part of the field: tapping one keeps the keyboard up.
    return TextFieldTapRegion(
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  button(
                    MarkdownFormatRowKeys.heading,
                    messages.documentEditHeading,
                    controller.toggleHeading,
                  ),
                  button(
                    MarkdownFormatRowKeys.list,
                    messages.documentEditList,
                    controller.toggleList,
                  ),
                  button(
                    MarkdownFormatRowKeys.bold,
                    messages.documentEditBold,
                    controller.toggleBold,
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: undoController,
            builder: (context, history, _) => DesignSystemIconAction(
              key: MarkdownFormatRowKeys.undo,
              icon: LottiIcons.undo,
              tooltip: messages.designSystemUndoLabel,
              onPressed: history.canUndo ? undoController.undo : null,
            ),
          ),
        ],
      ),
    );
  }
}
