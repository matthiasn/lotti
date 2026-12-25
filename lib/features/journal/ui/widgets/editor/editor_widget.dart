// flutter_quill's API takes the SDK's own material types.
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_styles.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_toolbar.dart';
import 'package:lotti/features/journal/ui/widgets/editor/embed_builders.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/features/speech/services/speech_dictionary_service.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:material_ui/material_ui.dart';

/// Returns the appropriate user-facing message for a speech dictionary result.
/// Returns null for edge cases that should be silent (no user notification needed).
///
/// This is extracted as a top-level function for testability.
String? getDictionaryResultMessage(
  SpeechDictionaryResult result,
  AppLocalizations messages,
) {
  return switch (result) {
    SpeechDictionaryResult.success => messages.addToDictionarySuccess,
    SpeechDictionaryResult.duplicate => messages.addToDictionaryDuplicate,
    SpeechDictionaryResult.termTooLong => messages.addToDictionaryTooLong,
    SpeechDictionaryResult.saveFailed => messages.addToDictionarySaveFailed,
    // Silent for truly unexpected edge cases
    SpeechDictionaryResult.emptyTerm ||
    SpeechDictionaryResult.entryNotFound => null,
  };
}

/// Extracts the currently selected text from a QuillController.
/// Returns an empty string if no text is selected (selection is collapsed).
///
/// This is extracted as a top-level function for testability.
String getSelectedText(QuillController controller) {
  final selection = controller.selection;
  if (selection.isCollapsed) {
    return '';
  }
  return controller.document.getPlainText(
    selection.start,
    selection.end - selection.start,
  );
}

/// Shows a toast with the dictionary result message if applicable.
/// Returns true if a toast was shown, false otherwise.
///
/// This is extracted as a top-level function for testability.
bool showDictionaryResultToast(
  BuildContext context,
  SpeechDictionaryResult result,
  AppLocalizations messages,
) {
  final message = getDictionaryResultMessage(result, messages);
  if (message == null) {
    return false;
  }

  // Silent results (emptyTerm / entryNotFound) return a
  // null message above and never reach this switch — the default warning
  // arm is the common fall-through for the remaining warning cases.
  final tone = switch (result) {
    SpeechDictionaryResult.success => DesignSystemToastTone.success,
    SpeechDictionaryResult.saveFailed => DesignSystemToastTone.error,
    _ => DesignSystemToastTone.warning,
  };

  context.showToast(tone: tone, title: message);
  return true;
}

/// Rich-text editor for a journal entry's body, backed by the Quill controller
/// and focus node owned by [EntryController] (keyed by `entryId`).
///
/// The toolbar and surrounding card chrome appear only while the entry is
/// focused/being edited (`shouldShowEditorToolBar`); otherwise it renders as
/// flat transparent text. Its local save command keeps Primary+S attached to
/// the editor on every surface where it is embedded. Adds an "Add to
/// Dictionary" context-menu action that pushes the selected term into the
/// entry category's speech dictionary.
class EditorWidget extends ConsumerStatefulWidget {
  const new({
    required this.entryId,
    super.key,
    this.minHeight = 40,
    this.maxHeight = double.maxFinite,
    this.margin,
  });

  final String entryId;
  final double maxHeight;
  final double minHeight;
  final EdgeInsets? margin;

  @override
  ConsumerState<EditorWidget> createState() => _EditorWidgetState();
}

class _EditorWidgetState extends ConsumerState<EditorWidget> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = entryControllerProvider(widget.entryId);
    final notifier = ref.read(provider.notifier);
    final entryState = ref.watch(provider);

    final controller = notifier.controller;
    final focusNode = notifier.focusNode;

    final shouldShowEditorToolBar =
        entryState.value?.shouldShowEditorToolBar ?? false;

    final contentPadding = shouldShowEditorToolBar
        ? const EdgeInsets.only(top: 5, bottom: 15, left: 10, right: 10)
        : EdgeInsets.zero;

    return Card(
      margin: widget.margin,
      color: shouldShowEditorToolBar
          ? context.colorScheme.surface.brighten()
          : Colors.transparent,
      elevation: 0,
      clipBehavior: shouldShowEditorToolBar ? Clip.hardEdge : Clip.none,
      // While editing, the panel sits on the same dark surface as the entry card
      // around it, so a brightness step alone is imperceptible. A clear outline
      // bounds the whole editing panel (toolbar + text) so it reads as a single,
      // distinct edit zone within the card — the toolbar and text stay one
      // surface inside that boundary. Transparent (no box) when read-only.
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(inputBorderRadius),
        ),
        side: BorderSide(
          color: shouldShowEditorToolBar
              ? context.colorScheme.outline
              : Colors.transparent,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: widget.maxHeight,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shouldShowEditorToolBar)
              ToolbarWidget(
                controller: controller,
                entryId: widget.entryId,
              ),
            Flexible(
              child: AppCommandScope(
                handlers: {
                  AppCommandId.save: AppCommandHandler(
                    isEnabled: () => shouldShowEditorToolBar,
                    invoke: (_) => notifier.save(),
                  ),
                },
                child: RichTextEditor(
                  controller: controller,
                  scrollController: _scrollController,
                  focusNode: focusNode,
                  // When read-only/unfocused the editor hugs its content — no
                  // reserved blank band beneath a short note (which left the
                  // following value line floating over a void). The min tap
                  // height only applies while it is being edited.
                  minHeight: shouldShowEditorToolBar ? widget.minHeight : 0,
                  padding: contentPadding,
                  contextMenuBuilder: (context, rawEditorState) =>
                      _buildContextMenu(context, rawEditorState, controller),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a custom context menu with standard items plus "Add to Dictionary".
  ///
  /// The "Add to Dictionary" option appears only when text is selected.
  /// It adds the selected term to the speech dictionary of the entry's category.
  Widget _buildContextMenu(
    BuildContext context,
    QuillRawEditorState rawEditorState,
    QuillController controller,
  ) {
    final selectedText = getSelectedText(controller);
    final trimmedText = selectedText.trim();

    final buttonItems = <ContextMenuButtonItem>[
      // Standard context menu items
      ...rawEditorState.contextMenuButtonItems,

      // Add "Add to Dictionary" option if text is selected
      if (trimmedText.isNotEmpty)
        ContextMenuButtonItem(
          label: context.messages.addToDictionary,
          onPressed: () {
            _addToDictionary(context, trimmedText);
            // Hide context menu
            ContextMenuController.removeAny();
          },
        ),
    ];

    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: rawEditorState.contextMenuAnchors,
      buttonItems: buttonItems,
    );
  }

  /// Adds the selected term to the speech dictionary, limited to the
  /// entry's category when it has one.
  ///
  /// Shows a toast for the outcome; silent for edge cases.
  Future<void> _addToDictionary(
    BuildContext context,
    String term,
  ) async {
    final service = ref.read(speechDictionaryServiceProvider);
    final result = await service.addTermForEntry(
      entryId: widget.entryId,
      term: term,
    );

    if (!context.mounted) return;

    showDictionaryResultToast(context, result, context.messages);
  }
}

/// The app's rich text editor, over a [controller] its host owns: styles,
/// embeds, Markdown shortcuts and colours, without the frame or the toolbar.
class RichTextEditor extends StatelessWidget {
  const new({
    required this.controller,
    required this.scrollController,
    required this.focusNode,
    this.scrollable = true,
    this.minHeight = 0,
    this.padding = EdgeInsets.zero,
    this.contextMenuBuilder,
    super.key,
  });

  final QuillController controller;

  /// The editor's own, or with [scrollable] off that of the view around it,
  /// which it then scrolls to keep the cursor in sight.
  final ScrollController scrollController;
  final FocusNode focusNode;
  final bool scrollable;
  final double minHeight;
  final EdgeInsets padding;
  final QuillEditorContextMenuBuilder? contextMenuBuilder;

  @override
  Widget build(BuildContext context) => QuillEditor(
    controller: controller,
    scrollController: scrollController,
    focusNode: focusNode,
    config: QuillEditorConfig(
      embedBuilders: const [
        DividerEmbedBuilder(),
        ImageEmbedBuilder(),
      ],
      unknownEmbedBuilder: const UnknownEmbedBuilder(),
      textSelectionThemeData: legacy.TextSelectionThemeData(
        cursorColor: context.colorScheme.onSurface,
        selectionColor: context.colorScheme.primary.withAlpha(127),
      ),
      // ignore: experimental_member_use
      spaceShortcutEvents: [
        formatHyphenToBulletList,
        formatOrderedNumberToList,
        formatHeaderToHeaderStyle,
        formatHeader2ToHeaderStyle,
        formatHeader3ToHeaderStyle,
      ],
      scrollable: scrollable,
      minHeight: minHeight,
      placeholder: context.messages.editorPlaceholder,
      padding: padding,
      keyboardAppearance: Theme.of(context).brightness,
      customStyles: customEditorStyles(
        themeData: Theme.of(context),
        tokens: context.designTokens,
      ),
      contextMenuBuilder: contextMenuBuilder,
    ),
  );
}
