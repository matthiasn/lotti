import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_toolbar.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_tools.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_widget.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:material_ui/material_ui.dart';

/// The editor open on the text of a conflict. It writes nowhere by itself: its
/// host hears every change.
class ConflictTextEditor {
  new({required EntryText text, required ValueChanged<EntryText> onChanged})
    : controller = makeController(
        serializedQuill: jsonEncode(textDocumentOf(text).toJson()),
        markdownPasteEnabled: true,
      ) {
    controller.moveCursorToEnd();
    _changes = controller.changes.listen(
      (_) => onChanged(entryTextFromController(controller)),
    );
  }

  final QuillController controller;
  final focusNode = FocusNode();
  late final StreamSubscription<DocChange> _changes;

  // ignore: avoid_setters_without_getters
  set isReadOnly(bool value) => controller.readOnly = value;

  /// Adds [text] at the end, after an empty line. Undone like any typing.
  void add(EntryText text) {
    if (controller.readOnly) return;
    final written = controller.document.toDelta();
    final joined = joinTextDocuments(written, textDocumentOf(text));
    if (joined == written) return;
    controller
      ..compose(
        _changeBeforeLastBreak(written, joined),
        controller.selection,
        ChangeSource.local,
      )
      ..moveCursorToEnd();
  }

  static int _lastBreak(Delta document) =>
      document.toList().map((operation) => operation.length!).sum - 1;

  /// What turns [from] into [to]. Unlike [Delta.diff] it leaves the last line
  /// break in place and only formats it anew: Quill inserts nothing after it.
  static Delta _changeBeforeLastBreak(Delta from, Delta to) {
    final first = from.diff(to).toList().firstOrNull;
    final last = _lastBreak(from);
    final kept = first != null && first.isPlain && first.isRetain
        ? min(first.length!, last)
        : 0;
    final change = Delta()..retain(kept);
    to.slice(kept, _lastBreak(to)).toList().forEach(change.push);
    return change
      ..delete(last - kept)
      ..retain(1, {
        for (final format in from.last.attributes?.keys ?? <String>[])
          format: null,
        ...?to.last.attributes,
      });
  }

  /// Ends the writing: whatever still changes the text is heard no more.
  void stop() {
    _changes.cancel();
    focusNode.unfocus();
  }

  void dispose() {
    _changes.cancel();
    controller.dispose();
    focusNode.dispose();
  }
}

/// What a page for deciding lets the user do with the text, beyond taking
/// that of a version.
class ConflictTextActions {
  const new({
    required this.editor,
    required this.scrollController,
    required this.onUseAll,
    required this.onEdit,
    required this.onDone,
  });

  /// `null` while the text is there to read.
  final ConflictTextEditor? editor;

  /// Of the page around the editor, which grows with its text.
  final ScrollController scrollController;
  final void Function({required bool useAll}) onUseAll;
  final VoidCallback onEdit;
  final VoidCallback onDone;
}

/// The text while it is written, in the place where it is read.
class ConflictTextField extends StatelessWidget {
  const new({
    required this.editor,
    required this.scrollController,
    required this.label,
    super.key,
  });

  final ConflictTextEditor editor;
  final ScrollController scrollController;

  /// What a screen reader calls the text.
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Semantics(
      container: true,
      label: label,
      child: Material(
        // The toolbar's, so that the two are one panel.
        color: context.colorScheme.surface.brighten(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radii.m),
          side: BorderSide(color: tokens.colors.interactive.enabled),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            FormattingToolbar(
              controller: editor.controller,
              focusNode: editor.focusNode,
            ),
            RichTextEditor(
              controller: editor.controller,
              focusNode: editor.focusNode,
              scrollController: scrollController,
              scrollable: false,
              minHeight: tokens.spacing.step9,
              padding: EdgeInsets.fromLTRB(
                tokens.spacing.step4,
                tokens.spacing.step2,
                tokens.spacing.step4,
                tokens.spacing.step4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The two ways to keep more than one version's text, or the way out of
/// writing it.
class ConflictTextButtons extends StatelessWidget {
  const new({
    required this.actions,
    required this.textCount,
    required this.usesAll,
    super.key,
  });

  final ConflictTextActions actions;

  /// How many texts could be kept together.
  final int textCount;
  final bool usesAll;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    Widget button(String label, VoidCallback onPressed) => DesignSystemButton(
      label: label,
      variant: DesignSystemButtonVariant.tertiary,
      tapTargetSize: MaterialTapTargetSize.padded,
      alignsLabelToLeadingEdge: true,
      onPressed: onPressed,
    );
    return Wrap(
      spacing: context.designTokens.spacing.step3,
      children: [
        if (actions.editor != null)
          button(messages.doneButton, actions.onDone)
        else ...[
          if (textCount > 1)
            button(
              usesAll
                  ? messages.conflictUseOneText
                  : textCount > 2
                  ? messages.conflictUseAllTexts
                  : messages.conflictUseBothTexts,
              () => actions.onUseAll(useAll: !usesAll),
            ),
          button(messages.conflictEditText, actions.onEdit),
        ],
      ],
    );
  }
}
